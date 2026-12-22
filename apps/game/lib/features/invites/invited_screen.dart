import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/app/copies.dart';
import 'package:game_night/app/services.dart';
import 'package:game_night/app/submitting.dart';
import 'package:game_night/features/friends/code_owner.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:game_night/router/app_screen.dart';
import 'package:game_night/router/navigation.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_domain/gn_domain.dart';

/// Opened from a friend's invite link: who it is from, and the welcome gift.
class InvitedScreen extends StatelessWidget {
  const InvitedScreen(this.code, {super.key});

  final String code;

  @override
  Widget build(BuildContext context) {
    final words = AppLocalizations.of(context);
    final navigation = AppNavigation.of(context);
    return GamePage(
      title: words.titleInvite,
      onBack: navigation.back,
      maxWidth: GamePage.narrow,
      child: CopyArea(
        codeOwnerProvider(code),
        icon: GameIcons.gift,
        builder: (person) => switch (person) {
          null => _Letter(
            title: words.refNotFound,
            body: words.refNotFoundBody(code),
            buttons: [
              GameButton(
                label: words.goHome,
                kind: GameButtonKind.gold,
                onPressed: navigation.home,
              ),
            ],
          ),
          Person(relation: Relation.me) => _Letter(
            title: words.refMine,
            body: words.refMineBody,
            buttons: [
              GameButton(
                label: words.refSee,
                kind: GameButtonKind.gold,
                onPressed: () => navigation.replace(AppScreen.invite.path),
              ),
            ],
          ),
          final person => _Gift(code, person),
        },
      ),
    );
  }
}

class _Gift extends ConsumerStatefulWidget {
  const _Gift(this.code, this.person);

  final String code;
  final Person person;

  @override
  ConsumerState<_Gift> createState() => _GiftState();
}

class _GiftState extends ConsumerState<_Gift> with Submitting<_Gift> {
  bool _isDone = false;

  Future<void> _take() async {
    final isDone = await submit(
      () => ref.read(servicesProvider).rewards.redeemInvite(widget.code),
    );
    if (isDone && mounted) setState(() => _isDone = true);
  }

  @override
  Widget build(BuildContext context) {
    final words = AppLocalizations.of(context);
    final navigation = AppNavigation.of(context);
    final name = widget.person.name;
    final ownFriends = GameButton(
      label: words.refOwn,
      kind: GameButtonKind.secondary,
      fullWidth: true,
      onPressed: () => navigation.open(AppScreen.invite.path),
    );
    if (_isDone) {
      return _Letter(
        title: words.refDone(name),
        body: words.refDoneBody,
        buttons: [
          GameButton(
            label: words.refOpenStash,
            kind: GameButtonKind.gold,
            onPressed: () => navigation.replace(AppScreen.stash.path),
          ),
          ownFriends,
        ],
      );
    }
    final isGuest = ref.watch(accountProvider)?.isGuest ?? true;
    return _Letter(
      title: words.refTheyInvited(name),
      body: isGuest ? words.refGuestBody : words.refTakeBody,
      problem: problem,
      buttons: [
        if (isGuest)
          GameButton(
            label: words.refGuestSave,
            kind: GameButtonKind.gold,
            onPressed: () => navigation.open(AppScreen.save.path),
          )
        else ...[
          GameButton(
            label: words.refTake,
            kind: GameButtonKind.gold,
            onPressed: isBusy ? null : _take,
          ),
          // Such as when the player was invited by someone else already.
          if (problem != null) ownFriends,
        ],
      ],
    );
  }
}

class _Letter extends StatelessWidget {
  const _Letter({
    required this.title,
    required this.body,
    required this.buttons,
    this.problem,
  });

  final String title;
  final String body;
  final String? problem;
  final List<Widget> buttons;

  @override
  Widget build(BuildContext context) => GameCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Padding(
          padding: EdgeInsets.symmetric(vertical: Space.x14),
          child: GiftLetter(),
        ),
        CardTitle(title, textAlign: TextAlign.center),
        Lead(body, textAlign: TextAlign.center),
        if (problem case final problem?) Notice(problem),
        Column(spacing: Space.x10, children: buttons),
      ],
    ),
  );
}
