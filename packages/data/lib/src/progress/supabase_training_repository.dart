import 'package:gn_core/gn_core.dart';
import 'package:gn_data/src/remote/backend.dart';
import 'package:gn_data/src/remote/json.dart';
import 'package:gn_domain/gn_domain.dart';

final class SupabaseTrainingRepository implements TrainingRepository {
  const SupabaseTrainingRepository(this._backend);

  final Backend _backend;

  @override
  Kept<Training> mine() => _backend.kept('my_training', decode: _training);

  @override
  Future<Result<int>> save(
    String challenge,
    List<Map<String, Object?>> shots,
  ) => _backend.rpc(
    'training_save',
    params: {'p_id': challenge, 'p_shots': shots},
    decode: (answer) => asJson(answer).integer('won'),
  );
}

Training _training(Object? answer) {
  final json = asJson(answer);
  return Training(
    stars: {
      for (final MapEntry(:key, :value) in asJson(json['stars']).entries)
        key: (value! as num).toInt(),
    },
    paid: {
      for (final MapEntry(:key, :value) in asJson(json['paid']).entries)
        int.parse(key): (value! as num).toInt(),
    },
    prizes: [for (final coins in asValues<num>(json['prizes'])) coins.toInt()],
  );
}
