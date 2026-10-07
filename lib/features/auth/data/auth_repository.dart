import '../domain/app_user.dart';
import '../domain/contact_info.dart';

/// Contract for the buyer's mock account state: the signed-in [AppUser] (or
/// `null` for a guest) plus every mutation production spreads across
/// `/verify`, `/register`, `/login`, the two password-reset screens,
/// `/password/change`, `user.profile.store`, and `became-a-seller-register`.
/// Bundled into one repository because, unlike Orders/Cart/Chat, there's
/// only ever one record (the current session's user) for all of it to act on.
abstract class AuthRepository {
  AppUser? get currentUser;

  /// Generates and "sends" a 6-digit code for [identifier] (a phone number
  /// or an email address), returning it so the calling screen can surface it
  /// — there's no real SMS/email gateway in this mock build. Used by both
  /// sign-up verification and forgot-password.
  String sendVerificationCode(String identifier);

  bool checkVerificationCode(String identifier, String code);

  /// Creates the account and signs it in immediately — production
  /// auto-verifies and auto-logs-in a new user too, with no separate
  /// "confirm your email" step.
  AppUser register({
    required String identifier,
    required String fullName,
    required String mobileNumber,
    required String district,
    required String thana,
    required String address,
    required String password,
  });

  /// Returns the matched account, or `null` if [identifier]/[password]
  /// don't match any registered user.
  AppUser? login(String identifier, String password);

  void logout();

  void resetPassword(String identifier, String newPassword);

  /// Returns `false` without changing anything if [oldPassword] doesn't
  /// match the signed-in user's current password.
  bool changePassword(String oldPassword, String newPassword);

  void updateContactInfo(ContactInfo contact);
}
