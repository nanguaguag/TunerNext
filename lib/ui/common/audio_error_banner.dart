import 'package:flutter/material.dart';

import '../../audio/audio_source_interface.dart';
import '../../l10n/app_localizations.dart';

/// Compact top-right AppBar action icon surfacing microphone permission or hardware
/// errors. Tapping opens a detail dialog with Settings (when permanently denied) and Retry.
class AudioErrorActionButton extends StatelessWidget {
  const AudioErrorActionButton({
    super.key,
    required this.error,
    this.onRetry,
    this.onOpenSettings,
  });

  final AudioSourceError error;
  final VoidCallback? onRetry;
  final VoidCallback? onOpenSettings;

  static String resolveMessage(AudioSourceError error, AppLocalizations? l10n) {
    return switch (error) {
      PermissionDeniedError(:final isPermanentlyDenied) =>
        isPermanentlyDenied
            ? (l10n?.audioRecordPermissionPermanentRationale ??
                  'Microphone permission is permanently denied. Open Settings to grant access.')
            : (l10n?.audioRecordPermissionRationale ??
                  'Grant microphone access to start tuning.'),
      AudioReadFailedError(:final code) =>
        l10n?.soundSourceReadFailed(code) ?? 'Microphone read error ($code)',
      MicrophoneUnavailableError(:final message) =>
        l10n?.soundSourceMicrophoneUnavailable ??
            message ??
            'Cannot access the microphone.',
      AudioBufferOverflowError(:final message) =>
        message ?? 'Audio buffer overflow',
      AudioSourceClosedError(:final message) =>
        message ?? 'Audio source is closed',
      AudioProcessingFailedError() =>
        'Audio analysis stopped. Tap Retry to resume tuning.',
    };
  }

  void _showErrorDialog(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final message = resolveMessage(error, l10n);
    final showSettingsButton =
        error is PermissionDeniedError &&
        (error as PermissionDeniedError).isPermanentlyDenied &&
        onOpenSettings != null;

    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        icon: Icon(Icons.mic_off_outlined, color: theme.colorScheme.error),
        title: Text(l10n?.microphoneAccessTitle ?? 'Microphone Access'),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(l10n?.dismiss ?? 'Close'),
          ),
          if (showSettingsButton)
            TextButton(
              onPressed: () {
                Navigator.of(ctx).pop();
                onOpenSettings?.call();
              },
              child: Text(l10n?.settings ?? 'Settings'),
            ),
          if (onRetry != null)
            FilledButton(
              onPressed: () {
                Navigator.of(ctx).pop();
                onRetry?.call();
              },
              child: Text(l10n?.retry ?? 'Retry'),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final message = resolveMessage(error, l10n);

    return IconButton(
      key: const ValueKey('audio_error_action_button'),
      icon: Icon(Icons.mic_off_outlined, color: theme.colorScheme.error),
      tooltip: message,
      onPressed: () => _showErrorDialog(context),
    );
  }
}

/// Compact non-overflowing banner surfacing microphone permission or hardware errors
/// with retry and OS settings actions.
class AudioErrorBanner extends StatelessWidget {
  const AudioErrorBanner({
    super.key,
    required this.error,
    this.onRetry,
    this.onOpenSettings,
  });

  final AudioSourceError error;
  final VoidCallback? onRetry;
  final VoidCallback? onOpenSettings;

