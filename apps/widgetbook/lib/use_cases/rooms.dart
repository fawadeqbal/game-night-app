import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_widgetbook/use_cases/on_felt.dart';
import 'package:material_ui/material_ui.dart';

Widget openRoomUseCase(BuildContext context) => OnFelt(
  children: [
    OpenRoomCard(
      picture: const GameArt(GameLook.doubleSix),
      name: "Sara's table",
      detail: 'Double six dice · Sara',
      rules: '2 dice · 5 rolls each',
      seats: '1/4',
      seatsLabel: '1 of 4 seats taken',
      stake: CoinText(CoinText.amount(100)),
      isFree: false,
      onPressed: () {},
      action: RowButton(label: 'Join', isAccent: true, onPressed: () {}),
    ),
  ],
);

Widget roomRowUseCase(BuildContext context) => OnFelt(
  children: [
    GameCard(
      child: SwipeActions(
        end: [
          SwipeAction(
            label: 'Leave',
            icon: GameIcons.swipeLeave,
            tone: SwipeTone.red,
            onSelected: () {},
          ),
        ],
        child: RoomRow(
          name: 'Friday night',
          detail: 'Kat · 4 players · KAT234',
          status: 'Playing',
          mood: RoomMood.playing,
          onPressed: () {},
        ),
      ),
    ),
  ],
);

Widget liveCountsUseCase(BuildContext context) => OnFelt(
  children: [
    const LiveCounts(['3 online', '2 in games']),
    FeltButton.gold(
      label: 'New room',
      icon: const GameIcon(GameIcons.play),
      onPressed: () {},
    ),
    FeltButton(label: 'Open rooms', count: 3, onPressed: () {}),
    const GameCard(child: Center(child: Radar())),
  ],
);
