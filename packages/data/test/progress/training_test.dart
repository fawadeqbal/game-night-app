import 'package:gn_core/gn_core.dart';
import 'package:gn_data/gn_data.dart';
import 'package:test/test.dart';

import '../helpers.dart';
import '../sync/fake_app.dart';

Map<String, Object?> _answer({
  Map<String, int> stars = const {},
  Map<String, int> paid = const {},
  int? won,
}) => {
  'stars': stars,
  'paid': paid,
  'prizes': [100, 200, 300],
  'won': ?won,
};

void main() {
  late FakeApp app;
  late SupabaseTrainingRepository training;

  setUp(() async {
    app = FakeApp();
    training = SupabaseTrainingRepository(app.backend);
    await app.signIn('me');
  });
  tearDown(() => app.dispose());

  test('stars and prizes are read', () async {
    app.answers['my_training'] = (_) =>
        _answer(stars: {'carrom-1-01': 3, 'carrom-1-02': 1}, paid: {'1': 80});
    final mine = (await training.mine().load()).value;
    expect(mine.stars, {'carrom-1-01': 3, 'carrom-1-02': 1});
    expect(mine.prizeOf(1), 80, reason: 'what it paid, not what it pays now');
    expect(mine.prizeOf(2), 200);
    expect(mine.prizeOf(4), isNull);
  });

  test('a solved challenge sends its shots, and its answer is kept', () async {
    final shots = [
      {'x': 272.0, 'y': 860.0, 'vx': -360.51, 'vy': -1249.01},
    ];
    app.answers['training_save'] = (sent) {
      expect(sent, {'p_id': 'carrom-1-01', 'p_shots': shots});
      return _answer(stars: {'carrom-1-01': 3}, paid: {'1': 100}, won: 100);
    };
    expect((await training.save('carrom-1-01', shots)).value, 100);
    final copy = await training.mine().watch().first;
    expect(copy?.value.stars, {'carrom-1-01': 3});
    expect(copy?.value.paid, {1: 100});
  });

  test('shots that solve nothing are refused', () async {
    app.answers['training_save'] = (_) =>
        const Refusal("Those shots don't solve it", code: '22023');
    expect(
      (await training.save('carrom-1-01', const [])).failure,
      isA<RuleFailure>(),
    );
  });
}
