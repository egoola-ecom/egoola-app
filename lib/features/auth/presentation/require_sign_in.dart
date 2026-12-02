import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../data/auth_providers.dart';

/// Gate for buyer-only actions (heart, add to cart…). Returns `true` when a
/// buyer is signed in. Otherwise it opens sign-in, remembering the current
/// page so the buyer comes back to it afterwards, and returns `false`.
bool requireSignIn(BuildContext context, WidgetRef ref) {
  if (ref.read(isLoggedInProvider)) return true;
  final from = GoRouterState.of(context).uri.toString();
  context.push(Uri(path: '/profile/sign-in', queryParameters: {'from': from}).toString());
  return false;
}
