/// Cache key for a network image that stays the same across re-signed URLs.
///
/// Storage returns presigned URLs (`...?X-Amz-Signature=...&X-Amz-Expires=…`)
/// whose query changes on every API fetch even though the file is the same.
/// Keyed by the full URL, CachedNetworkImage treats each fetch as a new image
/// and downloads it again (e.g. every time the My Ads tab is reopened).
/// Dropping the signature query keeps one cache entry per file.
String imageCacheKey(String url) {
  final q = url.indexOf('?');
  if (q == -1 || !url.contains('X-Amz-', q)) return url;
  return url.substring(0, q);
}
