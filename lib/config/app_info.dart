/// The app's release identity.
///
/// Profile used to print a hard-coded "v0.4" while `pubspec.yaml` said 1.0.0 —
/// so the APK a tester installed disagreed with the build that produced it.
/// There is no `package_info_plus` dependency (and no reason to add one for a
/// single line of text), so this constant is the one place the UI reads the
/// version from. Bump it with `version:` in `pubspec.yaml`; the CI release tag
/// is derived from pubspec, which is why the two must not drift.
class AppInfo {
  const AppInfo._();

  static const String version = '1.0.0';
}
