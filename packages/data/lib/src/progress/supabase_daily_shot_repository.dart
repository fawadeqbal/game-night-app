import 'package:gn_core/gn_core.dart';
import 'package:gn_data/src/remote/backend.dart';
import 'package:gn_data/src/remote/json.dart';
import 'package:gn_domain/gn_domain.dart';

final class SupabaseDailyShotRepository implements DailyShotRepository {
  const SupabaseDailyShotRepository(this._backend);

  final Backend _backend;

  @override
  Kept<DailyShots> mine() => _backend.kept('daily_shot', decode: _shots);

  @override
  Future<Result<DailyPay>> save(String day, List<Map<String, Object?>> shots) =>
      _backend.rpc(
        'daily_shot_save',
        params: {'p_day': day, 'p_shots': shots},
        decode: (answer) => switch (asJson(answer)) {
          final json => (
            coins: json.integer('won'),
            bonus: json.integer('bonus'),
          ),
        },
      );

  @override
  Kept<DailyBoard> board(String day) => _backend.kept(
    'daily_shot_board',
    params: {'p_day': day},
    decode: (answer) {
      final json = asJson(answer);
      return DailyBoard(
        players: json.integer('players'),
        friends: asList(json['friends'], _row),
        everyone: asList(json['everyone'], _row),
      );
    },
  );

  @override
  Future<Result<void>> remind({required bool isOn}) => _backend.rpc(
    'daily_shot_remind',
    params: {'p_on': isOn},
    decode: (_) {},
  );
}

DailyShots _shots(Object? answer) {
  final json = asJson(answer);
  final today = asJsonOrNull(json['today']);
  final last = asJsonOrNull(json['last']);
  return DailyShots(
    today: today == null ? null : _shot(today),
    ends: today?.time('ends'),
    tries: asList(
      json['tries'],
      (row) => (shots: row.integer('shots'), stars: row.integer('stars')),
    ),
    best: _best(json['best']),
    streak: json.integer('streak'),
    coins: json.integer('coins'),
    weekCoins: json.integer('weekCoins'),
    hasReminder: json.flag('reminder'),
    last: last == null
        ? null
        : PastShot(
            shot: _shot(last),
            answer: asList(last['answer'], (shot) => shot),
            best: _best(last['best']),
          ),
  );
}

DailyShot _shot(Json json) => DailyShot(
  day: json.text('day'),
  number: json.integer('number'),
  pieces: [
    for (final piece in asValues<List<Object?>>(json['pieces']))
      (
        id: (piece[0]! as num).toInt(),
        x: (piece[1]! as num).toDouble(),
        y: (piece[2]! as num).toDouble(),
      ),
  ],
  par: json.integer('par'),
);

DailyBest? _best(Object? answer) => switch (asJsonOrNull(answer)) {
  null => null,
  final json => DailyBest(
    shots: json.integer('shots'),
    attempt: json.integer('try'),
    stars: json.integer('stars'),
  ),
};

DailyRow _row(Json row) => DailyRow(
  userId: row.text('id'),
  name: row.text('name'),
  shots: row.integer('shots'),
  attempt: row.integer('try'),
  stars: row.integer('stars'),
  place: row.integer('place'),
);
