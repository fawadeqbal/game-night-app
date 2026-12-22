import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/app/feel.dart';
import 'package:game_night/app/player_avatar.dart';
import 'package:game_night/features/play/double_six/double_six_game.dart';
import 'package:game_night/features/play/double_six/double_six_words.dart';
import 'package:game_night/features/play/play_game.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_domain/gn_domain.dart';
import 'package:gn_game_engines/gn_game_engines.dart';

/// The dice table: whose turn it is, the dice, what they came to and what it
/// takes to win.
class DoubleSixBoard extends ConsumerStatefulWidget {
  const DoubleSixBoard(this.table, {super.key});

  final PlayTable table;

  @override
  ConsumerState<DoubleSixBoard> createState() => _DoubleSixBoardState();
}

class _DoubleSixBoardState extends ConsumerState<DoubleSixBoard> {
  /// The dice lie like this before anyone has rolled.
  static const _atRest = [5, 3];

  /// The newest roll whose dice have landed.
  late RoomEvent? _landed = _table.view.isShowing ? null : _table.view.last;
  Timer? _landing;

  /// Only a roll that lands while the player looks jumps out.
  int? _popped;
  int _turns = 0;
  (int?, int) _turn = (null, 0);

  PlayTable get _table => widget.table;

  @override
  void initState() {
    super.initState();
    final state = DoubleSixGame.stateOf(_table);
    _turn = (state.turn, state.superOver);
    final isNew =
        state.chain.isEmpty && state.seats.every((s) => s.results.isEmpty);
    if (isNew) _turns = 1;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_landed == null && _landing == null && _table.view.isShowing) _land();
  }

  @override
  void didUpdateWidget(DoubleSixBoard old) {
    super.didUpdateWidget(old);
    final view = _table.view;
    if (view.last?.id != old.table.view.last?.id) {
      view.isShowing ? _land() : _landed = view.last;
    }
    final state = DoubleSixGame.stateOf(_table);
    final turn = (state.turn, state.superOver);
    if (turn != _turn && state.turn != null) _turns++;
    _turn = turn;
  }

  /// The dice are on their way down to what was rolled.
  void _land() {
    _landing?.cancel();
    final roll = _table.view.last!;
    _landing = Timer(
      Motion.of(context).isReduced ? Duration.zero : DoubleSixGame.landing,
      () {
        setState(() {
          _landed = roll;
          _popped = roll.id;
        });
        _feel(roll);
      },
    );
  }

  void _feel(RoomEvent roll) {
    final buzz = ref.read(buzzProvider);
    switch (DoubleSixRoll.fromMap(roll.data).outcome) {
      case DiceOutcome.again:
        buzz(BuzzKind.medium);
      case DiceOutcome.cancel:
        buzz(BuzzKind.heavy);
      case DiceOutcome.result when roll.userId == _table.userId:
        buzz(BuzzKind.light);
      default:
    }
  }

  @override
  void dispose() {
    _landing?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final words = AppLocalizations.of(context);
    final state = DoubleSixGame.stateOf(_table);
    final view = _table.view;
    final landed = _landed;
    final roll = landed == null ? null : DoubleSixRoll.fromMap(landed.data);
    final faces = view.last == null
        ? null
        : DoubleSixRoll.fromMap(view.last!.data).dice;
    final hasJustLanded = landed != null && landed.id == _popped;
    final chase = state.chase;
    return Column(
      spacing: Space.x8,
      children: [
        Expanded(
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned.fill(
                child: FeltReaction(
                  id: _popped,
                  mood: switch (roll?.outcome) {
                    _ when !hasJustLanded => FeltMood.calm,
                    DiceOutcome.cancel => FeltMood.shake,
                    DiceOutcome.again => FeltMood.flash,
                    _ => FeltMood.calm,
                  },
                  child: BoardShell(
                    myTurn: _table.isMyTurn,
                    child: Column(
                      children: [
                        _TurnRow(_table),
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              vertical: Space.x10,
                            ),
                            child: DiceStage(
                              faces: [
                                for (var at = 0; at < state.rules.dice; at++)
                                  faces?.elementAtOrNull(at) ?? _atRest[at],
                              ],
                              throwId: view.last?.id,
                              isRolling: view.isThrowing,
                              isLit:
                                  !view.isThrowing &&
                                  landed?.id == view.last?.id &&
                                  roll?.outcome == DiceOutcome.again,
                              onTap: _table.canPlay ? _table.onPlay : null,
                            ),
                          ),
                        ),
                        _Chain(landed, roll, turn: state.turn),
                        const SizedBox(height: Space.x18),
                        _message(words, landed, roll),
                        const SizedBox(height: Space.x12),
                      ],
                    ),
                  ),
                ),
              ),
              Positioned.fill(
                child: BoardPop(
                  id: _popped,
                  pop: hasJustLanded ? words.pop(roll!) : null,
                ),
              ),
              Positioned.fill(child: Center(child: _banner(words, state))),
            ],
          ),
        ),
        if (chase != null)
          GoalPill(
            words.goal(chase, superOver: state.superOver),
            tone: state.superOver > 0
                ? GoalTone.extra
                : (chase.need ?? 0) > chase.left * state.rules.dice * 6
                ? GoalTone.hard
                : GoalTone.plain,
          ),
      ],
    );
  }

  /// What the last roll meant while its player is still on, and then what to
  /// do.
  Widget _message(
    AppLocalizations words,
    RoomEvent? landed,
    DoubleSixRoll? roll,
  ) {
    if (landed != null && landed.seat == _table.onTurn?.seat) {
      final story = words.story(
        roll!,
        name: landed.data['name'] as String? ?? _table.onTurn!.name,
        isMine: _table.isYou,
        isAuto: landed.data['auto'] == true,
      );
      return BoardMessage(
        story.text,
        note: story.note,
        tone: story.tone,
        isNoteGood: story.isNoteGood,
      );
    }
    if (_table.view.isPlaying && !_table.view.hasStarted) {
      return BoardMessage(words.waitingForBoards);
    }
    return BoardMessage(_table.isMyTurn ? words.tapToRoll : '');
  }

  Widget _banner(AppLocalizations words, DoubleSixState state) {
    final onTurn = _table.onTurn;
    if (onTurn == null || _turns == 0) return const SizedBox.shrink();
    final isMine = _table.isMyTurn;
    final isFirst =
        state.chain.isEmpty && state.seats.every((s) => s.results.isEmpty);
    final turnOf = _table.isYou ? words.yourTurn : words.turnOf(onTurn.name);
    return TurnBanner(
      id: _turns,
      isMine: isMine,
      title: isFirst
          ? words.letsRoll
          : state.superOver > 0
          ? words.superOver
          : turnOf,
      detail: isFirst
          ? (_table.isYou ? words.youGoFirst : words.goesFirst(onTurn.name))
          : state.superOver > 0
          ? turnOf
          : words
                .goal(state.chase!, superOver: state.superOver)
                .replaceAll('*', ''),
    );
  }
}

