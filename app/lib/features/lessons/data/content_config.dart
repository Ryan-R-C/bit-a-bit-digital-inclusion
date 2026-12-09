/// Origin of the published content. It is configuration, never fixed in
/// the code: until the backend exists (etapa 13), set it at build time with
/// `--dart-define=CONTENT_BASE_URL=<origin>`. Without it, the app works
/// with what is already downloaded and offers no download.
const contentBaseUrlDefine = String.fromEnvironment('CONTENT_BASE_URL');

/// The content origin from [value], or null when it is not configured or
/// is not an absolute http(s) address.
Uri? contentBaseUri([String value = contentBaseUrlDefine]) {
  final uri = Uri.tryParse(value.trim());
  if (uri == null || !uri.hasAuthority) return null;
  return uri.isScheme('https') || uri.isScheme('http') ? uri : null;
}
