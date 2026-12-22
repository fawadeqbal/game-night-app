import 'package:gn_domain/gn_domain.dart';
import 'package:test/test.dart';

void main() {
  test('a season ends at midnight in Pakistan', () {
    expect(SeasonMonth.parse('2026-11').end, DateTime.utc(2026, 11, 30, 19));
    expect(SeasonMonth.parse('2026-12').end, DateTime.utc(2026, 12, 31, 19));
  });

  test('earlier seasons go back over the new year', () {
    final season = SeasonMonth.parse('2026-02');
    expect(season.before(0), season);
    expect(season.before(1).id, '2026-01');
    expect(season.before(2).id, '2025-12');
    expect(season.before(14).id, '2024-12');
  });

  test('only a month is a season', () {
    expect(SeasonMonth.isId('2026-12'), isTrue);
    expect(SeasonMonth.isId('2026-13'), isFalse);
    expect(SeasonMonth.isId('rewards'), isFalse);
  });

  test('a tier fills up until the next one', () {
    expect(RankTier.bronze.next, RankTier.silver);
    expect(RankTier.silver.progress(300), 0);
    expect(RankTier.silver.progress(500), .5);
    expect(RankTier.diamond.next, isNull);
    expect(RankTier.diamond.progress(1200), 1);
  });
}
