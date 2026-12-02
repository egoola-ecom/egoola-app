import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app.dart';
import 'features/auth/data/auth_providers.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Riverpod 3 retries a failed provider on its own, up to ten times with a
  // growing delay, and shows "loading" meanwhile. A 404 or a 400 will not
  // change on retry, so a missing job or order would spin for about a minute
  // before saying so. Fail at once instead; every error state has a retry button.
  final container = ProviderContainer(retry: (retryCount, error) => null);
  // Restore a saved session before the first frame so a returning buyer
  // never flashes the signed-out UI.
  await container.read(authProvider.notifier).restore();
  runApp(UncontrolledProviderScope(container: container, child: const EgoolaApp()));
}
