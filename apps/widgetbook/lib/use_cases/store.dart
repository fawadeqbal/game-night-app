import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_widgetbook/use_cases/on_felt.dart';
import 'package:material_ui/material_ui.dart';

Widget _price(String price, {required bool isGems}) => ConfirmButton(
  label: price,
  confirmLabel: 'Tap to buy',
  spokenLabel: 'Buy for $price ${isGems ? 'gems' : 'coins'}',
  kind: isGems ? GameButtonKind.gem : GameButtonKind.gold,
  icon: isGems ? const GemIcon(size: 18) : const CoinIcon(size: 18),
  onConfirmed: () {},
);

Widget boxTileUseCase(BuildContext context) => OnFelt(
  children: [
    TileGrid(
      columns: isLargeText(context) ? 1 : 3,
      children: [
        for (final kind in GiftBoxKind.values.take(
          isLargeText(context) ? 1 : 3,
        ))
          BoxTile(
            kind: kind,
            name: 'Box',
            count: '×2',
            insideLabel: 'Inside',
            insideSpoken: 'What is inside',
            onInside: () {},
            action: GameButton(
              label: 'Open',
              kind: GameButtonKind.gold,
              isTight: true,
              fullWidth: true,
              onPressed: () {},
            ),
          ),
      ],
    ),
  ],
);

Widget offerRowUseCase(BuildContext context) => OnFelt(
  children: [
    OfferRow(
      look: OfferLook.gold,
      emoji: '🎁',
      title: 'Free gift',
      detail: '50 coins, free every few hours',
      action: GameButton(
        label: 'Claim',
        kind: GameButtonKind.primary,
        fullWidth: true,
        onPressed: () {},
      ),
    ),
    Tagged(
      tag: 'One time only',
      alignment: AlignmentDirectional.topStart,
      child: OfferRow(
        look: OfferLook.hero,
        emoji: '👑',
        title: 'Starter pack',
        action: _price('20', isGems: true),
        child: const RewardChips(
          spokenLabel: '1500 coins, 3 re-rolls',
          coins: 1500,
          items: [('🎲', 3)],
          isOnDark: true,
        ),
      ),
    ),
    OfferRow(
      emoji: '🚀',
      count: '×2',
      title: 'Coin boost',
      detail: 'Your next 3 games pay double.',
      action: _price('150', isGems: false),
    ),
  ],
);

Widget rewardChipsUseCase(BuildContext context) => const OnFelt(
  children: [
    GameCard(
      child: RewardChips(
        spokenLabel: '150 coins, 3 gems, 2 boosts, Gold',
        coins: 150,
        gems: 3,
        items: [('🚀', 2)],
        look: 'Gold',
      ),
    ),
  ],
);

Widget oddsRowUseCase(BuildContext context) => const OnFelt(
  children: [
    GameCard(
      child: Column(
        spacing: Space.x6,
        children: [
          OddsRow(
            prize: RewardChips(spokenLabel: '100 coins', coins: 100),
            chance: '40%',
          ),
          OddsRow(prize: RowWords('A look you do not own'), chance: '5%'),
        ],
      ),
    ),
  ],
);

Widget activityRowUseCase(BuildContext context) => OnFelt(
  children: [
    ActivityRow(
      emoji: '🏆',
      title: 'Win 25 games',
      share: 1,
      status: '25/25',
      reward: const RewardChips(
        spokenLabel: '300 coins, 5 gems',
        coins: 300,
        gems: 5,
      ),
      tiers: const TierDots(count: 5, done: 1, label: 'Tier 2 of 5'),
      action: GameButton(
        label: 'Claim',
        kind: GameButtonKind.gold,
        isTight: true,
        fullWidth: true,
        onPressed: () {},
      ),
    ),
    const ActivityRow(
      emoji: '🎲',
      title: 'Play 15 games',
      share: .6,
      status: '9/15',
      reward: RewardChips(spokenLabel: '150 coins', coins: 150),
    ),
    const ActivityRow(
      emoji: '🎯',
      title: 'Roll a double six',
      share: 1,
      status: 'Claimed',
      reward: RewardChips(spokenLabel: '30 coins', coins: 30),
    ),
  ],
);

Widget dailyCardUseCase(BuildContext context) => OnFelt(
  children: [
    DailyCard(
      title: 'Daily reward, day 3',
      detail: '30 coins',
      done: 2,
      note: 'A streak freeze keeps your streak.',
      action: GameButton(
        label: 'Claim',
        kind: GameButtonKind.gold,
        isTight: true,
        fullWidth: true,
        onPressed: () {},
      ),
    ),
    const DailyCard(
      title: '3-day streak',
      detail: 'Come back tomorrow for the next reward',
      done: 3,
      action: null,
    ),
  ],
);

