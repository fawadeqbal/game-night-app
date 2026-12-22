import 'package:gn_design_system/src/color/game_colors.dart';
import 'package:gn_design_system/src/color/oklab.dart';
import 'package:material_ui/material_ui.dart';

/// The colour pair of each group in the menu (`.mgrp.g-*`), leaning towards
/// the board so it suits every one.
enum MenuHue {
  play(Color(0xFFFFB547), Color(0xFFF2663F)),
  rewards(Color(0xFF3FD68F), Color(0xFF12A07F)),
  shop(Color(0xFFFF7EB6), Color(0xFFC34BD8)),
  friends(Color(0xFF5CB8FF), Color(0xFF4A63F0)),
  you(Color(0xFFB59CFF), Color(0xFF7A5CE0));

  const MenuHue(this._from, this._to);

  final Color _from;
  final Color _to;

  static const _share = .84;

  Color from(GameColors c) => mixOklab(_from, c.board.palette.felt, _share);
  Color to(GameColors c) => mixOklab(_to, c.board.palette.felt, _share);
}
