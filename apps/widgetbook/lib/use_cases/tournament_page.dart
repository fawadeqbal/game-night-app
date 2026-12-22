import 'package:gn_design_system/gn_design_system.dart';
import 'package:gn_widgetbook/use_cases/on_felt.dart';
import 'package:material_ui/material_ui.dart';

Widget _face(String name, double size, int seat) =>
    GameAvatar(name: name, size: size, color: GameAvatar.colors[seat]);

Widget tournamentHeroUseCase(BuildContext context) => const OnFelt(
  children: [
    TournamentHero(
      about: 'Kat · 11 points',
      name: 'Friday cup',
      tags: [CupTag('Live', look: CupTagLook.live)],
      note: '8 players',
    ),
    StageTrack(['Sign-up', 'Semi-final', 'Final', 'Champion'], now: 1),
  ],
);

Widget championBannerUseCase(BuildContext context) => const OnFelt(
  children: [
    ChampionBanner(
      kicker: 'Champion',
      name: 'Sara',
      note: 'Won Friday cup · 8 players',
    ),
  ],
);

MatchTile _match(MatchTone tone, String status, {String? score}) => MatchTile(
  first: MatchPlayer(
    name: 'Ali',
    avatar: _face('Ali', MatchTile.avatar, 0),
    score: score ?? '',
    isWinner: score != null,
  ),
  second: MatchPlayer(
    name: 'Sara',
    avatar: _face('Sara', MatchTile.avatar, 1),
    isOut: score != null,
  ),
  status: status,
  tone: tone,
  isMine: tone == MatchTone.mine,
  onPressed: () {},
);

Widget bracketUseCase(BuildContext context) => OnFelt(
  children: [
    GameCard(
      padding: const EdgeInsets.symmetric(vertical: Space.x12),
      child: Bracket(
        rounds: [
          (
            title: 'Semi-final',
            matches: [
              _match(MatchTone.plain, 'Done', score: '31'),
              _match(MatchTone.mine, 'Your match'),
            ],
          ),
          (
            title: 'Final',
            matches: [
              MatchTile(
                first: MatchPlayer(
                  name: 'Ali',
                  avatar: _face('Ali', MatchTile.avatar, 0),
                ),
                second: const MatchPlayer(name: 'Omar or Zoya'),
                status: 'Waiting',
                tone: MatchTone.plain,
                onPressed: () {},
              ),
            ],
          ),
        ],
        championTitle: 'Champion',
        champion: null,
        now: 0,
      ),
    ),
  ],
);

Widget leagueTableUseCase(BuildContext context) {
  LeagueLine line(String name, int seat, int won, {bool isMe = false}) =>
      LeagueLine(
        avatar: _face(name, LeagueTable.avatar, seat),
        name: name,
        played: 2,
        won: won,
        drawn: 0,
        lost: 2 - won,
        difference: won * 6 - 6,
        points: won * 3,
        spoken: 'Played 2, won $won, ${won * 3} points',
        isMe: isMe,
      );
  return OnFelt(
    children: [
      GameCard(
        child: LeagueTable(
          heads: (
            player: 'Player',
            played: 'P',
            won: 'W',
            drawn: 'D',
            lost: 'L',
            difference: '+/−',
            points: 'Pts',
          ),
          lines: [
            line('Sara', 1, 2),
            line('Ali', 0, 1, isMe: true),
            line('Omar', 2, 0),
          ],
        ),
      ),
    ],
  );
}

Widget clubScoreUseCase(BuildContext context) => const OnFelt(
  children: [
    GameCard(
      child: ClubScore(first: ('Aces', 4), second: ('Kings', 1)),
    ),
  ],
);

Widget liveMatchUseCase(BuildContext context) => OnFelt(
  children: [
    GameCard(
      child: LiveMatchRow(
        first: (_face('Ali', 28, 0), 'Ali'),
        second: (_face('Sara', 28, 1), 'Sara'),
        stage: 'Semi-final',
        action: 'Watch',
        onPressed: () {},
      ),
    ),
  ],
);
