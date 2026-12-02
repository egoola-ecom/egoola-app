import 'dart:math';

/// Stand-in for the SMS/email OTP gateway used by Forgot Password. The
/// backend has no password-reset endpoint yet, so this stays a local demo.
class MockVerificationService {
  final _random = Random();
  final Map<String, String> _pendingCodes = {};

  /// Generates a 6-digit code for [identifier] and returns it so the screen
  /// can show it — nothing is actually sent.
  String sendCode(String identifier) {
    final code = (100000 + _random.nextInt(900000)).toString();
    _pendingCodes[identifier] = code;
    return code;
  }

  bool check(String identifier, String code) => _pendingCodes[identifier] == code;

  void clear(String identifier) => _pendingCodes.remove(identifier);
}
