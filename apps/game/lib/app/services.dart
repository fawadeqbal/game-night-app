import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gn_core/gn_core.dart';
import 'package:gn_domain/gn_domain.dart';

/// Everything the screens may ask for, as interfaces. `bootstrap` makes the
/// real ones and tests make their own, so nothing above this line knows where
/// data comes from.
final class Services {
  const Services({
    required this.auth,
    required this.config,
    required this.profile,
    required this.progress,
    required this.friends,
    required this.notifications,
    required this.outbox,
    required this.settings,
    required this.connectivity,
    required this.refresh,
    this.clock = const SystemClock(),
  });

  final AuthRepository auth;
  final ConfigRepository config;
  final ProfileRepository profile;
  final ProgressRepository progress;
  final FriendsRepository friends;
  final NotificationsRepository notifications;
  final Outbox outbox;
  final LocalSettings settings;
  final Connectivity connectivity;
  final Clock clock;

  /// Renews what is old. For when the app comes to the front.
  final Future<void> Function() refresh;
}

final servicesProvider = Provider<Services>(
  (ref) => throw StateError('Services are given to the app when it starts'),
);

/// The signed-in player, or null.
final accountProvider = NotifierProvider<AccountNotifier, Account?>(
  AccountNotifier.new,
);

final class AccountNotifier extends Notifier<Account?> {
  @override
  Account? build() {
    final auth = ref.watch(servicesProvider).auth;
    final changes = auth.watch().listen((account) => state = account);
    ref.onDispose(changes.cancel);
    return auth.current;
  }
}

/// What the team switched on and off. Everything is on until it is known.
final configProvider = NotifierProvider<ConfigNotifier, AppConfig>(
  ConfigNotifier.new,
);

final class ConfigNotifier extends Notifier<AppConfig> {
  @override
  AppConfig build() {
    final config = ref.watch(servicesProvider).config;
    final changes = config.current().watch().listen((copy) {
      if (copy != null) state = copy.value;
    });
    ref.onDispose(changes.cancel);
    return const AppConfig();
  }
}
