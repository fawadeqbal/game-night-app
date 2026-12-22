import 'package:gn_domain/gn_domain.dart';

const lions = ClubBadge(
  id: 'club-lions',
  name: 'Lahore Lions',
  tag: 'LHR',
  emblem: ClubEmblem.lion,
  members: 3,
);

const kings = ClubBadge(
  id: 'club-kings',
  name: 'Karachi Kings',
  tag: 'KHI',
  emblem: ClubEmblem.crown,
  members: 5,
);

ClubMember clubMember(
  String id,
  String name, {
  bool isOwner = false,
  int points = 0,
  int games = 0,
  int wins = 0,
}) => ClubMember(
  userId: id,
  name: name,
  isOwner: isOwner,
  points: points,
  games: games,
  wins: wins,
);

/// Lahore Lions, seen by one of its members.
Club lionsClub({String owner = 'ali', List<ClubMember>? members}) => Club(
  badge: lions,
  ownerId: owner,
  isMember: true,
  members:
      members ??
      [
        clubMember(
          'ali',
          'Ali',
          isOwner: owner == 'ali',
          points: 24,
          games: 12,
          wins: 6,
        ),
        clubMember(
          'sara',
          'Sara',
          isOwner: owner == 'sara',
          points: 17,
          games: 9,
          wins: 4,
        ),
        clubMember('omar', 'Omar', points: 1, games: 1),
      ],
  month: '2026-12',
  points: 42,
  trophies: 1,
  place: 2,
  code: 'CLUB23',
  myClubId: 'club-lions',
  events: const [
    ClubEvent(
      code: 'CUP234',
      name: 'LHR vs KHI',
      status: TournamentStatus.registration,
      clubA: 'Lahore Lions',
      clubB: 'Karachi Kings',
      isClubA: true,
    ),
    ClubEvent(
      code: 'CUP345',
      name: 'KHI vs LHR',
      status: TournamentStatus.finished,
      clubA: 'Karachi Kings',
      clubB: 'Lahore Lions',
      isClubA: false,
      winnerClubId: 'club-lions',
    ),
  ],
);

/// Karachi Kings, seen by someone who isn't in it.
Club kingsClub({String? myClubId = 'club-lions'}) => Club(
  badge: kings,
  ownerId: 'bilal',
  isMember: false,
  members: [
    clubMember(
      'bilal',
      'Bilal',
      isOwner: true,
      points: 51,
      games: 20,
      wins: 15,
    ),
  ],
  month: '2026-12',
  points: 51,
  trophies: 0,
  place: 1,
  myClubId: myClubId,
);

const topClubs = [
  ClubStanding(badge: kings, place: 1, points: 51, games: 20, wins: 15),
  ClubStanding(badge: lions, place: 2, points: 42, games: 22, wins: 10),
];
