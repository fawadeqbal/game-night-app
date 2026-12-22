import 'package:flutter_test/flutter_test.dart';

import '../support/fake_services.dart';
import '../support/pump_app.dart';

void main() {
  testWidgets('says which phone this is once there is a connection', (
    tester,
  ) async {
    final fakes = FakeServices(account: ali);
    fakes.connectivity.online.value = false;
    await pumpApp(tester, fakes);
    expect(fakes.devices.told, 0);
    fakes.connectivity.online.value = true;
    await tester.pumpAndSettle();
    expect(fakes.devices.told, 1);
  });

  testWidgets('says nothing before someone is signed in', (tester) async {
    final fakes = FakeServices();
    await pumpApp(tester, fakes);
    expect(fakes.devices.told, 0);
  });
}
