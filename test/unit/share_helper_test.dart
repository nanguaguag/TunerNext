import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tuner_flutter/core/share/share_helper.dart';
import 'package:tuner_flutter/domain/instruments/instrument.dart';
import 'package:tuner_flutter/domain/models/musical_note.dart';
import 'package:tuner_flutter/domain/stretch_tuning/stretch_tuning.dart';
import 'package:tuner_flutter/domain/temperaments/custom_temperament.dart';
import 'package:tuner_flutter/l10n/app_localizations.dart';
import 'package:tuner_flutter/state/tuner_controller.dart';
import 'package:tuner_flutter/ui/dialogs/temperament_dialog.dart';
import 'package:tuner_flutter/ui/instruments/instruments_screen.dart';
import 'package:tuner_flutter/ui/screens/stretch_tuning_overview_screen.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(TunerController.platformChannel, null);
  });

  group('ShareHelper Unit Tests', () {
    test(
      'shareText dispatches shareFile on platform channel when supported',
      () async {
        Map<dynamic, dynamic>? capturedArgs;
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(TunerController.platformChannel, (
              call,
            ) async {
              if (call.method == 'shareFile') {
                capturedArgs = call.arguments as Map<dynamic, dynamic>;
                return true;
              }
              return null;
            });

        final result = await ShareHelper.shareText(
          content: '! demo.scl\nDemo\n2\n!\n700.0\n2/1\n',
          fileName: 'demo.scl',
          subject: 'Demo',
        );

        expect(result.status, ShareStatus.shared);
        expect(result.fileName, 'demo.scl');
        expect(capturedArgs, isNotNull);
        expect(capturedArgs!['fileName'], 'demo.scl');
        expect(capturedArgs!['mimeType'], 'text/plain');
        expect(capturedArgs!['subject'], 'Demo');
        final sentBytes = capturedArgs!['bytes'] as Uint8List;
        expect(utf8.decode(sentBytes), contains('700.0'));
      },
    );

    test('shareBytes returns empty when payload is null or empty', () async {
      final nullRes = await ShareHelper.shareBytes(
        bytes: null,
        fileName: 'a.wav',
      );
      expect(nullRes.status, ShareStatus.empty);

      final emptyTextRes = await ShareHelper.shareText(
        content: '',
        fileName: 'a.txt',
      );
      expect(emptyTextRes.status, ShareStatus.empty);
    });

    test(
      'falls back to save dialog on MissingPluginException and handles cancel',
      () async {
        final resSaved = await ShareHelper.shareBytes(
          bytes: Uint8List.fromList([1, 2, 3, 4]),
          fileName: 'snap.wav',
          mimeType: 'audio/wav',
          nativeShareInvoker:
              ({
                required bytes,
                required fileName,
                required mimeType,
                subject,
                text,
              }) async {
                throw MissingPluginException('No Android channel on desktop');
              },
          fallbackSaveHandler:
              ({
                required fileName,
                required bytes,
                required mimeType,
                dialogTitle,
              }) async => Uri.file('/tmp/$fileName'),
        );
        expect(resSaved.status, ShareStatus.savedFallback);
        expect(resSaved.savedUri?.path, '/tmp/snap.wav');

        final resCancelled = await ShareHelper.shareBytes(
          bytes: Uint8List.fromList([1, 2, 3]),
          fileName: 'snap.wav',
          nativeShareInvoker:
              ({
                required bytes,
                required fileName,
                required mimeType,
                subject,
                text,
              }) async {
                throw MissingPluginException();
              },
          fallbackSaveHandler:
              ({
                required fileName,
                required bytes,
                required mimeType,
                dialogTitle,
              }) async => null,
        );
        expect(resCancelled.status, ShareStatus.cancelled);
      },
    );

    test(
      'reports ShareStatus.failed when platform channel throws PlatformException',
      () async {
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(TunerController.platformChannel, (
              call,
            ) async {
              if (call.method == 'shareFile') {
                throw PlatformException(
                  code: 'SHARE_ERROR',
                  message: 'No chooser activity',
                );
              }
              return null;
            });

        final res = await ShareHelper.shareBytes(
          bytes: Uint8List.fromList([5, 6, 7]),
          fileName: 'demo.st',
        );
        expect(res.status, ShareStatus.failed);
        expect(res.errorMessage, 'No chooser activity');
      },
    );

    test(
      'macOS DebugProfile and Release entitlements enable user-selected read-write for file export',
      () {
        for (final path in [
          'macos/Runner/DebugProfile.entitlements',
          'macos/Runner/Release.entitlements',
        ]) {
          final content = File(path).readAsStringSync();
          expect(
            content,
            contains('com.apple.security.files.user-selected.read-write'),
            reason: '$path must declare user-selected.read-write',
          );
          expect(
            content,
            isNot(contains('com.apple.security.files.user-selected.read-only')),
            reason: '$path must not lock file picker to read-only',
          );
        }
      },
    );
  });

  group('UI Share Button Wiring', () {
    testWidgets(
      'InstrumentsScreen & StretchTuningOverviewScreen & TemperamentDialog invoke shareFile',
      (tester) async {
        final sharedFiles = <String>[];
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(TunerController.platformChannel, (
              call,
            ) async {
              if (call.method == 'shareFile') {
                final args = call.arguments as Map<dynamic, dynamic>;
                sharedFiles.add(args['fileName'] as String);
                return true;
              }
              return null;
            });

        const customInst = Instrument(
          name: 'Custom Lute',
          strings: [MusicalNote(base: BaseNote.g, octave: 4)],
          stableId: 1001,
        );

        await tester.pumpWidget(
          MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: InstrumentsScreen(
              selectedInstrument: customInst,
              customInstruments: const [customInst],
              onSelectInstrument: (_) {},
            ),
          ),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.byIcon(Icons.share_outlined));
        await tester.pumpAndSettle();
        expect(sharedFiles, contains('custom_instruments.txt'));

        final customStretch = StretchTuning(
          name: 'Concert Grand',
          description: 'Demo',
          unstretchedFrequencies: const [110.0, 220.0],
          stretchInCents: const [0.0, 1.5],
          stableId: 2001,
        );

        await tester.pumpWidget(
          MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: StretchTuningOverviewScreen(
              selectedStretchTuningId: 2001,
              customStretchTunings: [customStretch],
            ),
          ),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.byIcon(Icons.share_outlined));
        await tester.pumpAndSettle();
        expect(sharedFiles, contains('stretch_tunings.st'));

        final customTemp = CustomTemperament(
          name: 'My Scale',
          abbreviation: 'MS',
          description: 'Custom',
          rootNote: const MusicalNote(base: BaseNote.c, octave: 4),
          cents: const [0.0, 400.0, 700.0, 1200.0],
          stableId: 3001,
        );

        await tester.pumpWidget(
          MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: TemperamentDialog(
              selectedTemperament: customTemp,
              customTemperaments: [customTemp],
              onSelectTemperament: (_) {},
            ),
          ),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.byIcon(Icons.share_outlined));
        await tester.pumpAndSettle();
        expect(sharedFiles, contains('My_Scale.scl'));
      },
    );
  });
}
