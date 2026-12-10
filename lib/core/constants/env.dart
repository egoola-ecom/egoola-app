/// Environment configuration for the buyer app.
///
/// Override at build/run time, e.g.:
///   flutter run --dart-define=API_BASE_URL=https://api.egoola.com/api/v1
class Env {
  Env._();

  static const String apiBaseUrl = String.fromEnvironment('API_BASE_URL', defaultValue: 'http://localhost:8000/api/v1');

  /// Egoola Buyer Web's public origin — used to build a shareable link to a
  /// listing/gig (the web app, not this API). Override at build time, e.g.
  ///   flutter run --dart-define=BUYER_WEB_BASE_URL=https://egoola.com
  static const String buyerWebBaseUrl = String.fromEnvironment('BUYER_WEB_BASE_URL', defaultValue: 'https://egoola.com');

  /// egoola-chat-service (NestJS + socket.io + MongoDB) — a separate service
  /// from egoola-server, not /api/v1 scoped. Same JWT access token reused.
  static const String chatApiBaseUrl = String.fromEnvironment('CHAT_API_BASE_URL', defaultValue: 'http://localhost:3100');

  /// Server origin (scheme + host + port), used to absolutize relative
  /// media paths such as `/media/categories/x.png`.
  static String get mediaOrigin => Uri.parse(apiBaseUrl).origin;

  /// Turns a server-relative path into an absolute URL; `null` stays `null`.
  static String? absoluteMediaUrl(String? path) {
    if (path == null || path.isEmpty) return null;
    if (path.startsWith('http://') || path.startsWith('https://')) return path;
    return '$mediaOrigin${path.startsWith('/') ? '' : '/'}$path';
  }
}
