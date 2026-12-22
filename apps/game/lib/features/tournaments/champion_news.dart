import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/app/feel.dart';
import 'package:game_night/app/services.dart';
import 'package:game_night/app/waiting.dart';
import 'package:game_night/features/tournaments/champion_moment.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_domain/gn_domain.dart';

/// Finds what a player won in a tournament. Each win is shown once on a phone,
/// whichever screen finds it.
final championNewsProvider = Provider<ChampionNews>(ChampionNews.new);

final class ChampionNews {
  ChampionNews(this._ref);

  final Ref _ref;
  bool _isAsking = false;

  static const _seen = 'champion_moments';

  /// More than anyone wins before the first is long over.
  static const _most = 40;

  Set<String> get _known =>
      (_ref.read(settingsProvider)[_seen] ?? '').split(' ').toSet();

  /// What the tournament with [code] brought, or without one any that still
  /// has prizes waiting. Null when there is nothing new.
  Future<CupPrize?> find([String? code]) async {
    final me = _ref.read(accountProvider)?.id;
    if (me == null || _isAsking || _known.contains('$code:$me')) return null;
    _isAsking = true;
    try {
      final services = _ref.read(servicesProvider);
      // Without it the prizes aren't known, and it would be shown half.
      final stash = (await services.rewards.stash().load()).valueOrNull;
      if (stash == null) return null;
      final waiting = stash.waiting;
      final about =
          code ??
          waiting
              .map(CupPrize.codeOf)
              .nonNulls
              .where((code) => !_known.contains('$code:$me'))
              .firstOrNull;
      if (about == null) return null;
      final cup = (await services.tournaments.byCode(about)).valueOrNull;
      if (cup == null || _ref.read(accountProvider)?.id != me) return null;
      return CupPrize.of(
        cup,
        userId: me,
        waiting: waiting,
        now: services.clock.now(),
      );
    } finally {
      _isAsking = false;
    }
  }

  /// From now on [find] leaves it out.
  void seen(CupPrize prize) {
    final me = _ref.read(accountProvider)?.id;
    final known = [
      ..._known.where((code) => code.isNotEmpty),
      '${prize.cup.tournament.code}:$me',
    ];
    final old = known.length > _most ? known.length - _most : 0;
    _ref.read(settingsProvider.notifier).set(_seen, known.skip(old).join(' '));
  }
}

/// Celebrates over [child] what this player won: in the finished tournament
/// with [code], or, without one, in any that ended while the app was closed.
class ChampionGate extends ConsumerStatefulWidget {
  const ChampionGate({
    required this.child,
    this.code,
    this.isOver = true,
    super.key,
  });

  final String? code;

  /// Whether the tournament has its champion yet.
  final bool isOver;
  final Widget child;

  @override
  ConsumerState<ChampionGate> createState() => _ChampionGateState();
}

class _ChampionGateState extends ConsumerState<ChampionGate> {
  /// How many prizes waited when it last looked. It looks again when that
  /// changes.
  int? _looked;

  @override
  void initState() {
    super.initState();
    ref.listenManual(_waiting, (_, _) => _look());
  }

  static final _waiting = waitingCountsProvider.select(
    (counts) => counts.value?.stash ?? 0,
  );

  /// Also when a screen over this one closes.
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (ModalRoute.isCurrentOf(context) ?? true) _look();
  }

  @override
  void didUpdateWidget(ChampionGate old) {
    super.didUpdateWidget(old);
    if (widget.isOver != old.isOver) _look();
  }

  void _look() => unawaited(Future.microtask(_show));

  Future<void> _show() async {
    if (!mounted || !widget.isOver) return;
    if (!(ModalRoute.of(context)?.isCurrent ?? true)) return;
    final waiting = ref.read(_waiting);
    if (_looked == waiting || (widget.code == null && waiting == 0)) return;
    _looked = waiting;
    final prize = await ref.read(championNewsProvider).find(widget.code);
    if (prize == null || !mounted) return;
    ref.read(buzzProvider)(BuzzKind.heavy);
    await showCelebration<void>(context, builder: (_) => ChampionMoment(prize));
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
