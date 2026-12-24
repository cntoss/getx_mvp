/// The one place that knows how your backend wraps its responses.
///
/// The default understands `{"data": ..., "message": "..."}` and Laravel-style
/// `{"errors": {"field": ["message"]}}`, and falls back to the raw body.
/// Change these two methods to match your API; nothing else needs to know.
class ApiEnvelope {
  const ApiEnvelope._();

  /// Returns the payload of a successful response.
  static dynamic unwrap(dynamic body) {
    if (body is Map<String, dynamic> && body.containsKey('data')) {
      return body['data'];
    }
    return body;
  }

  /// Returns the message of an error response, or null if there is none.
  static String? errorMessage(dynamic body) {
    if (body is! Map<String, dynamic>) return null;
    final message = body['message'] ?? body['error'];
    if (message is String && message.isNotEmpty) return message;
    final errors = body['errors'];
    if (errors is Map && errors.isNotEmpty) {
      final first = errors.values.first;
      if (first is List && first.isNotEmpty) return first.first.toString();
      return first.toString();
    }
    return null;
  }
}
