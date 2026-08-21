import 'package:dudu_scanner/data/baby_name_store.dart';
import 'package:dudu_scanner/domain/family_member.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('baby name normalization', () {
    test('trims surrounding whitespace', () {
      expect(normalizeBabyName('  李明明  '), '李明明');
    });

    test('rejects null, empty, and whitespace-only values', () {
      expect(normalizeBabyName(null), isNull);
      expect(normalizeBabyName(''), isNull);
      expect(normalizeBabyName('   '), isNull);
    });
  });

  group('family members', () {
    final members = buildFamilyMembers('李明明');

    test('builds six adults and one baby in the required order', () {
      expect(members, hasLength(7));
      expect(members.map((member) => member.displayName), [
        '李明明',
        '李明明爸爸',
        '李明明妈妈',
        '李明明爷爷',
        '李明明奶奶',
        '李明明姥姥',
        '李明明姥爷',
      ]);
    });

    test('maps only the baby to the bugs-found video', () {
      for (final member in members.where((member) => !member.isBaby)) {
        expect(member.videoAsset, 'assets/videos/all-clear.mp4');
      }
      expect(members.first.videoAsset, 'assets/videos/bugs-found.mp4');
    });
  });
}
