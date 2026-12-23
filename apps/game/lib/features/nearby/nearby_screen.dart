import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/app/game_looks.dart';
import 'package:game_night/app/life.dart';
import 'package:game_night/app/live.dart';
import 'package:game_night/app/services.dart';
import 'package:game_night/app/toasts.dart';
import 'package:game_night/features/bump/bump_card.dart';
import 'package:game_night/features/friends/qr.dart';
import 'package:game_night/features/games/pick_game_page.dart';
import 'package:game_night/features/nearby/nearby_code_sheet.dart';
import 'package:game_night/features/nearby/nearby_kept.dart';
import 'package:game_night/features/nearby/nearby_visit.dart';
import 'package:game_night/features/nearby/nearby_words.dart';
import 'package:game_night/features/new_room/new_room.dart';
import 'package:game_night/features/play/play_game.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:game_night/router/app_screen.dart';
import 'package:game_night/router/navigation.dart';
import 'package:gn_core/gn_core.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_domain/gn_domain.dart';
import 'package:gn_nearby/gn_nearby.dart';

/// The tables around. Null until the first look round. It only looks while
/// this is on the screen, because looking drains the battery.
final nearbyTablesProvider = StreamProvider.autoDispose<List<NearbyTable>>((
  ref,
) {
  if (!ref.watch(isVisibleProvider)) return const Stream.empty();
  // Allowed or not changes what can be found.
  ref.watch(nearbyAccessProvider);
  return ref
      .watch(servicesProvider)
      .nearby
      .find()
      .map((result) => result.valueOrNull ?? const []);
});

/// Whether the phone lets the app look round. Asked again when the player
/// comes back, perhaps from the phone's settings.
final nearbyAccessProvider = FutureProvider.autoDispose<NearbyAccess>((
  ref,
) async {
  final isVisible = ref.watch(isVisibleProvider);
  final access = await ref.watch(servicesProvider).nearby.access();
  if (isVisible && ref.mounted && access == NearbyAccess.off) {
    // Bluetooth is switched on without leaving the app.
    final again = Timer(const Duration(seconds: 3), ref.invalidateSelf);
    ref.onDispose(again.cancel);
  }
  return access;
});

/// Playing with friends in the same place: their tables, or a new one.
class NearbyGate extends StatelessWidget {
  const NearbyGate(this.step, {super.key});

  /// [open] for the choice of a game, or a table from a QR code. Null for the
  /// tables around.
  final String? step;

  static const open = 'open';

  @override
  Widget build(BuildContext context) => step == open
      ? const _OpenTable()
      : _Tables(InviteLink.nearbyIn(step ?? ''));
}

class _Tables extends ConsumerStatefulWidget {
  const _Tables(this.scanned);

  /// The table to sit down at as soon as it is found.
  final ({String id, String code})? scanned;

  @override
  ConsumerState<_Tables> createState() => _TablesState();
}

class _TablesState extends ConsumerState<_Tables> {
  late final OwnLine _ownLine;
  bool _isGoing = false;
  late ({String id, String code})? _scanned = widget.scanned;

  /// Nobody needs to hear about the internet here.
  @override
  void initState() {
    super.initState();
    _ownLine = ref.read(ownLineProvider.notifier)..set(this, isUp: true);
    if (_scanned == null) return;
    // The table may be known already, and joining it needs a built screen.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      ref.listenManual(
        nearbyTablesProvider,
        (_, around) => unawaited(_joinScanned(around.value ?? const [])),
        fireImmediately: true,
      );
    });
  }

  @override
  void dispose() {
    _ownLine.set(this, isUp: null);
    super.dispose();
  }

  void _sitDown(String code) =>
      AppNavigation.of(context).open(AppScreen.room.location(code));

  Future<void> _join(NearbyTable table) async {
    final kept = ref.read(nearbyKeptProvider);
    // They have a place there already.
    if (kept?.tableId == table.id) return _carryOn(kept!);
    if (await showNearbyCodeSheet(context, table) && mounted) {
      _sitDown(ref.read(nearbyVisitProvider)!.code);
    }
  }

  Future<void> _joinScanned(List<NearbyTable> around) async {
    final scanned = _scanned;
    final table = around.where((it) => it.id == scanned?.id).firstOrNull;
    if (scanned == null || table == null) return;
    // Once. After that it is one of the tables in the list.
    _scanned = null;
    final words = AppLocalizations.of(context);
    final toasts = ref.read(toastsProvider.notifier);
    final result = await ref
        .read(nearbyVisitProvider.notifier)
        .join(table, scanned.code);
    if (!mounted) return;
    if (result case Ok(value: null)) return _sitDown(scanned.code);
    setState(() {});
    toasts.show(switch (result) {
      Ok(value: final why?) => words.nearbyRefusal(why, table.hostName),
      _ => words.nearbyNotReached(table.hostName),
    }, ToastKind.error);
  }

  Future<void> _carryOn(NearbyKept kept) async {
    if (_isGoing) return;
    setState(() => _isGoing = true);
    final words = AppLocalizations.of(context);
    final toasts = ref.read(toastsProvider.notifier);
    final result = await ref.read(nearbyVisitProvider.notifier).carryOn(kept);
    if (!mounted) return;
    setState(() => _isGoing = false);
    switch (result) {
      case Ok(value: null):
        _sitDown(kept.code);
      case Ok(value: final why?):
        toasts.show(words.nearbyRefusal(why, kept.hostName), ToastKind.error);
      case Err():
        toasts.show(
          kept.save == null
              ? words.nearbyNotReached(kept.hostName)
              : words.nearbyNotOpened,
          ToastKind.error,
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final words = AppLocalizations.of(context);
    final kept = ref.watch(nearbyKeptProvider);
    final around = ref.watch(nearbyTablesProvider).value;
    final tables = [
      for (final table in around ?? const <NearbyTable>[])
        if (table.id != kept?.tableId) table,
    ];
    return GamePage(
      title: words.titleNearby,
      onBack: AppNavigation.of(context).back,
      // Looks round from the start.
      onRefresh: () async => ref
        ..invalidate(nearbyAccessProvider)
        ..invalidate(nearbyTablesProvider),
      dock: ActionDock(
        child: DockButton(
          label: words.nearbyOpen,
          detail: Text(words.nearbyOpenNote),
          detailLabel: words.nearbyOpenNote,
          onPressed: () =>
              AppNavigation.of(context)
                  .open(AppScreen.nearby.location(NearbyGate.open)),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Space.x14,
        children: [
          FeltNote(words.nearbyNote),
          if (kept != null)
            _TableCard(
              game: kept.game,
              title: words.nearbyTableOf(kept.hostName),
              detail: kept.save == null
                  ? words.nearbyYourPlace
                  : words.nearbyYours,
              action: _isGoing ? words.oneMoment : words.carryOn,
              onAction: () => unawaited(_carryOn(kept)),
            ),
          for (final table in tables)
            _TableCard(
              key: ValueKey(table.id),
              game: table.game,
              title: words.nearbyTableOf(table.hostName),
              detail: words.nearbyLine(table),
              action: _canJoin(table) ? words.join : null,
              onAction: () => unawaited(_join(table)),
            ),
          if (tables.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: Space.x14),
              child: LoadingDie(
                _scanned != null
                    ? words.nearbyFinding
                    : around == null
                    ? words.nearbyLooking
                    : words.nearbyNone,
              ),
            ),
          const ScanButton(),
          const BumpCard(),
          const _Access(),
          GameCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                CardTitle(words.nearbyHow),
                const SizedBox(height: Space.x10),
                NumberedSteps([
                  (words.nearbyStepNetworkTitle, words.nearbyStepNetwork),
                  (words.nearbyStepOpenTitle, words.nearbyStepOpen),
                  (words.nearbyStepJoinTitle, words.nearbyStepJoin),
                ]),
              ],
            ),
          ),
        ],
      ),
    );
  }

  static bool _canJoin(NearbyTable table) =>
      table.version == NearbyProtocol.version &&
      !table.isPlaying &&
      !table.isFull;
}

