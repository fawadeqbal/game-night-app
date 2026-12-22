import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/app/copies.dart';
import 'package:game_night/app/feel.dart';
import 'package:game_night/app/reward_view.dart';
import 'package:game_night/app/services.dart';
import 'package:game_night/app/submitting.dart';
import 'package:game_night/features/locker/look_picture.dart';
import 'package:game_night/features/store/box_offers.dart';
import 'package:game_night/features/store/store_copies.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:game_night/l10n/look_words.dart';
import 'package:game_night/l10n/store_words.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_domain/gn_domain.dart';

/// Every prize a box can give, with its chance.
Future<void> showOddsSheet(BuildContext context, BoxKind kind) =>
    showGameSheet(context, builder: (_) => _OddsSheet(kind));

/// Opens one box the player has.
Future<void> showOpenBox(BuildContext context, BoxKind kind) =>
    showGameSheet(context, builder: (_) => _OpenBoxSheet(kind));

class _OddsSheet extends StatelessWidget {
  const _OddsSheet(this.kind);

  final BoxKind kind;

  @override
  Widget build(BuildContext context) {
    final words = AppLocalizations.of(context);
    final (_, name, note) = words.box(kind);
    return GameSheet(
      title: name,
      onClose: Navigator.of(context).pop,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Space.x12,
        children: [
          Center(child: GiftBox(size: 64, kind: kind.look)),
          Lead('$note ${words.storeInsideNote}'),
          CopyArea<Map<BoxKind, List<BoxOdds>>>(
            boxOddsProvider,
            icon: GameIcons.gift,
            builder: (odds) => Column(
              spacing: Space.x6,
              children: [
                for (final BoxOdds(:prize, :percent, :reward)
                    in odds[kind] ?? const <BoxOdds>[])
                  OddsRow(
                    chance: '${_short(percent)}%',
                    prize: prize == 'look'
                        ? RowWords('✨ ${words.boxNewLook}')
                        : RewardView(reward),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Without a ".0".
  static String _short(double percent) =>
      percent == percent.roundToDouble() ? '${percent.round()}' : '$percent';
}

class _OpenBoxSheet extends ConsumerStatefulWidget {
  const _OpenBoxSheet(this.kind);

  final BoxKind kind;

  @override
  ConsumerState<_OpenBoxSheet> createState() => _OpenBoxSheetState();
}

class _OpenBoxSheetState extends ConsumerState<_OpenBoxSheet>
    with Submitting<_OpenBoxSheet> {
  /// The box is looked at for a moment, however fast the answer is.
  static const _suspense = Duration(milliseconds: 900);

  OpenedBox? _opened;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => unawaited(_open()));
  }

  Future<void> _open() async {
    setState(() => _opened = null);
    final store = ref.read(servicesProvider).store;
    final buzz = ref.read(buzzProvider)..call(BuzzKind.light);
    final wait = Future<void>.delayed(_suspense);
    OpenedBox? opened;
    final isOpen = await submit(() async {
      final result = await store.openBox(widget.kind);
      await wait;
      opened = result.valueOrNull;
      return result;
    });
    if (!isOpen || !mounted) return;
    buzz(BuzzKind.heavy);
    setState(() => _opened = opened);
  }

  @override
  Widget build(BuildContext context) {
    final words = AppLocalizations.of(context);
    final (_, name, _) = words.box(widget.kind);
    final opened = _opened;
    final left =
        ref.watch(progressProvider).value?.value.items[widget.kind.itemId] ?? 0;
    final navigator = Navigator.of(context);
    return Confetti(
      key: ObjectKey(opened),
      isOn: opened != null,
      child: GameSheet(
        title: name,
        onClose: navigator.pop,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: Space.x10,
          children: [
            BoxStage(kind: widget.kind.look, isOpen: opened != null),
            if (problem case final problem?)
              Notice(problem)
            else if (opened == null)
              Center(child: SmallNote(words.boxOpening(name)))
            else ...[
              _Prize(opened),
              if (opened.reward.look case final look?)
                GameButton(
                  label: words.boxUseNow,
                  kind: GameButtonKind.gold,
                  fullWidth: true,
                  onPressed: () {
                    unawaited(ref.read(servicesProvider).store.wear(look));
                    navigator.pop();
                  },
                ),
              if (left > 0)
                GameButton(
                  label: words.boxAnother('$left'),
                  kind: opened.reward.look == null
                      ? GameButtonKind.gold
                      : GameButtonKind.secondary,
                  fullWidth: true,
                  onPressed: () => unawaited(_open()),
                ),
              GameButton(
                label: words.done,
                kind: GameButtonKind.secondary,
                fullWidth: true,
                onPressed: navigator.pop,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// What was in the box.
class _Prize extends StatelessWidget {
  const _Prize(this.opened);

  final OpenedBox opened;

  @override
  Widget build(BuildContext context) {
    final words = AppLocalizations.of(context);
    final OpenedBox(:reward, :note) = opened;
    final look = reward.look;
    final kind = LookKind.values.asNameMap()[look?.kind];
    return Semantics(
      liveRegion: true,
      child: Column(
        spacing: Space.x8,
        children: [
          if (look != null && kind != null)
            SizedBox(height: 72, child: LookPicture(kind, look.id))
          else
            RewardView(reward, isCentered: true),
          ExcludeSemantics(
            excluding: look == null,
            child: CardTitle(
              kind == null
                  ? words.spokenPrize(reward)
                  : '${words.lookKind(kind)}: ${words.spokenPrize(reward)}',
            ),
          ),
          if (note != null) SmallNote(words.boxNote(note)),
        ],
      ),
    );
  }
}
