# Platform verification ledger

The Android metronome entry was updated on 2026-12-24. The other platform entries retain their 2026-12-01 scope. Device checks are recorded separately from Dart and widget tests.

## Android metronome on `main` (`5569f2f`)

The [device test suite](../integration_test/metronome_test.dart) passed all six cases on both an API 34 emulator and an Android 13 phone (23078RKD5C, API 33). This suite uses simulated microphone input. Four additional checks ran only in a separate debug package. They covered 48 kHz Bluetooth A2DP background playback and media controls, 44.1 kHz microphone recovery, a second queue measurement and Chinese UI interaction.

The [device report](metronome_device_verification.md) separates AudioTrack queue depth from acoustic latency and lists outstanding hardware checks. The [migration record](metronome_migration.md) covers emulator results and UI differences. The metronome was added after the `v1.0.1` tag and is enabled only on Android.

## Platform release checks

| Platform | Evidence in this workspace | Still required before a production release |
| --- | --- | --- |
| Android | `:app:compileDebugKotlin` passed. `:app:signingReport` showed no release signing config without credentials. The metronome debug build passed the device checks above. | Verify signed APK/AAB builds, microphone and audio routes in the release build, wired and Bluetooth disconnects, real calls, secure lock screen, file opening, decoding and sharing. |
| iOS | `flutter build ios --release --no-codesign` passed after setting deployment target to iOS 14. | Apple signing credentials, signed install and real device audio, permissions, decoding and sharing checks. |
| macOS | Native Swift source parses and CI has a release build job. | Release app launch, audio route, decoder and share sheet checks on a clean host. |
| Windows | CI has a release build job. | Release bundle launch, decoder dependency and file sharing checks on a clean host. |
| Linux | CI has a release build job. | Release bundle launch, decoder dependency and file sharing checks on a clean host. |

The release workflow requires `ANDROID_KEYSTORE_BASE64`, `ANDROID_STORE_PASSWORD`, `ANDROID_KEY_ALIAS`, and `ANDROID_KEY_PASSWORD` secrets before publishing Android artifacts. The CI iOS job checks compilation without signing and does not produce an installable release. Record device model, OS version, audio input, format/container and observed result for each manual native test before marking it verified.
