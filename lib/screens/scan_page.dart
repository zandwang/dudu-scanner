import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../domain/family_member.dart';
import '../theme/app_theme.dart';
import '../widgets/asset_video_player.dart';

typedef ScanVideoBuilder =
    Widget Function(BuildContext context, String assetPath, Key playbackKey);

class ScanPage extends StatefulWidget {
  const ScanPage({required this.member, this.videoBuilder, super.key});

  final FamilyMember member;
  final ScanVideoBuilder? videoBuilder;

  @override
  State<ScanPage> createState() => _ScanPageState();
}

class _ScanPageState extends State<ScanPage>
    with SingleTickerProviderStateMixin {
  static const _allClearAsset = 'assets/videos/all-clear.mp4';
  static const _requiredRetestTaps = 5;

  late String _videoAsset;
  int _hiddenTapCount = 0;
  int _playbackSession = 0;
  bool _retestTriggered = false;
  late final AnimationController _tapPulseController;

  @override
  void initState() {
    super.initState();
    _videoAsset = widget.member.videoAsset;
    _tapPulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 360),
      value: 1,
    );
    unawaited(_enterScanMode());
  }

  Future<void> _enterScanMode() async {
    await SystemChrome.setPreferredOrientations([
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);
    await SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
  }

  @override
  void dispose() {
    _tapPulseController.dispose();
    unawaited(_leaveScanMode());
    super.dispose();
  }

  Future<void> _leaveScanMode() async {
    await SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  }

  void _handleHiddenTap() {
    if (!widget.member.isBaby || _retestTriggered) return;

    _hiddenTapCount += 1;
    _tapPulseController.forward(from: 0);

    if (_hiddenTapCount < _requiredRetestTaps) {
      unawaited(HapticFeedback.selectionClick());
      return;
    }

    unawaited(HapticFeedback.mediumImpact());

    setState(() {
      _hiddenTapCount = 0;
      _retestTriggered = true;
      _videoAsset = _allClearAsset;
      _playbackSession += 1;
    });
  }

  Widget _buildVideo(BuildContext context) {
    final playbackKey = ValueKey('$_videoAsset-$_playbackSession');
    final customBuilder = widget.videoBuilder;
    if (customBuilder != null) {
      return customBuilder(context, _videoAsset, playbackKey);
    }
    return AssetVideoPlayer(key: playbackKey, assetPath: _videoAsset);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF071416),
      body: Stack(
        fit: StackFit.expand,
        children: [
          Center(child: _buildVideo(context)),
          SafeArea(
            child: Align(
              alignment: Alignment.topLeft,
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton.filled(
                      key: const Key('scan-back-button'),
                      onPressed: () => Navigator.of(context).maybePop(),
                      tooltip: '返回',
                      style: IconButton.styleFrom(
                        backgroundColor: Colors.black.withValues(alpha: 0.58),
                        foregroundColor: Colors.white,
                      ),
                      icon: const Icon(Icons.arrow_back_rounded),
                    ),
                    const SizedBox(width: 10),
                    Flexible(
                      child: Container(
                        constraints: const BoxConstraints(maxWidth: 320),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.58),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          '${widget.member.displayName}的扫描影像',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          SafeArea(
            child: Align(
              alignment: Alignment.bottomLeft,
              child: Container(
                margin: const EdgeInsets.all(12),
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 9,
                ),
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.58),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.document_scanner_rounded,
                      color: AppColors.teal,
                      size: 18,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      _retestTriggered ? '复检影像' : '扫描影像',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            right: 14,
            bottom: 14,
            child: IgnorePointer(
              child: AnimatedBuilder(
                animation: _tapPulseController,
                builder: (context, child) {
                  final progress = Curves.easeOut.transform(
                    _tapPulseController.value,
                  );
                  return Opacity(
                    key: const Key('hidden-retest-pulse'),
                    opacity: 1 - progress,
                    child: Container(
                      width: 24 + (progress * 52),
                      height: 24 + (progress * 52),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppColors.teal.withValues(alpha: 0.10),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.32),
                          width: 1.5,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
          Positioned(
            right: 0,
            bottom: 0,
            width: 92,
            height: 92,
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                key: const Key('hidden-retest-zone'),
                onTap: _handleHiddenTap,
                splashColor: Colors.white.withValues(alpha: 0.10),
                highlightColor: AppColors.teal.withValues(alpha: 0.05),
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(92),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
