import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/app/instant.dart';
import 'package:game_night/app/life.dart';
import 'package:game_night/app/live.dart';
import 'package:game_night/app/services.dart';
import 'package:gn_core/gn_core.dart';
import 'package:gn_domain/gn_domain.dart';

/// How a tournament stopped being there for this player.
enum CupEnd {
  /// None has this code.
  notFound,

  /// It was open, and its organiser deleted it.
  deleted,

  /// The organiser took them out.
  removed,

  /// They left or deleted it themselves.
  left,
}

/// A tournament as its page knows it: still opening, open, one to join, or
/// gone.
@immutable
final class CupView {
  const CupView({this.detail, this.preview, this.failure, this.end});

  final TournamentDetail? detail;

  /// Set for someone who isn't in it.
  final TournamentPreview? preview;

  /// Why it can't be read now. It keeps trying.
  final Failure? failure;
  final CupEnd? end;
}

/// The tournament with a code, live for as long as its page is open.
final cupProvider = NotifierProvider.autoDispose
    .family<CupSession, CupView, String>(CupSession.new);

final class CupSession extends Notifier<CupView> {
  CupSession(this.code);

  /// Its code, or its id: that is all someone who isn't in it knows of a
  /// tournament they saw on a profile.
  final String code;

  static bool isId(String code) => code.contains('-');

  /// Changes come at once. This is for when one gets lost.
  static const every = Duration(seconds: 20);

  /// A draw changes every match, which is one thing to read.
  static const _together = Duration(milliseconds: 150);

  Timer? _next;
  StreamSubscription<void>? _changes;
  int _asked = 0;
  int _shown = 0;

  TournamentsRepository get _cups => ref.read(servicesProvider).tournaments;

  @override
  CupView build() {
    ref
      ..watch(accountProvider.select((account) => account?.id))
      ..onDispose(() {
        _next?.cancel();
        unawaited(_changes?.cancel());
        _changes = null;
      });
    if (ref.watch(isOnlineProvider) && ref.watch(isVisibleProvider)) {
      _next = Timer(Duration.zero, refresh);
      return stateOrNull ?? const CupView();
    }
    return stateOrNull ?? const CupView(failure: NetworkFailure('offline'));
  }

  Future<void> refresh() async {
    _next?.cancel();
    if (state.end != null) return;
    final asked = ++_asked;
    final result = await _read();
    // An older answer never comes after a newer one.
    if (!ref.mounted || state.end != null || asked < _shown) return;
    _shown = asked;
    switch (result) {
      case Err(:final failure):
        state = CupView(
          detail: state.detail,
          preview: state.preview,
          failure: failure,
        );
      case Ok(value: final detail?):
        state = CupView(detail: detail);
        _follow(detail.tournament.id);
      case Ok():
        await _onNotIn();
    }
    if (!ref.mounted || state.end != null) return;
    _askIn(every);
  }

  Future<Result<TournamentDetail?>> _read() async {
    if (!isId(code)) return _cups.byCode(code);
    final card = await _cups.card(code);
    final own = card.valueOrNull?.tournament.code;
    // Those who are in it get the whole page.
    return own == null ? card : _cups.byCode(own);
  }

  void _follow(String id) =>
      _changes ??= _cups.changes(id).listen((_) => _askIn(_together));

  void _askIn(Duration wait) {
    _next?.cancel();
    _next = Timer(wait, refresh);
  }

  /// There is none, or this player isn't in it.
  Future<void> _onNotIn() async {
    final wasIn = state.detail != null;
    if (isId(code)) return _end(CupEnd.notFound);
    final preview = await _cups.preview(code);
    if (!ref.mounted || state.end != null) return;
    switch (preview) {
      case Err(:final failure):
        state = CupView(
          detail: state.detail,
          preview: state.preview,
          failure: failure,
        );
      case Ok(value: null):
        _end(wasIn ? CupEnd.deleted : CupEnd.notFound);
      case Ok(value: final _?) when wasIn:
        _end(CupEnd.removed);
      case Ok(value: final preview?):
        state = CupView(preview: preview);
    }
  }

  void _end(CupEnd end) {
    _next?.cancel();
    state = CupView(detail: state.detail, end: end);
  }

  /// Asks the server for something about this tournament, then reads it again,
  /// so what comes after sees the change.
  Future<Result<T>> ask<T>(
    Future<Result<T>> Function(TournamentsRepository cups, String id) action,
  ) async {
    final id = state.detail?.tournament.id;
    if (id == null) return const Err(NetworkFailure());
    final result = await action(_cups, id);
    if (result.isOk && ref.mounted) await refresh();
    return result;
  }

  /// [ask] for a choice that shows before the server has it.
  Future<bool> choose<T>(
    CupChoice<T> what,
    T value,
    Future<Result<Object?>> Function(TournamentsRepository cups, String id)
    save,
  ) => ref
      .read(instantProvider.notifier)
      .change((code, what), value, () => ask(save));

  Future<Result<void>> join() async {
    final result = await _cups.join(code);
    if (result.isOk && ref.mounted) {
      _readRest();
      await refresh();
    }
    return result;
  }

  /// Leaves, or deletes it as its organiser.
  Future<Result<void>> leave() async {
    final id = state.detail?.tournament.id;
    if (id == null) return const Ok(null);
    final result = await _cups.leave(id);
    if (result.isOk && ref.mounted) {
      _readRest();
      _end(CupEnd.left);
    }
    return result;
  }

  /// The list it is in, and the coins: a fee was paid or came back.
  void _readRest() {
    unawaited(_cups.mine().load());
    unawaited(ref.read(servicesProvider).progress.mine().load());
  }
}

/// What the organiser changes before the draw, for [CupSession.choose].
final class CupChoice<T> {
  const CupChoice._(this._name);

  static const isPublic = CupChoice<bool>._('public');
  static const rules = CupChoice<GameRules>._('rules');
  static const most = CupChoice<int>._('most');
  static const fee = CupChoice<int>._('fee');
  static const startsAt = CupChoice<DateTime?>._('starts at');

  /// Players who are being taken out.
  static const removed = CupChoice<Set<String>>._('removed');

  final String _name;

  @override
  String toString() => _name;
}

/// The tournament with the organiser's newest choices in it, saved or not.
final shownCupProvider = Provider.autoDispose.family<TournamentDetail?, String>(
  (ref, code) {
    final detail = ref.watch(cupProvider(code)).detail;
    if (detail == null) return null;
    T newest<T>(CupChoice<T> what, T saved) =>
        ref.watch(instantProvider.of((code, what), saved));
    final cup = detail.tournament;
    final removed = newest(CupChoice.removed, const <String>{});
    final fee = newest(CupChoice.fee, cup.fee);
    return detail.copyWith(
      tournament: cup.copyWith(
        isPublic: newest(CupChoice.isPublic, cup.isPublic),
        rules: newest(CupChoice.rules, cup.rules),
        maxPlayers: newest(CupChoice.most, cup.maxPlayers),
        startsAt: newest(CupChoice.startsAt, cup.startsAt),
        fee: fee,
        pot: fee == cup.fee ? cup.pot : fee * detail.players.length,
      ),
      players: [
        for (final player in detail.players)
          if (!removed.contains(player.userId)) player,
      ],
    );
  },
);
