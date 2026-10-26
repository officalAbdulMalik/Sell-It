/// socket_io_client delivers JSON objects as `Map<dynamic, dynamic>`, so an
/// `is Map<String, dynamic>` check on a socket payload is always false.
/// Converts any map payload to `Map<String, dynamic>`, or returns null.
Map<String, dynamic>? socketPayloadAsMap(dynamic data) {
  if (data is Map<String, dynamic>) return data;
  if (data is Map) return Map<String, dynamic>.from(data);
  return null;
}
