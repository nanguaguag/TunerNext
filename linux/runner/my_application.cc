#include "my_application.h"

#include <flutter_linux/flutter_linux.h>
#ifdef GDK_WINDOWING_X11
#include <gdk/gdkx.h>
#endif

#include <cstring>
#include <string>
#include <vector>

#include "flutter/generated_plugin_registrant.h"
#include "metronome_output.h"

struct _MyApplication {
  GtkApplication parent_instance;
  char** dart_entrypoint_arguments;
  LinuxMetronomeOutput* metronome_output;
  FlMethodChannel* metronome_channel;
  FlMethodChannel* transport_channel;
  FlMethodChannel* platform_channel;
};

G_DEFINE_TYPE(MyApplication, my_application, GTK_TYPE_APPLICATION)

namespace {

struct IdleOpenReply {
  FlMethodCall* call;
  bool ok;
  std::string error;
};

struct IdleWriteReply {
  FlMethodCall* call;
  bool has_head;
  int64_t head;
  std::string error;
};

gboolean dispatch_open_reply(gpointer user_data) {
  auto* reply = static_cast<IdleOpenReply*>(user_data);
  if (reply->ok) {
    fl_method_call_respond_success(reply->call, nullptr, nullptr);
  } else {
    fl_method_call_respond_error(reply->call, "metronome_audio",
                                 reply->error.c_str(), nullptr, nullptr);
  }
  g_object_unref(reply->call);
  delete reply;
  return G_SOURCE_REMOVE;
}

gboolean dispatch_write_reply(gpointer user_data) {
  auto* reply = static_cast<IdleWriteReply*>(user_data);
  if (!reply->error.empty()) {
    fl_method_call_respond_error(reply->call, "metronome_audio",
                                 reply->error.c_str(), nullptr, nullptr);
  } else if (reply->has_head) {
    g_autoptr(FlValue) value = fl_value_new_int(reply->head);
    fl_method_call_respond_success(reply->call, value, nullptr);
  } else {
    fl_method_call_respond_success(reply->call, nullptr, nullptr);
  }
  g_object_unref(reply->call);
  delete reply;
  return G_SOURCE_REMOVE;
}

bool extract_float_pcm(FlValue* args, std::vector<float>* out_pcm) {
  if (args == nullptr) return false;
  FlValue* target = args;
  if (fl_value_get_type(args) == FL_VALUE_TYPE_LIST &&
      fl_value_get_length(args) > 0) {
    target = fl_value_get_list_value(args, 0);
  }
  if (target == nullptr ||
      fl_value_get_type(target) != FL_VALUE_TYPE_FLOAT32_LIST) {
    return false;
  }
  const size_t len = fl_value_get_length(target);
  const float* data = fl_value_get_float32_list(target);
  out_pcm->assign(data, data + len);
  return true;
}

void metronome_method_call_cb(FlMethodChannel* /*channel*/,
                              FlMethodCall* method_call,
                              gpointer user_data) {
  auto* self = MY_APPLICATION(user_data);
  const gchar* method = fl_method_call_get_name(method_call);
  FlValue* args = fl_method_call_get_args(method_call);

  if (std::strcmp(method, "open") == 0) {
    if (args == nullptr || fl_value_get_type(args) != FL_VALUE_TYPE_INT) {
      fl_method_call_respond_error(method_call, "metronome_audio",
                                   "Invalid sample rate", nullptr, nullptr);
      return;
    }
    const int rate = static_cast<int>(fl_value_get_int(args));
    g_object_ref(method_call);
    self->metronome_output->Open(
        rate, [method_call](bool ok, const std::string& error) {
          auto* reply = new IdleOpenReply{method_call, ok, error};
          g_idle_add(dispatch_open_reply, reply);
        });
    return;
  }

  if (std::strcmp(method, "write") == 0) {
    std::vector<float> pcm;
    if (!extract_float_pcm(args, &pcm)) {
      fl_method_call_respond_error(method_call, "metronome_audio",
                                   "Expected Float32List PCM block", nullptr,
                                   nullptr);
      return;
    }
    g_object_ref(method_call);
    self->metronome_output->Write(
        std::move(pcm),
        [method_call](bool has_head, int64_t head, const std::string& error) {
          auto* reply = new IdleWriteReply{method_call, has_head, head, error};
          g_idle_add(dispatch_write_reply, reply);
        });
    return;
  }

  if (std::strcmp(method, "close") == 0) {
    self->metronome_output->Close();
    fl_method_call_respond_success(method_call, nullptr, nullptr);
    return;
  }

  if (std::strcmp(method, "info") == 0) {
    g_autoptr(FlValue) info = fl_value_new_map();
    fl_value_set_string_take(info, "vibrator", fl_value_new_bool(FALSE));
    fl_value_set_string_take(
        info, "queuedMs", fl_value_new_int(self->metronome_output->QueuedMs()));
    fl_value_set_string_take(
        info, "audioApi",
        fl_value_new_string(self->metronome_output->AudioApiName()));
    fl_method_call_respond_success(method_call, info, nullptr);
    return;
  }

  fl_method_call_respond_not_implemented(method_call, nullptr);
}

void transport_method_call_cb(FlMethodChannel* /*channel*/,
                              FlMethodCall* method_call,
                              gpointer /*user_data*/) {
  const gchar* method = fl_method_call_get_name(method_call);
  if (std::strcmp(method, "source") == 0 ||
      std::strcmp(method, "translations") == 0) {
    const char* uri = (std::strcmp(method, "source") == 0)
                          ? "https://codeberg.org/thetwom/metronome"
                          : "https://translate.codeberg.org/projects/metronome";
    g_autoptr(GError) error = nullptr;
    gboolean opened = g_app_info_launch_default_for_uri(uri, nullptr, &error);
    g_autoptr(FlValue) result = fl_value_new_bool(opened);
    fl_method_call_respond_success(method_call, result, nullptr);
    return;
  }
  if (std::strcmp(method, "begin") == 0) {
    g_autoptr(FlValue) result = fl_value_new_bool(TRUE);
    fl_method_call_respond_success(method_call, result, nullptr);
    return;
  }
  if (std::strcmp(method, "metadata") == 0 || std::strcmp(method, "end") == 0) {
    fl_method_call_respond_success(method_call, nullptr, nullptr);
    return;
  }
  fl_method_call_respond_not_implemented(method_call, nullptr);
}

void platform_method_call_cb(FlMethodChannel* /*channel*/,
                             FlMethodCall* method_call,
                             gpointer /*user_data*/) {
  const gchar* method = fl_method_call_get_name(method_call);
  if (std::strcmp(method, "setDisplayOnLockScreen") == 0 ||
      std::strcmp(method, "getSystemAccentColor") == 0) {
    fl_method_call_respond_success(method_call, nullptr, nullptr);
    return;
  }
  // shareFile, decodeMetronomeSound, decodeAudioFile and getInitialOpenFile
  // intentionally fall back to FilePicker.saveFile, pure-Dart WAV/ffmpeg,
  // and dart_entrypoint_arguments on Linux.
  fl_method_call_respond_not_implemented(method_call, nullptr);
}

}  // namespace

