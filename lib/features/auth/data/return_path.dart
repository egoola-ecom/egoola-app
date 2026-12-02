/// Where to go after signing in: the `from` path the guard attached, or the
/// profile tab. Only same-app paths are accepted, so a crafted link can't
/// bounce the buyer to another site.
String returnPathAfterAuth(String? from) {
  if (from == null || !from.startsWith('/') || from.startsWith('//')) return '/profile';
  if (from.startsWith('/profile/sign-in') || from.startsWith('/profile/sign-up')) return '/profile';
  return from;
}
