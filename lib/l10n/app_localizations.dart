import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_cs.dart';
import 'app_localizations_de.dart';
import 'app_localizations_en.dart';
import 'app_localizations_es.dart';
import 'app_localizations_fr.dart';
import 'app_localizations_hu.dart';
import 'app_localizations_it.dart';
import 'app_localizations_ja.dart';
import 'app_localizations_nl.dart';
import 'app_localizations_pl.dart';
import 'app_localizations_pt.dart';
import 'app_localizations_ro.dart';
import 'app_localizations_ru.dart';
import 'app_localizations_sk.dart';
import 'app_localizations_sv.dart';
import 'app_localizations_tr.dart';
import 'app_localizations_uk.dart';
import 'app_localizations_vi.dart';
import 'app_localizations_zh.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('cs'),
    Locale('de'),
    Locale('en'),
    Locale('es'),
    Locale('fr'),
    Locale('hu'),
    Locale('it'),
    Locale('ja'),
    Locale('nl'),
    Locale('pl'),
    Locale('pt'),
    Locale('pt', 'BR'),
    Locale('ro'),
    Locale('ru'),
    Locale('sk'),
    Locale('sv'),
    Locale('tr'),
    Locale('uk'),
    Locale('vi'),
    Locale('zh'),
  ];

  /// No description provided for @appName.
  ///
  /// In en, this message translates to:
  /// **'Tuner'**
  String get appName;

  /// No description provided for @percent.
  ///
  /// In en, this message translates to:
  /// **'{count}%'**
  String percent(int count);

  /// No description provided for @hertz.
  ///
  /// In en, this message translates to:
  /// **'{value} Hz'**
  String hertz(num value);

  /// No description provided for @hertz1f.
  ///
  /// In en, this message translates to:
  /// **'{value} Hz'**
  String hertz1f(num value);

  /// No description provided for @hertzStr.
  ///
  /// In en, this message translates to:
  /// **'{value} Hz'**
  String hertzStr(String value);

  /// No description provided for @seconds.
  ///
  /// In en, this message translates to:
  /// **'{value} s'**
  String seconds(num value);

  /// No description provided for @windowingFunction.
  ///
  /// In en, this message translates to:
  /// **'Windowing function'**
  String get windowingFunction;

  /// No description provided for @windowHamming.
  ///
  /// In en, this message translates to:
  /// **'Hamming window'**
  String get windowHamming;

  /// No description provided for @windowHann.
  ///
  /// In en, this message translates to:
  /// **'Hann window'**
  String get windowHann;

  /// No description provided for @noWindow.
  ///
  /// In en, this message translates to:
  /// **'No windowing function'**
  String get noWindow;

  /// No description provided for @appearance.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get appearance;

  /// No description provided for @darkAppearance.
  ///
  /// In en, this message translates to:
  /// **'Dark appearance'**
  String get darkAppearance;

  /// No description provided for @lightAppearance.
  ///
  /// In en, this message translates to:
  /// **'Light appearance'**
  String get lightAppearance;

  /// No description provided for @systemAppearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance follows system settings'**
  String get systemAppearance;

  /// No description provided for @darkAppearanceShort.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get darkAppearanceShort;

  /// No description provided for @lightAppearanceShort.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get lightAppearanceShort;

  /// No description provided for @systemAppearanceShort.
  ///
  /// In en, this message translates to:
  /// **'System Default'**
  String get systemAppearanceShort;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @overlap.
  ///
  /// In en, this message translates to:
  /// **'Window overlap'**
  String get overlap;

  /// No description provided for @windowSize.
  ///
  /// In en, this message translates to:
  /// **'Window size'**
  String get windowSize;

  /// No description provided for @minimumFrequency.
  ///
  /// In en, this message translates to:
  /// **'Minimum frequency: '**
  String get minimumFrequency;

  /// No description provided for @pitchHistoryDuration.
  ///
  /// In en, this message translates to:
  /// **'Duration of pitch history'**
  String get pitchHistoryDuration;

  /// No description provided for @pitchHistoryNumFaultyValues.
  ///
  /// In en, this message translates to:
  /// **'Jump to new pitch'**
  String get pitchHistoryNumFaultyValues;

  /// No description provided for @pitchHistoryNumFaultyValuesSummary.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Directly jump to new pitch result} other{After {count} similar pitch results}}'**
  String pitchHistoryNumFaultyValuesSummary(int count);

  /// No description provided for @numMovingAverage.
  ///
  /// In en, this message translates to:
  /// **'Moving average'**
  String get numMovingAverage;

  /// No description provided for @numMovingAverageSummary.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{No averaging} other{Average over {count} pitch results}}'**
  String numMovingAverageSummary(int count);

  /// No description provided for @about.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get about;

  /// No description provided for @aboutMessage.
  ///
  /// In en, this message translates to:
  /// **'Tuner app\nVersion: {version}\nLicense: GPLv3\nhttps://codeberg.org/thetwom/Tuner'**
  String aboutMessage(String version);

  /// No description provided for @resetAllSettings.
  ///
  /// In en, this message translates to:
  /// **'Reset all settings'**
  String get resetAllSettings;

  /// No description provided for @resetSettingsPrompt.
  ///
  /// In en, this message translates to:
  /// **'Do you really want to reset all settings?'**
  String get resetSettingsPrompt;

  /// No description provided for @yes.
  ///
  /// In en, this message translates to:
  /// **'Yes'**
  String get yes;

  /// No description provided for @no.
  ///
  /// In en, this message translates to:
  /// **'No'**
  String get no;

  /// No description provided for @autocorrelation.
  ///
  /// In en, this message translates to:
  /// **'autocorrelation'**
  String get autocorrelation;

  /// No description provided for @pitchHistory.
  ///
  /// In en, this message translates to:
  /// **'pitch history'**
  String get pitchHistory;

  /// No description provided for @spectrum.
  ///
  /// In en, this message translates to:
  /// **'spectrum'**
  String get spectrum;

  /// No description provided for @cent.
  ///
  /// In en, this message translates to:
  /// **'{cents} ¢'**
  String cent(String cents);

  /// No description provided for @centNosign.
  ///
  /// In en, this message translates to:
  /// **'{cents} ¢'**
  String centNosign(String cents);

  /// No description provided for @cent1f.
  ///
  /// In en, this message translates to:
  /// **'{cents} ¢'**
  String cent1f(String cents);

  /// No description provided for @keepScreenOn.
  ///
  /// In en, this message translates to:
  /// **'Keep screen on'**
  String get keepScreenOn;

  /// No description provided for @displayOnLockScreen.
  ///
  /// In en, this message translates to:
  /// **'Display on lock screen'**
  String get displayOnLockScreen;

  /// No description provided for @samples.
  ///
  /// In en, this message translates to:
  /// **'samples'**
  String get samples;

  /// No description provided for @scientificMode.
  ///
  /// In en, this message translates to:
  /// **'Scientific mode'**
  String get scientificMode;

  /// No description provided for @toleranceInCents.
  ///
  /// In en, this message translates to:
  /// **'Tolerance'**
  String get toleranceInCents;

  /// No description provided for @toleranceSummary.
  ///
  /// In en, this message translates to:
  /// **'±{cents} ¢'**
  String toleranceSummary(int cents);

  /// No description provided for @expert.
  ///
  /// In en, this message translates to:
  /// **'Expert'**
  String get expert;

  /// No description provided for @basic.
  ///
  /// In en, this message translates to:
  /// **'Basic'**
  String get basic;

  /// No description provided for @others.
  ///
  /// In en, this message translates to:
  /// **'Others'**
  String get others;

  /// No description provided for @chromatic.
  ///
  /// In en, this message translates to:
  /// **'Chromatic'**
  String get chromatic;

  /// No description provided for @guitarEadgbe.
  ///
  /// In en, this message translates to:
  /// **'6-string guitar'**
  String get guitarEadgbe;

  /// No description provided for @bassEadg.
  ///
  /// In en, this message translates to:
  /// **'4-string bass'**
  String get bassEadg;

  /// No description provided for @bassBeadg.
  ///
  /// In en, this message translates to:
  /// **'5-string bass'**
  String get bassBeadg;

  /// No description provided for @ukuleleGcea.
  ///
  /// In en, this message translates to:
  /// **'Ukulele'**
  String get ukuleleGcea;

  /// No description provided for @cNoteName.
  ///
  /// In en, this message translates to:
  /// **'C'**
  String get cNoteName;

  /// No description provided for @dNoteName.
  ///
  /// In en, this message translates to:
  /// **'D'**
  String get dNoteName;

  /// No description provided for @eNoteName.
  ///
  /// In en, this message translates to:
  /// **'E'**
  String get eNoteName;

  /// No description provided for @fNoteName.
  ///
  /// In en, this message translates to:
  /// **'F'**
  String get fNoteName;

  /// No description provided for @gNoteName.
  ///
  /// In en, this message translates to:
  /// **'G'**
  String get gNoteName;

  /// No description provided for @aNoteName.
  ///
  /// In en, this message translates to:
  /// **'A'**
  String get aNoteName;

  /// No description provided for @bNoteName.
  ///
  /// In en, this message translates to:
  /// **'B'**
  String get bNoteName;

  /// No description provided for @bflatNoteName.
  ///
  /// In en, this message translates to:
  /// **'-'**
  String get bflatNoteName;

  /// No description provided for @cSolfege.
  ///
  /// In en, this message translates to:
  /// **'Do'**
  String get cSolfege;

  /// No description provided for @dSolfege.
  ///
  /// In en, this message translates to:
  /// **'Re'**
  String get dSolfege;

  /// No description provided for @eSolfege.
  ///
  /// In en, this message translates to:
  /// **'Mi'**
  String get eSolfege;

  /// No description provided for @fSolfege.
  ///
  /// In en, this message translates to:
  /// **'Fa'**
  String get fSolfege;

  /// No description provided for @gSolfege.
  ///
  /// In en, this message translates to:
  /// **'Sol'**
  String get gSolfege;

  /// No description provided for @aSolfege.
  ///
  /// In en, this message translates to:
  /// **'La'**
  String get aSolfege;

  /// No description provided for @bSolfege.
  ///
  /// In en, this message translates to:
  /// **'Si'**
  String get bSolfege;

  /// No description provided for @cNoteInternational.
  ///
  /// In en, this message translates to:
  /// **'C'**
  String get cNoteInternational;

  /// No description provided for @dNoteInternational.
  ///
  /// In en, this message translates to:
  /// **'D'**
  String get dNoteInternational;

  /// No description provided for @eNoteInternational.
  ///
  /// In en, this message translates to:
  /// **'E'**
  String get eNoteInternational;

  /// No description provided for @fNoteInternational.
  ///
  /// In en, this message translates to:
  /// **'F'**
  String get fNoteInternational;

  /// No description provided for @gNoteInternational.
  ///
  /// In en, this message translates to:
  /// **'G'**
  String get gNoteInternational;

  /// No description provided for @aNoteInternational.
  ///
  /// In en, this message translates to:
  /// **'A'**
  String get aNoteInternational;

  /// No description provided for @bNoteInternational.
  ///
  /// In en, this message translates to:
  /// **'B'**
  String get bNoteInternational;

  /// No description provided for @notation.
  ///
  /// In en, this message translates to:
  /// **'Notation'**
  String get notation;

  /// No description provided for @notationRegional.
  ///
  /// In en, this message translates to:
  /// **'Regional'**
  String get notationRegional;

  /// No description provided for @notationRegionalDescription.
  ///
  /// In en, this message translates to:
  /// **'C-D-E-…-B'**
  String get notationRegionalDescription;

  /// No description provided for @notationSolfege.
  ///
  /// In en, this message translates to:
  /// **'Solfège'**
  String get notationSolfege;

  /// No description provided for @notationSolfegeDescription.
  ///
  /// In en, this message translates to:
  /// **'Do-Re-Mi-…-Si'**
  String get notationSolfegeDescription;

  /// No description provided for @notationInternational.
  ///
  /// In en, this message translates to:
  /// **'International'**
  String get notationInternational;

  /// No description provided for @notationInternationalDescription.
  ///
  /// In en, this message translates to:
  /// **'C-D-E-…-B'**
  String get notationInternationalDescription;

  /// No description provided for @violinGdae.
  ///
  /// In en, this message translates to:
  /// **'Violin'**
  String get violinGdae;

  /// No description provided for @abort.
  ///
  /// In en, this message translates to:
  /// **'Abort'**
  String get abort;

  /// No description provided for @instrumentName.
  ///
  /// In en, this message translates to:
  /// **'Instrument name'**
  String get instrumentName;

  /// No description provided for @addNote.
  ///
  /// In en, this message translates to:
  /// **'Add note'**
  String get addNote;

  /// No description provided for @deleteNote.
  ///
  /// In en, this message translates to:
  /// **'Delete note'**
  String get deleteNote;

  /// No description provided for @latelyDetectedNotes.
  ///
  /// In en, this message translates to:
  /// **'Lately detected tones'**
  String get latelyDetectedNotes;

  /// No description provided for @done.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get done;

  /// No description provided for @editInstrument.
  ///
  /// In en, this message translates to:
  /// **'Edit instrument'**
  String get editInstrument;

  /// No description provided for @predefinedItems.
  ///
  /// In en, this message translates to:
  /// **'Default'**
  String get predefinedItems;

  /// No description provided for @customItem.
  ///
  /// In en, this message translates to:
  /// **'Custom'**
  String get customItem;

  /// No description provided for @fileEmpty.
  ///
  /// In en, this message translates to:
  /// **'File is empty: {filename}'**
  String fileEmpty(String filename);

  /// No description provided for @fileInvalid.
  ///
  /// In en, this message translates to:
  /// **'File is invalid: {filename}'**
  String fileInvalid(String filename);

  /// No description provided for @itemsDeleted.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{count} item deleted} other{{count} items deleted}}'**
  String itemsDeleted(int count);

  /// No description provided for @undo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get undo;

  /// No description provided for @pickIcon.
  ///
  /// In en, this message translates to:
  /// **'Pick icon'**
  String get pickIcon;

  /// No description provided for @copyExtension.
  ///
  /// In en, this message translates to:
  /// **'{name} (copy)'**
  String copyExtension(String name);

  /// No description provided for @failedToArchiveItems.
  ///
  /// In en, this message translates to:
  /// **'Failed to write items to file'**
  String get failedToArchiveItems;

  /// No description provided for @databaseNumSaved.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Writing {count} item to \\\"{filename}\\\".} other{Writing {count} items to \\\"{filename}\\\".}}'**
  String databaseNumSaved(int count, String filename);

  /// No description provided for @databaseEmpty.
  ///
  /// In en, this message translates to:
  /// **'There are no items which can be saved.'**
  String get databaseEmpty;

  /// No description provided for @loadInstruments.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Loading {count} instrument} other{Loading {count} instruments}}'**
  String loadInstruments(int count);

  /// No description provided for @loadTemperaments.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Loading {count} temperament} other{Loading {count} temperaments}}'**
  String loadTemperaments(int count);

  /// No description provided for @loadStretchTunings.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Loading {count} stretch tuning} other{Loading {count} stretch tunings}}'**
  String loadStretchTunings(int count);

  /// No description provided for @replaceCurrentList.
  ///
  /// In en, this message translates to:
  /// **'Replace current list'**
  String get replaceCurrentList;

  /// No description provided for @prependCurrentList.
  ///
  /// In en, this message translates to:
  /// **'Prepend to current list'**
  String get prependCurrentList;

  /// No description provided for @appendCurrentList.
  ///
  /// In en, this message translates to:
  /// **'Append to current list'**
  String get appendCurrentList;

  /// No description provided for @share.
  ///
  /// In en, this message translates to:
  /// **'Share items'**
  String get share;

  /// No description provided for @sharingNumItems.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Sharing {count} items} other{Sharing {count} items}}'**
  String sharingNumItems(int count);

  /// No description provided for @loadFromDisk.
  ///
  /// In en, this message translates to:
  /// **'Load items from file'**
  String get loadFromDisk;

  /// No description provided for @saveToDisk.
  ///
  /// In en, this message translates to:
  /// **'Save items to file'**
  String get saveToDisk;

  /// No description provided for @preferFlat.
  ///
  /// In en, this message translates to:
  /// **'Prefer \\u266D over \\u266F'**
  String get preferFlat;

  /// No description provided for @violaCgda.
  ///
  /// In en, this message translates to:
  /// **'Viola'**
  String get violaCgda;

  /// No description provided for @celloCgda.
  ///
  /// In en, this message translates to:
  /// **'Cello'**
  String get celloCgda;

  /// No description provided for @doubleBassEadg.
  ///
  /// In en, this message translates to:
  /// **'Double bass'**
  String get doubleBassEadg;

  /// No description provided for @equalTemperament12.
  ///
  /// In en, this message translates to:
  /// **'Equal temperament'**
  String get equalTemperament12;

  /// No description provided for @equalTemperamentX.
  ///
  /// In en, this message translates to:
  /// **'Equal temperament {divisions}'**
  String equalTemperamentX(int divisions);

  /// No description provided for @equalTemperamentXDesc.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{count} note per octave} other{{count} notes per octave}}'**
  String equalTemperamentXDesc(int count);

  /// No description provided for @equalTemperamentXAbbr.
  ///
  /// In en, this message translates to:
  /// **'EDO {divisions}'**
  String equalTemperamentXAbbr(int divisions);

  /// No description provided for @pythagoreanTuning.
  ///
  /// In en, this message translates to:
  /// **'Pythagorean tuning'**
  String get pythagoreanTuning;

  /// No description provided for @pythagoreanTuningAbbr.
  ///
  /// In en, this message translates to:
  /// **'Pythagorean'**
  String get pythagoreanTuningAbbr;

  /// No description provided for @pureTuning.
  ///
  /// In en, this message translates to:
  /// **'Just tuning'**
  String get pureTuning;

  /// No description provided for @pureTuningDesc.
  ///
  /// In en, this message translates to:
  /// **'5-limit, asymmetric scale'**
  String get pureTuningDesc;

  /// No description provided for @pureTuningAbbr.
  ///
  /// In en, this message translates to:
  /// **'Just'**
  String get pureTuningAbbr;

  /// No description provided for @quarterCommaMeanTone.
  ///
  /// In en, this message translates to:
  /// **'¼ comma meantone'**
  String get quarterCommaMeanTone;

  /// No description provided for @quarterCommaMeanToneDesc.
  ///
  /// In en, this message translates to:
  /// **'Pure major 3rds'**
  String get quarterCommaMeanToneDesc;

  /// No description provided for @quarterCommaMeanToneAbbr.
  ///
  /// In en, this message translates to:
  /// **'¼ comma meantone'**
  String get quarterCommaMeanToneAbbr;

  /// No description provided for @thirdCommaMeanTone.
  ///
  /// In en, this message translates to:
  /// **'⅓ comma meantone'**
  String get thirdCommaMeanTone;

  /// No description provided for @thirdCommaMeanToneDesc.
  ///
  /// In en, this message translates to:
  /// **'Pure minor 3rds'**
  String get thirdCommaMeanToneDesc;

  /// No description provided for @thirdCommaMeanToneAbbr.
  ///
  /// In en, this message translates to:
  /// **'⅓ comma meantone'**
  String get thirdCommaMeanToneAbbr;

  /// No description provided for @fifthCommaMeanTone.
  ///
  /// In en, this message translates to:
  /// **'⅕ comma meantone'**
  String get fifthCommaMeanTone;

  /// No description provided for @fifthCommaMeanToneDesc.
  ///
  /// In en, this message translates to:
  /// **'Pure diatonic semitones'**
  String get fifthCommaMeanToneDesc;

  /// No description provided for @fifthCommaMeanToneAbbr.
  ///
  /// In en, this message translates to:
  /// **'⅕ comma meantone'**
  String get fifthCommaMeanToneAbbr;

  /// No description provided for @werckmeisterIii.
  ///
  /// In en, this message translates to:
  /// **'Werckmeister III'**
  String get werckmeisterIii;

  /// No description provided for @werckmeisterIiiDesc.
  ///
  /// In en, this message translates to:
  /// **'¼ comma divisions'**
  String get werckmeisterIiiDesc;

  /// No description provided for @werckmeisterIiiAbbr.
  ///
  /// In en, this message translates to:
  /// **'Werckmeister III'**
  String get werckmeisterIiiAbbr;

  /// No description provided for @werckmeisterIv.
  ///
  /// In en, this message translates to:
  /// **'Werckmeister IV'**
  String get werckmeisterIv;

  /// No description provided for @werckmeisterIvDesc.
  ///
  /// In en, this message translates to:
  /// **'⅓ comma divisions'**
  String get werckmeisterIvDesc;

  /// No description provided for @werckmeisterIvAbbr.
  ///
  /// In en, this message translates to:
  /// **'Werckmeister IV'**
  String get werckmeisterIvAbbr;

  /// No description provided for @werckmeisterV.
  ///
  /// In en, this message translates to:
  /// **'Werckmeister V'**
  String get werckmeisterV;

  /// No description provided for @werckmeisterVDesc.
  ///
  /// In en, this message translates to:
  /// **'Other ¼ comma divisions'**
  String get werckmeisterVDesc;

  /// No description provided for @werckmeisterVAbbr.
  ///
  /// In en, this message translates to:
  /// **'Werckmeister V'**
  String get werckmeisterVAbbr;

  /// No description provided for @werckmeisterVi.
  ///
  /// In en, this message translates to:
  /// **'Werckmeister VI'**
  String get werckmeisterVi;

  /// No description provided for @werckmeisterViDesc.
  ///
  /// In en, this message translates to:
  /// **'Septenarius'**
  String get werckmeisterViDesc;

  /// No description provided for @werckmeisterViAbbr.
  ///
  /// In en, this message translates to:
  /// **'Werckmeister VI'**
  String get werckmeisterViAbbr;

  /// No description provided for @kirnberger1.
  ///
  /// In en, this message translates to:
  /// **'Kirnberger I'**
  String get kirnberger1;

  /// No description provided for @kirnberger1Desc.
  ///
  /// In en, this message translates to:
  /// **'One syntonic comma'**
  String get kirnberger1Desc;

  /// No description provided for @kirnberger1Abbr.
  ///
  /// In en, this message translates to:
  /// **'Kirnberger I'**
  String get kirnberger1Abbr;

  /// No description provided for @kirnberger2.
  ///
  /// In en, this message translates to:
  /// **'Kirnberger II'**
  String get kirnberger2;

  /// No description provided for @kirnberger2Desc.
  ///
  /// In en, this message translates to:
  /// **'½ syntonic comma divisions'**
  String get kirnberger2Desc;

  /// No description provided for @kirnberger2Abbr.
  ///
  /// In en, this message translates to:
  /// **'Kirnberger II'**
  String get kirnberger2Abbr;

  /// No description provided for @kirnberger3.
  ///
  /// In en, this message translates to:
  /// **'Kirnberger III'**
  String get kirnberger3;

  /// No description provided for @kirnberger3Desc.
  ///
  /// In en, this message translates to:
  /// **'¼ syntonic comma divisions'**
  String get kirnberger3Desc;

  /// No description provided for @kirnberger3Abbr.
  ///
  /// In en, this message translates to:
  /// **'Kirnberger III'**
  String get kirnberger3Abbr;

  /// No description provided for @neidhardt1.
  ///
  /// In en, this message translates to:
  /// **'Neidhardt 1'**
  String get neidhardt1;

  /// No description provided for @neidhardt1Desc.
  ///
  /// In en, this message translates to:
  /// **'For a village, 1732'**
  String get neidhardt1Desc;

  /// No description provided for @neidhardt1Abbr.
  ///
  /// In en, this message translates to:
  /// **'Neidhardt 1'**
  String get neidhardt1Abbr;

  /// No description provided for @neidhardt2.
  ///
  /// In en, this message translates to:
  /// **'Neidhardt 2'**
  String get neidhardt2;

  /// No description provided for @neidhardt2Desc.
  ///
  /// In en, this message translates to:
  /// **'For a small town, 1732'**
  String get neidhardt2Desc;

  /// No description provided for @neidhardt2Abbr.
  ///
  /// In en, this message translates to:
  /// **'Neidhardt 2'**
  String get neidhardt2Abbr;

  /// No description provided for @neidhardt3.
  ///
  /// In en, this message translates to:
  /// **'Neidhardt 3'**
  String get neidhardt3;

  /// No description provided for @neidhardt3Desc.
  ///
  /// In en, this message translates to:
  /// **'For a big city, 1732'**
  String get neidhardt3Desc;

  /// No description provided for @neidhardt3Abbr.
  ///
  /// In en, this message translates to:
  /// **'Neidhardt 3'**
  String get neidhardt3Abbr;

  /// No description provided for @valotti.
  ///
  /// In en, this message translates to:
  /// **'Vallotti'**
  String get valotti;

  /// No description provided for @valottiAbbr.
  ///
  /// In en, this message translates to:
  /// **'Vallotti'**
  String get valottiAbbr;

  /// No description provided for @young2.
  ///
  /// In en, this message translates to:
  /// **'Young 2'**
  String get young2;

  /// No description provided for @young2Abbr.
  ///
  /// In en, this message translates to:
  /// **'Young 2'**
  String get young2Abbr;

  /// No description provided for @referenceFrequency.
  ///
  /// In en, this message translates to:
  /// **'Reference frequency'**
  String get referenceFrequency;

  /// No description provided for @referenceNote.
  ///
  /// In en, this message translates to:
  /// **'Reference note'**
  String get referenceNote;

  /// No description provided for @frequency.
  ///
  /// In en, this message translates to:
  /// **'Frequency'**
  String get frequency;

  /// No description provided for @temperament.
  ///
  /// In en, this message translates to:
  /// **'Temperament'**
  String get temperament;

  /// No description provided for @rootNote.
  ///
  /// In en, this message translates to:
  /// **'Key note'**
  String get rootNote;

  /// No description provided for @testTuning.
  ///
  /// In en, this message translates to:
  /// **'Test tuning'**
  String get testTuning;

  /// No description provided for @details.
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get details;

  /// No description provided for @pythagoreanComma.
  ///
  /// In en, this message translates to:
  /// **'{num}/{den}'**
  String pythagoreanComma(int num, int den);

  /// No description provided for @syntonicComma.
  ///
  /// In en, this message translates to:
  /// **'{num}/{den}'**
  String syntonicComma(int num, int den);

  /// No description provided for @schisma.
  ///
  /// In en, this message translates to:
  /// **'{num}/{den}'**
  String schisma(int num, int den);

  /// No description provided for @plusCorrection.
  ///
  /// In en, this message translates to:
  /// **' + '**
  String get plusCorrection;

  /// No description provided for @minusCorrection.
  ///
  /// In en, this message translates to:
  /// **' - '**
  String get minusCorrection;

  /// No description provided for @pythagoreanCommaDesc.
  ///
  /// In en, this message translates to:
  /// **'pC: Pythagorean Comma, 531441\\u2044524288\nsC: Syntonic Comma, 81\\u204480\nsch: Schisma, 32805\\u204432768'**
  String get pythagoreanCommaDesc;

  /// No description provided for @circleOfFifths.
  ///
  /// In en, this message translates to:
  /// **'Circle of fifths'**
  String get circleOfFifths;

  /// No description provided for @setDefault.
  ///
  /// In en, this message translates to:
  /// **'Reset to default'**
  String get setDefault;

  /// No description provided for @acknowledged.
  ///
  /// In en, this message translates to:
  /// **'Acknowledged'**
  String get acknowledged;

  /// No description provided for @blackNightMode.
  ///
  /// In en, this message translates to:
  /// **'Black background in dark mode'**
  String get blackNightMode;

  /// No description provided for @systemColorAccents.
  ///
  /// In en, this message translates to:
  /// **'Color accents from system'**
  String get systemColorAccents;

  /// No description provided for @incorrectTemperament.
  ///
  /// In en, this message translates to:
  /// **'Incompatible temperament!'**
  String get incorrectTemperament;

  /// No description provided for @keySignatureSharp.
  ///
  /// In en, this message translates to:
  /// **'Key signature: one more sharp or one less flat'**
  String get keySignatureSharp;

  /// No description provided for @keySignatureFlat.
  ///
  /// In en, this message translates to:
  /// **'Key signature: one more flat or one less sharp'**
  String get keySignatureFlat;

  /// No description provided for @staffClef.
  ///
  /// In en, this message translates to:
  /// **'Clef'**
  String get staffClef;

  /// No description provided for @staffTargetShort.
  ///
  /// In en, this message translates to:
  /// **'Target'**
  String get staffTargetShort;

  /// No description provided for @staffCurrentShort.
  ///
  /// In en, this message translates to:
  /// **'Current'**
  String get staffCurrentShort;

  /// No description provided for @staffDeviationShort.
  ///
  /// In en, this message translates to:
  /// **'Deviation'**
  String get staffDeviationShort;

  /// No description provided for @staffClefGrand.
  ///
  /// In en, this message translates to:
  /// **'Piano (treble and bass)'**
  String get staffClefGrand;

  /// No description provided for @staffClefTreble.
  ///
  /// In en, this message translates to:
  /// **'Treble'**
  String get staffClefTreble;

  /// No description provided for @staffClefTenor.
  ///
  /// In en, this message translates to:
  /// **'Tenor (octave treble)'**
  String get staffClefTenor;

  /// No description provided for @staffClefBass.
  ///
  /// In en, this message translates to:
  /// **'Bass'**
  String get staffClefBass;

  /// No description provided for @chromaticAsStaff.
  ///
  /// In en, this message translates to:
  /// **'Chromatic tuner as note staff'**
  String get chromaticAsStaff;

  /// No description provided for @chromaticAsStaffSummary.
  ///
  /// In en, this message translates to:
  /// **'Show the target note on a staff instead of the list of all notes'**
  String get chromaticAsStaffSummary;

  /// No description provided for @ok.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get ok;

  /// No description provided for @newTemperamentRequiresAdaptingReferenceNote.
  ///
  /// In en, this message translates to:
  /// **'New temperament requires adapting the reference note!'**
  String get newTemperamentRequiresAdaptingReferenceNote;

  /// No description provided for @commaSeparator.
  ///
  /// In en, this message translates to:
  /// **', '**
  String get commaSeparator;

  /// No description provided for @capture.
  ///
  /// In en, this message translates to:
  /// **'Capture'**
  String get capture;

  /// No description provided for @captureDuration.
  ///
  /// In en, this message translates to:
  /// **'Capture duration: {seconds} s'**
  String captureDuration(int seconds);

  /// No description provided for @noCaptureDuration.
  ///
  /// In en, this message translates to:
  /// **'Disable capturing'**
  String get noCaptureDuration;

  /// No description provided for @saCarnatic.
  ///
  /// In en, this message translates to:
  /// **'Sa'**
  String get saCarnatic;

  /// No description provided for @ri1Carnatic.
  ///
  /// In en, this message translates to:
  /// **'Ri₁'**
  String get ri1Carnatic;

  /// No description provided for @ri2Carnatic.
  ///
  /// In en, this message translates to:
  /// **'Ri₂'**
  String get ri2Carnatic;

  /// No description provided for @ga1Carnatic.
  ///
  /// In en, this message translates to:
  /// **'Ga₁'**
  String get ga1Carnatic;

  /// No description provided for @ga2Carnatic.
  ///
  /// In en, this message translates to:
  /// **'Ga₂'**
  String get ga2Carnatic;

  /// No description provided for @ma1Carnatic.
  ///
  /// In en, this message translates to:
  /// **'Ma₁'**
  String get ma1Carnatic;

  /// No description provided for @ma2Carnatic.
  ///
  /// In en, this message translates to:
  /// **'Ma₂'**
  String get ma2Carnatic;

  /// No description provided for @paCarnatic.
  ///
  /// In en, this message translates to:
  /// **'Pa'**
  String get paCarnatic;

  /// No description provided for @dha1Carnatic.
  ///
  /// In en, this message translates to:
  /// **'Dha₁'**
  String get dha1Carnatic;

  /// No description provided for @dha2Carnatic.
  ///
  /// In en, this message translates to:
  /// **'Dha₂'**
  String get dha2Carnatic;

  /// No description provided for @ni1Carnatic.
  ///
  /// In en, this message translates to:
  /// **'Ni₁'**
  String get ni1Carnatic;

  /// No description provided for @ni2Carnatic.
  ///
  /// In en, this message translates to:
  /// **'Ni₂'**
  String get ni2Carnatic;

  /// No description provided for @notationCarnatic.
  ///
  /// In en, this message translates to:
  /// **'Carnatic'**
  String get notationCarnatic;

  /// No description provided for @notationCarnaticDescription.
  ///
  /// In en, this message translates to:
  /// **'Sa-Ri₁-Ri₂-…-Ni₂'**
  String get notationCarnaticDescription;

  /// No description provided for @saHindustani.
  ///
  /// In en, this message translates to:
  /// **'Sa'**
  String get saHindustani;

  /// No description provided for @re1Hindustani.
  ///
  /// In en, this message translates to:
  /// **'Re₁'**
  String get re1Hindustani;

  /// No description provided for @re2Hindustani.
  ///
  /// In en, this message translates to:
  /// **'Re₂'**
  String get re2Hindustani;

  /// No description provided for @ga1Hindustani.
  ///
  /// In en, this message translates to:
  /// **'Ga₁'**
  String get ga1Hindustani;

  /// No description provided for @ga2Hindustani.
  ///
  /// In en, this message translates to:
  /// **'Ga₂'**
  String get ga2Hindustani;

  /// No description provided for @ma1Hindustani.
  ///
  /// In en, this message translates to:
  /// **'Ma₁'**
  String get ma1Hindustani;

  /// No description provided for @ma2Hindustani.
  ///
  /// In en, this message translates to:
  /// **'Ma₂'**
  String get ma2Hindustani;

  /// No description provided for @paHindustani.
  ///
  /// In en, this message translates to:
  /// **'Pa'**
  String get paHindustani;

  /// No description provided for @dha1Hindustani.
  ///
  /// In en, this message translates to:
  /// **'Dha₁'**
  String get dha1Hindustani;

  /// No description provided for @dha2Hindustani.
  ///
  /// In en, this message translates to:
  /// **'Dha₂'**
  String get dha2Hindustani;

  /// No description provided for @ni1Hindustani.
  ///
  /// In en, this message translates to:
  /// **'Ni₁'**
  String get ni1Hindustani;

  /// No description provided for @ni2Hindustani.
  ///
  /// In en, this message translates to:
  /// **'Ni₂'**
  String get ni2Hindustani;

  /// No description provided for @notationHindustani.
  ///
  /// In en, this message translates to:
  /// **'Hindustani'**
  String get notationHindustani;

  /// No description provided for @notationHindustaniDescription.
  ///
  /// In en, this message translates to:
  /// **'Sa-Re₁-Re₂-…-Ni₂'**
  String get notationHindustaniDescription;

  /// No description provided for @niByzantine.
  ///
  /// In en, this message translates to:
  /// **'Νη'**
  String get niByzantine;

  /// No description provided for @paByzantine.
  ///
  /// In en, this message translates to:
  /// **'Πα'**
  String get paByzantine;

  /// No description provided for @vouByzantine.
  ///
  /// In en, this message translates to:
  /// **'Βου'**
  String get vouByzantine;

  /// No description provided for @ghaByzantine.
  ///
  /// In en, this message translates to:
  /// **'Γα'**
  String get ghaByzantine;

  /// No description provided for @dhiByzantine.
  ///
  /// In en, this message translates to:
  /// **'Δι'**
  String get dhiByzantine;

  /// No description provided for @keByzantine.
  ///
  /// In en, this message translates to:
  /// **'Κε'**
  String get keByzantine;

  /// No description provided for @zoByzantine.
  ///
  /// In en, this message translates to:
  /// **'Ζω'**
  String get zoByzantine;

  /// No description provided for @notationByzantine.
  ///
  /// In en, this message translates to:
  /// **'Byzantine'**
  String get notationByzantine;

  /// No description provided for @notationByzantineDescription.
  ///
  /// In en, this message translates to:
  /// **'Νη-Πα-Βου-…-Ζω'**
  String get notationByzantineDescription;

  /// No description provided for @extendedQuarterCommaMeanTone.
  ///
  /// In en, this message translates to:
  /// **'Extended ¼ comma meantone'**
  String get extendedQuarterCommaMeanTone;

  /// No description provided for @extendedQuarterCommaMeanToneDesc.
  ///
  /// In en, this message translates to:
  /// **'Pure major 3rds, 15 notes'**
  String get extendedQuarterCommaMeanToneDesc;

  /// No description provided for @extendedQuarterCommaMeanToneAbbr.
  ///
  /// In en, this message translates to:
  /// **'Extended ¼ comma meantone'**
  String get extendedQuarterCommaMeanToneAbbr;

  /// No description provided for @sensitivity.
  ///
  /// In en, this message translates to:
  /// **'Sensitivity'**
  String get sensitivity;

  /// No description provided for @deleteItems.
  ///
  /// In en, this message translates to:
  /// **'Delete items'**
  String get deleteItems;

  /// No description provided for @databaseEmptyShare.
  ///
  /// In en, this message translates to:
  /// **'There are no items to share.'**
  String get databaseEmptyShare;

  /// No description provided for @audioRecordPermissionRationale.
  ///
  /// In en, this message translates to:
  /// **'Grant microphone access to start tuning.'**
  String get audioRecordPermissionRationale;

  /// No description provided for @soundSourceInvalidBufferSize.
  ///
  /// In en, this message translates to:
  /// **'Recording audio is not supported with the current settings (error {error}).'**
  String soundSourceInvalidBufferSize(int error);

  /// No description provided for @soundSourceMicrophoneUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Cannot access the microphone. Another app might be using it.'**
  String get soundSourceMicrophoneUnavailable;

  /// No description provided for @soundSourceReadFailed.
  ///
  /// In en, this message translates to:
  /// **'Recording from the microphone failed (error {error}). Another app might be using it.'**
  String soundSourceReadFailed(int error);

  /// No description provided for @writingWaveFile.
  ///
  /// In en, this message translates to:
  /// **'Writing wave file: {filename}'**
  String writingWaveFile(String filename);

  /// No description provided for @failedWritingWaveFile.
  ///
  /// In en, this message translates to:
  /// **'Did not write wave file.'**
  String get failedWritingWaveFile;

  /// No description provided for @instruments.
  ///
  /// In en, this message translates to:
  /// **'Instruments'**
  String get instruments;

  /// No description provided for @edit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get edit;

  /// No description provided for @copy.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get copy;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @temperaments.
  ///
  /// In en, this message translates to:
  /// **'Temperaments'**
  String get temperaments;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @temperamentEditor.
  ///
  /// In en, this message translates to:
  /// **'Edit temperament'**
  String get temperamentEditor;

  /// No description provided for @noteNumber.
  ///
  /// In en, this message translates to:
  /// **'Number of notes'**
  String get noteNumber;

  /// No description provided for @centStr.
  ///
  /// In en, this message translates to:
  /// **'cent'**
  String get centStr;

  /// No description provided for @octaveOffset.
  ///
  /// In en, this message translates to:
  /// **'Octave offset'**
  String get octaveOffset;

  /// No description provided for @ratio.
  ///
  /// In en, this message translates to:
  /// **'ratio'**
  String get ratio;

  /// No description provided for @temperamentName.
  ///
  /// In en, this message translates to:
  /// **'Temperament name'**
  String get temperamentName;

  /// No description provided for @temperamentAbbreviation.
  ///
  /// In en, this message translates to:
  /// **'Abbreviation'**
  String get temperamentAbbreviation;

  /// No description provided for @temperamentDescription.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get temperamentDescription;

  /// No description provided for @decreasingValueError.
  ///
  /// In en, this message translates to:
  /// **'Value must be greater than the previous one.'**
  String get decreasingValueError;

  /// No description provided for @missingNoteName.
  ///
  /// In en, this message translates to:
  /// **'Missing note name.'**
  String get missingNoteName;

  /// No description provided for @missingValue.
  ///
  /// In en, this message translates to:
  /// **'Missing cent or ratio value.'**
  String get missingValue;

  /// No description provided for @duplicateNoteName.
  ///
  /// In en, this message translates to:
  /// **'Duplicate note name.'**
  String get duplicateNoteName;

  /// No description provided for @invalidValue.
  ///
  /// In en, this message translates to:
  /// **'Invalid value.'**
  String get invalidValue;

  /// No description provided for @maximumValueExceeded.
  ///
  /// In en, this message translates to:
  /// **'Maximum value of {max} exceeded.'**
  String maximumValueExceeded(int max);

  /// No description provided for @edoTemperaments.
  ///
  /// In en, this message translates to:
  /// **'Equal temperaments'**
  String get edoTemperaments;

  /// No description provided for @otherTemperaments.
  ///
  /// In en, this message translates to:
  /// **'Other temperaments'**
  String get otherTemperaments;

  /// No description provided for @customTemperaments.
  ///
  /// In en, this message translates to:
  /// **'Custom temperaments'**
  String get customTemperaments;

  /// No description provided for @searchTemperamentsHint.
  ///
  /// In en, this message translates to:
  /// **'Search temperaments (e.g. 19-EDO, Pure)...'**
  String get searchTemperamentsHint;

  /// No description provided for @notationVietnamese.
  ///
  /// In en, this message translates to:
  /// **'Vietnamese'**
  String get notationVietnamese;

  /// No description provided for @notationVietnameseDescription.
  ///
  /// In en, this message translates to:
  /// **'Hò-Xư-Y-…-Phan'**
  String get notationVietnameseDescription;

  /// No description provided for @cNoteVietnamese.
  ///
  /// In en, this message translates to:
  /// **'Hò'**
  String get cNoteVietnamese;

  /// No description provided for @dNoteVietnamese.
  ///
  /// In en, this message translates to:
  /// **'Xư'**
  String get dNoteVietnamese;

  /// No description provided for @eNoteVietnamese.
  ///
  /// In en, this message translates to:
  /// **'Y'**
  String get eNoteVietnamese;

  /// No description provided for @fNoteVietnamese.
  ///
  /// In en, this message translates to:
  /// **'Xang'**
  String get fNoteVietnamese;

  /// No description provided for @gNoteVietnamese.
  ///
  /// In en, this message translates to:
  /// **'Xê'**
  String get gNoteVietnamese;

  /// No description provided for @aNoteVietnamese.
  ///
  /// In en, this message translates to:
  /// **'Công'**
  String get aNoteVietnamese;

  /// No description provided for @bNoteVietnamese.
  ///
  /// In en, this message translates to:
  /// **'Phan'**
  String get bNoteVietnamese;

  /// No description provided for @useDefault.
  ///
  /// In en, this message translates to:
  /// **'Use default'**
  String get useDefault;

  /// No description provided for @detectFrequency.
  ///
  /// In en, this message translates to:
  /// **'Detect frequency'**
  String get detectFrequency;

  /// No description provided for @stretch.
  ///
  /// In en, this message translates to:
  /// **'Stretch'**
  String get stretch;

  /// No description provided for @stretchTuning.
  ///
  /// In en, this message translates to:
  /// **'Stretch tuning'**
  String get stretchTuning;

  /// No description provided for @noStretchTuning.
  ///
  /// In en, this message translates to:
  /// **'No stretch tuning'**
  String get noStretchTuning;

  /// No description provided for @stretchTuningOff.
  ///
  /// In en, this message translates to:
  /// **'Stretch tuning is turned off.'**
  String get stretchTuningOff;

  /// No description provided for @railsback.
  ///
  /// In en, this message translates to:
  /// **'Railsback'**
  String get railsback;

  /// No description provided for @railsbackDescription.
  ///
  /// In en, this message translates to:
  /// **'Railsback data (average)'**
  String get railsbackDescription;

  /// No description provided for @name.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get name;

  /// No description provided for @description.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get description;

  /// No description provided for @stretchTuningEditor.
  ///
  /// In en, this message translates to:
  /// **'Edit stretch tuning'**
  String get stretchTuningEditor;

  /// No description provided for @stretchTuningInfo.
  ///
  /// In en, this message translates to:
  /// **'Stretch tuning info'**
  String get stretchTuningInfo;

  /// No description provided for @stretchedFrequency.
  ///
  /// In en, this message translates to:
  /// **'Stretched frequency'**
  String get stretchedFrequency;

  /// No description provided for @inputIsNoNumber.
  ///
  /// In en, this message translates to:
  /// **'Input is no valid number.'**
  String get inputIsNoNumber;

  /// No description provided for @valueMustBeLargerZero.
  ///
  /// In en, this message translates to:
  /// **'Value must be larger than zero.'**
  String get valueMustBeLargerZero;

  /// No description provided for @centSymbol.
  ///
  /// In en, this message translates to:
  /// **'¢'**
  String get centSymbol;

  /// No description provided for @cent2f.
  ///
  /// In en, this message translates to:
  /// **'{cents} ¢'**
  String cent2f(String cents);

  /// No description provided for @hertz2f.
  ///
  /// In en, this message translates to:
  /// **'{value} Hz'**
  String hertz2f(num value);

  /// No description provided for @stretchedFrequenciesMustBeStrictlyIncreasing.
  ///
  /// In en, this message translates to:
  /// **'Stretched frequencies must be strictly increasing (previous value: {prev} Hz, this value: {current} Hz).'**
  String stretchedFrequenciesMustBeStrictlyIncreasing(
    String prev,
    String current,
  );

  /// No description provided for @octaveNotationScientific.
  ///
  /// In en, this message translates to:
  /// **'Scientific'**
  String get octaveNotationScientific;

  /// No description provided for @octaveNotationScientificDescription.
  ///
  /// In en, this message translates to:
  /// **'… C¹ C² C³ C⁴ …'**
  String get octaveNotationScientificDescription;

  /// No description provided for @octaveNotationHelmholtz.
  ///
  /// In en, this message translates to:
  /// **'Helmholtz'**
  String get octaveNotationHelmholtz;

  /// No description provided for @octaveNotationHelmholtzDescription.
  ///
  /// In en, this message translates to:
  /// **'… C, C c c\' …'**
  String get octaveNotationHelmholtzDescription;

  /// No description provided for @octaveNotationHelmholtzNumbered.
  ///
  /// In en, this message translates to:
  /// **'Helmholtz numbered'**
  String get octaveNotationHelmholtzNumbered;

  /// No description provided for @octaveNotationHelmholtzNumberedDescription.
  ///
  /// In en, this message translates to:
  /// **'… C₁ C c c¹ …'**
  String get octaveNotationHelmholtzNumberedDescription;

  /// No description provided for @octaveRepresentation.
  ///
  /// In en, this message translates to:
  /// **'Octave representation'**
  String get octaveRepresentation;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @english.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get english;

  /// No description provided for @german.
  ///
  /// In en, this message translates to:
  /// **'Deutsch'**
  String get german;

  /// No description provided for @systemDefault.
  ///
  /// In en, this message translates to:
  /// **'System default'**
  String get systemDefault;

  /// No description provided for @french.
  ///
  /// In en, this message translates to:
  /// **'Français'**
  String get french;

  /// No description provided for @hungarian.
  ///
  /// In en, this message translates to:
  /// **'Magyar'**
  String get hungarian;

  /// No description provided for @polish.
  ///
  /// In en, this message translates to:
  /// **'Polski'**
  String get polish;

  /// No description provided for @ukrainian.
  ///
  /// In en, this message translates to:
  /// **'Українська'**
  String get ukrainian;

  /// No description provided for @simplifiedChinese.
  ///
  /// In en, this message translates to:
  /// **'简体中文'**
  String get simplifiedChinese;

  /// No description provided for @romanian.
  ///
  /// In en, this message translates to:
  /// **'Română'**
  String get romanian;

  /// No description provided for @advancedAcousticDsp.
  ///
  /// In en, this message translates to:
  /// **'Advanced Acoustic DSP'**
  String get advancedAcousticDsp;

  /// No description provided for @pitchAlgorithm.
  ///
  /// In en, this message translates to:
  /// **'Pitch Detection Engine'**
  String get pitchAlgorithm;

  /// No description provided for @pitchAlgorithmSummary.
  ///
  /// In en, this message translates to:
  /// **'Select core frequency tracking algorithm (Classic, MPM, TWM, pYIN, Hybrid Jacobsen).'**
  String get pitchAlgorithmSummary;

  /// No description provided for @pitchAlgoClassic.
  ///
  /// In en, this message translates to:
  /// **'Classic (Autocorrelation + Vocoder)'**
  String get pitchAlgoClassic;

  /// No description provided for @pitchAlgoClassicDescription.
  ///
  /// In en, this message translates to:
  /// **'Baseline algorithm. Combines time-domain autocorrelation and FFT phase vocoder.'**
  String get pitchAlgoClassicDescription;

  /// No description provided for @pitchAlgoHybrid.
  ///
  /// In en, this message translates to:
  /// **'Hybrid Jacobsen (Phase Vocoder + Jacobsen)'**
  String get pitchAlgoHybrid;

  /// No description provided for @pitchAlgoHybridDescription.
  ///
  /// In en, this message translates to:
  /// **'Uses 3-bin complex FFT interpolation to prevent integer bin phase jumps on high notes.'**
  String get pitchAlgoHybridDescription;

  /// No description provided for @pitchAlgoMpm.
  ///
  /// In en, this message translates to:
  /// **'MPM (McLeod Pitch Method)'**
  String get pitchAlgoMpm;

  /// No description provided for @pitchAlgoMpmDescription.
  ///
  /// In en, this message translates to:
  /// **'Normalized Square Difference Function (NSDF) with first-peak selection to eliminate octave errors.'**
  String get pitchAlgoMpmDescription;

  /// No description provided for @pitchAlgoTwm.
  ///
  /// In en, this message translates to:
  /// **'TWM (Two-Way Mismatch)'**
  String get pitchAlgoTwm;

  /// No description provided for @pitchAlgoTwmDescription.
  ///
  /// In en, this message translates to:
  /// **'Bidirectional harmonic matching with inharmonicity compensation. Excels at missing fundamentals.'**
  String get pitchAlgoTwmDescription;

  /// No description provided for @pitchAlgoPyin.
  ///
  /// In en, this message translates to:
  /// **'pYIN (Probabilistic Continuity Tracking)'**
  String get pitchAlgoPyin;

  /// No description provided for @pitchAlgoPyinDescription.
  ///
  /// In en, this message translates to:
  /// **'Probabilistic multi-candidate pitch tracking with temporal continuity smoothing.'**
  String get pitchAlgoPyinDescription;

  /// No description provided for @octaveJumpGate.
  ///
  /// In en, this message translates to:
  /// **'Attack Octave Jump Gate'**
  String get octaveJumpGate;

  /// No description provided for @octaveJumpGateSummary.
  ///
  /// In en, this message translates to:
  /// **'Suppresses transient octave jumping (such as violin bow-scratch overtones causing pitch indicators to fly off-screen on attack).'**
  String get octaveJumpGateSummary;

  /// No description provided for @medianFilter.
  ///
  /// In en, this message translates to:
  /// **'Anti-Jitter Median Filter'**
  String get medianFilter;

  /// No description provided for @medianFilterSummary.
  ///
  /// In en, this message translates to:
  /// **'Applies a 3-tap weighted median filter before moving average to eliminate erratic single-sample jumps on high violin notes without adding latency.'**
  String get medianFilterSummary;

  /// No description provided for @acousticWeighting.
  ///
  /// In en, this message translates to:
  /// **'Acoustic Weighting'**
  String get acousticWeighting;

  /// No description provided for @acousticWeightingSummary.
  ///
  /// In en, this message translates to:
  /// **'Applies A-weighting matching the human ear to heavily attenuate 50Hz/60Hz mains hum and HVAC room noise.'**
  String get acousticWeightingSummary;

  /// No description provided for @acousticWeightingNone.
  ///
  /// In en, this message translates to:
  /// **'Flat (No weighting)'**
  String get acousticWeightingNone;

  /// No description provided for @acousticWeightingNoneDescription.
  ///
  /// In en, this message translates to:
  /// **'Linear frequency response with no filtering.'**
  String get acousticWeightingNoneDescription;

  /// No description provided for @acousticWeightingA.
  ///
  /// In en, this message translates to:
  /// **'A-Weighting (Human hearing, eliminates hum)'**
  String get acousticWeightingA;

  /// No description provided for @acousticWeightingADescription.
  ///
  /// In en, this message translates to:
  /// **'IEC 61672 A-weighting curve; heavily attenuates low-frequency hum and HVAC noise (Recommended).'**
  String get acousticWeightingADescription;

  /// No description provided for @acousticWeightingC.
  ///
  /// In en, this message translates to:
  /// **'C-Weighting (High volume)'**
  String get acousticWeightingC;

  /// No description provided for @acousticWeightingCDescription.
  ///
  /// In en, this message translates to:
  /// **'Standard C-weighting curve for high sound pressure levels.'**
  String get acousticWeightingCDescription;

  /// No description provided for @instrumentTuner.
  ///
  /// In en, this message translates to:
  /// **'Instrument Tuner'**
  String get instrumentTuner;

  /// No description provided for @scientificTuner.
  ///
  /// In en, this message translates to:
  /// **'Scientific Tuner'**
  String get scientificTuner;

  /// No description provided for @selectInstrument.
  ///
  /// In en, this message translates to:
  /// **'Select Instrument'**
  String get selectInstrument;

  /// No description provided for @referencePitchDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'A4 Reference Pitch (Hz)'**
  String get referencePitchDialogTitle;

  /// No description provided for @unlock.
  ///
  /// In en, this message translates to:
  /// **'Unlock'**
  String get unlock;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @dismiss.
  ///
  /// In en, this message translates to:
  /// **'Dismiss'**
  String get dismiss;

  /// No description provided for @resetTo440hz.
  ///
  /// In en, this message translates to:
  /// **'Reset 440 Hz'**
  String get resetTo440hz;

  /// No description provided for @exportWav.
  ///
  /// In en, this message translates to:
  /// **'Export WAV'**
  String get exportWav;

  /// No description provided for @recordingExported.
  ///
  /// In en, this message translates to:
  /// **'Recording exported: {filename}'**
  String recordingExported(String filename);

  /// No description provided for @noRecordingData.
  ///
  /// In en, this message translates to:
  /// **'No recording data to export'**
  String get noRecordingData;

  /// No description provided for @exportFailed.
  ///
  /// In en, this message translates to:
  /// **'Export failed: {error}'**
  String exportFailed(String error);

  /// No description provided for @restoreAutoDetection.
  ///
  /// In en, this message translates to:
  /// **'Restore Auto Detection'**
  String get restoreAutoDetection;

  /// No description provided for @lockedString.
  ///
  /// In en, this message translates to:
  /// **'Locked String: {note}'**
  String lockedString(String note);

  /// No description provided for @italian.
  ///
  /// In en, this message translates to:
  /// **'Italian'**
  String get italian;

  /// No description provided for @russian.
  ///
  /// In en, this message translates to:
  /// **'Russian'**
  String get russian;

  /// No description provided for @japanese.
  ///
  /// In en, this message translates to:
  /// **'Japanese'**
  String get japanese;

  /// No description provided for @portuguese.
  ///
  /// In en, this message translates to:
  /// **'Portuguese'**
  String get portuguese;

  /// No description provided for @czech.
  ///
  /// In en, this message translates to:
  /// **'Czech'**
  String get czech;

  /// No description provided for @swedish.
  ///
  /// In en, this message translates to:
  /// **'Swedish'**
  String get swedish;

  /// No description provided for @spanish.
  ///
  /// In en, this message translates to:
  /// **'Spanish'**
  String get spanish;

  /// No description provided for @vietnamese.
  ///
  /// In en, this message translates to:
  /// **'Vietnamese'**
  String get vietnamese;

  /// No description provided for @keepScreenOnDesc.
  ///
  /// In en, this message translates to:
  /// **'Prevents display from sleeping while tuning'**
  String get keepScreenOnDesc;

  /// No description provided for @toleranceDesc.
  ///
  /// In en, this message translates to:
  /// **'Threshold for green pitch accuracy indicator'**
  String get toleranceDesc;

  /// No description provided for @preferFlatDesc.
  ///
  /// In en, this message translates to:
  /// **'Display accidentals as flat instead of sharp (♭)'**
  String get preferFlatDesc;

  /// No description provided for @chromaticAsStaffDesc.
  ///
  /// In en, this message translates to:
  /// **'Display musical stave in chromatic instrument mode'**
  String get chromaticAsStaffDesc;

  /// No description provided for @sensitivityDesc.
  ///
  /// In en, this message translates to:
  /// **'Input gain threshold for pitch detection'**
  String get sensitivityDesc;

  /// No description provided for @octaveJumpGateDesc.
  ///
  /// In en, this message translates to:
  /// **'Eliminates transient harmonic doubling attacks'**
  String get octaveJumpGateDesc;

  /// No description provided for @medianFilterDesc.
  ///
  /// In en, this message translates to:
  /// **'Filters anomalous single-frame pitch spikes'**
  String get medianFilterDesc;

  /// No description provided for @scientificModeDesc.
  ///
  /// In en, this message translates to:
  /// **'Enable FFT spectrum and correlation analysis views'**
  String get scientificModeDesc;

  /// No description provided for @numMovingAverageDesc.
  ///
  /// In en, this message translates to:
  /// **'Taps for outlier-removing smoothing buffer'**
  String get numMovingAverageDesc;

  /// No description provided for @windowSizeDesc.
  ///
  /// In en, this message translates to:
  /// **'Analysis buffer sample length'**
  String get windowSizeDesc;

  /// No description provided for @pitchSearchFloor.
  ///
  /// In en, this message translates to:
  /// **'Search floor'**
  String get pitchSearchFloor;

  /// No description provided for @overlapDesc.
  ///
  /// In en, this message translates to:
  /// **'Consecutive analysis frame overlap'**
  String get overlapDesc;

  /// No description provided for @pitchHistoryDurationDesc.
  ///
  /// In en, this message translates to:
  /// **'Time window shown on pitch history plot'**
  String get pitchHistoryDurationDesc;

  /// No description provided for @jumpToNewPitchDirect.
  ///
  /// In en, this message translates to:
  /// **'Directly jump to new pitch result'**
  String get jumpToNewPitchDirect;

  /// No description provided for @jumpToNewPitchMultiple.
  ///
  /// In en, this message translates to:
  /// **'After {count} similar pitch results'**
  String jumpToNewPitchMultiple(int count);

  /// No description provided for @audioCaptureDesc.
  ///
  /// In en, this message translates to:
  /// **'WAV export buffer capacity (0s disables export button)'**
  String get audioCaptureDesc;

  /// No description provided for @audioCaptureDisabled.
  ///
  /// In en, this message translates to:
  /// **'Disabled'**
  String get audioCaptureDisabled;

  /// No description provided for @displayOnLockScreenDesc.
  ///
  /// In en, this message translates to:
  /// **'Allows tuner to be active over device lock screen'**
  String get displayOnLockScreenDesc;

  /// No description provided for @resetAllSettingsDesc.
  ///
  /// In en, this message translates to:
  /// **'Restore factory default parameters'**
  String get resetAllSettingsDesc;

  /// No description provided for @aboutTunerDesc.
  ///
  /// In en, this message translates to:
  /// **'Version and architectural specifications'**
  String get aboutTunerDesc;

  /// No description provided for @resetSettingsConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Reset Settings'**
  String get resetSettingsConfirmTitle;

  /// No description provided for @resetSettingsConfirmMessage.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to restore all settings to default factory values? This cannot be undone.'**
  String get resetSettingsConfirmMessage;

  /// No description provided for @algorithmMpmDesc.
  ///
  /// In en, this message translates to:
  /// **'High precision, robust octave-jump suppression for strings.'**
  String get algorithmMpmDesc;

  /// No description provided for @algorithmTwmDesc.
  ///
  /// In en, this message translates to:
  /// **'Harmonic spectral matching for rich/inharmonic overtones.'**
  String get algorithmTwmDesc;

  /// No description provided for @algorithmClassicDesc.
  ///
  /// In en, this message translates to:
  /// **'FFT-based autocorrelation with parabolic peak fitting.'**
  String get algorithmClassicDesc;

  /// No description provided for @algorithmJacobsenDesc.
  ///
  /// In en, this message translates to:
  /// **'Enhanced complex 3-bin phase vocoder interpolation.'**
  String get algorithmJacobsenDesc;

  /// No description provided for @algorithmPyinDesc.
  ///
  /// In en, this message translates to:
  /// **'Viterbi path candidate tracking over time frames.'**
  String get algorithmPyinDesc;

  /// No description provided for @weightingNone.
  ///
  /// In en, this message translates to:
  /// **'None (Flat)'**
  String get weightingNone;

  /// No description provided for @weightingNoneDesc.
  ///
  /// In en, this message translates to:
  /// **'Raw unweighted linear audio frequency spectrum.'**
  String get weightingNoneDesc;

  /// No description provided for @windowingTophatDesc.
  ///
  /// In en, this message translates to:
  /// **'No windowing attenuation (highest frequency resolution).'**
  String get windowingTophatDesc;

  /// No description provided for @windowingHammingDesc.
  ///
  /// In en, this message translates to:
  /// **'Moderate sidelobe suppression (-42 dB attenuation).'**
  String get windowingHammingDesc;

  /// No description provided for @windowingHanningDesc.
  ///
  /// In en, this message translates to:
  /// **'Smooth cos^2 window with strong sidelobe drop-off.'**
  String get windowingHanningDesc;

  /// No description provided for @pureBlackOled.
  ///
  /// In en, this message translates to:
  /// **'Pure Black (OLED)'**
  String get pureBlackOled;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @confirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get confirm;

  /// No description provided for @actions.
  ///
  /// In en, this message translates to:
  /// **'Actions'**
  String get actions;

  /// No description provided for @searchStretchTuningsHint.
  ///
  /// In en, this message translates to:
  /// **'Search stretch tunings...'**
  String get searchStretchTuningsHint;

  /// No description provided for @deleteStretchTuning.
  ///
  /// In en, this message translates to:
  /// **'Delete Stretch Tuning'**
  String get deleteStretchTuning;

  /// No description provided for @deleteStretchTuningConfirm.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete \"{name}\"?'**
  String deleteStretchTuningConfirm(String name);

  /// No description provided for @newStretchTuning.
  ///
  /// In en, this message translates to:
  /// **'New Stretch Tuning'**
  String get newStretchTuning;

  /// No description provided for @noStretchPointsDefined.
  ///
  /// In en, this message translates to:
  /// **'No stretch points defined.\nTap + to add one.'**
  String get noStretchPointsDefined;

  /// No description provided for @editStretchPoint.
  ///
  /// In en, this message translates to:
  /// **'Edit Stretch Point'**
  String get editStretchPoint;

  /// No description provided for @addStretchPoint.
  ///
  /// In en, this message translates to:
  /// **'Add Stretch Point'**
  String get addStretchPoint;

  /// No description provided for @frequencyHz.
  ///
  /// In en, this message translates to:
  /// **'Frequency (Hz)'**
  String get frequencyHz;

  /// No description provided for @stretchCents.
  ///
  /// In en, this message translates to:
  /// **'Stretch (Cents)'**
  String get stretchCents;

  /// No description provided for @frequencyMustBeIncreasing.
  ///
  /// In en, this message translates to:
  /// **'Must be > previous'**
  String get frequencyMustBeIncreasing;

  /// No description provided for @createNewStretchTuning.
  ///
  /// In en, this message translates to:
  /// **'Create new stretch tuning'**
  String get createNewStretchTuning;

  /// No description provided for @predefinedSection.
  ///
  /// In en, this message translates to:
  /// **'PREDEFINED'**
  String get predefinedSection;

  /// No description provided for @customSection.
  ///
  /// In en, this message translates to:
  /// **'CUSTOM'**
  String get customSection;

  /// No description provided for @searchInstruments.
  ///
  /// In en, this message translates to:
  /// **'Search instruments...'**
  String get searchInstruments;

  /// No description provided for @customInstruments.
  ///
  /// In en, this message translates to:
  /// **'Custom Instruments'**
  String get customInstruments;

  /// No description provided for @predefinedInstruments.
  ///
  /// In en, this message translates to:
  /// **'Predefined Instruments'**
  String get predefinedInstruments;

  /// No description provided for @newInstrument.
  ///
  /// In en, this message translates to:
  /// **'New Instrument'**
  String get newInstrument;

  /// No description provided for @deleteInstrument.
  ///
  /// In en, this message translates to:
  /// **'Delete Instrument'**
  String get deleteInstrument;

  /// No description provided for @deleteInstrumentConfirm.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete \"{name}\"?'**
  String deleteInstrumentConfirm(String name);

  /// No description provided for @instrumentNameEmpty.
  ///
  /// In en, this message translates to:
  /// **'Instrument name cannot be empty'**
  String get instrumentNameEmpty;

  /// No description provided for @addString.
  ///
  /// In en, this message translates to:
  /// **'Add String'**
  String get addString;

  /// No description provided for @deleteString.
  ///
  /// In en, this message translates to:
  /// **'Delete String'**
  String get deleteString;

  /// No description provided for @selectIcon.
  ///
  /// In en, this message translates to:
  /// **'Select Icon'**
  String get selectIcon;

  /// No description provided for @duplicate.
  ///
  /// In en, this message translates to:
  /// **'Duplicate'**
  String get duplicate;

  /// No description provided for @guitarDropD.
  ///
  /// In en, this message translates to:
  /// **'6-string guitar (Drop D)'**
  String get guitarDropD;

  /// No description provided for @guitarDadgad.
  ///
  /// In en, this message translates to:
  /// **'6-string guitar (DADGAD)'**
  String get guitarDadgad;

  /// No description provided for @guitarOpenD.
  ///
  /// In en, this message translates to:
  /// **'6-string guitar (Open D)'**
  String get guitarOpenD;

  /// No description provided for @guitarOpenG.
  ///
  /// In en, this message translates to:
  /// **'6-string guitar (Open G)'**
  String get guitarOpenG;

  /// No description provided for @banjo.
  ///
  /// In en, this message translates to:
  /// **'5-string banjo'**
  String get banjo;

  /// No description provided for @mandolin.
  ///
  /// In en, this message translates to:
  /// **'Mandolin'**
  String get mandolin;

  /// No description provided for @viola.
  ///
  /// In en, this message translates to:
  /// **'Viola'**
  String get viola;

  /// No description provided for @uiSection.
  ///
  /// In en, this message translates to:
  /// **'UI & Appearance'**
  String get uiSection;

  /// No description provided for @waveformStrokeWidth.
  ///
  /// In en, this message translates to:
  /// **'Waveform line thickness'**
  String get waveformStrokeWidth;

  /// No description provided for @waveformStrokeWidthSummary.
  ///
  /// In en, this message translates to:
  /// **'Stroke width of the pitch trajectory graph: {width} px'**
  String waveformStrokeWidthSummary(String width);

  /// No description provided for @aboutApp.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get aboutApp;

  /// No description provided for @aboutAppSummary.
  ///
  /// In en, this message translates to:
  /// **'Version, repository, license, and third-party notices'**
  String get aboutAppSummary;

  /// No description provided for @appDescription.
  ///
  /// In en, this message translates to:
  /// **'High-precision cross-platform chromatic tuner with advanced acoustic DSP algorithms and historical temperaments.'**
  String get appDescription;

  /// No description provided for @version.
  ///
  /// In en, this message translates to:
  /// **'Version'**
  String get version;

  /// No description provided for @sourceCode.
  ///
  /// In en, this message translates to:
  /// **'Source Code Repository'**
  String get sourceCode;

  /// No description provided for @sourceCodeUrl.
  ///
  /// In en, this message translates to:
  /// **'https://codeberg.org/thetwom/Tuner'**
  String get sourceCodeUrl;

  /// No description provided for @license.
  ///
  /// In en, this message translates to:
  /// **'License'**
  String get license;

  /// No description provided for @licenseGpl.
  ///
  /// In en, this message translates to:
  /// **'GNU General Public License v3.0 (GPLv3)'**
  String get licenseGpl;

  /// No description provided for @licenseGplShort.
  ///
  /// In en, this message translates to:
  /// **'GNU General Public License v3.0'**
  String get licenseGplShort;

  /// No description provided for @thirdPartyLicenses.
  ///
  /// In en, this message translates to:
  /// **'Third-Party Licenses'**
  String get thirdPartyLicenses;

  /// No description provided for @thirdPartyLicensesSummary.
  ///
  /// In en, this message translates to:
  /// **'Open-source software licenses and copyright notices'**
  String get thirdPartyLicensesSummary;

  /// No description provided for @viewDetails.
  ///
  /// In en, this message translates to:
  /// **'View Details'**
  String get viewDetails;

  /// No description provided for @notationSettings.
  ///
  /// In en, this message translates to:
  /// **'Notation System'**
  String get notationSettings;

  /// No description provided for @notationSettingsSummary.
  ///
  /// In en, this message translates to:
  /// **'Note naming conventions and octave styles'**
  String get notationSettingsSummary;

  /// No description provided for @octaveNotation.
  ///
  /// In en, this message translates to:
  /// **'Octave notation'**
  String get octaveNotation;

  /// No description provided for @notationStandard.
  ///
  /// In en, this message translates to:
  /// **'Standard (Regional)'**
  String get notationStandard;

  /// No description provided for @notationStandardDesc.
  ///
  /// In en, this message translates to:
  /// **'Regional pitch names (C, D, E, F, G, A, B/H depending on language)'**
  String get notationStandardDesc;

  /// No description provided for @notationInternationalDesc.
  ///
  /// In en, this message translates to:
  /// **'Standard Latin pitch names with B (never H)'**
  String get notationInternationalDesc;

  /// No description provided for @notationSolfegeDesc.
  ///
  /// In en, this message translates to:
  /// **'Fixed-Do syllables (Do, Re, Mi, Fa, Sol, La, Si)'**
  String get notationSolfegeDesc;

  /// No description provided for @notationCarnaticDesc.
  ///
  /// In en, this message translates to:
  /// **'Classical South Indian Swara notation (Sa, Ri, Ga, Ma, Pa, Dha, Ni)'**
  String get notationCarnaticDesc;

  /// No description provided for @notationHindustaniDesc.
  ///
  /// In en, this message translates to:
  /// **'Classical North Indian Swara notation with Komal and Tivra variants'**
  String get notationHindustaniDesc;

  /// No description provided for @notationByzantineDesc.
  ///
  /// In en, this message translates to:
  /// **'Traditional Eastern liturgical neume names (Ni, Pa, Vou, Gha, Dhi, Ke, Zo)'**
  String get notationByzantineDesc;

  /// No description provided for @notationVietnameseDesc.
  ///
  /// In en, this message translates to:
  /// **'Traditional Vietnamese ngũ cung note names (Hò, Xự, Xang, Xê, Cống)'**
  String get notationVietnameseDesc;

  /// No description provided for @octaveScientific.
  ///
  /// In en, this message translates to:
  /// **'Scientific (C4, A4)'**
  String get octaveScientific;

  /// No description provided for @octaveScientificDesc.
  ///
  /// In en, this message translates to:
  /// **'Acoustic scientific pitch notation with integer octave index'**
  String get octaveScientificDesc;

  /// No description provided for @octaveHelmholtz.
  ///
  /// In en, this message translates to:
  /// **'Helmholtz (c\', a\')'**
  String get octaveHelmholtz;

  /// No description provided for @octaveHelmholtzDesc.
  ///
  /// In en, this message translates to:
  /// **'Classical Helmholtz notation using sub-primes and primes'**
  String get octaveHelmholtzDesc;

  /// No description provided for @mpmParams.
  ///
  /// In en, this message translates to:
  /// **'MPM Algorithm Parameters'**
  String get mpmParams;

  /// No description provided for @mpmCutoffClarity.
  ///
  /// In en, this message translates to:
  /// **'Cutoff Clarity'**
  String get mpmCutoffClarity;

  /// No description provided for @mpmCutoffClaritySummary.
  ///
  /// In en, this message translates to:
  /// **'Normalized square difference threshold for periodicity detection'**
  String get mpmCutoffClaritySummary;

  /// No description provided for @mpmPeakThresholdRatio.
  ///
  /// In en, this message translates to:
  /// **'Peak Threshold Ratio'**
  String get mpmPeakThresholdRatio;

  /// No description provided for @mpmPeakThresholdRatioSummary.
  ///
  /// In en, this message translates to:
  /// **'Fraction of max peak used for sub-harmonic peak acceptance'**
  String get mpmPeakThresholdRatioSummary;

  /// No description provided for @twmParams.
  ///
  /// In en, this message translates to:
  /// **'TWM Algorithm Parameters'**
  String get twmParams;

  /// No description provided for @twmMaxHarmonics.
  ///
  /// In en, this message translates to:
  /// **'Max Evaluated Harmonics'**
  String get twmMaxHarmonics;

  /// No description provided for @twmMaxHarmonicsSummary.
  ///
  /// In en, this message translates to:
  /// **'Number of harmonic peaks compared against the candidate fundamental'**
  String get twmMaxHarmonicsSummary;

  /// No description provided for @twmInharmonicity.
  ///
  /// In en, this message translates to:
  /// **'String Inharmonicity (B)'**
  String get twmInharmonicity;

  /// No description provided for @twmInharmonicitySummary.
  ///
  /// In en, this message translates to:
  /// **'Stiff string dispersion coefficient for acoustic pianos and harpsichords'**
  String get twmInharmonicitySummary;

  /// No description provided for @twmMaxMismatchError.
  ///
  /// In en, this message translates to:
  /// **'Max Mismatch Error Threshold'**
  String get twmMaxMismatchError;

  /// No description provided for @twmMaxMismatchErrorSummary.
  ///
  /// In en, this message translates to:
  /// **'Rejection threshold for mismatched spectral peak patterns'**
  String get twmMaxMismatchErrorSummary;

  /// No description provided for @staffDisplaySettings.
  ///
  /// In en, this message translates to:
  /// **'Staff Display Options'**
  String get staffDisplaySettings;

  /// No description provided for @showStaffTargetNote.
  ///
  /// In en, this message translates to:
  /// **'Show target note on staff'**
  String get showStaffTargetNote;

  /// No description provided for @showStaffTargetNoteSummary.
  ///
  /// In en, this message translates to:
  /// **'Display reference pitch note head on the classical staff'**
  String get showStaffTargetNoteSummary;

  /// No description provided for @showStaffCurrentNote.
  ///
  /// In en, this message translates to:
  /// **'Show current pitch on staff'**
  String get showStaffCurrentNote;

  /// No description provided for @showStaffCurrentNoteSummary.
  ///
  /// In en, this message translates to:
  /// **'Display real-time measured singing/playing pitch on staff'**
  String get showStaffCurrentNoteSummary;

  /// No description provided for @information.
  ///
  /// In en, this message translates to:
  /// **'Information'**
  String get information;

  /// No description provided for @importAndAnalyzeAudio.
  ///
  /// In en, this message translates to:
  /// **'Import & Analyze Audio'**
  String get importAndAnalyzeAudio;

  /// No description provided for @importAudioTitle.
  ///
  /// In en, this message translates to:
  /// **'Import Audio for Analysis'**
  String get importAudioTitle;

  /// No description provided for @selectAudioSourcePrompt.
  ///
  /// In en, this message translates to:
  /// **'Select an audio source to analyze offline:'**
  String get selectAudioSourcePrompt;

  /// No description provided for @chooseAudioFileTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose Audio File from Device...'**
  String get chooseAudioFileTitle;

  /// No description provided for @chooseAudioFileSubtitle.
  ///
  /// In en, this message translates to:
  /// **'WAV, AAC, M4A, MP3, FLAC, OGG'**
  String get chooseAudioFileSubtitle;

  /// No description provided for @decodingAnalyzingAudio.
  ///
  /// In en, this message translates to:
  /// **'Decoding and analyzing audio...'**
  String get decodingAnalyzingAudio;

  /// No description provided for @audioDecodingNoticeTitle.
  ///
  /// In en, this message translates to:
  /// **'Audio Decoding Notice'**
  String get audioDecodingNoticeTitle;

  /// No description provided for @failedToLoadAudio.
  ///
  /// In en, this message translates to:
  /// **'Failed to load audio: {error}\n\nSupported formats: WAV, AAC, M4A, MP3, FLAC, OGG.'**
  String failedToLoadAudio(String error);

  /// No description provided for @savedWavSnapshot.
  ///
  /// In en, this message translates to:
  /// **'Saved WAV snapshot: {target} ({bytes} bytes)'**
  String savedWavSnapshot(String target, int bytes);

  /// No description provided for @noCapturedAudioToExport.
  ///
  /// In en, this message translates to:
  /// **'No captured audio available to export yet'**
  String get noCapturedAudioToExport;

  /// No description provided for @failedToSaveWavSnapshot.
  ///
  /// In en, this message translates to:
  /// **'Failed to save WAV snapshot: {error}'**
  String failedToSaveWavSnapshot(String error);

  /// No description provided for @audioPitchAnalysis.
  ///
  /// In en, this message translates to:
  /// **'Audio Pitch Analysis'**
  String get audioPitchAnalysis;

  /// No description provided for @reanalyzeAudio.
  ///
  /// In en, this message translates to:
  /// **'Re-analyze Audio'**
  String get reanalyzeAudio;

  /// No description provided for @analyze.
  ///
  /// In en, this message translates to:
  /// **'Analyze'**
  String get analyze;

  /// No description provided for @changeAlgorithmWeighting.
  ///
  /// In en, this message translates to:
  /// **'Change Algorithm / Weighting'**
  String get changeAlgorithmWeighting;

  /// No description provided for @openAnotherAudioFile.
  ///
  /// In en, this message translates to:
  /// **'Open Another Audio File'**
  String get openAnotherAudioFile;

  /// No description provided for @failedToReanalyzeAudio.
  ///
  /// In en, this message translates to:
  /// **'Failed to re-analyze audio: {error}'**
  String failedToReanalyzeAudio(String error);

  /// No description provided for @playAction.
  ///
  /// In en, this message translates to:
  /// **'Play'**
  String get playAction;

  /// No description provided for @pauseAction.
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get pauseAction;

  /// No description provided for @muteAction.
  ///
  /// In en, this message translates to:
  /// **'Mute'**
  String get muteAction;

  /// No description provided for @unmuteAction.
  ///
  /// In en, this message translates to:
  /// **'Unmute'**
  String get unmuteAction;

  /// No description provided for @framesCount.
  ///
  /// In en, this message translates to:
  /// **'{count} frames'**
  String framesCount(int count);

  /// No description provided for @samplesCount.
  ///
  /// In en, this message translates to:
  /// **'{count} samples'**
  String samplesCount(int count);

  /// No description provided for @scalePrefix.
  ///
  /// In en, this message translates to:
  /// **'Scale: {sequence}'**
  String scalePrefix(String sequence);

  /// No description provided for @highPrecisionAcousticTuner.
  ///
  /// In en, this message translates to:
  /// **'High-Precision Acoustic Tuner'**
  String get highPrecisionAcousticTuner;

  /// No description provided for @scaleIntervals.
  ///
  /// In en, this message translates to:
  /// **'Scale Intervals'**
  String get scaleIntervals;

  /// No description provided for @noteColumn.
  ///
  /// In en, this message translates to:
  /// **'Note'**
  String get noteColumn;

  /// No description provided for @centsColumn.
  ///
  /// In en, this message translates to:
  /// **'Cents'**
  String get centsColumn;

  /// No description provided for @ratioColumn.
  ///
  /// In en, this message translates to:
  /// **'Ratio'**
  String get ratioColumn;

  /// No description provided for @centsOffsetColumn.
  ///
  /// In en, this message translates to:
  /// **'Cents Offset'**
  String get centsOffsetColumn;

  /// No description provided for @scaleDegreeIntervalsCents.
  ///
  /// In en, this message translates to:
  /// **'Scale Degree Intervals (Cents)'**
  String get scaleDegreeIntervalsCents;

  /// No description provided for @harmonicFrequencyRatios.
  ///
  /// In en, this message translates to:
  /// **'Harmonic Frequency Ratios'**
  String get harmonicFrequencyRatios;

  /// No description provided for @commaLegend.
  ///
  /// In en, this message translates to:
  /// **'PC = Pythagorean comma (531441/524288), SC = Syntonic comma (81/80), S = Schisma (32805/32768).'**
  String get commaLegend;

  /// No description provided for @rootWithValue.
  ///
  /// In en, this message translates to:
  /// **'Root: {root}'**
  String rootWithValue(String root);

  /// No description provided for @fifthColumn.
  ///
  /// In en, this message translates to:
  /// **'Fifth'**
  String get fifthColumn;

  /// No description provided for @modificationColumn.
  ///
  /// In en, this message translates to:
  /// **'Modification'**
  String get modificationColumn;

  /// No description provided for @offsetColumn.
  ///
  /// In en, this message translates to:
  /// **'Offset'**
  String get offsetColumn;

  /// No description provided for @fifthIndex.
  ///
  /// In en, this message translates to:
  /// **'Fifth {index}'**
  String fifthIndex(int index);

  /// No description provided for @closingGap.
  ///
  /// In en, this message translates to:
  /// **'Closing gap'**
  String get closingGap;

  /// No description provided for @closingFifthFC.
  ///
  /// In en, this message translates to:
  /// **'F – C (closing)'**
  String get closingFifthFC;

  /// No description provided for @importScl.
  ///
  /// In en, this message translates to:
  /// **'Import .scl'**
  String get importScl;

  /// No description provided for @exportScl.
  ///
  /// In en, this message translates to:
  /// **'Export .scl'**
  String get exportScl;

  /// No description provided for @exportSclTitle.
  ///
  /// In en, this message translates to:
  /// **'Export Scala (.scl)'**
  String get exportSclTitle;

  /// No description provided for @newCustomTemperament.
  ///
  /// In en, this message translates to:
  /// **'New custom temperament'**
  String get newCustomTemperament;

  /// No description provided for @invalidSclFile.
  ///
  /// In en, this message translates to:
  /// **'Invalid Scala (.scl) file.'**
  String get invalidSclFile;

  /// No description provided for @failedToImportScl.
  ///
  /// In en, this message translates to:
  /// **'Failed to import .scl: {error}'**
  String failedToImportScl(String error);

  /// No description provided for @failedToExportScl.
  ///
  /// In en, this message translates to:
  /// **'Failed to export .scl: {error}'**
  String failedToExportScl(String error);

  /// No description provided for @deleteCustomTemperamentConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete custom temperament \"{name}\"?'**
  String deleteCustomTemperamentConfirm(String name);

  /// No description provided for @stepsPerOctaveCount.
  ///
  /// In en, this message translates to:
  /// **'{count} steps per octave'**
  String stepsPerOctaveCount(int count);

  /// No description provided for @mustBeGreaterThanCents.
  ///
  /// In en, this message translates to:
  /// **'Must be > {cents} ¢'**
  String mustBeGreaterThanCents(String cents);

  /// No description provided for @editNoteIndexName.
  ///
  /// In en, this message translates to:
  /// **'Edit Note #{index} Name'**
  String editNoteIndexName(int index);

  /// No description provided for @noteNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Note name'**
  String get noteNameLabel;

  /// No description provided for @enterNumberOfStepsPrompt.
  ///
  /// In en, this message translates to:
  /// **'Enter the number of scale steps per octave ({min} – {max}):'**
  String enterNumberOfStepsPrompt(int min, int max);

  /// No description provided for @pleaseEnterNumber.
  ///
  /// In en, this message translates to:
  /// **'Please enter a number'**
  String get pleaseEnterNumber;

  /// No description provided for @invalidInteger.
  ///
  /// In en, this message translates to:
  /// **'Invalid integer'**
  String get invalidInteger;

  /// No description provided for @mustBeBetweenRange.
  ///
  /// In en, this message translates to:
  /// **'Must be between {min} and {max}'**
  String mustBeBetweenRange(int min, int max);

  /// No description provided for @invalidStretchTuningFile.
  ///
  /// In en, this message translates to:
  /// **'Invalid stretch tuning file.'**
  String get invalidStretchTuningFile;

  /// No description provided for @importedStretchName.
  ///
  /// In en, this message translates to:
  /// **'Imported Stretch {index}'**
  String importedStretchName(int index);

  /// No description provided for @failedToImportStretchTunings.
  ///
  /// In en, this message translates to:
  /// **'Failed to import stretch tunings: {error}'**
  String failedToImportStretchTunings(String error);

  /// No description provided for @failedToExportStretchTunings.
  ///
  /// In en, this message translates to:
  /// **'Failed to export stretch tunings: {error}'**
  String failedToExportStretchTunings(String error);

  /// No description provided for @exportCustomStretchTunings.
  ///
  /// In en, this message translates to:
  /// **'Export Custom Stretch Tunings'**
  String get exportCustomStretchTunings;

  /// No description provided for @importStretchTunings.
  ///
  /// In en, this message translates to:
  /// **'Import stretch tunings'**
  String get importStretchTunings;

  /// No description provided for @frequencyRequired.
  ///
  /// In en, this message translates to:
  /// **'Frequency is required'**
  String get frequencyRequired;

  /// No description provided for @mustBePositiveNumber.
  ///
  /// In en, this message translates to:
  /// **'Must be a positive number'**
  String get mustBePositiveNumber;

  /// No description provided for @mustBeMax50000Hz.
  ///
  /// In en, this message translates to:
  /// **'Must be <= 50000 Hz'**
  String get mustBeMax50000Hz;

  /// No description provided for @frequencyAlreadyExists.
  ///
  /// In en, this message translates to:
  /// **'Frequency already exists'**
  String get frequencyAlreadyExists;

  /// No description provided for @stretchRequired.
  ///
  /// In en, this message translates to:
  /// **'Stretch is required'**
  String get stretchRequired;

  /// No description provided for @mustBeValidNumber.
  ///
  /// In en, this message translates to:
  /// **'Must be a valid number'**
  String get mustBeValidNumber;

  /// No description provided for @mustBeBetweenPlusMinus1200.
  ///
  /// In en, this message translates to:
  /// **'Must be between -1200 and +1200 ¢'**
  String get mustBeBetweenPlusMinus1200;

  /// No description provided for @octaveNumber.
  ///
  /// In en, this message translates to:
  /// **'Octave {octave}'**
  String octaveNumber(int octave);

  /// No description provided for @standardPresets.
  ///
  /// In en, this message translates to:
  /// **'Standard Presets'**
  String get standardPresets;

  /// No description provided for @preset440Concert.
  ///
  /// In en, this message translates to:
  /// **'440 Hz (Concert)'**
  String get preset440Concert;

  /// No description provided for @preset442Symphony.
  ///
  /// In en, this message translates to:
  /// **'442 Hz (Symphony)'**
  String get preset442Symphony;

  /// No description provided for @preset415Baroque.
  ///
  /// In en, this message translates to:
  /// **'415 Hz (Baroque)'**
  String get preset415Baroque;

  /// No description provided for @preset432Verdi.
  ///
  /// In en, this message translates to:
  /// **'432 Hz (Verdi)'**
  String get preset432Verdi;

  /// No description provided for @invalidNumberFormat.
  ///
  /// In en, this message translates to:
  /// **'Invalid number format'**
  String get invalidNumberFormat;

  /// No description provided for @frequencyMustBeGreaterThanZero.
  ///
  /// In en, this message translates to:
  /// **'Frequency must be greater than zero'**
  String get frequencyMustBeGreaterThanZero;

  /// No description provided for @invalidInstrumentFile.
  ///
  /// In en, this message translates to:
  /// **'Invalid instrument file.'**
  String get invalidInstrumentFile;

  /// No description provided for @failedToImportInstruments.
  ///
  /// In en, this message translates to:
  /// **'Failed to import instruments: {error}'**
  String failedToImportInstruments(String error);

  /// No description provided for @failedToExportInstruments.
  ///
  /// In en, this message translates to:
  /// **'Failed to export instruments: {error}'**
  String failedToExportInstruments(String error);

  /// No description provided for @exportCustomInstruments.
  ///
  /// In en, this message translates to:
  /// **'Export Custom Instruments'**
  String get exportCustomInstruments;

  /// No description provided for @importInstruments.
  ///
  /// In en, this message translates to:
  /// **'Import instruments'**
  String get importInstruments;

  /// No description provided for @allSemitonesChromatic.
  ///
  /// In en, this message translates to:
  /// **'All semitones (Chromatic)'**
  String get allSemitonesChromatic;

  /// No description provided for @customInstrumentDefaultName.
  ///
  /// In en, this message translates to:
  /// **'Custom Instrument'**
  String get customInstrumentDefaultName;

  /// No description provided for @stringsPreviewCount.
  ///
  /// In en, this message translates to:
  /// **'Strings Preview ({count} Strings)'**
  String stringsPreviewCount(int count);

  /// No description provided for @pitchForString.
  ///
  /// In en, this message translates to:
  /// **'Pitch for String {index}: {note}'**
  String pitchForString(int index, String note);

  /// No description provided for @accidentalLabel.
  ///
  /// In en, this message translates to:
  /// **'Accidental: '**
  String get accidentalLabel;

  /// No description provided for @naturalAccidental.
  ///
  /// In en, this message translates to:
  /// **'Natural (♮)'**
  String get naturalAccidental;

  /// No description provided for @sharpAccidental.
  ///
  /// In en, this message translates to:
  /// **'Sharp (♯)'**
  String get sharpAccidental;

  /// No description provided for @flatAccidental.
  ///
  /// In en, this message translates to:
  /// **'Flat (♭)'**
  String get flatAccidental;

  /// No description provided for @octaveLabel.
  ///
  /// In en, this message translates to:
  /// **'Octave: '**
  String get octaveLabel;

  /// No description provided for @selectClef.
  ///
  /// In en, this message translates to:
  /// **'Select clef'**
  String get selectClef;

  /// No description provided for @microphoneSilentMuted.
  ///
  /// In en, this message translates to:
  /// **'Microphone input is silent (check hardware mute switch).'**
  String get microphoneSilentMuted;

  /// No description provided for @audioRecordPermissionPermanentRationale.
  ///
  /// In en, this message translates to:
  /// **'Microphone permission is permanently denied. Open Settings to grant access.'**
  String get audioRecordPermissionPermanentRationale;

  /// No description provided for @temperamentEditorTitle.
  ///
  /// In en, this message translates to:
  /// **'Temperament Editor'**
  String get temperamentEditorTitle;

  /// No description provided for @numberOfNotesTitle.
  ///
  /// In en, this message translates to:
  /// **'Number of Notes'**
  String get numberOfNotesTitle;

  /// No description provided for @deleteLabel.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get deleteLabel;

  /// No description provided for @editLabel.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get editLabel;

  /// No description provided for @oscilloscope.
  ///
  /// In en, this message translates to:
  /// **'Oscilloscope'**
  String get oscilloscope;

  /// No description provided for @shareFile.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get shareFile;

  /// No description provided for @failedToShare.
  ///
  /// In en, this message translates to:
  /// **'Failed to share: {error}'**
  String failedToShare(String error);

  /// No description provided for @showQuickSettingsBar.
  ///
  /// In en, this message translates to:
  /// **'Show bottom bar'**
  String get showQuickSettingsBar;

  /// No description provided for @showQuickSettingsBarDesc.
  ///
  /// In en, this message translates to:
  /// **'Display reference pitch, temperament, accidental, and stretch tuning shortcuts at the bottom'**
  String get showQuickSettingsBarDesc;

  /// No description provided for @scientificSections.
  ///
  /// In en, this message translates to:
  /// **'Scientific Tuner sections'**
  String get scientificSections;

  /// No description provided for @scientificSectionsDesc.
  ///
  /// In en, this message translates to:
  /// **'Enable or reorder panels in Scientific Tuner'**
  String get scientificSectionsDesc;

  /// No description provided for @scientificSectionSpectrum.
  ///
  /// In en, this message translates to:
  /// **'Frequency Spectrum (FFT)'**
  String get scientificSectionSpectrum;

  /// No description provided for @scientificSectionAutocorrelation.
  ///
  /// In en, this message translates to:
  /// **'Autocorrelation / Oscilloscope'**
  String get scientificSectionAutocorrelation;

  /// No description provided for @scientificSectionPitchHistory.
  ///
  /// In en, this message translates to:
  /// **'Pitch History'**
  String get scientificSectionPitchHistory;

  /// No description provided for @scientificSectionNoteStaff.
  ///
  /// In en, this message translates to:
  /// **'Musical Staff'**
  String get scientificSectionNoteStaff;

  /// No description provided for @microphoneAccessTitle.
  ///
  /// In en, this message translates to:
  /// **'Microphone Access'**
  String get microphoneAccessTitle;

  /// No description provided for @insufficientAudioForPitch.
  ///
  /// In en, this message translates to:
  /// **'Not enough audio samples for pitch analysis.'**
  String get insufficientAudioForPitch;

  /// No description provided for @playbackUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Audio playback is unavailable. You can still inspect the analysis.'**
  String get playbackUnavailable;

  /// No description provided for @scrollStringsToCenter.
  ///
  /// In en, this message translates to:
  /// **'Scroll strings to center'**
  String get scrollStringsToCenter;

  /// No description provided for @scrollToNextMatchingString.
  ///
  /// In en, this message translates to:
  /// **'Scroll to next matching string'**
  String get scrollToNextMatchingString;

  /// No description provided for @pitchHistoryNoteSpacing.
  ///
  /// In en, this message translates to:
  /// **'Pitch graph spacing'**
  String get pitchHistoryNoteSpacing;

  /// No description provided for @pitchHistoryNoteSpacingSummary.
  ///
  /// In en, this message translates to:
  /// **'Adjust vertical spacing between notes on the pitch graph'**
  String get pitchHistoryNoteSpacingSummary;

  /// No description provided for @pitchHistoryExponentialScale.
  ///
  /// In en, this message translates to:
  /// **'True pitch scale (exponential)'**
  String get pitchHistoryExponentialScale;

  /// No description provided for @pitchHistoryExponentialScaleSummary.
  ///
  /// In en, this message translates to:
  /// **'Use linear frequency axis so note spacing grows exponentially with pitch'**
  String get pitchHistoryExponentialScaleSummary;

  /// No description provided for @metroAppName.
  ///
  /// In en, this message translates to:
  /// **'Metronome'**
  String get metroAppName;

  /// No description provided for @metroSpeed.
  ///
  /// In en, this message translates to:
  /// **'Speed'**
  String get metroSpeed;

  /// No description provided for @metroBeatNote.
  ///
  /// In en, this message translates to:
  /// **'Beat note'**
  String get metroBeatNote;

  /// No description provided for @metroSixteenth.
  ///
  /// In en, this message translates to:
  /// **'Sixteenth'**
  String get metroSixteenth;

  /// No description provided for @metroEighth.
  ///
  /// In en, this message translates to:
  /// **'Eighth'**
  String get metroEighth;

  /// No description provided for @metroQuarter.
  ///
  /// In en, this message translates to:
  /// **'Quarter'**
  String get metroQuarter;

  /// No description provided for @metroBeatsPerMinute.
  ///
  /// In en, this message translates to:
  /// **'Beats per minute'**
  String get metroBeatsPerMinute;

  /// No description provided for @metroSound.
  ///
  /// In en, this message translates to:
  /// **'Sound'**
  String get metroSound;

  /// No description provided for @metroNoteValue.
  ///
  /// In en, this message translates to:
  /// **'Note value'**
  String get metroNoteValue;

  /// No description provided for @metroRhythm.
  ///
  /// In en, this message translates to:
  /// **'Rhythm'**
  String get metroRhythm;

  /// No description provided for @metroSpeedIncrement.
  ///
  /// In en, this message translates to:
  /// **'Speed increment'**
  String get metroSpeedIncrement;

  /// No description provided for @metroSpeedLimits.
  ///
  /// In en, this message translates to:
  /// **'Speed limits'**
  String get metroSpeedLimits;

  /// No description provided for @metroMinimumSpeed.
  ///
  /// In en, this message translates to:
  /// **'Minimum speed'**
  String get metroMinimumSpeed;

  /// No description provided for @metroMaximumSpeed.
  ///
  /// In en, this message translates to:
  /// **'Maximum speed'**
  String get metroMaximumSpeed;

  /// No description provided for @metroSpeedChangingSensitivity.
  ///
  /// In en, this message translates to:
  /// **'Speed changing sensitivity'**
  String get metroSpeedChangingSensitivity;

  /// No description provided for @metroTapIn.
  ///
  /// In en, this message translates to:
  /// **'Tap in'**
  String get metroTapIn;

  /// No description provided for @metroAlternate.
  ///
  /// In en, this message translates to:
  /// **'Alternate'**
  String get metroAlternate;

  /// No description provided for @metroBounce.
  ///
  /// In en, this message translates to:
  /// **'Bounce'**
  String get metroBounce;

  /// No description provided for @metroBlink.
  ///
  /// In en, this message translates to:
  /// **'Blink'**
  String get metroBlink;

  /// No description provided for @metroTickVisualization.
  ///
  /// In en, this message translates to:
  /// **'Tick visualization'**
  String get metroTickVisualization;

  /// No description provided for @metroMinimize.
  ///
  /// In en, this message translates to:
  /// **'Minimize'**
  String get metroMinimize;

  /// No description provided for @metroMaximize.
  ///
  /// In en, this message translates to:
  /// **'Maximize'**
  String get metroMaximize;

  /// No description provided for @metroOff.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get metroOff;

  /// No description provided for @metroLineN.
  ///
  /// In en, this message translates to:
  /// **'Line {count}'**
  String metroLineN(int count);

  /// No description provided for @metroAddNoteline.
  ///
  /// In en, this message translates to:
  /// **'Add noteline'**
  String get metroAddNoteline;

  /// No description provided for @metroNSelected.
  ///
  /// In en, this message translates to:
  /// **'{count} selected'**
  String metroNSelected(int count);

  /// No description provided for @metroReset.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get metroReset;

  /// No description provided for @metroVolume.
  ///
  /// In en, this message translates to:
  /// **'Volume'**
  String get metroVolume;

  /// No description provided for @metroPercent.
  ///
  /// In en, this message translates to:
  /// **'{percent} %'**
  String metroPercent(int percent);

  /// No description provided for @metroVolumeAndPercent.
  ///
  /// In en, this message translates to:
  /// **'Volume, {percent} %'**
  String metroVolumeAndPercent(int percent);

  /// No description provided for @metroMoveLeft.
  ///
  /// In en, this message translates to:
  /// **'Move left'**
  String get metroMoveLeft;

  /// No description provided for @metroMoveRight.
  ///
  /// In en, this message translates to:
  /// **'Move right'**
  String get metroMoveRight;

  /// No description provided for @metroMoveDown.
  ///
  /// In en, this message translates to:
  /// **'Move down'**
  String get metroMoveDown;

  /// No description provided for @metroMoveUp.
  ///
  /// In en, this message translates to:
  /// **'Move up'**
  String get metroMoveUp;

  /// No description provided for @metroBaseDrum.
  ///
  /// In en, this message translates to:
  /// **'Base'**
  String get metroBaseDrum;

  /// No description provided for @metroSnare.
  ///
  /// In en, this message translates to:
  /// **'Snare'**
  String get metroSnare;

  /// No description provided for @metroSticks.
  ///
  /// In en, this message translates to:
  /// **'Sticks'**
  String get metroSticks;

  /// No description provided for @metroWoodblock.
  ///
  /// In en, this message translates to:
  /// **'Woodblock'**
  String get metroWoodblock;

  /// No description provided for @metroClaves.
  ///
  /// In en, this message translates to:
  /// **'Claves'**
  String get metroClaves;

  /// No description provided for @metroHihat.
  ///
  /// In en, this message translates to:
  /// **'Hihat'**
  String get metroHihat;

  /// No description provided for @metroNoteRest.
  ///
  /// In en, this message translates to:
  /// **'Rest'**
  String get metroNoteRest;

  /// No description provided for @metroPlaybackError.
  ///
  /// In en, this message translates to:
  /// **'Could not play the metronome. Try again.'**
  String get metroPlaybackError;

  /// No description provided for @metroStepsPerCm.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{count} step per cm} other{{count} steps per cm}}'**
  String metroStepsPerCm(int count);

  /// No description provided for @metroSelection.
  ///
  /// In en, this message translates to:
  /// **'Select or clear line'**
  String get metroSelection;

  /// No description provided for @metroSaveError.
  ///
  /// In en, this message translates to:
  /// **'Could not save metronome settings.'**
  String get metroSaveError;

  /// No description provided for @metroTuning.
  ///
  /// In en, this message translates to:
  /// **'Tuning'**
  String get metroTuning;

  /// No description provided for @metroAddEffect.
  ///
  /// In en, this message translates to:
  /// **'Add effect'**
  String get metroAddEffect;

  /// No description provided for @metroRandomMute.
  ///
  /// In en, this message translates to:
  /// **'Random mute'**
  String get metroRandomMute;

  /// No description provided for @metroRandomMuteProbability.
  ///
  /// In en, this message translates to:
  /// **'Random mute, {percent} %'**
  String metroRandomMuteProbability(int percent);

  /// No description provided for @metroProbabilityToBeMuted.
  ///
  /// In en, this message translates to:
  /// **'Probability to be muted: {percent} %'**
  String metroProbabilityToBeMuted(int percent);

  /// No description provided for @metroNotesAlwaysMuted.
  ///
  /// In en, this message translates to:
  /// **'Notes always muted'**
  String get metroNotesAlwaysMuted;

  /// No description provided for @metroNoNotesMuted.
  ///
  /// In en, this message translates to:
  /// **'Notes never muted'**
  String get metroNoNotesMuted;

  /// No description provided for @metroStartAtNthCycle.
  ///
  /// In en, this message translates to:
  /// **'Start at cycle'**
  String get metroStartAtNthCycle;

  /// No description provided for @metroStartAtNthCycleValue.
  ///
  /// In en, this message translates to:
  /// **'Start at cycle: {count}'**
  String metroStartAtNthCycleValue(int count);

  /// No description provided for @metroValueMustBeGreaterThanZero.
  ///
  /// In en, this message translates to:
  /// **'Value must be greater than zero.'**
  String get metroValueMustBeGreaterThanZero;

  /// No description provided for @metroModifyBpm.
  ///
  /// In en, this message translates to:
  /// **'Modify bpm'**
  String get metroModifyBpm;

  /// No description provided for @metroChangeBy.
  ///
  /// In en, this message translates to:
  /// **'Change by'**
  String get metroChangeBy;

  /// No description provided for @metroEvery.
  ///
  /// In en, this message translates to:
  /// **'Every'**
  String get metroEvery;

  /// No description provided for @metroCycles.
  ///
  /// In en, this message translates to:
  /// **'cycles'**
  String get metroCycles;

  /// No description provided for @metroStopAt.
  ///
  /// In en, this message translates to:
  /// **'Stop at'**
  String get metroStopAt;

  /// No description provided for @metroStopPlaybackAtLimit.
  ///
  /// In en, this message translates to:
  /// **'Stop playback at limit'**
  String get metroStopPlaybackAtLimit;

  /// No description provided for @metroPlaybackStopsAtLimit.
  ///
  /// In en, this message translates to:
  /// **'Playback stops at limit'**
  String get metroPlaybackStopsAtLimit;

  /// No description provided for @metroLimitReached.
  ///
  /// In en, this message translates to:
  /// **'Limit reached'**
  String get metroLimitReached;

  /// No description provided for @metroModifyBpmLimit.
  ///
  /// In en, this message translates to:
  /// **'Stop at {limit} bpm'**
  String metroModifyBpmLimit(String limit);

  /// No description provided for @metroModifyBpmSummary.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{{delta} bpm every cycle} other{{delta} bpm every {count} cycles}}'**
  String metroModifyBpmSummary(int count, String delta);

  /// No description provided for @metroStepWarning.
  ///
  /// In en, this message translates to:
  /// **'The change ({delta} bpm) is not a multiple of the configured step ({step} bpm). The tempo will be rounded.'**
  String metroStepWarning(String delta, String step);

  /// No description provided for @metroLimitWarning.
  ///
  /// In en, this message translates to:
  /// **'The limit ({limit} bpm) is outside the configured range ({minimum}–{maximum} bpm) and cannot be reached.'**
  String metroLimitWarning(String limit, String minimum, String maximum);

  /// No description provided for @metroStopPlayback.
  ///
  /// In en, this message translates to:
  /// **'Stop playback'**
  String get metroStopPlayback;

  /// No description provided for @metroCyclesUntilStop.
  ///
  /// In en, this message translates to:
  /// **'Cycles until stop'**
  String get metroCyclesUntilStop;

  /// No description provided for @metroStopPlaybackAfterNCycles.
  ///
  /// In en, this message translates to:
  /// **'Cycles until stop: {count}'**
  String metroStopPlaybackAfterNCycles(int count);

  /// No description provided for @metroTapAutoStart.
  ///
  /// In en, this message translates to:
  /// **'Auto start'**
  String get metroTapAutoStart;

  /// No description provided for @metroPlayAfterTaps.
  ///
  /// In en, this message translates to:
  /// **'Play after number of taps'**
  String get metroPlayAfterTaps;

  /// No description provided for @metroTapCount.
  ///
  /// In en, this message translates to:
  /// **'Tap in ({count})'**
  String metroTapCount(int count);

  /// No description provided for @metroPlayAfterNTaps.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Play after 1 tap} other{Play after {count} taps}}'**
  String metroPlayAfterNTaps(int count);

  /// No description provided for @metroTapAccuracy.
  ///
  /// In en, this message translates to:
  /// **'Tap on for accuracy ({count})'**
  String metroTapAccuracy(int count);

  /// No description provided for @metroStopwatch.
  ///
  /// In en, this message translates to:
  /// **'Stopwatch'**
  String get metroStopwatch;

  /// No description provided for @metroTakeTime.
  ///
  /// In en, this message translates to:
  /// **'Take time'**
  String get metroTakeTime;

  /// No description provided for @metroCountBars.
  ///
  /// In en, this message translates to:
  /// **'Count bars'**
  String get metroCountBars;

  /// No description provided for @metroCountBeats.
  ///
  /// In en, this message translates to:
  /// **'Count beats'**
  String get metroCountBeats;

  /// No description provided for @metroTimeInterval.
  ///
  /// In en, this message translates to:
  /// **'Time interval: {seconds} s'**
  String metroTimeInterval(String seconds);

  /// No description provided for @metroSecondsWord.
  ///
  /// In en, this message translates to:
  /// **'seconds'**
  String get metroSecondsWord;

  /// No description provided for @metroBars.
  ///
  /// In en, this message translates to:
  /// **'bars'**
  String get metroBars;

  /// No description provided for @metroBeats.
  ///
  /// In en, this message translates to:
  /// **'beats'**
  String get metroBeats;

  /// No description provided for @metroSeconds.
  ///
  /// In en, this message translates to:
  /// **'{seconds} s'**
  String metroSeconds(String seconds);

  /// No description provided for @metroScene.
  ///
  /// In en, this message translates to:
  /// **'Scene'**
  String get metroScene;

  /// No description provided for @metroScenes.
  ///
  /// In en, this message translates to:
  /// **'Scenes'**
  String get metroScenes;

  /// No description provided for @metroSceneName.
  ///
  /// In en, this message translates to:
  /// **'Scene name'**
  String get metroSceneName;

  /// No description provided for @metroSaveScene.
  ///
  /// In en, this message translates to:
  /// **'Save scene'**
  String get metroSaveScene;

  /// No description provided for @metroSaveAs.
  ///
  /// In en, this message translates to:
  /// **'Save as …'**
  String get metroSaveAs;

  /// No description provided for @metroEditScene.
  ///
  /// In en, this message translates to:
  /// **'Edit scene'**
  String get metroEditScene;

  /// No description provided for @metroCopyScene.
  ///
  /// In en, this message translates to:
  /// **'Copy scene'**
  String get metroCopyScene;

  /// No description provided for @metroNewScene.
  ///
  /// In en, this message translates to:
  /// **'New'**
  String get metroNewScene;

  /// No description provided for @metroNoScenes.
  ///
  /// In en, this message translates to:
  /// **'Currently no saved scenes.'**
  String get metroNoScenes;

  /// No description provided for @metroCompactView.
  ///
  /// In en, this message translates to:
  /// **'Compact view'**
  String get metroCompactView;

  /// No description provided for @metroDetailedView.
  ///
  /// In en, this message translates to:
  /// **'Detailed view'**
  String get metroDetailedView;

  /// No description provided for @metroFollowTheme.
  ///
  /// In en, this message translates to:
  /// **'Follow main theme'**
  String get metroFollowTheme;

  /// No description provided for @metroPreviousScene.
  ///
  /// In en, this message translates to:
  /// **'Previous scene'**
  String get metroPreviousScene;

  /// No description provided for @metroNextScene.
  ///
  /// In en, this message translates to:
  /// **'Next scene'**
  String get metroNextScene;

  /// No description provided for @metroLoadScenes.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Loading 1 scene.} other{Loading {count} scenes.}}'**
  String metroLoadScenes(int count);

  /// No description provided for @metroShareScenes.
  ///
  /// In en, this message translates to:
  /// **'Share items'**
  String get metroShareScenes;

  /// No description provided for @metroExportScenes.
  ///
  /// In en, this message translates to:
  /// **'Save items to file'**
  String get metroExportScenes;

  /// No description provided for @metroImportScenes.
  ///
  /// In en, this message translates to:
  /// **'Load items from file'**
  String get metroImportScenes;

  /// No description provided for @metroNoScenesToSave.
  ///
  /// In en, this message translates to:
  /// **'There are no items which can be saved.'**
  String get metroNoScenesToSave;

  /// No description provided for @metroNoScenesToShare.
  ///
  /// In en, this message translates to:
  /// **'There are no items to share.'**
  String get metroNoScenesToShare;

  /// No description provided for @metroSceneWriteFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to write items to file'**
  String get metroSceneWriteFailed;

  /// No description provided for @metroSounds.
  ///
  /// In en, this message translates to:
  /// **'Sounds'**
  String get metroSounds;

  /// No description provided for @metroPercussion.
  ///
  /// In en, this message translates to:
  /// **'Percussion'**
  String get metroPercussion;

  /// No description provided for @metroSineWaves.
  ///
  /// In en, this message translates to:
  /// **'Sine waves'**
  String get metroSineWaves;

  /// No description provided for @metroSoundEditor.
  ///
  /// In en, this message translates to:
  /// **'Sound editor'**
  String get metroSoundEditor;

  /// No description provided for @metroChooseSound.
  ///
  /// In en, this message translates to:
  /// **'Choose sound'**
  String get metroChooseSound;

  /// No description provided for @metroOpenFile.
  ///
  /// In en, this message translates to:
  /// **'Open file'**
  String get metroOpenFile;

  /// No description provided for @metroBuiltInSound.
  ///
  /// In en, this message translates to:
  /// **'Choose built-in sound'**
  String get metroBuiltInSound;

  /// No description provided for @metroBankName.
  ///
  /// In en, this message translates to:
  /// **'Sound bank name'**
  String get metroBankName;

  /// No description provided for @metroCopyNoun.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get metroCopyNoun;

  /// No description provided for @metroSine.
  ///
  /// In en, this message translates to:
  /// **'Sine'**
  String get metroSine;

  /// No description provided for @metroDuration.
  ///
  /// In en, this message translates to:
  /// **'Duration'**
  String get metroDuration;

  /// No description provided for @metroSoundLoading.
  ///
  /// In en, this message translates to:
  /// **'Loading …'**
  String get metroSoundLoading;

  /// No description provided for @metroSoundShortened.
  ///
  /// In en, this message translates to:
  /// **'Shortened to {seconds} s.'**
  String metroSoundShortened(String seconds);

  /// No description provided for @metroSoundImported.
  ///
  /// In en, this message translates to:
  /// **'Imported {seconds} s.'**
  String metroSoundImported(String seconds);

  /// No description provided for @metroSoundFailed.
  ///
  /// In en, this message translates to:
  /// **'Loading file failed.'**
  String get metroSoundFailed;

  /// No description provided for @metroVibrationDuration.
  ///
  /// In en, this message translates to:
  /// **'Vibration duration'**
  String get metroVibrationDuration;

  /// No description provided for @metroAudition.
  ///
  /// In en, this message translates to:
  /// **'Preview sound'**
  String get metroAudition;

  /// No description provided for @metroCreateBank.
  ///
  /// In en, this message translates to:
  /// **'Create sound bank'**
  String get metroCreateBank;

  /// No description provided for @metroVisualization.
  ///
  /// In en, this message translates to:
  /// **'Visualization'**
  String get metroVisualization;

  /// No description provided for @metroDelayVisualEffects.
  ///
  /// In en, this message translates to:
  /// **'Delay visual effects'**
  String get metroDelayVisualEffects;

  /// No description provided for @metroSpeedSelection.
  ///
  /// In en, this message translates to:
  /// **'Speed selection'**
  String get metroSpeedSelection;

  /// No description provided for @metroVibration.
  ///
  /// In en, this message translates to:
  /// **'Vibration'**
  String get metroVibration;

  /// No description provided for @metroVibratingNotes.
  ///
  /// In en, this message translates to:
  /// **'Vibrating notes'**
  String get metroVibratingNotes;

  /// No description provided for @metroVibrationStrength.
  ///
  /// In en, this message translates to:
  /// **'Vibration strength'**
  String get metroVibrationStrength;

  /// No description provided for @metroVibrationDelay.
  ///
  /// In en, this message translates to:
  /// **'Vibration delay'**
  String get metroVibrationDelay;

  /// No description provided for @metroMilliseconds.
  ///
  /// In en, this message translates to:
  /// **'{value} ms'**
  String metroMilliseconds(int value);

  /// No description provided for @metroSampleRate.
  ///
  /// In en, this message translates to:
  /// **'Sample rate'**
  String get metroSampleRate;

  /// No description provided for @metroQueue.
  ///
  /// In en, this message translates to:
  /// **'Audio queue'**
  String get metroQueue;

  /// No description provided for @metroTranslations.
  ///
  /// In en, this message translates to:
  /// **'Translations'**
  String get metroTranslations;

  /// No description provided for @metroAudioApi.
  ///
  /// In en, this message translates to:
  /// **'Audio API'**
  String get metroAudioApi;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>[
    'cs',
    'de',
    'en',
    'es',
    'fr',
    'hu',
    'it',
    'ja',
    'nl',
    'pl',
    'pt',
    'ro',
    'ru',
    'sk',
    'sv',
    'tr',
    'uk',
    'vi',
    'zh',
  ].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when language+country codes are specified.
  switch (locale.languageCode) {
    case 'pt':
      {
        switch (locale.countryCode) {
          case 'BR':
            return AppLocalizationsPtBr();
        }
        break;
      }
  }

  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'cs':
      return AppLocalizationsCs();
    case 'de':
      return AppLocalizationsDe();
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
    case 'fr':
      return AppLocalizationsFr();
    case 'hu':
      return AppLocalizationsHu();
    case 'it':
      return AppLocalizationsIt();
    case 'ja':
      return AppLocalizationsJa();
    case 'nl':
      return AppLocalizationsNl();
    case 'pl':
      return AppLocalizationsPl();
    case 'pt':
      return AppLocalizationsPt();
    case 'ro':
      return AppLocalizationsRo();
    case 'ru':
      return AppLocalizationsRu();
    case 'sk':
      return AppLocalizationsSk();
    case 'sv':
      return AppLocalizationsSv();
    case 'tr':
      return AppLocalizationsTr();
    case 'uk':
      return AppLocalizationsUk();
    case 'vi':
      return AppLocalizationsVi();
    case 'zh':
      return AppLocalizationsZh();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
