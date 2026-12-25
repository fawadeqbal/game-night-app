import 'dart:async';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/app/copies.dart';
import 'package:game_night/app/life.dart';
import 'package:game_night/app/live.dart';
import 'package:game_night/app/services.dart';
import 'package:gn_core/gn_core.dart';
import 'package:gn_domain/gn_domain.dart';

/// The player's tickets, the last written first.
final CopyProvider<List<SupportTicket>> ticketsProvider = copyProvider(
  (services) => services.support.tickets(),
);

/// Counts up whenever a ticket may have changed. One line to the server for
/// every screen about tickets, and none while there is no such screen.
final supportNewsProvider = NotifierProvider.autoDispose<SupportNews, int>(
  SupportNews.new,
);

final class SupportNews extends Notifier<int> {
  @override
  int build() {
    ref.watch(accountProvider.select((account) => account?.id));
    if (ref.watch(isOnlineProvider) && ref.watch(isVisibleProvider)) {
      final changes = ref
          .watch(servicesProvider)
          .support
          .changes()
          .listen((_) => state++);
      ref.onDispose(changes.cancel);
    }
    return stateOrNull ?? 0;
  }
}

/// One ticket, live. Null when it isn't there or isn't theirs.
final ticketProvider = NotifierProvider.autoDispose
    .family<TicketNotifier, CopyView<SupportThread?>, int>(TicketNotifier.new);

final class TicketNotifier extends LiveNotifier<SupportThread?> {
  TicketNotifier(this.id);

  final int id;

  Future<void>? _asking;
  bool _isOutdated = false;

  @override
  Object get about => (runtimeType, id);

  /// The changes come by themselves. This is for the ones that got lost, and
  /// tells the server that the player still looks.
  @override
  Duration get every => const Duration(seconds: 25);

  @override
  CopyView<SupportThread?> build() {
    ref.listen(supportNewsProvider, (_, _) => unawaited(refresh()));
    return super.build();
  }

  @override
  Future<Result<SupportThread?>> ask() =>
      ref.read(servicesProvider).support.thread(id);

  /// One question at a time, so that an older answer never comes last. Done
  /// when what is there is as new as this call.
  @override
  Future<void> refresh() {
    _isOutdated = true;
    return _asking ??= _refresh().whenComplete(() => _asking = null);
  }

  Future<void> _refresh() async {
    while (_isOutdated && ref.mounted) {
      _isOutdated = false;
      await super.refresh();
    }
  }
}

/// A picture of a ticket. It never changes, so it is asked for once.
final ticketPictureProvider = FutureProvider.family<Uint8List, String>((
  ref,
  picture,
) async {
  ref.watch(accountProvider.select((account) => account?.id));
  final result = await ref.watch(servicesProvider).support.picture(picture);
  return result.fold((bytes) => bytes, (failure) => throw failure);
}, retry: (_, _) => null);
