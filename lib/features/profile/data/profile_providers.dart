import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/dio_client.dart';
import '../domain/buyer_profile.dart';
import 'profile_repository.dart';

final profileRepositoryProvider = Provider<ProfileRepository>((ref) => ApiProfileRepository(ref.watch(dioProvider)));

/// The buyer's profile, loaded fresh each time the screen opens.
final profileProvider = FutureProvider.autoDispose<BuyerProfile>((ref) => ref.watch(profileRepositoryProvider).fetch());