Widget challengeLineUseCase(BuildContext context) => OnFelt(
  children: [
    GameCard(
      child: Column(
        spacing: Space.x12,
        children: [
          ChallengeLine(
            emoji: '🎲',
            title: 'Play 3 games',
            share: 1 / 3,
            status: '1/3',
            reward: '+40 XP',
            action: GameButton(
              label: 'Free swap',
              kind: GameButtonKind.secondary,
              onPressed: () {},
            ),
          ),
          const ChallengeLine(
            emoji: '🎯',
            title: 'Hit 2 double sixes',
            share: 1,
            status: 'Done',
            reward: '+50 XP',
          ),
        ],
      ),
    ),
  ],
);

Widget playCardUseCase(BuildContext context) => OnFelt(
  children: [
    PlayCard(
      kind: PlayCardKind.lucky,
      emoji: '🎲',
      title: 'Lucky dice',
      detail: '3 free plays left today',
      action: 'Play',
      onPressed: () {},
    ),
    PlayCard(
      kind: PlayCardKind.calendar,
      emoji: '📅',
      title: 'December calendar',
      detail: 'Come back tomorrow',
      action: '8/31',
      isReady: false,
      onPressed: () {},
    ),
  ],
);

Widget calendarTileUseCase(BuildContext context) => OnFelt(
  children: [
    CalendarHero(
      title: 'Day 9',
      detail: 'A rare reward is waiting',
      isRare: true,
      reward: const RewardChips(
        spokenLabel: '65 coins',
        coins: 65,
        isOnDark: true,
      ),
      action: GameButton(
        label: 'Claim',
        kind: GameButtonKind.gold,
        isTight: true,
        fullWidth: true,
        onPressed: () {},
      ),
    ),
    const TileGrid(
      children: [
        CalendarTile(
          day: '8',
          picture: GemIcon(size: 28),
          label: '3 gems',
          spokenLabel: 'Day 8, 3 gems, collected',
          state: CalendarTileState.taken,
        ),
        CalendarTile(
          day: '9',
          picture: CoinIcon(size: 28),
          label: '65 coins',
          spokenLabel: 'Day 9, 65 coins, ready now',
          state: CalendarTileState.now,
        ),
        CalendarTile(
          day: '10',
          picture: EmojiPicture('🎁'),
          label: 'Golden box',
          spokenLabel: 'Day 10, Golden box, rare',
          state: CalendarTileState.later,
          rareLabel: 'Rare',
        ),
      ],
    ),
  ],
);

Widget luckyTableUseCase(BuildContext context) => OnFelt(
  children: [
    const PayTable(
      rows: [('Triple!', '80 coins and 2 gems'), ('Pair', '30 coins')],
      lit: 1,
    ),
    LuckyTable(
      dice: const [
        (face: 4, throwId: 0, isKept: true, label: 'Die 1: 4'),
        (face: 4, throwId: 0, isKept: false, label: 'Die 2: 4'),
        (face: 2, throwId: 0, isKept: false, label: 'Die 3: 2'),
      ],
      keepLabel: 'Keep',
      keptLabel: 'Kept',
      onPressed: (_) {},
    ),
  ],
);

Widget referralHeroUseCase(BuildContext context) => const OnFelt(
  children: [
    ReferralHero(
      title: 'Invite friends. You both win.',
      forYou: 'For every friend who joins, you get up to',
      yours: RewardChips(
        spokenLabel: '900 coins, 30 gems',
        coins: 900,
        gems: 30,
        isOnDark: true,
      ),
      forThem: 'and your friend gets',
      theirs: RewardChips(spokenLabel: '500 coins', coins: 500, isOnDark: true),
    ),
  ],
);

Widget referralStepUseCase(BuildContext context) => const OnFelt(
  children: [
    ReferralStep(
      number: 1,
      title: 'Your friend joins with your code',
      yourLabel: 'You get',
      yours: RewardChips(spokenLabel: '100 coins', coins: 100),
      theirLabel: 'They get',
      theirs: RewardChips(
        spokenLabel: '500 coins, 10 gems',
        coins: 500,
        gems: 10,
      ),
    ),
    GameCard(child: StepTags([('Joined', true), ('1/3 games', false)])),
  ],
);
