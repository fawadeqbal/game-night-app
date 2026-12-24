import 'package:gn_design_system/src/game/table_scene.dart';
import 'package:gn_design_system/src/looks/avatar_frame.dart';
import 'package:gn_design_system/src/looks/dice_skin.dart';
import 'package:gn_design_system/src/looks/look_art.dart';
import 'package:gn_design_system/src/looks/ludo_look.dart';
import 'package:gn_design_system/src/looks/table_look.dart';

/// Reads the pictures of every premium look and every card, for a test that shows them.
Future<void> loadAllLookArt() => Future.wait(
  [
    for (final skin in DiceSkin.values) ...[?skin.art, ?skin.shine],
    for (final frame in AvatarFrame.values) ?frame.art,
    for (final table in TableLook.values) ...[
      ...table.tableArt,
      table.carromArt,
      table.strikerArt,
    ],
    for (final look in LudoLook.values) look.board,
    for (final scene in TableScene.values) scene.art,
    LudoLook.pieces,
    LudoLook.shadow,
  ].map((LookArt art) => art.load()),
);
