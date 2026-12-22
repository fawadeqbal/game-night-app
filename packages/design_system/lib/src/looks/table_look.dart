import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:gn_design_system/src/looks/look_art.dart';

/// The table of a premium board: drawn from pictures instead of plain felt in
/// a plain rim.
enum TableLook {
  onyx(
    cloth: [Color(0x40504858), Color(0x33141218), Color(0x99000000)],
    rim: Color(0xFF121015),
    hasMiddle: true,
  ),
  mughal(
    cloth: [Color(0xFF23906A), Color(0xFF11614A), Color(0xFF083527)],
    rim: Color(0xFFF3EFE6),
    clothTile: 46,
    repeat: 48,
    isHalfOver: true,
    motif: (size: Size(250, 84), isAbove: false),
  ),
  truck(
    cloth: [Color(0xFF17A3B0), Color(0xFF0B6F86), Color(0xFF083F5E)],
    rim: Color(0xFFE01F2D),
    repeat: 48,
    hasMiddle: true,
    motif: (size: Size(300, 96), isAbove: true),
  );

  const TableLook({
    required this.cloth,
    required this.rim,
    this.clothTile,
    this.repeat,
    this.isHalfOver = false,
    this.hasMiddle = false,
    this.motif,
  });

  /// From the middle outward, over the cloth's picture.
  final List<Color> cloth;

  /// Shows until the pictures are read.
  final Color rim;

  /// How big one piece of a cloth that repeats is. Without it the picture
  /// covers the table.
  final double? clothTile;

  /// The length of the piece the edge is made of. Null for one that looks the
  /// same all along.
  final double? repeat;

  /// The edge ends half a piece further, because its corners are mirrored.
  final bool isHalfOver;

  /// Something lies under the dice.
  final bool hasMiddle;

  /// What stands above or below the dice.
  final ({Size size, bool isAbove})? motif;

  /// How wide the rim is drawn, over the edge of the felt.
  static const double rimWidth = 20;

  /// The corners' pictures, and how much of the edge they are.
  static const double corner = 50;

  bool get hasCloth => this != truck;

  LookArt get cornerArt => LookArt.of(name, 'corner');
  LookArt get edgeArt => LookArt.of(name, 'edge');
  LookArt get clothArt => LookArt.of(name, 'cloth');
  LookArt get middleArt => LookArt.of(name, 'middle');
  LookArt get motifArt => LookArt.of(name, 'motif');

  /// Not of the dice table, but it comes with it.
  LookArt get carromArt => LookArt.of(name, 'carrom');
  LookArt get strikerArt => LookArt.of(name, 'striker');

  List<LookArt> get tableArt => [
    cornerArt,
    edgeArt,
    if (hasCloth) clothArt,
    if (hasMiddle) middleArt,
    if (motif != null) motifArt,
  ];

  /// Tells when another picture of the dice table is read.
  Listenable get onTableArt => Listenable.merge(tableArt);
}
