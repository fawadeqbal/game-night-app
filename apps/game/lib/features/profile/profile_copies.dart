import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/app/copies.dart';
import 'package:game_night/app/services.dart';
import 'package:gn_core/gn_core.dart';
import 'package:gn_domain/gn_domain.dart';

/// Any player's profile. There is none for an id nobody has.
final playerProvider = copyProviderFamily<PlayerProfile?, String>(
  (services, id) => services.profile.player(id),
);

/// Their coins and gems, and how rich that makes them.
final playerStandingProvider = copyProviderFamily<PlayerStanding, String>(
  (services, id) => services.profile.standing(id),
);

/// This player's wins against them, and theirs.
final headToHeadProvider = copyProviderFamily<HeadToHead, String>(
  (services, id) => services.profile.headToHead(id),
);

/// Their level, tier, club and medals. Null when they can't be had now.
final playerLookProvider = FutureProvider.autoDispose
    .family<PlayerLook?, String>((ref, id) async {
      final looks = await ref.watch(servicesProvider).profile.looks([id]);
      return looks.valueOrNull?[id];
    });

/// Their games with others, newest first.
final pastGamesProvider = FutureProvider.autoDispose
    .family<Result<List<PastGame>>, String>(
      (ref, id) => ref.watch(servicesProvider).history.ofPlayer(id),
    );
