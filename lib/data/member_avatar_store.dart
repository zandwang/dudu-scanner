import 'dart:io';

import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../domain/family_member.dart';

abstract interface class MemberAvatarStore {
  Future<Map<FamilyRelation, String>> readAvatarPaths();

  Future<String> saveAvatar(FamilyRelation relation, String sourcePath);

  Future<void> deleteAvatar(FamilyRelation relation);

  Future<void> clearAllAvatars();
}

class FileMemberAvatarStore implements MemberAvatarStore {
  static String _preferenceKey(FamilyRelation relation) =>
      'member_avatar_${relation.name}';

  @override
  Future<Map<FamilyRelation, String>> readAvatarPaths() async {
    final preferences = await SharedPreferences.getInstance();
    final paths = <FamilyRelation, String>{};

    for (final relation in FamilyRelation.values) {
      final key = _preferenceKey(relation);
      final savedPath = preferences.getString(key);
      if (savedPath == null) continue;

      if (await File(savedPath).exists()) {
        paths[relation] = savedPath;
      } else {
        await preferences.remove(key);
      }
    }
    return paths;
  }

  @override
  Future<String> saveAvatar(FamilyRelation relation, String sourcePath) async {
    final source = File(sourcePath);
    if (!await source.exists()) {
      throw StateError('Selected avatar file does not exist.');
    }

    final supportDirectory = await getApplicationSupportDirectory();
    final avatarDirectory = Directory(
      path.join(supportDirectory.path, 'member_avatars'),
    );
    await avatarDirectory.create(recursive: true);

    final extension = path.extension(sourcePath).toLowerCase();
    final safeExtension = extension.isEmpty ? '.jpg' : extension;
    final target = File(
      path.join(avatarDirectory.path, '${relation.name}$safeExtension'),
    );

    await deleteAvatar(relation);
    await source.copy(target.path);

    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(_preferenceKey(relation), target.path);
    return target.path;
  }

  @override
  Future<void> deleteAvatar(FamilyRelation relation) async {
    final preferences = await SharedPreferences.getInstance();
    final key = _preferenceKey(relation);
    final savedPath = preferences.getString(key);
    if (savedPath != null) {
      final file = File(savedPath);
      if (await file.exists()) await file.delete();
    }
    await preferences.remove(key);
  }

  @override
  Future<void> clearAllAvatars() async {
    for (final relation in FamilyRelation.values) {
      await deleteAvatar(relation);
    }
  }
}