class _TurnRow extends StatelessWidget {
  const _TurnRow(this.table);

  final PlayTable table;

  @override
  Widget build(BuildContext context) {
    final words = AppLocalizations.of(context);
    final onTurn = table.onTurn;
    if (onTurn == null) return const SizedBox(height: _height);
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: _height),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        spacing: Space.x8,
        children: [
          Flexible(
            child: table.isMyTurn
                ? YourTurnPill(
                    table.isYou ? words.yourTurn : words.turnOf(onTurn.name),
                  )
                : PlayerPill(
                    words.isRolling(onTurn.name),
                    avatar: PlayerAvatar(
                      userId: onTurn.userId,
                      name: onTurn.name,
                      seat: onTurn.seat,
                      size: PlayerPill.avatarSize,
                    ),
                  ),
          ),
          ValueListenableBuilder(
            valueListenable: table.clock,
            builder: (context, clock, _) => clock == null
                ? const SizedBox.shrink()
                : TurnClockPill(clock, label: words.secondsLeft(clock.seconds)),
          ),
        ],
      ),
    );
  }

  static const double _height = 38;
}

/// The throws of the last roll and what they came to.
class _Chain extends StatelessWidget {
  const _Chain(this.landed, this.roll, {required this.turn});

  final RoomEvent? landed;
  final DoubleSixRoll? roll;
  final int? turn;

  @override
  Widget build(BuildContext context) {
    final words = AppLocalizations.of(context);
    final roll = this.roll;
    final isOver = turn != null && landed?.seat != turn;
    final value = roll?.value;
    final sum = roll?.chain.expand((dice) => dice).fold(0, (a, b) => a + b);
    return ThrowChain(
      throws: [
        for (final dice in roll?.chain ?? const <Dice>[])
          (dice.join(' + '), dice.isAllSixes),
      ],
      name: isOver ? landed?.data['name'] as String? : null,
      result: roll == null
          ? null
          : value == null
          ? words.soFar('$sum')
          : '= $value',
      isLost: roll?.outcome == DiceOutcome.cancel,
    );
  }
}
