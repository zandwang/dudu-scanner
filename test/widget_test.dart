import 'package:dudu_scanner/app.dart';
import 'package:dudu_scanner/data/baby_name_store.dart';
import 'package:dudu_scanner/data/member_avatar_store.dart';
import 'package:dudu_scanner/domain/family_member.dart';
import 'package:dudu_scanner/services/member_avatar_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('first launch requires and saves a baby name', (tester) async {
    final store = MemoryBabyNameStore();
    await tester.pumpWidget(_buildApp(store));
    await tester.pumpAndSettle();

    expect(find.text('先告诉我宝宝的名字'), findsOneWidget);

    await tester.tap(find.byKey(const Key('save-name-button')));
    await tester.pump();
    expect(find.text('请输入宝宝名称'), findsOneWidget);

    await tester.enterText(find.byKey(const Key('baby-name-field')), '  李明明  ');
    await tester.tap(find.byKey(const Key('save-name-button')));
    await tester.pumpAndSettle();

    expect(store.value, '李明明');
    expect(find.text('李明明爷爷'), findsOneWidget);
    expect(find.text('李明明妈妈'), findsOneWidget);
    expect(find.text('李明明'), findsOneWidget);
  });

  testWidgets('saved name opens selection and can be changed', (tester) async {
    final store = MemoryBabyNameStore('李明明');
    await tester.pumpWidget(_buildApp(store));
    await tester.pumpAndSettle();

    expect(find.text('今天扫描谁？'), findsOneWidget);
    await tester.tap(find.byKey(const Key('edit-name-button')));
    await tester.pumpAndSettle();

    expect(find.text('修改宝宝名称'), findsOneWidget);
    await tester.enterText(find.byKey(const Key('baby-name-field')), '陈小满');
    await tester.tap(find.byKey(const Key('save-name-button')));
    await tester.pumpAndSettle();

    expect(store.value, '陈小满');
    expect(find.text('陈小满爸爸'), findsOneWidget);
    expect(find.text('李明明爸爸'), findsNothing);
  });

  testWidgets('canceling name edit preserves the saved name', (tester) async {
    final store = MemoryBabyNameStore('李明明');
    await tester.pumpWidget(_buildApp(store));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('edit-name-button')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('baby-name-field')), '未保存');
    await tester.tap(find.byKey(const Key('cancel-name-edit-button')));
    await tester.pumpAndSettle();

    expect(store.value, '李明明');
    expect(find.text('李明明爸爸'), findsOneWidget);
  });

  testWidgets('profile deletion can be canceled', (tester) async {
    final store = MemoryBabyNameStore('李明明');
    final avatarStore = MemoryMemberAvatarStore({
      FamilyRelation.baby: '/tmp/baby.png',
    });
    await tester.pumpWidget(_buildApp(store, avatarStore: avatarStore));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('profile-menu-button')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('删除宝宝资料'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('取消'));
    await tester.pumpAndSettle();

    expect(store.value, '李明明');
    expect(avatarStore.paths, isNotEmpty);
    expect(find.text('今天扫描谁？'), findsOneWidget);
  });

  testWidgets('profile deletion clears local data and returns to setup', (
    tester,
  ) async {
    final store = MemoryBabyNameStore('李明明');
    final avatarStore = MemoryMemberAvatarStore({
      FamilyRelation.baby: '/tmp/baby.png',
      FamilyRelation.father: '/tmp/father.png',
    });
    await tester.pumpWidget(_buildApp(store, avatarStore: avatarStore));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('profile-menu-button')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('删除宝宝资料'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('confirm-delete-profile-button')));
    await tester.pumpAndSettle();

    expect(store.value, isNull);
    expect(avatarStore.paths, isEmpty);
    expect(find.text('先告诉我宝宝的名字'), findsOneWidget);
  });

  testWidgets('member avatar can be selected and restored to default', (
    tester,
  ) async {
    final store = MemoryBabyNameStore('李明明');
    final avatarStore = MemoryMemberAvatarStore();
    final picker = MemoryMemberAvatarPicker('/tmp/selected.png');
    await tester.pumpWidget(
      _buildApp(store, avatarStore: avatarStore, avatarPicker: picker),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('edit-avatar-father')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('从相册选择照片'));
    await tester.pumpAndSettle();

    expect(picker.pickCount, 1);
    expect(avatarStore.paths[FamilyRelation.father], '/tmp/selected.png');
    expect(find.byKey(const Key('custom-avatar-father')), findsOneWidget);

    await tester.tap(find.byKey(const Key('edit-avatar-father')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('reset-avatar-father')));
    await tester.pumpAndSettle();

    expect(avatarStore.paths.containsKey(FamilyRelation.father), isFalse);
    expect(find.byKey(const Key('custom-avatar-father')), findsNothing);
  });

  testWidgets('baby video changes only after the fifth hidden tap', (
    tester,
  ) async {
    final store = MemoryBabyNameStore('李明明');
    await tester.pumpWidget(_buildApp(store));
    await tester.pumpAndSettle();

    final babyTile = find.byKey(const Key('member-baby'));
    expect(babyTile, findsOneWidget);
    await tester.tap(babyTile);
    await tester.pumpAndSettle();

    expect(find.text('assets/videos/bugs-found.mp4'), findsOneWidget);
    final hiddenZone = find.byKey(const Key('hidden-retest-zone'));
    final pulse = find.byKey(const Key('hidden-retest-pulse'));
    expect(tester.widget<Opacity>(pulse).opacity, 0);
    for (var index = 0; index < 4; index += 1) {
      await tester.tap(hiddenZone);
      await tester.pump(const Duration(milliseconds: 80));
    }
    expect(find.text('assets/videos/bugs-found.mp4'), findsOneWidget);
    expect(tester.widget<Opacity>(pulse).opacity, greaterThan(0));
    await tester.pump(const Duration(milliseconds: 400));
    expect(tester.widget<Opacity>(pulse).opacity, 0);

    await tester.tap(hiddenZone);
    await tester.pump();
    expect(find.text('assets/videos/all-clear.mp4'), findsOneWidget);
    expect(find.text('复检影像'), findsOneWidget);
  });

  testWidgets('selection prioritizes baby and shows a portrait for everyone', (
    tester,
  ) async {
    final store = MemoryBabyNameStore('李明明');
    await tester.pumpWidget(_buildApp(store));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('member-baby')), findsOneWidget);
    expect(find.byKey(const Key('portrait-baby')), findsOneWidget);

    final expectedOrder = [
      'member-baby',
      'member-father',
      'member-mother',
      'member-paternalGrandfather',
      'member-paternalGrandmother',
      'member-maternalGrandmother',
      'member-maternalGrandfather',
    ];
    for (final key in expectedOrder) {
      expect(find.byKey(Key(key)), findsOneWidget);
    }
    expect(find.byKey(const Key('portrait-father')), findsOneWidget);
    expect(find.byKey(const Key('portrait-mother')), findsOneWidget);
    expect(
      find.byKey(const Key('portrait-paternalGrandfather')),
      findsOneWidget,
    );
    expect(
      find.byKey(const Key('portrait-paternalGrandmother')),
      findsOneWidget,
    );
    expect(
      find.byKey(const Key('portrait-maternalGrandmother')),
      findsOneWidget,
    );
    expect(
      find.byKey(const Key('portrait-maternalGrandfather')),
      findsOneWidget,
    );

    final babyTop = tester.getTopLeft(find.byKey(const Key('member-baby'))).dy;
    final fatherTop = tester
        .getTopLeft(find.byKey(const Key('member-father')))
        .dy;
    expect(babyTop, lessThan(fatherTop));
  });

  testWidgets('adult members always use the all-clear video', (tester) async {
    final store = MemoryBabyNameStore('李明明');
    await tester.pumpWidget(_buildApp(store));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('member-father')));
    await tester.pumpAndSettle();

    expect(find.text('assets/videos/all-clear.mp4'), findsOneWidget);
    final hiddenZone = find.byKey(const Key('hidden-retest-zone'));
    for (var index = 0; index < 5; index += 1) {
      await tester.tap(hiddenZone);
    }
    await tester.pump();

    expect(find.text('assets/videos/all-clear.mp4'), findsOneWidget);
    expect(find.text('复检影像'), findsNothing);
  });

  testWidgets('storage failures remain recoverable', (tester) async {
    await tester.pumpWidget(
      DuduScannerApp(
        nameStore: FailingBabyNameStore(),
        avatarStore: MemoryMemberAvatarStore(),
        avatarPicker: MemoryMemberAvatarPicker(),
        scanVideoBuilder: _fakeVideoBuilder,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('先告诉我宝宝的名字'), findsOneWidget);
    await tester.enterText(find.byKey(const Key('baby-name-field')), '李明明');
    await tester.tap(find.byKey(const Key('save-name-button')));
    await tester.pumpAndSettle();

    expect(find.text('保存失败，请重试'), findsOneWidget);
    expect(find.byKey(const Key('save-name-button')), findsOneWidget);
  });

  testWidgets('selection and scan pages fit a small phone viewport', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final store = MemoryBabyNameStore('一二三四五六七八九十甲乙');
    await tester.pumpWidget(_buildApp(store));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    await tester.tap(find.byKey(const Key('member-father')));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.byKey(const Key('hidden-retest-zone')), findsOneWidget);
  });
}

