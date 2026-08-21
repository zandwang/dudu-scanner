import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'app.dart';
import 'data/baby_name_store.dart';
import 'data/member_avatar_store.dart';
import 'services/member_avatar_picker.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  runApp(
    DuduScannerApp(
      nameStore: SharedPreferencesBabyNameStore(),
      avatarStore: FileMemberAvatarStore(),
      avatarPicker: ImagePickerMemberAvatarPicker(),
    ),
  );
}
