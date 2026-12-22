import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/app/code_letters.dart';
import 'package:game_night/app/services.dart';
import 'package:game_night/app/submitting.dart';
import 'package:game_night/app/toasts.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:game_night/l10n/time_words.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_domain/gn_domain.dart';
import 'package:material_ui/material_ui.dart';

/// Where a new player puts in a friend's code.
class UseCode extends ConsumerStatefulWidget {
  const UseCode(this.invites, {super.key});

  final Invites invites;

  @override
  ConsumerState<UseCode> createState() => _UseCodeState();
}

class _UseCodeState extends ConsumerState<UseCode> with Submitting<UseCode> {
  final _code = TextEditingController();

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  Future<void> _use() async {
    final words = AppLocalizations.of(context);
    final toasts = ref.read(toastsProvider.notifier);
    final code = JoinCode.of(InviteLink.referralCodeIn(_code.text));
    if (!JoinCode.isValid(code)) return showProblem(words.refWrong);
    // The page changes by itself: its copy is what the server answers.
    final isDone = await submit(
      () => ref.read(servicesProvider).rewards.redeemInvite(code),
    );
    if (isDone) toasts.show(words.refWelcome, ToastKind.ok);
  }

  @override
  Widget build(BuildContext context) {
    final words = AppLocalizations.of(context);
    return GameCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SectionTitle(words.refGot),
          SmallNote(words.refGotNote(words.dateOf(widget.invites.redeemUntil))),
          const SizedBox(height: Space.x10),
          GameField(
            isCode: true,
            label: words.refCode,
            controller: _code,
            hint: 'ABC123',
            action: TextInputAction.go,
            capitalization: TextCapitalization.characters,
            formatters: const [CodeLetters()],
            enabled: !isBusy,
            onSubmitted: _use,
          ),
          if (problem case final problem?) Notice(problem),
          GameButton(
            label: words.refUse,
            kind: GameButtonKind.gold,
            onPressed: isBusy ? null : _use,
          ),
        ],
      ),
    );
  }
}
