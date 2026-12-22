import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/app/cues.dart';
import 'package:game_night/app/feel.dart';
import 'package:game_night/app/life.dart';
import 'package:game_night/app/live.dart';
import 'package:game_night/app/services.dart';
import 'package:game_night/features/friends/calls.dart';
import 'package:game_night/features/nearby/nearby_visit.dart';
import 'package:game_night/features/new_room/new_room.dart';
import 'package:game_night/router/app_router.dart';
import 'package:game_night/router/app_screen.dart';
import 'package:game_night/router/here.dart';
import 'package:game_night/router/navigation.dart';
import 'package:gn_core/gn_core.dart';
import 'package:gn_domain/gn_domain.dart';
import 'package:gn_nearby/gn_nearby.dart';

/// Whether friends can bump their phone against this one. Off until the player
/// wants it, because the phone asks for Bluetooth then.
final bumpOnProvider = NotifierProvider<SwitchNotifier, bool>(
  () => SwitchNotifier('bump', isOnFirst: false),
);

/// Whether the phone lets the app use Bluetooth for it.
final bumpAccessProvider = FutureProvider<NearbyAccess>((ref) async {
  final isVisible = ref.watch(isVisibleProvider);
  final access = await ref.watch(servicesProvider).proximity.access();
  if (isVisible && ref.mounted && access == NearbyAccess.off) {
    // Bluetooth is switched on without leaving the app.
    final again = Timer(const Duration(seconds: 3), ref.invalidateSelf);
    ref.onDispose(again.cancel);
  }
  return access;
});

/// Switches it, and asks the phone when it has to.
Future<void> chooseBump(WidgetRef ref, {required bool isOn}) async {
  ref.read(bumpOnProvider.notifier).choose(isOn: isOn);
  if (!isOn) return;
  await ref.read(servicesProvider).proximity.askAccess();
  ref.invalidate(bumpAccessProvider);
}

/// Whether it looks for other phones now. It rests in a game and wherever
/// nothing may cover the screen, because looking drains the battery.
final _isLookingProvider = Provider<bool>((ref) {
  if (!ref.watch(bumpOnProvider) || !ref.watch(isVisibleProvider)) return false;
  if (ref.watch(bumpAccessProvider).value != NearbyAccess.ready) return false;
  final screen = AppScreen.at(ref.watch(hereProvider));
  return screen == AppScreen.nearby || !Calls.quiet.contains(screen);
});

/// The friends whose phones are held close.
final closePhonesProvider = StreamProvider<List<ClosePhone>>((ref) {
  final me = ref.watch(accountProvider);
  if (me == null || !ref.watch(_isLookingProvider)) return Stream.value([]);
  return ref
      .watch(servicesProvider)
      .proximity
      .around(CloseCard(userId: me.id, name: me.name))
      .map(
        (found) => [
          for (final phone in found.valueOrNull ?? const <ClosePhone>[])
            // The same player on another phone.
            if (phone.card.userId != me.id) phone,
        ],
      );
});

/// How far two players are.
enum BumpStep {
  /// They see each other, and may choose a game.
  choosing,

  /// This player said Play and waits for the friend.
  waiting,

  /// Both did. The table is on its way.
  opening,

  /// The friend said "Not now".
  refused,

  /// The friend's phone didn't answer.
  lost;

  bool get isOver => this == refused || this == lost;
}

/// A friend's phone met this one.
@immutable
final class BumpMeeting {
  const BumpMeeting(this.phone, {this.step = BumpStep.choosing, this.wanted});

  final ClosePhone phone;
  final BumpStep step;

  /// The game the friend asks for.
  final GameKind? wanted;

  CloseCard get friend => phone.card;
}

/// The meeting that is going on, or null.
final bumpProvider = NotifierProvider<BumpNotifier, BumpMeeting?>(
  BumpNotifier.new,
);

final class BumpNotifier extends Notifier<BumpMeeting?> {
  /// For the friend's phone to open the table and to find it.
  static const _patience = Duration(seconds: 25);
  static const _tries = 3;

  BumpDeal? _deal;
  Timer? _givingUp;
  String _tableName = '';

  Services get _services => ref.read(servicesProvider);

  @override
  BumpMeeting? build() {
    final finder = ref.watch(servicesProvider).proximity;
    final bumps = finder.bumps.listen(meet);
    final notes = finder.notes.listen((said) => _hear(said.$1, said.$2));
    ref
      // Another player has nothing to do with it.
      ..watch(accountProvider.select((account) => account?.id))
      ..listen(closePhonesProvider, (_, phones) => _follow(phones.value ?? []))
      ..onDispose(() {
        _givingUp?.cancel();
        unawaited(bumps.cancel());
        unawaited(notes.cancel());
      });
    _givingUp?.cancel();
    _deal = null;
    return null;
  }

  bool _isWith(ClosePhone phone) => state?.phone.code == phone.code;

  /// The phones touched, or the player tapped the friend.
  void meet(ClosePhone phone) {
    if (phone.card.userId == ref.read(accountProvider)?.id) return;
    if (state?.step case BumpStep.waiting || BumpStep.opening) return;
    if (_isWith(phone) && state?.step == BumpStep.choosing) return;
    _begin(phone);
  }

  void _begin(ClosePhone phone, {GameKind? wanted}) {
    _givingUp?.cancel();
    _deal = BumpDeal(
      // The same on both phones, without asking.
      isHost: ref.read(accountProvider)!.id.compareTo(phone.card.userId) < 0,
    );
    ref.read(cueProvider)(Cue.asked);
    state = BumpMeeting(phone, wanted: wanted);
  }

