import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:gn_data/src/nearby/close/close_radio.dart';
import 'package:gn_domain/gn_domain.dart';

/// The code a phone shows for a few minutes.
abstract final class CloseCode {
  static const length = 8;
  static const _letters =
      'ABCDEFGHJKMNPQRSTUVWXYZabcdefghjkmnpqrstuvwxyz23456789';
  static final _shape = RegExp('^[$_letters]{$length}\$');

  static String next(Random chance) => [
    for (var at = 0; at < length; at++)
      _letters[chance.nextInt(_letters.length)],
  ].join();

  static bool isOne(String text) => _shape.hasMatch(text);
}

/// Cuts a note into what fits a [CloseRadio]. Each piece starts with the code
/// of its sender, the number of the note, its own number and how many there are.
abstract final class CloseParcels {
  static const _head = CloseCode.length + 3;
  static const _room = CloseRadio.mostBytes - _head;

  /// More than any note has. Keeps a broken phone from filling the memory.
  static const mostPieces = 12;

  static List<Uint8List> cut(String from, int number, NearbyNote note) {
    final bytes = utf8.encode(jsonEncode(note));
    final count = max(1, (bytes.length / _room).ceil());
    if (count > mostPieces) {
      throw ArgumentError.value(note, 'note', 'is too long');
    }
    return [
      for (var at = 0; at < count; at++)
        Uint8List.fromList([
          ...ascii.encode(from),
          number & 0xff,
          at,
          count,
          ...bytes.sublist(at * _room, min(bytes.length, (at + 1) * _room)),
        ]),
    ];
  }
}

/// Puts the pieces from one phone together. They come in order, so a piece out
/// of place means that the note before it broke off.
final class CloseMailbox {
  final _coming = <String, (int number, List<int> bytes, int next)>{};

  /// Who wrote the piece, and the note once it is whole. Null when it isn't
  /// one of ours.
  (String from, NearbyNote? note)? take(Uint8List piece) {
    if (piece.length < CloseParcels._head) return null;
    final from = latin1.decode(piece.sublist(0, CloseCode.length));
    if (!CloseCode.isOne(from)) return null;
    final [number, at, count] = piece.sublist(
      CloseCode.length,
      CloseParcels._head,
    );
    if (count == 0 || count > CloseParcels.mostPieces || at >= count) {
      return null;
    }
    final before = at == 0 ? (number, const <int>[], 0) : _coming.remove(from);
    if (before == null || before.$1 != number || before.$3 != at) {
      return (from, null);
    }
    final bytes = [...before.$2, ...piece.sublist(CloseParcels._head)];
    if (at + 1 < count) {
      _coming[from] = (number, bytes, at + 1);
      return (from, null);
    }
    _coming.remove(from);
    try {
      return (from, jsonDecode(utf8.decode(bytes)) as NearbyNote);
    } on Object {
      return (from, null);
    }
  }

  void forget(String from) => _coming.remove(from);

  void clear() => _coming.clear();
}