// Called when first Flutter frame received.
static void first_frame_cb(MyApplication* self, FlView* view) {
  gtk_widget_show(gtk_widget_get_toplevel(GTK_WIDGET(view)));
}

// Implements GApplication::activate.
static void my_application_activate(GApplication* application) {
  MyApplication* self = MY_APPLICATION(application);
  GtkWindow* window =
      GTK_WINDOW(gtk_application_window_new(GTK_APPLICATION(application)));

  // Use a header bar when running in GNOME as this is the common style used
  // by applications and is the setup most users will be using (e.g. Ubuntu
  // desktop).
  // If running on X and not using GNOME then just use a traditional title bar
  // in case the window manager does more exotic layout, e.g. tiling.
  // If running on Wayland assume the header bar will work (may need changing
  // if future cases occur).
  gboolean use_header_bar = TRUE;
#ifdef GDK_WINDOWING_X11
  GdkScreen* screen = gtk_window_get_screen(window);
  if (GDK_IS_X11_SCREEN(screen)) {
    const gchar* wm_name = gdk_x11_screen_get_window_manager_name(screen);
    if (g_strcmp0(wm_name, "GNOME Shell") != 0) {
      use_header_bar = FALSE;
    }
  }
#endif
  if (use_header_bar) {
    GtkHeaderBar* header_bar = GTK_HEADER_BAR(gtk_header_bar_new());
    gtk_widget_show(GTK_WIDGET(header_bar));
    gtk_header_bar_set_title(header_bar, "tunerNext");
    gtk_header_bar_set_show_close_button(header_bar, TRUE);
    gtk_window_set_titlebar(window, GTK_WIDGET(header_bar));
  } else {
    gtk_window_set_title(window, "tunerNext");
  }

  gtk_window_set_default_size(window, 1280, 720);

  g_autoptr(FlDartProject) project = fl_dart_project_new();
  fl_dart_project_set_dart_entrypoint_arguments(
      project, self->dart_entrypoint_arguments);

  FlView* view = fl_view_new(project);
  GdkRGBA background_color;
  // Background defaults to black, override it here if necessary, e.g. #00000000
  // for transparent.
  gdk_rgba_parse(&background_color, "#000000");
  fl_view_set_background_color(view, &background_color);
  gtk_widget_show(GTK_WIDGET(view));
  gtk_container_add(GTK_CONTAINER(window), GTK_WIDGET(view));

  // Show the window when Flutter renders.
  // Requires the view to be realized so we can start rendering.
  g_signal_connect_swapped(view, "first-frame", G_CALLBACK(first_frame_cb),
                           self);
  gtk_widget_realize(GTK_WIDGET(view));

  fl_register_plugins(FL_PLUGIN_REGISTRY(view));

  if (self->metronome_output == nullptr) {
    self->metronome_output = new LinuxMetronomeOutput();
  }
  FlBinaryMessenger* messenger =
      fl_engine_get_binary_messenger(fl_view_get_engine(view));
  g_autoptr(FlStandardMethodCodec) codec = fl_standard_method_codec_new();

  g_clear_object(&self->metronome_channel);
  self->metronome_channel = fl_method_channel_new(
      messenger, "de.moekadu.tuner/metronome", FL_METHOD_CODEC(codec));
  fl_method_channel_set_method_call_handler(
      self->metronome_channel, metronome_method_call_cb, self, nullptr);

  g_clear_object(&self->transport_channel);
  self->transport_channel = fl_method_channel_new(
      messenger, "de.moekadu.tuner/transport", FL_METHOD_CODEC(codec));
  fl_method_channel_set_method_call_handler(
      self->transport_channel, transport_method_call_cb, self, nullptr);

  g_clear_object(&self->platform_channel);
  self->platform_channel = fl_method_channel_new(
      messenger, "de.moekadu.tuner/platform", FL_METHOD_CODEC(codec));
  fl_method_channel_set_method_call_handler(
      self->platform_channel, platform_method_call_cb, self, nullptr);

  gtk_widget_grab_focus(GTK_WIDGET(view));
}

