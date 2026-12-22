import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/app/services.dart';
import 'package:game_night/features/auth/name_screen.dart';
import 'package:game_night/features/auth/save_screen.dart';
import 'package:game_night/features/auth/sign_in_screen.dart';
import 'package:game_night/features/home/home_screen.dart';
import 'package:game_night/features/settings/fair_dice_screen.dart';
import 'package:game_night/features/settings/settings_screen.dart';
import 'package:game_night/features/shell/closed_screens.dart';
import 'package:game_night/router/app_screen.dart';

/// The screen at an address, or why it is closed for this player now.
class GuardedScreen extends ConsumerWidget {
  const GuardedScreen(this.screen, {this.argument, super.key});

  final AppScreen screen;

  /// What it is about, such as a room's code, or its tab.
  final String? argument;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final access = Access.of(
      screen,
      ref.watch(accountProvider),
      ref.watch(configProvider),
    );
    return switch (access) {
      Allowed() => _build(),
      GuestsOut(:final gate) => GuestGateScreen(screen, gate),
      FeatureOff() => FeatureOffScreen(screen),
    };
  }

  /// Each feature replaces its line here when it is built.
  Widget _build() => switch (screen) {
    AppScreen.home => const HomeScreen(),
    AppScreen.login => const SignInScreen(),
    AppScreen.name => const NameScreen(),
    AppScreen.save => const SaveScreen(),
    AppScreen.settings => const SettingsScreen(),
    AppScreen.fair => const FairDiceScreen(),
    _ => NotReadyScreen(screen),
  };
}
