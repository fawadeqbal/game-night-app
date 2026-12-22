import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/app/services.dart';
import 'package:game_night/app/submitting.dart';
import 'package:game_night/features/auth/code_form.dart';
import 'package:game_night/features/auth/perks.dart';
import 'package:game_night/features/auth/waiting_code.dart';
import 'package:game_night/l10n/failure_words.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:game_night/router/navigation.dart';
import 'package:gn_core/gn_core.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_domain/gn_domain.dart';
import 'package:material_ui/material_ui.dart';

/// A guest ties an email to everything they earned.
class SaveScreen extends ConsumerWidget {
  const SaveScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(servicesProvider).auth;
    final code = ref.watch(waitingCodeProvider);
    final isWaiting = code != null && code.use == CodeUse.save;
    return GamePage(
      title: AppLocalizations.of(context).titleSave,
      onBack: AppNavigation.of(context).back,
      maxWidth: GamePage.narrow,
      child: GameCard(
        child: isWaiting
            ? CodeForm(
                email: code.email,
                use: CodeUse.save,
                verify: (digits) =>
                    auth.verifyUpgradeCode(email: code.email, code: digits),
                resend: () => auth.sendUpgradeCode(code.email),
              )
            : const _SaveForm(),
      ),
    );
  }
}

class _SaveForm extends ConsumerStatefulWidget {
  const _SaveForm();

  @override
  ConsumerState<_SaveForm> createState() => _SaveFormState();
}

class _SaveFormState extends ConsumerState<_SaveForm>
    with Submitting<_SaveForm> {
  late final _oldName = ref.read(accountProvider)?.chosenName ?? '';
  late final _name = TextEditingController(
    text: PlayerName.isGuestName(_oldName) ? '' : _oldName,
  );
  late final _email = TextEditingController(
    text: ref.read(accountProvider)?.pendingEmail,
  );
  final _emailFocus = FocusNode();

  /// The address that turned out to have an account.
  String? _taken;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _emailFocus.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final words = AppLocalizations.of(context);
    final email = EmailAddress.clean(_email.text);
    final name = _name.text.trim();
    setState(() => _taken = null);
    if (!EmailAddress.isValid(email)) return showProblem(words.enterValidEmail);
    if (PlayerName.check(name) case final wrong?) {
      return showProblem(words.nameProblem(wrong));
    }
    final waiting = ref.read(waitingCodeProvider.notifier);
    final isSent = await submit(
      () => ref
          .read(servicesProvider)
          .auth
          .sendUpgradeCode(email, name: name == _oldName ? null : name),
      handles: (failure) {
        final isTaken =
            failure is AuthFailure && failure.problem == AuthProblem.emailTaken;
        if (isTaken) _taken = email;
        return isTaken;
      },
    );
    if (isSent) waiting.sent(CodeUse.save, email);
  }

  void _useAnother() {
    _email.clear();
    setState(() => _taken = null);
    _emailFocus.requestFocus();
  }

  Future<void> _signInInstead(String email) async {
    ref.read(waitingCodeProvider.notifier)
      ..clear()
      ..lastEmail = email;
    await ref.read(servicesProvider).auth.signOut();
  }

  @override
  Widget build(BuildContext context) {
    final words = AppLocalizations.of(context);
    final progress = ref.watch(progressProvider).value?.value;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        CardTitle(words.saveTitle),
        Lead(words.saveBody),
        ListHeading(words.youKeep),
        const SizedBox(height: Space.x4),
        PerkList(words.keeps(progress), dense: true),
        const SizedBox(height: Space.x8),
        ListHeading(words.youUnlock),
        const SizedBox(height: Space.x4),
        PerkList(words.savedPerks, isNew: true, dense: true),
        const SizedBox(height: Space.x8),
        if (problem case final problem?) Notice(problem),
        if (_taken case final email?)
          _EmailTaken(
            email,
            onOther: _useAnother,
            onSignIn: () => _signInInstead(email),
          ),
        GameField(
          label: words.yourName,
          controller: _name,
          hint: words.nameHint,
          maxLength: PlayerName.maxLength,
          action: TextInputAction.next,
          autofill: const [AutofillHints.nickname],
          capitalization: TextCapitalization.words,
          enabled: !isBusy,
          onSubmitted: _emailFocus.requestFocus,
        ),
        GameField(
          label: words.email,
          controller: _email,
          focusNode: _emailFocus,
          hint: 'you@example.com',
          keyboard: TextInputType.emailAddress,
          action: TextInputAction.send,
          autofill: const [AutofillHints.email],
          enabled: !isBusy,
          onSubmitted: _send,
        ),
        GameButton(
          label: words.sendCode,
          kind: GameButtonKind.gold,
          busyLabel: isBusy ? words.sending : null,
          onPressed: _send,
        ),
        const SizedBox(height: Space.x8),
        SmallNote(words.saveNote),
      ],
    );
  }
}

/// The two accounts can't be joined, so say what happens.
class _EmailTaken extends StatefulWidget {
  const _EmailTaken(
    this.email, {
    required this.onOther,
    required this.onSignIn,
  });

  final String email;
  final VoidCallback onOther;
  final VoidCallback onSignIn;

  @override
  State<_EmailTaken> createState() => _EmailTakenState();
}

class _EmailTakenState extends State<_EmailTaken> {
  /// Losing a guest can't be undone, so it takes a second tap soon after.
  Timer? _armed;

  void _signIn() {
    if (_armed?.isActive ?? false) return widget.onSignIn();
    _armed = Timer(const Duration(seconds: 4), () => setState(() {}));
    setState(() {});
  }

  @override
  void dispose() {
    _armed?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final words = AppLocalizations.of(context);
    return NotePanel(
      title: words.emailHasAccount(widget.email),
      body: words.emailHasAccountBody,
      children: [
        GameButton(
          label: words.useAnotherEmail,
          kind: GameButtonKind.secondary,
          fullWidth: true,
          onPressed: widget.onOther,
        ),
        GameButton(
          label: (_armed?.isActive ?? false)
              ? words.tapAgainLoseGuest
              : words.signInToIt,
          kind: GameButtonKind.danger,
          onPressed: _signIn,
        ),
      ],
    );
  }
}
