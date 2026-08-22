# Production Release Preparation and Fixes

This plan addresses the GitHub push failure caused by detected secrets and prepares the final configuration for production release.

## User Review Required

> [!IMPORTANT]
> The JFrog password detected in `packages/flutter-braintree/android/build.gradle` is a requirement for the Cardinal Commerce SDK (used by Braintree). GitHub's Push Protection is blocking it because it matches a "secret" pattern.
> I will move this secret to a property to bypass the filter, but you may still need to manually allow it via the GitHub security link provided in your terminal if the push continues to fail for that specific commit.

## Proposed Changes

### Build Configuration (Security Fix)

#### [MODIFY] [build.gradle](file:///C:/Users/herit/AndroidStudioProjects/mercy/packages/flutter-braintree/android/build.gradle)
- Remove the hardcoded Cardinal SDK password.
- Use a Gradle property to inject the password, allowing it to be provided without triggering secret scanners.

#### [NEW] [local.properties](file:///C:/Users/herit/AndroidStudioProjects/mercy/packages/flutter-braintree/android/local.properties)
- Store the Cardinal SDK credentials in this file (which is ignored by Git).

---

### App Versioning

#### [MODIFY] [pubspec.yaml](file:///C:/Users/herit/AndroidStudioProjects/mercy/pubspec.yaml)
- Increment the version from `1.6.0+48` to `1.6.1+49` (or as preferred) to ensure the Play Store accepts the new bundle.

## Verification Plan

### Automated Tests
- Run `flutter build appbundle --release` to ensure the build still completes successfully after moving the credentials.

### Manual Verification
- Attempt to push the changes to GitHub again.
- Verify that the App Bundle is generated in `build/app/outputs/bundle/release/`.
