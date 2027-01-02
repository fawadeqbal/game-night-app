import 'package:gn_design_system/src/game/game_art.dart';
import 'package:gn_design_system/src/looks/look_art.dart';

/// The picture on a card: a round table with what is played for or with on it,
/// in a place of its own. Made by `tools/art/coin_tables`.
enum TableScene {
  doubleSix('double_six'),
  snakes('snakes'),
  carrom('carrom'),
  kat('kat'),
  ludo('ludo'),
  ticTacToe('tic_tac_toe'),
  rung('rung'),
  callBreak('call_break'),
  bluff('bluff'),
  archery('archery'),
  free('free'),
  cafe('cafe', table: 'Garden Café'),
  harbour('harbour', table: 'Harbour Club'),
  lantern('lantern', table: 'Lantern Lounge'),
  marble('marble', table: 'Marble Hall'),
  velvet('velvet', table: 'Velvet Room'),
  skyline('skyline', table: 'Skyline Terrace'),
  sapphire('sapphire', table: 'Sapphire Suite'),
  emerald('emerald', table: 'Emerald Palace'),
  golden('golden', table: 'Golden Arena'),
  diamond('diamond', table: 'Diamond Club'),
  royal('royal', table: 'Royal Court'),
  emperor('emperor', table: "Emperor's Throne");

  const TableScene(this._file, {this.table});

  /// The scene of a game to pick.
  factory TableScene.ofGame(GameLook look) => switch (look) {
    GameLook.doubleSix => doubleSix,
    GameLook.snakes => snakes,
    GameLook.carrom => carrom,
    GameLook.kat => kat,
    GameLook.ludo => ludo,
    GameLook.ticTacToe => ticTacToe,
    GameLook.rung => rung,
    GameLook.callBreak => callBreak,
    GameLook.bluff => bluff,
    GameLook.archery => archery,
  };

  /// The scene of the coin table [name]. One that the server named anew gets
  /// the scene that is as grand as its [tier] of [topTier].
  factory TableScene.ofTable(
    String name, {
    required int tier,
    required int topTier,
  }) {
    final last = values.length - 1 - cafe.index;
    return values.where((scene) => scene.table == name).firstOrNull ??
        values[cafe.index + (tier * last / topTier).round().clamp(0, last)];
  }

  final String _file;

  /// The coin table it was made for.
  final String? table;

  LookArt get art => LookArt.scene(_file);
}
