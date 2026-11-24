import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

/// Lightweight widget that extracts and displays a real paused frame from a
/// remote video URL so circular story avatars show an actual video thumbnail.
class StoryVideoThumbnail extends StatefulWidget {
  final String url;
  final double? width;
  final double? height;
  final Widget? placeholder;

  const StoryVideoThumbnail({
    super.key,
    required this.url,
    this.width,
    this.height,
    this.placeholder,
  });

  @override
  State<StoryVideoThumbnail> createState() => _StoryVideoThumbnailState();
}

class _StoryVideoThumbnailState extends State<StoryVideoThumbnail> {
  VideoPlayerController? _controller;
  bool _ready = false;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    _initFrame();
  }

  @override
  void didUpdateWidget(covariant StoryVideoThumbnail oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.url != widget.url) {
      _disposeController();
      _ready = false;
      _failed = false;
      _initFrame();
    }
  }

  Future<void> _initFrame() async {
    final uri = Uri.tryParse(widget.url);
    if (uri == null || widget.url.trim().isEmpty) {
      if (mounted) setState(() => _failed = true);
      return;
    }

    final controller = VideoPlayerController.networkUrl(uri);
    _controller = controller;
    try {
      await controller.initialize();
      await controller.setVolume(0);
      if (controller.value.duration > const Duration(milliseconds: 250)) {
        await controller.seekTo(const Duration(milliseconds: 250));
      }
      await controller.pause();
      if (mounted && _controller == controller) {
        setState(() => _ready = true);
      }
    } catch (_) {
      if (mounted && _controller == controller) {
        setState(() => _failed = true);
      }
    }
  }

  void _disposeController() {
    final old = _controller;
    _controller = null;
    old?.dispose();
  }

  @override
  void dispose() {
    _disposeController();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_ready && _controller != null && _controller!.value.isInitialized) {
      final size = _controller!.value.size;
      final vw = size.width > 0 ? size.width : 16.0;
      final vh = size.height > 0 ? size.height : 9.0;
      return SizedBox(
        width: widget.width ?? double.infinity,
        height: widget.height ?? double.infinity,
        child: ClipRect(
          child: FittedBox(
            fit: BoxFit.cover,
            child: SizedBox(
              width: vw,
              height: vh,
              child: VideoPlayer(_controller!),
            ),
          ),
        ),
      );
    }

    if (_failed && widget.placeholder != null) {
      return widget.placeholder!;
    }

    return Container(
      width: widget.width ?? double.infinity,
      height: widget.height ?? double.infinity,
      color: const Color(0xFF1F1D1A),
      alignment: Alignment.center,
      child: widget.placeholder ??
          const Icon(
            Icons.videocam_rounded,
            color: Colors.white54,
            size: 22,
          ),
    );
  }
}
