import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/app/alert_phone.dart';
import 'package:game_night/app/life.dart';
import 'package:game_night/app/live.dart';
import 'package:game_night/app/services.dart';
import 'package:gn_core/gn_core.dart';

/// Notifications while the game is closed, for the player who is signed in.
enum AlertState { missing, needsInstall, blocked, off, on }

final alertsProvider = NotifierProvider<Alerts, AlertState>(Alerts.new);

final class Alerts extends Notifier<AlertState> {
  /// Who gets them on this phone, or [_nobody]. It outlives signing out, so the
  /// same player has them back and the next one is asked first.
  static const _owner = 'alerts_for';
  static const _nobody = 'off';

  /// When they were last offered, after how many times.
  static const _offers = 'alerts_offers';
  static const _cardHidden = 'alerts_card_hidden';

  static const _mostOffers = 3;
  static const _offerRest = Duration(days: 3);
  static const _cardRest = Duration(days: 14);

  bool _hasOffered = false;

  /// While the player waits for it.
  Future<Result<void>>? _turningOn;

  /// Whose address the server has had since the app opened.
  String? _savedFor;

  Services get _services => ref.read(servicesProvider);
  SettingsNotifier get _keep => ref.read(settingsProvider.notifier);

  @override
  AlertState build() {
    final player = ref.watch(accountProvider.select((account) => account?.id));
    if (player != _savedFor) _savedFor = null;
    final owner = ref.watch(settingsProvider.select((all) => all[_owner]));
    // The player may have been to the phone's settings meanwhile.
    ref.listen(isVisibleProvider, (_, isVisible) {
      if (isVisible) unawaited(_look());
    });
    return switch (ref.watch(servicesProvider).alertPhone.access) {
      AlertAccess.missing => AlertState.missing,
      AlertAccess.needsInstall => AlertState.needsInstall,
      AlertAccess.blocked => AlertState.blocked,
      AlertAccess.allowed when player != null && player == owner =>
        AlertState.on,
      AlertAccess.allowed || AlertAccess.askable => AlertState.off,
    };
  }

  Future<void> _look() async {
    await _services.alertPhone.look();
    if (ref.mounted) ref.invalidateSelf();
  }

  /// Call it straight from a tap: a browser only asks the player then. The
  /// answer may still be no, which [state] tells.
  Future<Result<void>> turnOn() =>
      _turningOn ??= _turnOn().whenComplete(() => _turningOn = null);

  Future<Result<void>> _turnOn() async {
    final player = ref.read(accountProvider)?.id;
    if (player == null) return const Ok(null);
    final result = await _register();
    if (!ref.mounted) return result;
    if (result case Ok(value: true)) _keep.set(_owner, player);
    ref.invalidateSelf();
    return result;
  }

  Future<void> turnOff() async {
    _savedFor = null;
    _keep.set(_owner, _nobody);
    await stopAlerts(_services.alertPhone, _services.alerts);
  }

  /// Tells the server where this phone is now, once per visit: browsers move
  /// now and then.
  Future<void> renew() async {
    if (_savedFor == null) await _register();
  }

  /// Stops what still comes in for nobody: the server ended the session, or
  /// signing out had no connection.
  Future<void> tidy() async {
    if (_turningOn != null) return;
    final phone = _services.alertPhone;
    if (await phone.address() == null) return;
    // The server has to hear of this phone again once they are back on.
    _savedFor = null;
    await phone.turnOff();
  }

  /// Whether the player allowed it and the server knows.
  Future<Result<bool>> _register() async {
    final Services(:alertPhone, :alerts, :auth) = _services;
    final player = auth.current?.id;
    final result = await alertPhone.turnOn();
    switch (result) {
      case Err(:final failure):
        return Err(failure);
      case Ok(value: null):
        return const Ok(false);
      case Ok(value: final address?):
        // Signed out while the browser was busy.
        if (auth.current?.id != player) {
          await alertPhone.turnOff();
          return const Ok(false);
        }
        final saved = await alerts.save(address);
        if (saved case Err(:final failure)) return Err(failure);
        _savedFor = player;
        return const Ok(true);
    }
  }

  bool get _isWanted {
    final account = ref.read(accountProvider);
    return account != null &&
        !account.isGuest &&
        ref.read(settingsProvider)[_owner] != _nobody;
  }

  /// Whether to offer them over the screen now, and counts it if so: never to
  /// a guest or after a no, once per visit and three times in all, days apart.
  bool takeOffer() {
    final canTurnOn =
        state == AlertState.off || state == AlertState.needsInstall;
    if (!canTurnOn || _hasOffered || !_isWanted) return false;
    final kept = (ref.read(settingsProvider)[_offers] ?? '').split(' ');
    final times = int.tryParse(kept.first) ?? 0;
    if (times >= _mostOffers || !_isOver(kept.last, _offerRest)) return false;
    _hasOffered = true;
    _keep.set(_offers, '${times + 1} ${_now.millisecondsSinceEpoch}');
    return true;
  }

  bool get _hasCard =>
      state != AlertState.missing &&
      state != AlertState.on &&
      _isWanted &&
      _isOver(ref.read(settingsProvider)[_cardHidden] ?? '', _cardRest);

  void hideCard() => _keep.set(_cardHidden, '${_now.millisecondsSinceEpoch}');

  DateTime get _now => _services.clock.now();

  bool _isOver(String since, Duration rest) =>
      _now.difference(
        DateTime.fromMillisecondsSinceEpoch(int.tryParse(since) ?? 0),
      ) >=
      rest;
}

/// Whether the inbox offers them.
final hasAlertsCardProvider = Provider<bool>((ref) {
  ref
    ..watch(alertsProvider)
    ..watch(settingsProvider)
    ..watch(accountProvider);
  return ref.read(alertsProvider.notifier)._hasCard;
});

/// Keeps the server's list right while it is listened to.
final keepAlertsProvider = Provider<void>((ref) {
  ref.watch(accountProvider.select((account) => account?.id));
  final isOn = ref.watch(alertsProvider) == AlertState.on;
  if (!ref.watch(isOnlineProvider)) return;
  final alerts = ref.read(alertsProvider.notifier);
  unawaited(isOn ? alerts.renew() : alerts.tidy());
});
