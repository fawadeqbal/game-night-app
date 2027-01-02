import 'package:gn_core/gn_core.dart';
import 'package:gn_data/src/remote/backend.dart';
import 'package:gn_data/src/remote/json.dart';
import 'package:gn_domain/gn_domain.dart';

final class SupabaseGameMoves implements GameMoves {
  const SupabaseGameMoves(this._backend);

  final Backend _backend;

  @override
  Future<Result<Json>> rollDoubleSix(String roomId, {int? seen}) =>
      _play('dice_roll', roomId, {'p_seen': seen});

  @override
  Future<Result<Json>> rerollDoubleSix(String roomId, {int? seen}) =>
      _play('dice_reroll', roomId, {'p_seen': seen});

  @override
  Future<Result<Json>> rollSnakes(String roomId, {int? seen}) =>
      _play('snakes_roll', roomId, {'p_seen': seen});

  @override
  Future<Result<Json>> rollLudo(String roomId, {int? seen}) =>
      _play('ludo_roll', roomId, {'p_seen': seen});

  @override
  Future<Result<Json>> moveLudo(String roomId, int piece, {int? seen}) =>
      _play('ludo_pick', roomId, {'p_piece': piece, 'p_seen': seen});

  @override
  Future<Result<Json>> moveKat(String roomId, Json move) =>
      _play('kat_move', roomId, {'p_move': move});

  @override
  Future<Result<void>> offerKatDraw(String roomId) =>
      _backend.run('kat_draw', {'p_room': roomId, 'p_act': 'offer'});

  @override
  Future<Result<void>> answerKatDraw(String roomId, {required bool accept}) =>
      _backend.run('kat_draw', {
        'p_room': roomId,
        'p_act': accept ? 'accept' : 'decline',
      });

  @override
  Future<Result<void>> resignKat(String roomId) =>
      _backend.run('kat_resign', {'p_room': roomId});

  @override
  Future<Result<Json>> markTicTacToe(String roomId, int cell, {int? seen}) =>
      _play('tic_tac_toe_mark', roomId, {'p_cell': cell, 'p_seen': seen});

  @override
  Future<Result<Json>> playCards(String roomId, Json move, {int? seen}) =>
      _play('card_act', roomId, {'p_act': move, 'p_seen': seen});

  @override
  Future<Result<Json>> shootArrow(String roomId, Json shot, {int? seen}) =>
      _play('archery_shoot', roomId, {'p_shot': shot, 'p_seen': seen});

  @override
  Future<Result<Json>> shootCarrom(String roomId, Json shot) =>
      _play('carrom_shot', roomId, {'p_shot': shot});

  @override
  Future<Result<void>> playForLate(String roomId) =>
      _backend.run('room_auto_roll', {'p_room': roomId});

  @override
  Future<Result<void>> skipTurn(String roomId) =>
      _backend.run('room_skip_turn', {'p_room': roomId});

  Future<Result<Json>> _play(String name, String roomId, Json params) =>
      _backend.rpc(name, params: {'p_room': roomId, ...params}, decode: asJson);
}