// Implements GApplication::local_command_line.
static gboolean my_application_local_command_line(GApplication* application,
                                                  gchar*** arguments,
                                                  int* exit_status) {
  MyApplication* self = MY_APPLICATION(application);
  // Strip out the first argument as it is the binary name.
  self->dart_entrypoint_arguments = g_strdupv(*arguments + 1);

  g_autoptr(GError) error = nullptr;
  if (!g_application_register(application, nullptr, &error)) {
    g_warning("Failed to register: %s", error->message);
    *exit_status = 1;
    return TRUE;
  }

  g_application_activate(application);
  *exit_status = 0;

  return TRUE;
}

// Implements GApplication::startup.
static void my_application_startup(GApplication* application) {
  G_APPLICATION_CLASS(my_application_parent_class)->startup(application);
}

// Implements GApplication::shutdown.
static void my_application_shutdown(GApplication* application) {
  MyApplication* self = MY_APPLICATION(application);
  if (self->metronome_output != nullptr) {
    self->metronome_output->Close();
  }
  G_APPLICATION_CLASS(my_application_parent_class)->shutdown(application);
}

// Implements GObject::dispose.
static void my_application_dispose(GObject* object) {
  MyApplication* self = MY_APPLICATION(object);
  g_clear_object(&self->metronome_channel);
  g_clear_object(&self->transport_channel);
  g_clear_object(&self->platform_channel);
  if (self->metronome_output != nullptr) {
    delete self->metronome_output;
    self->metronome_output = nullptr;
  }
  g_clear_pointer(&self->dart_entrypoint_arguments, g_strfreev);
  G_OBJECT_CLASS(my_application_parent_class)->dispose(object);
}

static void my_application_class_init(MyApplicationClass* klass) {
  G_APPLICATION_CLASS(klass)->activate = my_application_activate;
  G_APPLICATION_CLASS(klass)->local_command_line =
      my_application_local_command_line;
  G_APPLICATION_CLASS(klass)->startup = my_application_startup;
  G_APPLICATION_CLASS(klass)->shutdown = my_application_shutdown;
  G_OBJECT_CLASS(klass)->dispose = my_application_dispose;
}

static void my_application_init(MyApplication* self) {}

MyApplication* my_application_new() {
  // Set the program name to the application ID, which helps various systems
  // like GTK and desktop environments map this running application to its
  // corresponding .desktop file. This ensures better integration by allowing
  // the application to be recognized beyond its binary name.
  g_set_prgname(APPLICATION_ID);

  return MY_APPLICATION(g_object_new(my_application_get_type(),
                                     "application-id", APPLICATION_ID, "flags",
                                     G_APPLICATION_NON_UNIQUE, nullptr));
}
