import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:gn_domain/src/progress/progress.dart';

part 'reward.freezed.dart';

/// Something to wear or play with: a dice skin, board, frame, title, sound or
/// sticker pack.
@freezed
abstract class LookId with _$LookId {
  const factory LookId(String kind, String id) = _LookId;

  const LookId._();

  /// Reads `dice:gold`, the form the server stores.
  factory LookId.parse(String text) {
    final colon = text.indexOf(':');
    if (colon < 1) throw FormatException('Not a look: $text');
    return LookId(text.substring(0, colon), text.substring(colon + 1));
  }

  @override
  String toString() => '$kind:$id';
}

/// Anything a player can be given. Every prize, claim and purchase in the app
/// is one of these, so they all show the same way.
@freezed
abstract class Reward with _$Reward {
  const factory Reward({
    @Default(Money()) Money money,

    /// Consumables by id, such as `freeze` or `box_gold`.
    @Default(<String, int>{}) Map<String, int> items,
    LookId? look,
  }) = _Reward;
}
