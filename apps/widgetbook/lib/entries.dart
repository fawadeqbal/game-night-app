import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_widgetbook/use_cases/archery.dart';
import 'package:gn_widgetbook/use_cases/buttons.dart';
import 'package:gn_widgetbook/use_cases/cards.dart';
import 'package:gn_widgetbook/use_cases/carrom.dart';
import 'package:gn_widgetbook/use_cases/celebrations.dart';
import 'package:gn_widgetbook/use_cases/chips.dart';
import 'package:gn_widgetbook/use_cases/clubs.dart';
import 'package:gn_widgetbook/use_cases/daily.dart';
import 'package:gn_widgetbook/use_cases/game.dart';
import 'package:gn_widgetbook/use_cases/history.dart';
import 'package:gn_widgetbook/use_cases/home.dart';
import 'package:gn_widgetbook/use_cases/kat.dart';
import 'package:gn_widgetbook/use_cases/lobby.dart';
import 'package:gn_widgetbook/use_cases/looks.dart';
import 'package:gn_widgetbook/use_cases/ludo.dart';
import 'package:gn_widgetbook/use_cases/match.dart';
import 'package:gn_widgetbook/use_cases/menu.dart';
import 'package:gn_widgetbook/use_cases/notices.dart';
import 'package:gn_widgetbook/use_cases/phone_widgets.dart';
import 'package:gn_widgetbook/use_cases/play.dart';
import 'package:gn_widgetbook/use_cases/profile.dart';
import 'package:gn_widgetbook/use_cases/radii.dart';
import 'package:gn_widgetbook/use_cases/rank.dart';
import 'package:gn_widgetbook/use_cases/replay.dart';
import 'package:gn_widgetbook/use_cases/results.dart';
import 'package:gn_widgetbook/use_cases/rooms.dart';
import 'package:gn_widgetbook/use_cases/settings.dart';
import 'package:gn_widgetbook/use_cases/setup.dart';
import 'package:gn_widgetbook/use_cases/snakes.dart';
import 'package:gn_widgetbook/use_cases/store.dart';
import 'package:gn_widgetbook/use_cases/surfaces.dart';
import 'package:gn_widgetbook/use_cases/talk.dart';
import 'package:gn_widgetbook/use_cases/tic_tac_toe.dart';
import 'package:gn_widgetbook/use_cases/tournament_page.dart';
import 'package:gn_widgetbook/use_cases/tournaments.dart';
import 'package:gn_widgetbook/use_cases/training.dart';
import 'package:material_ui/material_ui.dart';

/// One state of one component. The Widgetbook shows it, and the golden test
/// shoots it on every board in light and dark, so a component added here
/// gets both.
@immutable
final class CatalogEntry {
  const CatalogEntry(
    this.folder,
    this.component,
    this.builder, {
    required this.height,
    this.state = 'Default',
  });

  final String folder;
  final String component;
  final String state;
  final WidgetBuilder builder;

  /// How tall its golden is, on a 390 wide phone.
  final double height;

  /// The golden's file name, such as `results_screen_win`.
  String get slug => '$component $state'
      .replaceAll(' Default', '')
      .replaceAllMapped(RegExp('([a-z])([A-Z])'), (m) => '${m[1]}_${m[2]}')
      .toLowerCase()
      .replaceAll(RegExp('[^a-z0-9]+'), '_');
}

