import 'package:gn_domain/gn_domain.dart';

const aliProfile = Profile(userId: 'ali', name: 'Ali', friendCode: '9ABR5V');

const zara = Person(
  userId: 'zara',
  name: 'Zara',
  relation: Relation.received,
  friendshipId: 'f-zara',
);

const sara = Person(
  userId: 'sara',
  name: 'Sara',
  relation: Relation.friend,
  friendshipId: 'f-sara',
  gamesTogether: 1,
);

const bilal = Person(
  userId: 'bilal',
  name: 'Bilal',
  relation: Relation.friend,
  friendshipId: 'f-bilal',
);

const omar = Person(userId: 'omar', name: 'Omar', relation: Relation.none);