class _TableCard extends StatelessWidget {
  const _TableCard({
    required this.game,
    required this.title,
    required this.detail,
    required this.action,
    required this.onAction,
    super.key,
  });

  final GameKind game;
  final String title;
  final String detail;
  final String? action;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) => GameCard(
    padding: const EdgeInsets.all(Space.x12),
    child: ChosenRow(
      picture: GameArt(game.look),
      title: title,
      detail: detail,
      actionLabel: action,
      onAction: onAction,
    ),
  );
}

/// What the phone has to allow for the way that needs no Wi-Fi, and why.
class _Access extends ConsumerWidget {
  const _Access();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final words = AppLocalizations.of(context);
    return switch (ref.watch(nearbyAccessProvider).value) {
      NearbyAccess.mustAsk => GameCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: Space.x10,
          children: [
            CardTitle(words.nearbyAllowTitle),
            IconNote(text: words.nearbyAllowBody),
            GameButton(
              label: words.nearbyAllow,
              kind: GameButtonKind.secondary,
              fullWidth: true,
              onPressed: () async {
                await ref.read(servicesProvider).nearby.askAccess();
                ref.invalidate(nearbyAccessProvider);
              },
            ),
          ],
        ),
      ),
      NearbyAccess.refused => FeltNote(words.nearbyRefused),
      NearbyAccess.off => FeltNote(words.nearbyOff),
      _ => const SizedBox.shrink(),
    };
  }
}

/// Which game to put on a new table. Its rules can change in the lobby.
class _OpenTable extends ConsumerStatefulWidget {
  const _OpenTable();

  @override
  ConsumerState<_OpenTable> createState() => _OpenTableState();
}

class _OpenTableState extends ConsumerState<_OpenTable> {
  bool _isOpening = false;

  Future<void> _open(GameKind game) async {
    if (_isOpening) return;
    _isOpening = true;
    final words = AppLocalizations.of(context);
    final toasts = ref.read(toastsProvider.notifier);
    ref.read(newRoomProvider.notifier).choose(game);
    final result = await ref
        .read(nearbyVisitProvider.notifier)
        .open(
          ref.read(newRoomProvider).rulesOf(game),
          name: words.nearbyTableOf(ref.read(accountProvider)?.name ?? ''),
        );
    _isOpening = false;
    if (!mounted) return;
    switch (result) {
      case Ok(:final value):
        AppNavigation.of(context).replace(AppScreen.room.location(value));
      case Err():
        toasts.show(words.nearbyNotOpened, ToastKind.error);
    }
  }

  @override
  Widget build(BuildContext context) {
    final words = AppLocalizations.of(context);
    return PickGamePage(
      title: words.nearbyOpen,
      note: words.nearbyPick,
      games: [
        for (final game in ref.watch(configProvider).gamesFor(PlayMode.cpu))
          if (playGames.containsKey(game) && game.isNearby) game,
      ],
      initial: ref.read(newRoomProvider).game,
      numbersOf: (_) => (
        TableNumber(words.internet, Text(words.notNeeded)),
        TableNumber(words.coinsLabel, Text(words.noneOf)),
      ),
      nextOf: words.nearbyPickNext,
      onNext: (game) => unawaited(_open(game)),
    );
  }
}
