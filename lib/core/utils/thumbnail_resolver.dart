/// Picks a usable thumbnail value out of a listing-schema `thumbnail` (or
/// `media.thumbnail`) field. The backend has two shapes in the wild:
///
/// - a plain string — a raw storage key (needs `ApiUrl.resolveUrl`) or
///   occasionally already a full URL.
/// - a structured object, e.g.
///   `{"keys": {"card": null, "tile": null, "small": null},
///     "rawKey": "https://...?X-Amz-Expires=3600&...", "placeholder": null}`
///   — processed size variants (`keys.*`), populated once the backend's
///   image pipeline finishes with the upload, and `rawKey`/`placeholder` as
///   possible stand-ins while that's in flight.
///
/// Passing the structured object straight to `.toString()` (what every
/// caller used to do) produces Dart's `{key: value, ...}` debug text, not a
/// URL — silently breaking the image instead of throwing.
///
/// `rawKey` is deliberately NOT used as a fallback: confirmed in practice
/// (NoSuchKey on the bucket) that the backend's pipeline consumes/removes
/// the raw upload while generating `keys.*`, so by the time a client reads
/// it, it's usually already a dead link — worse than showing nothing, since
/// the UI then renders a broken-image state instead of its normal
/// loading/placeholder one. `placeholder`, if the backend ever populates
/// it with something durable, is used; otherwise this returns null until
/// `keys.*` are ready on a later fetch.
///
/// Separately, the `/marketplace/my-ads` list endpoint has been observed
/// storing an already-presigned URL as the "key" and re-signing it again on
/// read, producing a URL nested inside a URL (e.g.
/// `https://host/bucket/https%3A//host/bucket/ads/..?X-Amz-...?X-Amz-...`).
/// Both embedded signatures are stale by the time this is read and there's
/// no client-side way to construct a valid one — this is a backend bug, not
/// fixable here — so [_looksDoublyPresigned] detects and rejects it rather
/// than handing the UI a URL guaranteed to fail.
String? resolveThumbnailField(dynamic field) {
  if (field == null) return null;
  if (field is String) {
    if (field.isEmpty || _looksDoublyPresigned(field)) return null;
    return field;
  }

  if (field is Map) {
    final keys = field['keys'];
    if (keys is Map) {
      for (final size in ['card', 'tile', 'small']) {
        final value = keys[size]?.toString();
        if (value != null && value.isNotEmpty && !_looksDoublyPresigned(value)) {
          return value;
        }
      }
    }
    final placeholder = field['placeholder']?.toString();
    if (placeholder != null &&
        placeholder.isNotEmpty &&
        !_looksDoublyPresigned(placeholder)) {
      return placeholder;
    }
    return null;
  }

  final asString = field.toString();
  return _looksDoublyPresigned(asString) ? null : asString;
}

/// True when a URL string has more than one `http(s)://` in it once
/// percent-encoding is undone — the signature of a presigned URL having
/// been embedded inside, and re-signed as, another one.
bool _looksDoublyPresigned(String url) {
  String decoded;
  try {
    decoded = Uri.decodeFull(url);
  } catch (_) {
    decoded = url;
  }
  final matches = RegExp(r'https?://', caseSensitive: false).allMatches(decoded);
  return matches.length > 1;
}
