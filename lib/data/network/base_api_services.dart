/// Abstract definition of all API service methods.

abstract class BaseApiService {
  /// GET, no authentication.
  Future<dynamic> getApi(String url, {Map<String, String>? headers});

  /// GET, with Bearer [token] authorization.
  Future<dynamic> getApiAuthorized(String url, String token);

  /// GET, with optional Bearer [token]. If token is empty, falls back to no-auth.
  Future<dynamic> getApiOptionalAuth(String url, String? token);

  /// POST, no authentication. [data] is sent as a form-encoded body.
  Future<dynamic> postApi(
    String url,
    dynamic data, {
    Map<String, String>? headers,
  });
  Future<dynamic> putApi(
    String url,
    dynamic data, {
    Map<String, String>? headers,
  });

  /// POST, no authentication. [body] is JSON-encoded automatically.
  Future<dynamic> postApiWithBody(String url, Map<String, dynamic> body);

  /// POST, with Bearer [token] authorization.
  /// Optional [data] is JSON-encoded.
  Future<dynamic> postApiAuthorized(
    String url,
    String token, {
    Map<String, dynamic>? data,
  });

  /// POST, with Bearer [token] authorization. [body] is JSON-encoded.
  Future<dynamic> postApiAuthorizedWithBody(
    String url,
    String token,
    Map<String, dynamic> body,
  );

  /// PATCH, with Bearer [token] authorization. [body] is JSON-encoded.
  Future<dynamic> patchApiAuthorizedWithBody(
    String url,
    String token,
    Map<String, dynamic> body,
  );

  Future<dynamic> patchApiAuthorized(
    String url,
    String token,
  );

  /// DELETE, with Bearer [token] authorization.
  Future<dynamic> deleteApiAuthorized(String url, String token);

  /// PUT, with Bearer [token] authorization. [body] is JSON-encoded.
  Future<dynamic> putApiAuthorizedWithBody(
    String url,
    String token,
    Map<String, dynamic> body,
  );
}
