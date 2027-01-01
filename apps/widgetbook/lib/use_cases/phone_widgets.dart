import 'package:gn_design_system/gn_design_system.dart';
import 'package:material_ui/material_ui.dart';

/// Widgets as they lie on a phone's home screen.
class _Screen extends StatelessWidget {
  const _Screen(this.widgets);

  final List<(PhoneWidgetSize, Widget)> widgets;

  static const _gap = 13.0;

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: GameColors.of(context).line,
    child: Align(
      alignment: Alignment.topCenter,
      child: Padding(
        padding: const EdgeInsets.all(_gap),
        child: Wrap(
          spacing: 364 - 340,
          runSpacing: _gap,
          children: [
            for (final (size, child) in widgets)
              SizedBox.fromSize(size: size.size, child: child),
          ],
        ),
      ),
    ),
  );
}

const _small = PhoneWidgetSize.small;
const _wide = PhoneWidgetSize.wide;
const _big = PhoneWidgetSize.big;
const _days = ['Day 1', 'Day 2', 'Day 3', 'Day 4', 'Today', 'Day 6', 'Day 7'];
const _daysAfter = [
  'Day 1',
  'Day 2',
  'Day 3',
  'Day 4',
  'Day 5',
  'Day 6',
  'Day 7',
];

const _daily = DailyWidgetWords(
  streak: 4,
  streakLabel: 'day streak',
  title: '4-day streak',
  detail: '60 coins today',
  hasCoins: true,
  done: 4,
  days: _days,
  claim: 'Claim day 5',
  claimShort: 'Claim',
);

const _claimed = DailyWidgetWords(
  streak: 5,
  streakLabel: 'day streak',
  title: '5-day streak',
  detail: 'Come back tomorrow for 80 coins',
  done: 5,
  days: _daysAfter,
);

const _frozen = DailyWidgetWords(
  streak: 4,
  streakLabel: 'day streak',
  title: '4-day streak',
  detail: 'A streak freeze keeps your streak',
  isFrozen: true,
  done: 4,
  days: _days,
  claim: 'Claim day 5',
  claimShort: 'Claim',
);

const _goals = GoalsWidgetWords(
  title: "Today's challenges",
  count: '1 of 3',
  goals: [
    (name: 'Play 3 games', state: '2 of 3', share: 2 / 3),
    (name: 'Win 2 games', state: 'Done', share: 1),
    (
      name: 'Climb 3 ladders in Snakes and ladders',
      state: '1 of 3',
      share: 1 / 3,
    ),
  ],
);

const _games = [
  (look: GameLook.doubleSix, name: 'Double six', location: '/a'),
  (look: GameLook.snakes, name: 'Snakes', location: '/b'),
  (look: GameLook.carrom, name: 'Carrom', location: '/c'),
  (look: GameLook.kat, name: 'Kat', location: '/d'),
  (look: GameLook.ludo, name: 'Ludo', location: '/e'),
  (look: GameLook.ticTacToe, name: 'Tic tac toe', location: '/f'),
];

const _pick = PlayPhoneWidget.wide(
  title: 'Pick a game',
  play: 'Quick play',
  location: '/',
  games: _games,
);

Widget playPhoneWidgetUseCase(BuildContext context) => const _Screen([
  (_small, PlayPhoneWidget.small(play: 'Play', location: '/')),
  (
    _small,
    NewsPhoneWidget(
      title: "Sara's room",
      detail: 'Your game is waiting',
      action: 'Carry on',
      look: GameLook.doubleSix,
      size: _small,
    ),
  ),
  (_wide, _pick),
  (
    _wide,
    NewsPhoneWidget(
      title: 'Game Night',
      detail: 'Sign in to see your streak, your friends and your cups here.',
      action: 'Sign in',
      size: _wide,
    ),
  ),
]);

Widget dailyPhoneWidgetUseCase(BuildContext context) => const _Screen([
  (_small, DailyPhoneWidget(_daily, size: _small)),
  (_small, DailyPhoneWidget(_claimed, size: _small)),
  (_small, DailyPhoneWidget(_frozen, size: _small)),
  (
    _small,
    NewsPhoneWidget(
      title: 'Game Night',
      detail: 'Open the app once to fill this in.',
      action: null,
      size: _small,
    ),
  ),
  (_wide, DailyPhoneWidget(_daily, size: _wide)),
  (_wide, DailyPhoneWidget(_claimed, size: _wide)),
]);

