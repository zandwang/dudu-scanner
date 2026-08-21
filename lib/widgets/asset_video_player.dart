import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

import '../theme/app_theme.dart';

class AssetVideoPlayer extends StatefulWidget {
  const AssetVideoPlayer({required this.assetPath, super.key});

  final String assetPath;

  @override
  State<AssetVideoPlayer> createState() => _AssetVideoPlayerState();
}

class _AssetVideoPlayerState extends State<AssetVideoPlayer> {
  VideoPlayerController? _controller;
  Object? _loadError;
  bool _isPlaying = false;
  bool _isCompleted = false;

  @override
  void initState() {
    super.initState();
    _initializeController();
  }

  @override
  void didUpdateWidget(covariant AssetVideoPlayer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.assetPath != widget.assetPath) {
      _initializeController();
    }
  }

  Future<void> _initializeController() async {
    final oldController = _controller;
    if (oldController != null) {
      oldController.removeListener(_syncPlaybackState);
      await oldController.dispose();
    }

    if (!mounted) return;
    setState(() {
      _controller = null;
      _loadError = null;
      _isPlaying = false;
      _isCompleted = false;
    });

    final controller = VideoPlayerController.asset(widget.assetPath);
    _controller = controller;
    controller.addListener(_syncPlaybackState);

    try {
      await controller.initialize();
      await controller.play();
      if (mounted) setState(() => _isPlaying = true);
    } catch (error) {
      await controller.dispose();
      if (!mounted) return;
      setState(() {
        _controller = null;
        _loadError = error;
      });
    }
  }

  void _syncPlaybackState() {
    final controller = _controller;
    if (!mounted || controller == null || !controller.value.isInitialized) {
      return;
    }

    final isPlaying = controller.value.isPlaying;
    final isCompleted = controller.value.isCompleted;
    if (_isPlaying == isPlaying && _isCompleted == isCompleted) return;

    setState(() {
      _isPlaying = isPlaying;
      _isCompleted = isCompleted;
    });
  }

  Future<void> _togglePlayback() async {
    final controller = _controller;
    if (controller == null || !controller.value.isInitialized) return;

    if (controller.value.isCompleted) {
      await controller.seekTo(Duration.zero);
      await controller.play();
    } else if (controller.value.isPlaying) {
      await controller.pause();
    } else {
      await controller.play();
    }
  }

  @override
  void dispose() {
    final controller = _controller;
    if (controller != null) {
      controller.removeListener(_syncPlaybackState);
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_loadError != null) {
      return _VideoError(onRetry: _initializeController);
    }

    final controller = _controller;
    if (controller == null || !controller.value.isInitialized) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.teal),
      );
    }

    final aspectRatio = controller.value.aspectRatio > 0
        ? controller.value.aspectRatio
        : 16 / 9;

    return AspectRatio(
      aspectRatio: aspectRatio,
      child: Stack(
        fit: StackFit.expand,
        children: [
          VideoPlayer(controller),
          if (!_isPlaying)
            Center(
              child: IconButton.filled(
                key: const Key('video-playback-button'),
                onPressed: _togglePlayback,
                tooltip: _isCompleted ? '重新播放' : '继续播放',
                style: IconButton.styleFrom(
                  backgroundColor: Colors.black.withValues(alpha: 0.62),
                  foregroundColor: Colors.white,
                  minimumSize: const Size(58, 58),
                ),
                icon: Icon(
                  _isCompleted
                      ? Icons.replay_rounded
                      : Icons.play_arrow_rounded,
                  size: 32,
                ),
              ),
            ),
          Positioned(
            left: 8,
            bottom: 8,
            child: IconButton.filledTonal(
              key: const Key('video-play-pause-button'),
              onPressed: _togglePlayback,
              tooltip: _isPlaying ? '暂停' : '播放',
              style: IconButton.styleFrom(
                backgroundColor: Colors.black.withValues(alpha: 0.5),
                foregroundColor: Colors.white,
              ),
              icon: Icon(
                _isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _VideoError extends StatelessWidget {
  const _VideoError({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.error_outline_rounded,
              color: Colors.white70,
              size: 38,
            ),
            const SizedBox(height: 12),
            const Text(
              '影像加载失败',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 14),
            OutlinedButton.icon(
              key: const Key('retry-video-button'),
              onPressed: onRetry,
              style: OutlinedButton.styleFrom(foregroundColor: Colors.white),
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('重试'),
            ),
          ],
        ),
      ),
    );
  }
}
