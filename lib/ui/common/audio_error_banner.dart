import 'package:flutter/material.dart';

import '../../audio/audio_source_interface.dart';
import '../../l10n/app_localizations.dart';

/// Compact non-overflowing banner surfacing microphone permission or hardware errors
/// with a retry action.
class AudioErrorBanner extends StatelessWidget {
  const AudioErrorBanner({super.key, required this.error, this.onRetry});

  final AudioSourceError error;
  final VoidCallback? onRetry;

  String _resolveMessage(AppLocalizations? l10n) {
    return switch (error) {
      PermissionDeniedError() =>
        l10n?.audioRecordPermissionRationale ??
            'Grant microphone access to start tuning.',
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
    };
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);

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