/// Every component and state, in the order the catalog lists them.
final List<CatalogEntry> catalogEntries = [
  const CatalogEntry('Buttons', 'GameButton', gameButtonsUseCase, height: 560),
  const CatalogEntry('Buttons', 'BigButton', bigButtonsUseCase, height: 740),
  const CatalogEntry(
    'Buttons',
    'Icon and felt buttons',
    iconButtonsUseCase,
    height: 260,
  ),
  const CatalogEntry('Chips', 'AmountChip', amountChipsUseCase, height: 300),
  const CatalogEntry('Chips', 'XpBar', xpBarsUseCase, height: 200),
  const CatalogEntry(
    'Chips',
    'GameAvatar and badges',
    avatarsUseCase,
    height: 200,
  ),
  const CatalogEntry('Game', 'GameFrame', gameFrameUseCase, height: 780),
  const CatalogEntry('Game', 'Die', diceUseCase, height: 260),
  const CatalogEntry(
    'Game',
    'TableCard and SwipePager',
    tablesUseCase,
    height: 420,
  ),
  const CatalogEntry('Game', 'DieButton', dieButtonUseCase, height: 300),
  const CatalogEntry('Game', 'StatusPill', statusPillUseCase, height: 300),
  const CatalogEntry('Game', 'Snakes board', snakesBoardUseCase, height: 420),
  const CatalogEntry('Game', 'Kat board', katBoardUseCase, height: 420),
  const CatalogEntry('Game', 'Carrom board', carromBoardUseCase, height: 420),
  const CatalogEntry(
    'Game',
    'Carrom bank shot',
    carromBankUseCase,
    height: 420,
  ),
  const CatalogEntry('Game', 'Carrom rail', carromRailUseCase, height: 120),
  const CatalogEntry('Game', 'Ludo board', ludoBoardUseCase, height: 420),
  const CatalogEntry(
    'Game',
    'Tic tac toe board',
    ticTacToeBoardUseCase,
    height: 420,
  ),
  const CatalogEntry(
    'Game',
    'Tic tac toe board',
    ticTacToeWinUseCase,
    state: 'Three in a row',
    height: 420,
  ),
  const CatalogEntry(
    'Game',
    'Tic tac toe hint',
    ticTacToeHintUseCase,
    height: 300,
  ),
  const CatalogEntry('Game', 'Archery wind', archeryWindUseCase, height: 260),
  const CatalogEntry('Game', 'Archery signs', archerySignsUseCase, height: 260),
  const CatalogEntry('Game', 'Playing cards', playingCardsUseCase, height: 560),
  const CatalogEntry('Game', 'Card tables', cardTablesUseCase, height: 720),
  const CatalogEntry('Game', 'Choice keys', choiceKeysUseCase, height: 420),
  const CatalogEntry('Game', 'Corner seats', cornerSeatsUseCase, height: 300),
  const CatalogEntry('Game', 'Replay bar', replayBarUseCase, height: 330),
  const CatalogEntry('Game', 'Replay mark', replayMarkUseCase, height: 230),
  const CatalogEntry('Game', 'Clip covers', clipCoversUseCase, height: 380),
  const CatalogEntry(
    'Setup',
    'Numbered steps',
    numberedStepsUseCase,
    height: 280,
  ),
  const CatalogEntry('Game', 'Round card', roundCardUseCase, height: 420),
  const CatalogEntry('Game', 'Game chip', gameChipUseCase, height: 160),
  const CatalogEntry('Training', 'Stage card', stageCardUseCase, height: 560),
  const CatalogEntry(
    'Training',
    'Lesson parts',
    lessonPartsUseCase,
    height: 440,
  ),
  const CatalogEntry('Home', 'Shot card', shotCardUseCase, height: 260),
  const CatalogEntry('Game', 'HintPill', hintPillUseCase, height: 180),
  const CatalogEntry('Game', 'QuestionBar', questionBarUseCase, height: 120),
  const CatalogEntry('Game', 'Game scenes', gameScenesUseCase, height: 680),
  const CatalogEntry('Setup', 'New room steps', setupUseCase, height: 460),
  const CatalogEntry('Setup', 'Rules of a game', ruleStepsUseCase, height: 420),
  const CatalogEntry(
    'Setup',
    'Players on one phone',
    numberedUseCase,
    height: 300,
  ),
  const CatalogEntry('Setup', 'Rule choices', ruleChoicesUseCase, height: 460),
  const CatalogEntry('Lobby', 'Invite', inviteUseCase, height: 640),
  const CatalogEntry('Lobby', 'PlayerRow', playerRowsUseCase, height: 400),
  const CatalogEntry('Lobby', 'Friend rows', friendRowsUseCase, height: 250),
  const CatalogEntry('Lobby', 'TeamTable', teamTableUseCase, height: 360),
  const CatalogEntry('Lobby', 'Waiting', waitingUseCase, height: 460),
  const CatalogEntry('Start', 'StartPage', startPageUseCase, height: 700),
  const CatalogEntry('Play', 'Turn', turnUseCase, height: 340),
  const CatalogEntry('Play', 'Roll button', rollControlUseCase, height: 300),
  const CatalogEntry('Play', 'Roll story', rollStoryUseCase, height: 380),
  const CatalogEntry('Play', 'RoomStrip', roomStripUseCase, height: 180),
  const CatalogEntry('Play', 'Voice', voiceStripUseCase, height: 240),
  const CatalogEntry('Play', 'ScoreCard', scoresUseCase, height: 460),
  const CatalogEntry('Talk', 'TalkPop', talkPopsUseCase, height: 260),
  const CatalogEntry('Talk', 'Stickers', stickersUseCase, height: 380),
  CatalogEntry('Talk', 'Chat', (_) => const ChatUseCase(), height: 560),
  const CatalogEntry('Setup', 'ActionDock', actionDockUseCase, height: 300),
  for (final result in ResultCase.values)
    CatalogEntry(
      'Results',
      'ResultScaffold',
      (context) => resultsUseCase(context, result),
      state: result.name,
      height: 1100,
    ),
  for (final moment in MomentCase.values)
    CatalogEntry(
      'Results',
      'CelebrationMoment',
      (context) => celebrationUseCase(context, moment),
      state: moment.name,
      height: 844,
    ),
  const CatalogEntry('Results', 'After a game', afterGameUseCase, height: 440),
  const CatalogEntry('Home', 'HomeScene', homeSceneUseCase, height: 420),
  const CatalogEntry('Home', 'Cards', homeCardsUseCase, height: 320),
  const CatalogEntry('Home', 'ContinueCard', continueCardsUseCase, height: 360),
  const CatalogEntry('Match', 'MatchCard', matchCardUseCase, height: 1180),
  const CatalogEntry('Match', 'ReadyCard', readyCardUseCase, height: 1000),
  const CatalogEntry('Match', 'PotCard', potCardUseCase, height: 1000),
  const CatalogEntry('Menu', 'Menu', menuUseCase, height: 960),
  const CatalogEntry('Settings', 'ChoiceField', choicesUseCase, height: 460),
  const CatalogEntry('Settings', 'LogoColorField', logoUseCase, height: 760),
  const CatalogEntry('Rooms', 'OpenRoomCard', openRoomUseCase, height: 160),
  const CatalogEntry('Rooms', 'RoomRow', roomRowUseCase, height: 180),
  const CatalogEntry('Rooms', 'LiveCounts', liveCountsUseCase, height: 320),
  const CatalogEntry(
    'Tournaments',
    'TournamentCard',
    tournamentCardUseCase,
    height: 210,
  ),
  const CatalogEntry(
    'Tournaments',
    'MatchBanner',
    matchBannerUseCase,
    height: 180,
  ),
  const CatalogEntry(
    'Tournaments',
    'TournamentHero',
    tournamentHeroUseCase,
    height: 260,
  ),
  const CatalogEntry(
    'Tournaments',
    'ChampionBanner',
    championBannerUseCase,
    height: 260,
  ),
  const CatalogEntry('Tournaments', 'Bracket', bracketUseCase, height: 360),
  const CatalogEntry(
    'Tournaments',
    'LeagueTable',
    leagueTableUseCase,
    height: 260,
  ),
  const CatalogEntry('Tournaments', 'ClubScore', clubScoreUseCase, height: 170),
  const CatalogEntry(
    'Tournaments',
    'LiveMatchRow',
    liveMatchUseCase,
    height: 190,
  ),
  const CatalogEntry(
    'Tournaments',
    'GuideSteps',
    guideStepsUseCase,
    height: 240,
  ),
  const CatalogEntry('Clubs', 'ClubHero', clubHeroUseCase, height: 150),
  const CatalogEntry('Clubs', 'ClubRow', clubRowUseCase, height: 290),
  const CatalogEntry('Clubs', 'EmblemChoice', emblemChoiceUseCase, height: 150),
  const CatalogEntry('Rank', 'RankCard', rankCardUseCase, height: 260),
  const CatalogEntry('Rank', 'Tiers and NavCard', tiersUseCase, height: 180),
  const CatalogEntry('Rank', 'SeasonCard', seasonUseCase, height: 220),
  const CatalogEntry('Rank', 'Standings', standingsUseCase, height: 300),
  const CatalogEntry('Rank', 'TierReward', tierRewardsUseCase, height: 220),
  const CatalogEntry('Rank', 'PastCard', pastSeasonUseCase, height: 180),
  const CatalogEntry('Settings', 'GameTabs', tabsUseCase, height: 460),
  const CatalogEntry('Surfaces', 'GameCard', cardUseCase, height: 160),
  const CatalogEntry('Surfaces', 'GameSheet', sheetUseCase, height: 320),
  const CatalogEntry('Surfaces', 'StatePanel', statesUseCase, height: 640),
  const CatalogEntry(
    'Surfaces',
    'ConnectionBar',
    connectionUseCase,
    height: 120,
  ),
  const CatalogEntry('Surfaces', 'ToastCard', toastsUseCase, height: 330),
  const CatalogEntry(
    'Notices',
    'NoticeRow, new',
    newNoticeRowUseCase,
    height: 270,
  ),
  const CatalogEntry('Notices', 'NoticeRow', noticeRowUseCase, height: 230),
  const CatalogEntry('Notices', 'NoticeCard', noticeCardUseCase, height: 190),
  const CatalogEntry('History', 'StatCards', statCardsUseCase, height: 130),
  const CatalogEntry('History', 'FormStrip', formStripUseCase, height: 90),
  const CatalogEntry('History', 'GameRow', gameRowUseCase, height: 180),
  const CatalogEntry('History', 'PlayerTabs', playerTabsUseCase, height: 100),
  const CatalogEntry('History', 'StatGrid', statGridUseCase, height: 140),
  const CatalogEntry('History', 'CardLine', cardLineUseCase, height: 250),
  const CatalogEntry('History', 'ScoreTable', scoreTableUseCase, height: 340),
  const CatalogEntry('Looks', 'LookTile', lookTileUseCase, height: 240),
  const CatalogEntry(
    'Looks',
    'LookTile Locked',
    lockedLookTileUseCase,
    height: 240,
  ),
  const CatalogEntry('Looks', 'DiceSkins', diceSkinsUseCase, height: 550),
  const CatalogEntry('Looks', 'AvatarFrames', framesUseCase, height: 280),
  const CatalogEntry('Looks', 'BoardPicture', boardPictureUseCase, height: 180),
  const CatalogEntry('Looks', 'BalanceCard', balanceCardUseCase, height: 180),
  const CatalogEntry('Looks', 'WalletRow', walletRowUseCase, height: 170),
  const CatalogEntry('Looks', 'FeltHeading', feltHeadingUseCase, height: 90),
  const CatalogEntry('Shop', 'BoxTile', boxTileUseCase, height: 290),
  const CatalogEntry('Shop', 'OfferRow', offerRowUseCase, height: 340),
  const CatalogEntry('Shop', 'RewardChips', rewardChipsUseCase, height: 100),
  const CatalogEntry('Shop', 'OddsRow', oddsRowUseCase, height: 170),
  const CatalogEntry('Rewards', 'ActivityRow', activityRowUseCase, height: 380),
  const CatalogEntry('Rewards', 'DailyCard', dailyCardUseCase, height: 310),
  const CatalogEntry(
    'Rewards',
    'ChallengeLine',
    challengeLineUseCase,
    height: 230,
  ),
  const CatalogEntry('Rewards', 'PlayCard', playCardUseCase, height: 200),
  const CatalogEntry(
    'Rewards',
    'CalendarTile',
    calendarTileUseCase,
    height: 290,
  ),
  const CatalogEntry(
    'Rewards',
    'ReferralHero',
    referralHeroUseCase,
    height: 420,
  ),
  const CatalogEntry(
    'Rewards',
    'ReferralStep',
    referralStepUseCase,
    height: 300,
  ),
  const CatalogEntry('Rewards', 'LuckyTable', luckyTableUseCase, height: 330),
  const CatalogEntry('Profile', 'ProfileHead', profileHeadUseCase, height: 350),
  const CatalogEntry(
    'Profile',
    'HeadToHeadBar',
    headToHeadBarUseCase,
    height: 160,
  ),
  const CatalogEntry(
    'Profile',
    'ProfileTiles',
    profileTilesUseCase,
    height: 220,
  ),
  const CatalogEntry('Profile', 'Trophies', trophiesUseCase, height: 290),
  const CatalogEntry('Profile', 'BadgeTile', badgeTileUseCase, height: 250),
  const CatalogEntry(
    'Surfaces',
    'MenuTile and TopBar',
    tilesUseCase,
    height: 260,
  ),
  const CatalogEntry(
    'Phone widgets',
    'PlayPhoneWidget',
    playPhoneWidgetUseCase,
    height: 562,
  ),
  const CatalogEntry(
    'Phone widgets',
    'DailyPhoneWidget',
    dailyPhoneWidgetUseCase,
    height: 745,
  ),
  const CatalogEntry(
    'Phone widgets',
    'GoalsPhoneWidget',
    goalsPhoneWidgetUseCase,
    height: 379,
  ),
  const CatalogEntry(
    'Phone widgets',
    'RankPhoneWidget',
    rankPhoneWidgetUseCase,
    height: 379,
  ),
  const CatalogEntry(
    'Phone widgets',
    'CupPhoneWidget',
    cupPhoneWidgetUseCase,
    height: 379,
  ),
  const CatalogEntry(
    'Phone widgets',
    'FriendsPhoneWidget',
    friendsPhoneWidgetUseCase,
    height: 379,
  ),
  const CatalogEntry(
    'Phone widgets',
    'AllPhoneWidget',
    allPhoneWidgetUseCase,
    height: 408,
  ),
  CatalogEntry(
    'Tokens',
    'Felt',
    (context) => const SizedBox.expand(child: Felt()),
    height: 240,
  ),
  const CatalogEntry('Tokens', 'Radii', radiiUseCase, height: 340),
];
