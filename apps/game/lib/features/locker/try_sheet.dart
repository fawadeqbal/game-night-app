import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/app/cues.dart';
import 'package:game_night/app/player_avatar.dart';
import 'package:game_night/app/player_looks.dart';
import 'package:game_night/app/services.dart';
import 'package:game_night/features/local/local_session.dart';
import 'package:game_night/features/locker/locker_copies.dart';
import 'package:game_night/features/locker/look_buttons.dart';
import 'package:game_night/features/locker/look_picture.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:game_night/l10n/look_words.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_domain/gn_domain.dart';

/// Tries a look on, before or after buying it.
Future<void> showTrySheet(BuildContext context, LookKind kind, String id) =>
    showGameSheet(context, builder: (_) => _TrySheet(kind, id));

class _TrySheet extends ConsumerWidget {
  const _TrySheet(this.kind, this.id);

  final LookKind kind;
  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final words = AppLocalizations.of(context);
    final item = ref
        .watch(lockerProvider(kind))
        ?.where((look) => look.id == id)
        .firstOrNull;
    final note = item == null ? '' : lookNote(words, item);
    final name = ref.watch(accountProvider)?.name ?? '';
    return GameSheet(
      title: words.lookName(kind, id),
      onClose: Navigator.of(context).pop,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Space.x14,
        children: [
          switch (kind) {
            LookKind.dice => _TryDice(DiceSkin.of(id)),
            LookKind.theme => BoardPicture(
              Board.fromId(id),
              isBig: true,
              skin: ref.watch(
                playerDiceProvider(ref.watch(accountProvider)?.id ?? ''),
              ),
            ),
            LookKind.frame => Center(
              child: Padding(
                padding: const EdgeInsets.all(Space.x14),
                child: MyAvatar(size: 104, frame: AvatarFrame.of(id)),
              ),
            ),
            LookKind.title => Column(
              spacing: Space.x4,
              children: [
                CardTitle(name),
                if (words.wornTitle((id, 0)) case final title?) TitleTag(title),
              ],
            ),
            LookKind.sound => _TrySounds(id),
            LookKind.stickers => StickerRow(id, count: 4),
          },
          SmallNote(switch (kind) {
            LookKind.dice => words.tryDice,
            LookKind.theme => words.tryBoard,
            LookKind.frame => words.tryFrame,
            LookKind.title => words.tryTitle,
            LookKind.sound => words.trySound,
            LookKind.stickers => words.tryStickers,
          }),
          if (note.isNotEmpty) Lead(note),
          if (item != null) LookButtons(item),
        ],
      ),
    );
  }
}

/// Plays some of a pack: a roll, points and a win.
class _TrySounds extends ConsumerStatefulWidget {
  const _TrySounds(this.pack);

  final String pack;

  @override
  ConsumerState<_TrySounds> createState() => _TrySoundsState();
}

class _TrySoundsState extends ConsumerState<_TrySounds> {
  static const _sample = [GameSound.roll, GameSound.points, GameSound.win];
  static const _apart = Duration(milliseconds: 800);

  Timer? _next;

  void _play([int at = 0]) {
    _next?.cancel();
    ref.read(playSoundProvider)(_sample[at], pack: widget.pack);
    if (at + 1 < _sample.length) _next = Timer(_apart, () => _play(at + 1));
  }

  @override
  void dispose() {
    _next?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Column(
    spacing: Space.x14,
    children: [
      Center(child: LookPicture(LookKind.sound, widget.pack)),
      GameButton(
        label: AppLocalizations.of(context).hearSounds,
        kind: GameButtonKind.soft,
        icon: const GameIcon(GameIcons.spk),
        onPressed: _play,
      ),
    ],
  );
}

/// Two dice to throw.
class _TryDice extends ConsumerStatefulWidget {
  const _TryDice(this.skin);

  final DiceSkin skin;

  @override
  ConsumerState<_TryDice> createState() => _TryDiceState();
}

class _TryDiceState extends ConsumerState<_TryDice> {
  static const double _height = 150;

  List<int> _faces = const [5, 6];
  int _throws = 0;

  void _throw() {
    final chance = ref.read(chanceProvider);
    ref.read(cueProvider)(Cue.roll);
    setState(() {
      _throws++;
      _faces = [for (final _ in _faces) chance.nextInt(6) + 1];
    });
  }

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: AppLocalizations.of(context).tryDice,
    onTap: _throw,
    child: SizedBox(
      height: _height,
      child: DiceStage(
        faces: _faces,
        throwId: _throws,
        skin: widget.skin,
        onTap: _throw,
      ),
    ),
  );
}
