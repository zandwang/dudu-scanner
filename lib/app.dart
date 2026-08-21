import 'package:flutter/material.dart';

import 'data/baby_name_store.dart';
import 'data/member_avatar_store.dart';
import 'domain/family_member.dart';
import 'services/member_avatar_picker.dart';
import 'screens/baby_name_page.dart';
import 'screens/member_selection_page.dart';
import 'screens/scan_page.dart';
import 'theme/app_theme.dart';

class DuduScannerApp extends StatefulWidget {
  const DuduScannerApp({
    required this.nameStore,
    required this.avatarStore,
    required this.avatarPicker,
    this.scanVideoBuilder,
    super.key,
  });

  final BabyNameStore nameStore;
  final MemberAvatarStore avatarStore;
  final MemberAvatarPicker avatarPicker;
  final ScanVideoBuilder? scanVideoBuilder;

  @override
  State<DuduScannerApp> createState() => _DuduScannerAppState();
}

class _DuduScannerAppState extends State<DuduScannerApp> {
  String? _babyName;
  Map<FamilyRelation, String> _avatarPaths = {};
  bool _isLoading = true;
  bool _isEditingName = false;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    String? babyName;
    Map<FamilyRelation, String> avatarPaths = {};
    try {
      babyName = await widget.nameStore.readBabyName();
    } on Object {
      babyName = null;
    }
    try {
      avatarPaths = await widget.avatarStore.readAvatarPaths();
    } on Object {
      avatarPaths = {};
    }
    if (!mounted) return;

    setState(() {
      _babyName = normalizeBabyName(babyName);
      _avatarPaths = avatarPaths;
      _isLoading = false;
    });
  }

  Future<void> _saveBabyName(String babyName) async {
    final normalizedName = normalizeBabyName(babyName);
    if (normalizedName == null) return;

    await widget.nameStore.saveBabyName(normalizedName);
    if (!mounted) return;

    setState(() {
      _babyName = normalizedName;
      _isEditingName = false;
    });
  }

  void _startEditingName() {
    setState(() => _isEditingName = true);
  }

  void _cancelEditingName() {
    setState(() => _isEditingName = false);
  }

  Future<bool> _pickAvatar(FamilyRelation relation) async {
    final sourcePath = await widget.avatarPicker.pickFromGallery();
    if (sourcePath == null) return false;

    final savedPath = await widget.avatarStore.saveAvatar(relation, sourcePath);
    if (!mounted) return true;
    setState(() => _avatarPaths = {..._avatarPaths, relation: savedPath});
    return true;
  }

  Future<void> _deleteAvatar(FamilyRelation relation) async {
    await widget.avatarStore.deleteAvatar(relation);
    if (!mounted) return;
    final updatedPaths = {..._avatarPaths}..remove(relation);
    setState(() => _avatarPaths = updatedPaths);
  }

  Future<void> _deleteProfile() async {
    await widget.avatarStore.clearAllAvatars();
    await widget.nameStore.deleteBabyName();
    if (!mounted) return;
    setState(() {
      _babyName = null;
      _avatarPaths = {};
      _isEditingName = false;
    });
  }

  void _startScan(BuildContext context, FamilyMember member) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) =>
            ScanPage(member: member, videoBuilder: widget.scanVideoBuilder),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: '肚肚扫描仪',
      theme: buildAppTheme(),
      home: Builder(
        builder: (context) {
          if (_isLoading) return const _StartupPage();

          final babyName = _babyName;
          if (babyName == null || _isEditingName) {
            return BabyNamePage(
              initialName: _isEditingName ? babyName : null,
              onSave: _saveBabyName,
              onCancel: _isEditingName ? _cancelEditingName : null,
            );
          }

          return MemberSelectionPage(
            babyName: babyName,
            avatarPaths: _avatarPaths,
            onEditName: _startEditingName,
            onPickAvatar: _pickAvatar,
            onDeleteAvatar: _deleteAvatar,
            onDeleteProfile: _deleteProfile,
            onMemberSelected: (member) => _startScan(context, member),
          );
        },
      ),
    );
  }
}

class _StartupPage extends StatelessWidget {
  const _StartupPage();

  @override
  Widget build(BuildContext context) {
    return const Scaffold(body: Center(child: CircularProgressIndicator()));
  }
}
