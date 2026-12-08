# Flutter Android and iOS Package Identifier Change Plan

## Objective

Change the Android and iOS package/application identifiers to
`au.com.taskoraservices.mobile` without changing the Flutter/Dart package name
or runtime behavior.

Before implementation, confirm these values:

| Purpose | Current value | New value |
| --- | --- | --- |
| Dart package/project name | `service_marketplace_au_frontend` | Keep unchanged |
| Android application ID and namespace | `com.example.service_marketplace_au_frontend` | `au.com.taskoraservices.mobile` |
| iOS bundle identifier | `com.example.serviceMarketplaceAuFrontend` | `au.com.taskoraservices.mobile` |
| macOS bundle identifier | `com.example.serviceMarketplaceAuFrontend` | No change |
| Linux application ID | `com.example.service_marketplace_au_frontend` | No change |
| User-facing app name | `service_marketplace_au_frontend` / `Service Marketplace Au Frontend` | No change |

Use `au.com.taskoraservices.mobile` exactly for Android and iOS. The Dart
package name remains `service_marketplace_au_frontend`; do not rename the
`pubspec.yaml` package or unrelated desktop/web identifiers.

## Implementation steps

1. **Confirm the mobile identifier decision**
   - Use `au.com.taskoraservices.mobile` for both Android and iOS.
   - Confirm whether the old mobile IDs are already released; changing them can
     make app stores treat the result as a new application.
   - Keep the display name unchanged unless a separate product-name change is
     requested.

2. **Preserve Flutter/Dart metadata**
   - Do not change `name:` in [`pubspec.yaml`](../pubspec.yaml); retain
     `service_marketplace_au_frontend`.
   - Do not rename Dart imports, project documentation, or desktop/web names
     solely as part of this mobile identifier change.

3. **Update Android**
   - Change `namespace` and `applicationId` in
     [`android/app/build.gradle.kts`](../android/app/build.gradle.kts) to
     `au.com.taskoraservices.mobile`.
   - Move `MainActivity.kt` from
     `android/app/src/main/kotlin/com/example/service_marketplace_au_frontend/`
     to `android/app/src/main/kotlin/au/com/taskoraservices/mobile/`.
   - Update the `package` declaration in `MainActivity.kt` to
     `au.com.taskoraservices.mobile`.
   - Leave the Android application label unchanged unless separately requested.
   - Update any debug/profile manifests, signing, deep-link, Firebase, or OAuth
     configuration that references the Android application ID.

4. **Update iOS**
   - Change `PRODUCT_BUNDLE_IDENTIFIER` for Runner, Debug, Profile, Release,
     and RunnerTests in
     [`ios/Runner.xcodeproj/project.pbxproj`](../ios/Runner.xcodeproj/project.pbxproj)
     to `au.com.taskoraservices.mobile`; use a suitable test-target suffix
     such as `.RunnerTests` where required by Xcode.
   - Leave the display name in [`ios/Runner/Info.plist`](../ios/Runner/Info.plist)
     unchanged.
   - Review entitlements, URL schemes, associated domains, provisioning
     profiles, Apple Developer App ID, and service configuration files.
   - Regenerate or refresh CocoaPods integration only if the identifier change
     requires it; avoid committing generated local artifacts.

5. **Leave other platforms unchanged**
   - Do not change macOS, Linux, Windows, or web identifiers in this task.
   - Review generated Flutter files only for accidental changes and revert
     unrelated identifier updates.

6. **Review mobile integrations and release configuration**
   - Search Firebase files, deep links, notification configuration, OAuth
     redirect settings, signing configuration, and CI/CD workflows for the old
     Android or iOS IDs.
   - Update external provider registrations and signing/provisioning secrets
     outside the repository through their respective consoles.
   - Confirm upgrade/migration behavior for any persisted data or integrations
     keyed by the old mobile identifier.

## Validation checklist

- Run `flutter pub get` without changing the Dart package name.
- Run `dart analyze` (or the repository's standard Flutter analyze command).
- Run the existing test suite with `flutter test`.
- Build Android and iOS with `flutter build apk` and
  `flutter build ios --no-codesign` where the required SDKs are available.
- Verify the Android artifact uses `au.com.taskoraservices.mobile` as its
  application ID/namespace and the iOS artifact uses it as its bundle ID.
- Launch the app on Android and iOS and verify existing behavior is unchanged.
- Re-run a repository-wide search for the old Android/iOS IDs and review every
  remaining match; retain only intentional migration notes or historical
  references.
- Inspect `git diff` for accidental changes to generated files, signing data,
  dependencies, the Dart package name, or unrelated platform code.

## Completion criteria

The change is complete when Android and iOS use
`au.com.taskoraservices.mobile`, the Dart package remains
`service_marketplace_au_frontend`, mobile builds and tests pass, integrations
are updated, and no unintended old Android/iOS identifier remains.
