import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:gn_domain/src/game_kind.dart';
import 'package:gn_domain/src/kept.dart';
import 'package:gn_domain/src/rooms/game_rules.dart';
import 'package:gn_domain/src/rooms/room_talk.dart';

part 'app_config.freezed.dart';

/// What the team controls from the admin panel, without an app update.
@freezed
abstract class AppConfig with _$AppConfig {
  const factory AppConfig({
    /// Set while the game is closed for work.
    Maintenance? maintenance,

    /// Features turned off, by name.
    @Default(<String>{}) Set<String> off,
    @Default(<Announcement>[]) List<Announcement> announcements,
    @Default(<GameKind, GameSettings>{}) Map<GameKind, GameSettings> games,

    /// The coin tables' looks, lowest stake first.
    @Default(<TableLook>[]) List<TableLook> tables,

    /// Words changed by the team: language, then key.
    @Default(<String, Map<String, String>>{})
    Map<String, Map<String, String>> text,
  }) = _AppConfig;

  const AppConfig._();

  /// A feature the server doesn't mention is on.
  bool has(String feature) => !off.contains(feature);
}

@freezed
abstract class Maintenance with _$Maintenance {
  const factory Maintenance({String? title, String? message, DateTime? until}) =
      _Maintenance;
}

@freezed
abstract class Announcement with _$Announcement {
  const factory Announcement({
    required String id,
    required String title,
    String? body,
    String? tone,
    String? buttonLabel,
    String? buttonLink,
  }) = _Announcement;
}

/// The ways a game can be played.
enum PlayMode {
  /// Against the computer.
  cpu,
  room,
  quick,
  ranked,
  tournament,
}

@freezed
abstract class GameSettings with _$GameSettings {
  const factory GameSettings({
    required Set<PlayMode> modes,

    /// Stakes of the open coin tables, lowest first.
    required List<int> tables,

    /// There is a quick match table without coins.
    required bool freeTable,
    required GameRules quickRules,
    required GameRules rankedRules,

    /// Tournament entry fees to choose from, whether free is one, and the
    /// winner's share of the pot in percent.
    required List<int> tournamentFees,
    required bool freeTournaments,
    required int winnerPercent,
  }) = _GameSettings;
}

/// A coin table's name and colours.
@freezed
abstract class TableLook with _$TableLook {
  const factory TableLook({
    required int stake,
    required String name,
    required String tagline,
    required String icon,

    /// From light to dark, as `0xAARRGGBB`.
    required int light,
    required int dark,
  }) = _TableLook;
}

abstract interface class ConfigRepository {
  Kept<AppConfig> current();

  /// What players can send with one tap during a game.
  Kept<List<QuickEmote>> emotes();
}
