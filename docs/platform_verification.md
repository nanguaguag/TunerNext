# Platform verification ledger

Updated 2026-12-01. A Dart test run verifies Dart logic and widget behavior; it does not exercise device permissions, audio routes, native decoders, or OS share sheets.

| Platform | Evidence in this workspace | Still required before a production release |
| --- | --- | --- |
| Android | `:app:compileDebugKotlin` passed; `:app:signingReport` shows `release` has no signing config when credentials are absent. | Signed APK/AAB build with release keystore; real device microphone, route change, file opening, decoding and sharing checks. |
| iOS | `flutter build ios --release --no-codesign` passed after setting deployment target to iOS 14. | Apple signing credentials, signed install and real device audio, permissions, decoding and sharing checks. |
| macOS | Native Swift source parses and CI has a release build job. | Release app launch, audio route, decoder and share sheet checks on a clean host. |
| Windows | CI has a release build job. | Release bundle launch, decoder dependency and file sharing checks on a clean host. |
| Linux | CI has a release build job. | Release bundle launch, decoder dependency and file sharing checks on a clean host. |

The release workflow requires `ANDROID_KEYSTORE_BASE64`, `ANDROID_STORE_PASSWORD`, `ANDROID_KEY_ALIAS`, and `ANDROID_KEY_PASSWORD` secrets before publishing Android artifacts. The CI iOS job checks compilation without signing and does not produce an installable release. Record device model, OS version, audio input, format/container and observed result for each manual native test before marking it verified.
