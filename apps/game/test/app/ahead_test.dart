import 'package:flutter_test/flutter_test.dart';

import '../support/fake_services.dart';
import '../support/pump_app.dart';
import '../support/samples.dart';
import '../support/store_samples.dart';

void main() {
  testWidgets('gets the shop while the player is still at home', (
    tester,
  ) async {
    final fakes = FakeServices(account: ali);
    fakes.progress.kept.value = sampleProgress();
    await pumpApp(tester, fakes);
    expect(fakes.store.keptStore.loads, 1);
  });

  testWidgets('leaves what is on the phone already to the page', (
    tester,
  ) async {
    final fakes = FakeServices(account: ali);
    fakes.progress.kept.value = sampleProgress();
    fakes.store.keptStore.value = sampleStore;
    await pumpApp(tester, fakes);
    expect(fakes.store.keptStore.loads, 0);
  });

  testWidgets('asks for nothing without a player', (tester) async {
    final fakes = FakeServices();
    await pumpApp(tester, fakes);
    expect(fakes.store.keptStore.loads, 0);
  });
}