  /// Asks the friend for [game], or agrees to it. A table opened here is
  /// called [tableName].
  Future<void> play(GameKind game, {required String tableName}) async {
    final (deal, meeting) = (_deal, state);
    if (deal == null || meeting == null) return;
    _tableName = tableName;
    ref.read(newRoomProvider.notifier).choose(game);
    final offer = deal.want(game, isOnline: ref.read(isOnlineProvider));
    _go(BumpStep.waiting);
    final hasArrived = await _tell(meeting.phone, offer.write());
    if (!ref.mounted || _deal != deal || !_isWith(meeting.phone)) return;
    if (!hasArrived) return _go(BumpStep.lost);
    _agree();
  }

  /// "Not now", or the sheet was put away.
  void close() {
    final meeting = state;
    if (meeting == null) return;
    if (!meeting.step.isOver) {
      unawaited(_tell(meeting.phone, const {'no': true}));
    }
    _end();
  }

  void _end() {
    _givingUp?.cancel();
    _deal = null;
    state = null;
  }

  void _go(BumpStep step) {
    if (step.isOver) {
      _givingUp?.cancel();
      _deal = null;
    }
    final meeting = state!;
    state = BumpMeeting(meeting.phone, step: step, wanted: _deal?.theirs?.game);
  }

  Future<bool> _tell(ClosePhone phone, NearbyNote note) async {
    for (var tries = 0; tries < _tries; tries++) {
      if (await _services.proximity.tell(phone, note)) return true;
    }
    return false;
  }

  void _hear(ClosePhone phone, NearbyNote note) {
    if (BumpOffer.read(note) case final offer?) return _onOffer(phone, offer);
    if (!_isWith(phone) || state!.step.isOver) return;
    switch (note) {
      case {'no': true}:
        _go(BumpStep.refused);
      case {'failed': true}:
        _go(BumpStep.lost);
      case {'room': final String code}
          when _isCode(code) && _deal?.agreed != null:
        _arrive(AppScreen.join.location(code));
      case {'table': final String id, 'code': final String code}
          when _isCode(code) && _deal?.agreed != null:
        unawaited(_sitDown(_deal!, id, code));
    }
  }

  void _onOffer(ClosePhone phone, BumpOffer offer) {
    if (!_isWith(phone) || state!.step.isOver) {
      if (state?.step case BumpStep.waiting || BumpStep.opening) {
        // Busy with someone else.
        unawaited(_tell(phone, const {'no': true}));
        return;
      }
      _begin(phone, wanted: offer.game);
    }
    final deal = _deal!..hear(offer);
    if (state!.step == BumpStep.opening) return;
    _go(deal.mine == null ? BumpStep.choosing : BumpStep.waiting);
    _agree();
  }

  void _agree() {
    final deal = _deal!;
    final game = deal.agreed;
    if (game == null || state!.step == BumpStep.opening) return;
    ref.read(cueProvider)(Cue.great);
    _go(BumpStep.opening);
    _givingUp?.cancel();
    _givingUp = Timer(_patience, () => _go(BumpStep.lost));
    if (deal.isHost) unawaited(_open(deal, game));
  }

  /// In the online room when both have the internet, or at a table nearby.
  Future<void> _open(BumpDeal deal, GameKind game) async {
    final phone = state!.phone;
    final rules = ref.read(newRoomProvider).rulesOf(game);
    if (deal.areBothOnline) {
      final made = await _services.rooms.create(rules, name: _tableName);
      if (!ref.mounted || _deal != deal) return;
      if (made case Ok(value: final code)) {
        await _tell(phone, {'room': code});
        return _arriveIf(deal, AppScreen.room.location(code));
      }
    }
    final visits = ref.read(nearbyVisitProvider.notifier);
    final opened = await visits.open(rules, name: _tableName);
    if (!ref.mounted || _deal != deal) return;
    if (opened case Ok(value: final code)) {
      final seat = ref.read(nearbyVisitProvider)!.seat as NearbyHost;
      await _tell(phone, {'table': seat.table.id, 'code': code});
      return _arriveIf(deal, AppScreen.room.location(code));
    }
    await _tell(phone, const {'failed': true});
    if (ref.mounted && _deal == deal) _go(BumpStep.lost);
  }

  /// Nothing but a code comes into an address.
  static bool _isCode(String text) =>
      RegExp(r'^[A-Za-z0-9]{4,12}$').hasMatch(text);

  Future<void> _sitDown(BumpDeal deal, String id, String code) async {
    final table = await _find(id);
    if (!ref.mounted || _deal != deal) return;
    final sat = table == null
        ? null
        : await ref.read(nearbyVisitProvider.notifier).join(table, code);
    if (!ref.mounted || _deal != deal) return;
    if (sat case Ok(value: null)) {
      return _arrive(AppScreen.room.location(code));
    }
    _go(BumpStep.lost);
  }

  Future<NearbyTable?> _find(String id) async {
    try {
      return await _services.nearby
          .find()
          .map(
            (found) => (found.valueOrNull ?? const <NearbyTable>[])
                .where((table) => table.id == id)
                .firstOrNull,
          )
          .firstWhere((table) => table != null)
          .timeout(_patience);
    } on Object {
      return null;
    }
  }

  void _arriveIf(BumpDeal deal, String location) {
    if (ref.mounted && _deal == deal) _arrive(location);
  }

  void _arrive(String location) {
    _end();
    AppNavigation(ref.read(routerProvider)).open(location);
  }

  /// The friend took their phone away before anything was agreed.
  void _follow(List<ClosePhone> phones) {
    final meeting = state;
    if (meeting == null || meeting.step != BumpStep.choosing) return;
    if (!phones.any(_isWith)) _end();
  }
}
