enum FamilyRelation {
  baby(''),
  father('爸爸'),
  mother('妈妈'),
  paternalGrandfather('爷爷'),
  paternalGrandmother('奶奶'),
  maternalGrandmother('姥姥'),
  maternalGrandfather('姥爷');

  const FamilyRelation(this.label);

  final String label;

  bool get isBaby => this == FamilyRelation.baby;
}

class FamilyMember {
  const FamilyMember({required this.babyName, required this.relation});

  final String babyName;
  final FamilyRelation relation;

  bool get isBaby => relation.isBaby;

  String get displayName => isBaby ? babyName : '$babyName${relation.label}';

  String get videoAsset =>
      isBaby ? 'assets/videos/bugs-found.mp4' : 'assets/videos/all-clear.mp4';
}

List<FamilyMember> buildFamilyMembers(String babyName) => [
  for (final relation in FamilyRelation.values)
    FamilyMember(babyName: babyName, relation: relation),
];
