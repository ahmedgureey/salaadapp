/// Which religious content the app may show (CI-06).
///
/// * [ContentChannel.release]: the bundled `assets/app_content/` files, which
///   contain approved records only. This is what every normal build uses.
/// * [ContentChannel.preview]: unapproved AI-assisted drafts for development
///   review. Compiled in only with
///   `--dart-define=BAROSALAADA_CONTENT_PREVIEW=true`; every screen then shows
///   a "not approved" banner.
enum ContentChannel { release, preview }

/// Compile-time switch. Because it is `const`, the preview data is
/// unreachable (and tree-shaken) when the define is absent.
const bool kContentPreview = bool.fromEnvironment(
  'BAROSALAADA_CONTENT_PREVIEW',
);
