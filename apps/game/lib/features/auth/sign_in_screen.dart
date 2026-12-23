import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/app/services.dart';
import 'package:game_night/app/submitting.dart';
import 'package:game_night/app/toasts.dart';
import 'package:game_night/features/auth/code_form.dart';
import 'package:game_night/features/auth/waiting_code.dart';
import 'package:game_night/l10n/gen/app_localizations.dart';
import 'package:game_night/router/app_screen.dart';
import 'package:game_night/router/guards.dart';
import 'package:game_night/router/navigation.dart';
import 'package:gn_core/gn_core.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_domain/gn_domain.dart';
import 'package:material_ui/material_ui.dart';

/// The first screen: an email and its code, or playing as a guest. No
/// passwords.
class SignInScreen extends ConsumerWidget {
  const SignInScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final words = AppLocalizations.of(context);
    final auth = ref.watch(servicesProvider).auth;
    final code = ref.watch(waitingCodeProvider);
    return SignInPage(
      line: words.tagline,
      credit: words.credit,
      child: code != null && code.use == CodeUse.signIn
          ? CodeForm(
              email: code.email,
              use: CodeUse.signIn,
              verify: (digits) =>
                  auth.verifyCode(email: code.email, code: digits),
              resend: () => auth.sendCode(code.email),
            )
          : const _EmailForm(),
    );
  }
}

class _EmailForm extends ConsumerStatefulWidget {
  const _EmailForm();

  @override
  ConsumerState<_EmailForm> createState() => _EmailFormState();
}

class _EmailFormState extends ConsumerState<_EmailForm>
    with Submitting<_EmailForm> {
  late final _email = TextEditingController(
    text: ref.read(waitingCodeProvider.notifier).lastEmail,
  );
  final _focus = FocusNode();
  bool _isGuest = false;

  @override
  void dispose() {
    _email.dispose();
    _focus.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final email = EmailAddress.clean(_email.text);
    if (!EmailAddress.isValid(email)) {
      showProblem(AppLocalizations.of(context).enterValidEmail);
      return;
    }
    final waiting = ref.read(waitingCodeProvider.notifier);
    _isGuest = false;
    if (await submit(() => ref.read(servicesProvider).auth.sendCode(email))) {
      waiting.sent(CodeUse.signIn, email);
    }
  }

  Future<void> _playAsGuest() async {
    final words = AppLocalizations.of(context);
    final toasts = ref.read(toastsProvider.notifier);
    _isGuest = true;
    await submit(() async {
      final result = await ref.read(servicesProvider).auth.playAsGuest();
      // Home is on the screen by now.
      if (result case Ok(value: final account)) {
        toasts.show(words.playingAsGuest(account.name));
      }
      return result;
    });
  }

  @override
  Widget build(BuildContext context) {
    final words = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ValueListenableBuilder(
          valueListenable: ref.watch(pendingLinkProvider),
          builder: (context, link, _) {
            final (title, body) = switch (AppScreen.at(link ?? '/')) {
              AppScreen.join || AppScreen.room => (
                words.signInToJoinTitle,
                words.signInToJoinBody,
              ),
              AppScreen.invited => (
                words.signInInvitedTitle,
                words.signInInvitedBody,
              ),
              _ => (words.signInTitle, words.signInBody),
            };
            return SignInHeading(title: title, body: body);
          },
        ),
        if (problem case final problem?) Notice(problem),
        GameField(
          label: words.email,
          controller: _email,
          focusNode: _focus,
          hint: 'you@example.com',
          leading: SignInIcons.mail,
          isBare: true,
          keyboard: TextInputType.emailAddress,
          action: TextInputAction.send,
          autofill: const [AutofillHints.email],
          enabled: !isBusy,
          onSubmitted: _send,
        ),
        const SizedBox(height: Space.x10),
        GameButton(
          label: words.sendCode,
          kind: GameButtonKind.gold,
          busyLabel: isBusy && !_isGuest ? words.sending : null,
          onPressed: isBusy ? null : _send,
        ),
        // The gold button's edge comes under it.
        const SizedBox(height: Space.x14),
        ButtonPair(
          GameButton(
            label: words.playAsGuest,
            kind: GameButtonKind.secondary,
            icon: const GameIcon(GameIcons.menuUser),
            iconSize: 20,
            isTight: true,
            fullWidth: true,
            busyLabel: isBusy && _isGuest ? words.starting : null,
            onPressed: isBusy ? null : _playAsGuest,
          ),
          GameButton(
            label: words.playOffline,
            kind: GameButtonKind.secondary,
            icon: const GameIcon(SignInIcons.phone),
            iconSize: 20,
            isTight: true,
            fullWidth: true,
            onPressed: () =>
                AppNavigation.of(context).open(AppScreen.offline.path),
          ),
        ),
      ],
    );
  }
}
