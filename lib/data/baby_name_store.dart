import 'package:shared_preferences/shared_preferences.dart';

abstract interface class BabyNameStore {
  Future<String?> readBabyName();

  Future<void> saveBabyName(String name);

  Future<void> deleteBabyName();
}

class SharedPreferencesBabyNameStore implements BabyNameStore {
  static const _babyNameKey = 'baby_name';

  @override
  Future<String?> readBabyName() async {
    final preferences = await SharedPreferences.getInstance();
    return preferences.getString(_babyNameKey);
  }

  @override
  Future<void> saveBabyName(String name) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(_babyNameKey, name);
  }

  @override
  Future<void> deleteBabyName() async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.remove(_babyNameKey);
  }
}

String? normalizeBabyName(String? value) {
  final normalized = value?.trim();
  return normalized == null || normalized.isEmpty ? null : normalized;
}
