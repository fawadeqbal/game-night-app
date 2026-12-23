import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_night/app/player_avatar.dart';
import 'package:game_night/app/player_looks.dart';
import 'package:game_night/app/services.dart';
import 'package:gn_design_system/gn_design_system.dart';

import '../support/fake_services.dart';
import '../support/profile_samples.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late FakeServices fakes;
  late ProviderContainer container;

  setUp(() {
    fakes = FakeServices(account: ali);
    fakes.profile
      ..look = sampleLook.copyWith(frame: 'gold')
      ..faces['sara'] = 'old.jpg';
    container = ProviderContainer(
      overrides: [servicesProvider.overrideWithValue(fakes.services)],
    );
    addTearDown(container.dispose);
  });

  test('a change of another player shows while they are on a screen', () async {
    final frames = <AvatarFrame>[];
    container
      ..listen(
        playerFrameProvider('sara'),
        (_, frame) => frames.add(frame),
        fireImmediately: true,
      )
      ..listen(playerPhotoProvider('sara'), (_, _) {});
    await pumpEventQueue();
    expect(frames, [AvatarFrame.none, AvatarFrame.gold]);

    fakes.profile
      ..look = sampleLook.copyWith(frame: 'fire')
      ..faces['sara'] = 'new.jpg';
    await pumpEventQueue();
    expect(frames.last, AvatarFrame.gold);

    fakes.online.looks.value = 'sara';
    await pumpEventQueue();
    // Straight from one to the other, without a moment of none.
    expect(frames, [AvatarFrame.none, AvatarFrame.gold, AvatarFrame.fire]);
    expect(container.read(photosProvider)['sara'], 'new.jpg');
  });

  test('nobody asks about a player who was on no screen', () async {
    container.listen(playerFrameProvider('sara'), (_, _) {});
    await pumpEventQueue();
    fakes.online.looks.value = 'omar';
    await pumpEventQueue();
    expect(container.read(looksProvider).keys, ['sara']);
  });
}