Widget _buildApp(
  MemoryBabyNameStore store, {
  MemoryMemberAvatarStore? avatarStore,
  MemoryMemberAvatarPicker? avatarPicker,
}) {
  return DuduScannerApp(
    nameStore: store,
    avatarStore: avatarStore ?? MemoryMemberAvatarStore(),
    avatarPicker: avatarPicker ?? MemoryMemberAvatarPicker(),
    scanVideoBuilder: _fakeVideoBuilder,
  );
}

Widget _fakeVideoBuilder(
  BuildContext context,
  String assetPath,
  Key playbackKey,
) {
  return Center(
    key: playbackKey,
    child: Text(assetPath, style: const TextStyle(color: Colors.white)),
  );
}

class MemoryBabyNameStore implements BabyNameStore {
  MemoryBabyNameStore([this.value]);

  String? value;

  @override
  Future<String?> readBabyName() async => value;

  @override
  Future<void> saveBabyName(String name) async {
    value = name;
  }

  @override
  Future<void> deleteBabyName() async {
    value = null;
  }
}

class FailingBabyNameStore implements BabyNameStore {
  @override
  Future<void> deleteBabyName() => Future.error(StateError('delete failed'));

  @override
  Future<String?> readBabyName() => Future.error(StateError('read failed'));

  @override
  Future<void> saveBabyName(String name) =>
      Future.error(StateError('save failed'));
}

class MemoryMemberAvatarStore implements MemberAvatarStore {
  MemoryMemberAvatarStore([Map<FamilyRelation, String>? initialPaths])
    : paths = {...?initialPaths};

  final Map<FamilyRelation, String> paths;

  @override
  Future<void> clearAllAvatars() async => paths.clear();

  @override
  Future<void> deleteAvatar(FamilyRelation relation) async {
    paths.remove(relation);
  }

  @override
  Future<Map<FamilyRelation, String>> readAvatarPaths() async => {...paths};

  @override
  Future<String> saveAvatar(FamilyRelation relation, String sourcePath) async {
    paths[relation] = sourcePath;
    return sourcePath;
  }
}

class MemoryMemberAvatarPicker implements MemberAvatarPicker {
  MemoryMemberAvatarPicker([this.result]);

  final String? result;
  int pickCount = 0;

  @override
  Future<String?> pickFromGallery() async {
    pickCount += 1;
    return result;
  }
}
