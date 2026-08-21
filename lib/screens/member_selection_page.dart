import 'dart:io';

import 'package:flutter/material.dart';

import '../domain/family_member.dart';
import '../theme/app_theme.dart';

class MemberSelectionPage extends StatelessWidget {
  const MemberSelectionPage({
    required this.babyName,
    required this.avatarPaths,
    required this.onEditName,
    required this.onPickAvatar,
    required this.onDeleteAvatar,
    required this.onDeleteProfile,
    required this.onMemberSelected,
    super.key,
  });

  final String babyName;
  final Map<FamilyRelation, String> avatarPaths;
  final VoidCallback onEditName;
  final Future<bool> Function(FamilyRelation relation) onPickAvatar;
  final Future<void> Function(FamilyRelation relation) onDeleteAvatar;
  final Future<void> Function() onDeleteProfile;
  final ValueChanged<FamilyMember> onMemberSelected;

  Future<void> _showAvatarActions(
    BuildContext context,
    FamilyRelation relation,
  ) async {
    final hasCustomAvatar = avatarPaths.containsKey(relation);
    final action = await showModalBottomSheet<_AvatarAction>(
      context: context,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_library_rounded),
              title: Text(hasCustomAvatar ? '更换照片' : '从相册选择照片'),
              onTap: () => Navigator.pop(context, _AvatarAction.pick),
            ),
            if (hasCustomAvatar)
              ListTile(
                key: Key('reset-avatar-${relation.name}'),
                leading: const Icon(Icons.restart_alt_rounded),
                title: const Text('恢复默认头像'),
                onTap: () => Navigator.pop(context, _AvatarAction.reset),
              ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
    if (action == null || !context.mounted) return;

    try {
      if (action == _AvatarAction.pick) {
        final changed = await onPickAvatar(relation);
        if (changed && context.mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(const SnackBar(content: Text('头像已更新')));
        }
      } else {
        await onDeleteAvatar(relation);
        if (context.mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(const SnackBar(content: Text('已恢复默认头像')));
        }
      }
    } on Object {
      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('头像更新失败，请重试')));
      }
    }
  }

  Future<void> _confirmDeleteProfile(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('删除宝宝资料？'),
        content: const Text('宝宝名称和所有自定义头像都会从本机删除，之后需要重新设置。'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('取消'),
          ),
          FilledButton(
            key: const Key('confirm-delete-profile-button'),
            style: FilledButton.styleFrom(backgroundColor: AppColors.coral),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('删除并重新设置'),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;

    try {
      await onDeleteProfile();
    } on Object {
      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('删除失败，请重试')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final members = buildFamilyMembers(babyName);
    final baby = members.first;
    final adults = members.skip(1).toList(growable: false);

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          '肚肚扫描仪',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
        actions: [
          IconButton(
            key: const Key('edit-name-button'),
            onPressed: onEditName,
            tooltip: '修改宝宝名称',
            icon: const Icon(Icons.edit_rounded),
          ),
          PopupMenuButton<_ProfileAction>(
            key: const Key('profile-menu-button'),
            tooltip: '宝宝资料',
            icon: const Icon(Icons.more_vert_rounded),
            onSelected: (action) {
              if (action == _ProfileAction.delete) {
                _confirmDeleteProfile(context);
              }
            },
            itemBuilder: (context) => const [
              PopupMenuItem(
                value: _ProfileAction.delete,
                child: Row(
                  children: [
                    Icon(Icons.delete_outline_rounded, color: AppColors.coral),
                    SizedBox(width: 12),
                    Text('删除宝宝资料'),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final columns = constraints.maxWidth >= 560 ? 3 : 2;
            final horizontalPadding = constraints.maxWidth >= 560 ? 32.0 : 18.0;

            return CustomScrollView(
              slivers: [
                SliverPadding(
                  padding: EdgeInsets.fromLTRB(
                    horizontalPadding,
                    16,
                    horizontalPadding,
                    8,
                  ),
                  sliver: SliverToBoxAdapter(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '今天扫描谁？',
                          style: Theme.of(context).textTheme.headlineMedium,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          '先选宝宝，也可以选择一位家人',
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                      ],
                    ),
                  ),
                ),
                SliverPadding(
                  padding: EdgeInsets.fromLTRB(
                    horizontalPadding,
                    16,
                    horizontalPadding,
                    12,
                  ),
                  sliver: SliverToBoxAdapter(
                    child: _BabyMemberCard(
                      member: baby,
                      avatarPath: avatarPaths[baby.relation],
                      onTap: () => onMemberSelected(baby),
                      onEditAvatar: () =>
                          _showAvatarActions(context, baby.relation),
                    ),
                  ),
                ),
                SliverPadding(
                  padding: EdgeInsets.fromLTRB(
                    horizontalPadding,
                    10,
                    horizontalPadding,
                    10,
                  ),
                  sliver: const SliverToBoxAdapter(
                    child: Text(
                      '家庭成员',
                      style: TextStyle(
                        color: AppColors.ink,
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
                SliverPadding(
                  padding: EdgeInsets.fromLTRB(
                    horizontalPadding,
                    2,
                    horizontalPadding,
                    24,
                  ),
                  sliver: SliverGrid(
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: columns,
                      mainAxisSpacing: 12,
                      crossAxisSpacing: 12,
                      childAspectRatio: columns == 3 ? 1.05 : 0.93,
                    ),
                    delegate: SliverChildBuilderDelegate((context, index) {
                      final member = adults[index];
                      return _AdultMemberCard(
                        member: member,
                        avatarPath: avatarPaths[member.relation],
                        onTap: () => onMemberSelected(member),
                        onEditAvatar: () =>
                            _showAvatarActions(context, member.relation),
                      );
                    }, childCount: adults.length),
                  ),
                ),
                const SliverPadding(
                  padding: EdgeInsets.only(bottom: 20),
                  sliver: SliverToBoxAdapter(
                    child: Text(
                      '仅供家庭娱乐，不作医学诊断',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Color(0xFF74878A), fontSize: 12),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _BabyMemberCard extends StatelessWidget {
  const _BabyMemberCard({
    required this.member,
    required this.avatarPath,
    required this.onTap,
    required this.onEditAvatar,
  });

  final FamilyMember member;
  final String? avatarPath;
  final VoidCallback onTap;
  final VoidCallback onEditAvatar;

  @override
  Widget build(BuildContext context) {
    return Material(
      key: const Key('member-baby'),
      color: AppColors.coralSoft,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: AppColors.coral.withValues(alpha: 0.42)),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Row(
            children: [
              _EditablePortrait(
                relation: member.relation,
                avatarPath: avatarPath,
                size: 92,
                onEdit: onEditAvatar,
              ),
              const SizedBox(width: 18),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text(
                      '宝宝',
                      style: TextStyle(
                        color: AppColors.coral,
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      member.displayName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppColors.ink,
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      '开始肚肚扫描',
                      style: TextStyle(color: Color(0xFF775D5A), fontSize: 13),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.arrow_forward_rounded,
                color: AppColors.coral,
                size: 28,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AdultMemberCard extends StatelessWidget {
  const _AdultMemberCard({
    required this.member,
    required this.avatarPath,
    required this.onTap,
    required this.onEditAvatar,
  });

  final FamilyMember member;
  final String? avatarPath;
  final VoidCallback onTap;
  final VoidCallback onEditAvatar;

  @override
  Widget build(BuildContext context) {
    return Material(
      key: Key('member-${member.relation.name}'),
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: AppColors.line),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 16, 12, 14),
          child: Column(
            children: [
              _EditablePortrait(
                relation: member.relation,
                avatarPath: avatarPath,
                size: 76,
                onEdit: onEditAvatar,
              ),
              const SizedBox(height: 12),
              Expanded(
                child: Center(
                  child: SizedBox(
                    width: double.infinity,
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        member.displayName,
                        maxLines: 1,
                        style: const TextStyle(
                          color: AppColors.ink,
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              Text(
                member.relation.label,
                style: const TextStyle(color: AppColors.tealDark, fontSize: 12),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EditablePortrait extends StatelessWidget {
  const _EditablePortrait({
    required this.relation,
    required this.avatarPath,
    required this.size,
    required this.onEdit,
  });

  final FamilyRelation relation;
  final String? avatarPath;
  final double size;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        _MemberPortrait(relation: relation, avatarPath: avatarPath, size: size),
        Positioned(
          right: -5,
          bottom: -5,
          child: Material(
            color: relation.isBaby ? AppColors.coral : AppColors.tealDark,
            shape: const CircleBorder(),
            elevation: 2,
            child: InkWell(
              key: Key('edit-avatar-${relation.name}'),
              customBorder: const CircleBorder(),
              onTap: onEdit,
              child: const Padding(
                padding: EdgeInsets.all(6),
                child: Icon(
                  Icons.camera_alt_rounded,
                  color: Colors.white,
                  size: 16,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _MemberPortrait extends StatelessWidget {
  const _MemberPortrait({
    required this.relation,
    required this.avatarPath,
    required this.size,
  });

  final FamilyRelation relation;
  final String? avatarPath;
  final double size;

  IconData get _icon => switch (relation) {
    FamilyRelation.paternalGrandfather ||
    FamilyRelation.maternalGrandfather => Icons.face_6_rounded,
    FamilyRelation.paternalGrandmother ||
    FamilyRelation.maternalGrandmother => Icons.face_3_rounded,
    FamilyRelation.father => Icons.face_rounded,
    FamilyRelation.mother => Icons.face_4_rounded,
    FamilyRelation.baby => Icons.child_care_rounded,
  };

  List<Color> get _colors => switch (relation) {
    FamilyRelation.baby => const [Color(0xFFFFC4B8), Color(0xFFFFE9E4)],
    FamilyRelation.father => const [Color(0xFF8BCAC3), Color(0xFFE1F4F0)],
    FamilyRelation.mother => const [Color(0xFFF3B5C5), Color(0xFFFFE8EE)],
    FamilyRelation.paternalGrandfather => const [
      Color(0xFFA6BECC),
      Color(0xFFEAF1F5),
    ],
    FamilyRelation.paternalGrandmother => const [
      Color(0xFFD5B9DC),
      Color(0xFFF5EBF7),
    ],
    FamilyRelation.maternalGrandmother => const [
      Color(0xFFE1C18F),
      Color(0xFFFFF2DC),
    ],
    FamilyRelation.maternalGrandfather => const [
      Color(0xFFAABDA4),
      Color(0xFFEBF2E8),
    ],
  };

  @override
  Widget build(BuildContext context) {
    final foreground = relation.isBaby ? AppColors.coral : AppColors.tealDark;

    return Semantics(
      label: '${relation.isBaby ? '宝宝' : relation.label}头像',
      image: true,
      child: Container(
        key: Key('portrait-${relation.name}'),
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: _colors,
          ),
          border: Border.all(color: Colors.white, width: 3),
          boxShadow: [
            BoxShadow(
              color: foreground.withValues(alpha: 0.15),
              blurRadius: 14,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: avatarPath == null
            ? Icon(_icon, color: foreground, size: size * 0.54)
            : Image.file(
                File(avatarPath!),
                key: Key('custom-avatar-${relation.name}'),
                fit: BoxFit.cover,
                width: size,
                height: size,
                errorBuilder: (_, _, _) =>
                    Icon(_icon, color: foreground, size: size * 0.54),
              ),
      ),
    );
  }
}

enum _AvatarAction { pick, reset }

enum _ProfileAction { delete }
