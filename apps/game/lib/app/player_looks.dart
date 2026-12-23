import 'dart:async';
import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_night/app/services.dart';
import 'package:gn_core/gn_core.dart';
import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_domain/gn_domain.dart';

/// Someone only this phone knows: `bot:1`, or `friend:2`.
bool isLocalId(String userId) => userId.contains(':');

/// Something about every player that was on a screen, by user id. Null for
/// someone without it.
typedef AboutPlayers<T extends Object> =
    NotifierProvider<PlayersNotifier<T>, Map<String, T?>>;

/// Photos.
final AboutPlayers<String> photosProvider = NotifierProvider(
  PhotosNotifier.new,
);

/// Remembers where photos are, so faces are there as soon as the app opens,
/// also without the internet. Each is still asked for once, in case it changed.
final class PhotosNotifier extends PlayersNotifier<String> {
  PhotosNotifier() : super((services, ids) => services.profile.photos(ids));

  static const _setting = 'photos';

  /// The ones seen last.
  static const _most = 200;

  @override
  Map<String, String?> build() {
    super.build();
    return _read(ref.read(settingsProvider)[_setting]);
  }

  static Map<String, String?> _read(String? text) {
    if (text == null) return const {};
    try {
      return (jsonDecode(text) as Map<String, Object?>).cast();
    } on Object {
      return const {};
    }
  }

  @override
  void learned(Set<String> ids) {
    final seen = [
      for (final MapEntry(:key, :value) in state.entries)
        if (value != null && !ids.contains(key)) (key, value),
      for (final id in ids)
        if (state[id] case final photo?) (id, photo),
    ];
    final kept = seen.skip(seen.length > _most ? seen.length - _most : 0);
    final text = jsonEncode({for (final (id, photo) in kept) id: photo});
    final settings = ref.read(settingsProvider);
    if (settings[_setting] == text) return;
    ref.read(settingsProvider.notifier).set(_setting, text);
  }
}

/// What they wear, their level and their club.
final AboutPlayers<PlayerLook> looksProvider = NotifierProvider(
  () => PlayersNotifier((services, ids) => services.profile.looks(ids)),
);

final class PlayersNotifier<T extends Object>
    extends Notifier<Map<String, T?>> {
  PlayersNotifier(this._load);

  final Future<Result<Map<String, T>>> Function(
    Services services,
    Iterable<String> ids,
  )
  _load;

  /// How long an answer is good enough when someone comes on a screen again.
  /// Changes are told sooner by the phone they were made on, unless it runs
  /// the web app, or there was no connection.
  static const _freshFor = Duration(minutes: 1);

  /// To ask for, with the next trip to the server.
  final _wanted = <String>{};

  /// On their way.
  final _asking = <String>{};

  /// When each was answered.
  final _asked = <String, DateTime>{};

  @override
  Map<String, T?> build() {
    ref.watch(accountProvider.select((account) => account?.id));
    final restyled = ref.watch(servicesProvider).online.restyled.listen(renew);
    ref.onDispose(restyled.cancel);
    _asked.clear();
    return const {};
  }

  /// Asks for everyone on a new screen in one go. Computer players and friends
  /// on this phone have none to ask for.
  void want(String userId) {
    if (isLocalId(userId) || _asking.contains(userId)) return;
    if (_asked[userId] case final at? when _now.difference(at) < _freshFor) {
      return;
    }
    _ask(userId);
  }

  /// Asks again for someone who has just changed. What was known shows until
  /// the answer is there. Nothing to do for someone who was on no screen yet.
  void renew(String userId) {
    if (!_asked.containsKey(userId) && !_asking.contains(userId)) return;
    _asked.remove(userId);
    _ask(userId);
  }

  /// The server told about [ids].
  void learned(Set<String> ids) {}

  DateTime get _now => ref.read(servicesProvider).clock.now();

  void _ask(String userId) {
    final isFirst = _wanted.isEmpty;
    _wanted.add(userId);
    if (isFirst && _asking.isEmpty) unawaited(Future.microtask(_go));
  }

  Future<void> _go() async {
    if (!ref.mounted) return;
    final ids = {..._wanted};
    _wanted.clear();
    _asking.addAll(ids);
    final result = await _load(ref.read(servicesProvider), ids);
    if (!ref.mounted) return;
    _asking.clear();
    // A failure is asked again the next time they are on a screen.
    if (result case Ok(value: final found)) {
      final now = _now;
      _asked.addAll({for (final id in ids) id: now});
      state = {...state, for (final id in ids) id: found[id]};
      learned(ids);
    }
    if (_wanted.isNotEmpty) unawaited(_go());
  }
}

extension AskAbout<T extends Object> on AboutPlayers<T> {
  /// Follows what is known about [userId], and asks for it the first time.
  T? of(Ref ref, String userId) {
    unawaited(
      Future.microtask(() {
        if (ref.mounted) ref.read(notifier).want(userId);
      }),
    );
    return ref.watch(select((all) => all[userId]));
  }
}

/// What a player wears of one kind, such as `frame`. The player's own is what
/// this phone knows, so a change shows at once.
final Provider<String?> Function((String userId, LookKind kind)) wornProvider =
    Provider.autoDispose.family<String?, (String, LookKind)>((ref, about) {
      final (userId, kind) = about;
      if (userId == ref.watch(accountProvider.select((me) => me?.id))) {
        return ref.watch(
          progressProvider.select(
            (copy) => copy.value?.value.equipped[kind.name],
          ),
        );
      }
      final look = looksProvider.of(ref, userId);
      return switch (kind) {
        LookKind.frame => look?.frame,
        LookKind.title => look?.title,
        LookKind.dice => look?.dice,
        _ => null,
      };
    }).call;

final Provider<AvatarFrame> Function(String userId) playerFrameProvider =
    Provider.autoDispose
        .family<AvatarFrame, String>(
          (ref, userId) =>
              AvatarFrame.of(ref.watch(wornProvider((userId, LookKind.frame)))),
        )
        .call;

/// The frame the player of this phone wears.
final myFrameProvider = Provider.autoDispose<AvatarFrame>(
  (ref) => ref.watch(
    playerFrameProvider(
      ref.watch(accountProvider.select((me) => me?.id)) ?? '',
    ),
  ),
);

final Provider<DiceSkin> Function(String userId) playerDiceProvider = Provider
    .autoDispose
    .family<DiceSkin, String>(
      (ref, userId) =>
          DiceSkin.of(ref.watch(wornProvider((userId, LookKind.dice)))),
    )
    .call;

/// The id of the title a player wears, and how many tournaments they won.
final Provider<(String? id, int championships)> Function(String userId)
playerTitleProvider = Provider.autoDispose
    .family<(String?, int), String>(
      (ref, userId) => (
        ref.watch(wornProvider((userId, LookKind.title))),
        looksProvider.of(ref, userId)?.championships ?? 0,
      ),
    )
    .call;