Widget goalsPhoneWidgetUseCase(BuildContext context) => const _Screen([
  (_wide, GoalsPhoneWidget(_goals)),
  (
    _wide,
    GoalsPhoneWidget(
      GoalsWidgetWords(
        title: "Today's challenges",
        count: '',
        goals: [],
        note: 'Three new challenges are ready.',
      ),
    ),
  ),
]);

RankPhoneWidget _rank(PhoneWidgetSize size) => RankPhoneWidget(
  look: TierLook.silver,
  tier: 'Silver',
  left: '9 days left',
  standing: '460 points · #9 of 41',
  next: '240 points to Gold',
  share: .4,
  play: 'Play ranked',
  size: size,
);

Widget rankPhoneWidgetUseCase(BuildContext context) =>
    _Screen([(_small, _rank(_small)), (_wide, _rank(_wide))]);

CupPhoneWidget _cup(PhoneWidgetSize size) => CupPhoneWidget(
  name: 'Friday cup',
  lead: 'Next one',
  big: 'Friday',
  when: 'Dec 25, 8:00 PM',
  detail: 'Double six dice · Dec 25, 8:00 PM',
  champion: 'Last champion: Sara',
  action: size == _small ? null : 'Join cup',
  size: size,
);

Widget cupPhoneWidgetUseCase(BuildContext context) => _Screen([
  (_small, _cup(_small)),
  const (
    _small,
    CupPhoneWidget(
      name: 'Friday cup',
      lead: '',
      big: 'Match ready',
      when: 'Semi-final',
      action: 'Open match',
      size: _small,
    ),
  ),
  (
    _wide,
    CupPhoneWidget(
      name: 'Friday cup',
      lead: 'Starts in',
      until: DateTime(2026, 12, 25, 20),
      when: 'Today, 8:00 PM',
      detail: 'Double six · Today, 8:00 PM',
      champion: 'Last champion: Sara',
      action: 'Join cup',
      size: _wide,
    ),
  ),
]);

final _sara = (name: 'Sara', color: GameAvatar.colors[0]);
final _omar = (name: 'Omar', color: GameAvatar.colors[1]);
final _hina = (name: 'Hina', color: GameAvatar.colors[2]);

FriendsPhoneWidget _friends(List<WidgetFriendNews> news) => FriendsPhoneWidget(
  title: 'Friends',
  news: news,
  friends: [_sara, _omar, _hina],
  quiet: 'Nobody is playing',
  quietNote: 'Start a game and invite them',
  action: 'Create a room',
);

final _news = [
  (
    friend: _sara,
    title: "Sara's room",
    detail: 'Sara invited you',
    action: 'Join',
    location: '/a',
    isGame: false,
  ),
  (
    friend: _omar,
    title: 'Omar is playing',
    detail: 'Carrom',
    action: 'Watch',
    location: '/b',
    isGame: true,
  ),
];

Widget friendsPhoneWidgetUseCase(BuildContext context) =>
    _Screen([(_wide, _friends(_news)), (_wide, _friends(const []))]);

final _all = AllPhoneWidget(
  name: 'Fatima',
  color: GameAvatar.colors[3],
  level: 'Level 12',
  coins: '2,450',
  daily: _daily,
  goals: _goals,
  play: 'Play',
  dailyLocation: '/daily',
  playLocation: '/play',
);

Widget allPhoneWidgetUseCase(BuildContext context) => _Screen([(_big, _all)]);

/// How each looks in the phone's list of widgets, by the name of its picture.
final phoneWidgetPreviews = <String, (PhoneWidgetSize, Widget)>{
  'play': (_small, const PlayPhoneWidget.small(play: 'Play', location: '/')),
  'play_wide': (_wide, _pick),
  'daily': (_small, const DailyPhoneWidget(_daily, size: _small)),
  'daily_wide': (_wide, const DailyPhoneWidget(_daily, size: _wide)),
  'goals': (_wide, const GoalsPhoneWidget(_goals)),
  'rank': (_small, _rank(_small)),
  'rank_wide': (_wide, _rank(_wide)),
  'cup': (_small, _cup(_small)),
  'cup_wide': (_wide, _cup(_wide)),
  'friends': (_wide, _friends(_news)),
  'all': (_big, _all),
};