  String _resolveMessage(AppLocalizations? l10n) {
    return switch (error) {
      PermissionDeniedError(:final isPermanentlyDenied) =>
        isPermanentlyDenied
            ? (l10n?.audioRecordPermissionPermanentRationale ??
                  'Microphone permission is permanently denied. Open Settings to grant access.')
            : (l10n?.audioRecordPermissionRationale ??
                  'Grant microphone access to start tuning.'),
      AudioReadFailedError(:final code) =>
        l10n?.soundSourceReadFailed(code) ?? 'Microphone read error ($code)',
      MicrophoneUnavailableError(:final message) =>
        l10n?.soundSourceMicrophoneUnavailable ??
            message ??
            'Cannot access the microphone.',
      AudioBufferOverflowError(:final message) =>
        message ?? 'Audio buffer overflow',
      AudioSourceClosedError(:final message) =>
        message ?? 'Audio source is closed',
      AudioProcessingFailedError() =>
        'Audio analysis stopped. Tap Retry to resume tuning.',
    };
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final showSettingsButton =
        error is PermissionDeniedError &&
        (error as PermissionDeniedError).isPermanentlyDenied &&
        onOpenSettings != null;

    return Container(
      width: double.infinity,
      color: theme.colorScheme.errorContainer,
      padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 4.0),
      child: Row(
        children: [
          Icon(
            Icons.mic_off_outlined,
            size: 18.0,
            color: theme.colorScheme.onErrorContainer,
          ),
          const SizedBox(width: 8.0),
          Expanded(
            child: Text(
              _resolveMessage(l10n),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onErrorContainer,
              ),
            ),
          ),
          if (showSettingsButton)
            TextButton(
              onPressed: onOpenSettings,
              style: TextButton.styleFrom(
                foregroundColor: theme.colorScheme.onErrorContainer,
                visualDensity: VisualDensity.compact,
                padding: const EdgeInsets.symmetric(horizontal: 8.0),
                minimumSize: const Size(0, 32),
              ),
              child: Text(l10n?.settings ?? 'Settings'),
            ),
          if (onRetry != null)
            TextButton(
              onPressed: onRetry,
              style: TextButton.styleFrom(
                foregroundColor: theme.colorScheme.onErrorContainer,
                visualDensity: VisualDensity.compact,
                padding: const EdgeInsets.symmetric(horizontal: 8.0),
                minimumSize: const Size(0, 32),
              ),
              child: Text(l10n?.retry ?? 'Retry'),
            ),
        ],
      ),
    );
  }
}

/// Compact top-right AppBar action icon shown when incoming audio consists
/// solely of continuous digital zeros (hardware mute switch or silent virtual mic).
class HardwareMutedActionButton extends StatelessWidget {
  const HardwareMutedActionButton({super.key, this.onRetry});

  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final message =
        l10n?.microphoneSilentMuted ??
        'Microphone input is silent (check hardware mute switch).';

    return IconButton(
      key: const ValueKey('hardware_muted_action_button'),
      icon: Icon(Icons.volume_off_outlined, color: theme.colorScheme.secondary),
      tooltip: message,
      onPressed: () {
        showDialog<void>(
          context: context,
          builder: (ctx) => AlertDialog(
            icon: Icon(
              Icons.volume_off_outlined,
              color: theme.colorScheme.secondary,
            ),
            title: Text(l10n?.microphoneAccessTitle ?? 'Microphone Access'),
            content: Text(message),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(ctx).pop(),
                child: Text(l10n?.dismiss ?? 'Close'),
              ),
              if (onRetry != null)
                FilledButton(
                  onPressed: () {
                    Navigator.of(ctx).pop();
                    onRetry?.call();
                  },
                  child: Text(l10n?.retry ?? 'Retry'),
                ),
            ],
          ),
        );
      },
    );
  }
}

/// Non-fatal banner shown when incoming audio consists solely of continuous digital zeros
/// (hardware mute switch or silent virtual mic), automatically clearing once signal arrives.
class HardwareMutedBanner extends StatelessWidget {
  const HardwareMutedBanner({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);

    return Container(
      width: double.infinity,
      color: theme.colorScheme.secondaryContainer,
      padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 4.0),
      child: Row(
        children: [
          Icon(
            Icons.volume_off_outlined,
            size: 18.0,
            color: theme.colorScheme.onSecondaryContainer,
          ),
          const SizedBox(width: 8.0),
          Expanded(
            child: Text(
              l10n?.microphoneSilentMuted ??
                  'Microphone input is silent (check hardware mute switch).',
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSecondaryContainer,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
