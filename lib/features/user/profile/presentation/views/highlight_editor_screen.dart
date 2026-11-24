import 'dart:io';
import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:dhabayih_lmamlaka/core/theme/colors.dart';
import '../manager/highlight_cubit.dart';
import '../manager/highlight_state.dart';

class HighlightEditorScreen extends StatefulWidget {
  final String filePath;
  final String mediaType;

  const HighlightEditorScreen({
    super.key,
    required this.filePath,
    required this.mediaType,
  });

  @override
  State<HighlightEditorScreen> createState() => _HighlightEditorScreenState();
}

class _HighlightEditorScreenState extends State<HighlightEditorScreen> {
  VideoPlayerController? _videoController;
  final TextEditingController _captionController = TextEditingController();

  @override
  void initState() {
    super.initState();
    if (widget.mediaType == 'video') {
      _videoController = VideoPlayerController.file(File(widget.filePath))
        ..initialize().then((_) {
          _videoController?.setLooping(true);
          _videoController?.play();
          setState(() {});
        });
    }
  }

  @override
  void dispose() {
    _videoController?.dispose();
    _captionController.dispose();
    super.dispose();
  }

  void _shareToStory() {
    context.read<HighlightCubit>().uploadHighlight(
          filePath: widget.filePath,
          mediaType: widget.mediaType,
          name: _captionController.text.trim(),
        );
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<HighlightCubit, HighlightState>(
      listener: (context, state) {
        if (state is HighlightUploadSuccess) {
          Navigator.of(context).pop(); // Go back after successful upload
        } else if (state is HighlightError) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(state.message)),
          );
        }
      },
      child: Scaffold(
        backgroundColor: Colors.black,
        body: Stack(
          children: [
            // Media Preview
            Positioned.fill(
              child: widget.mediaType == 'video'
                  ? (_videoController != null && _videoController!.value.isInitialized)
                      ? Center(
                          child: AspectRatio(
                            aspectRatio: _videoController!.value.aspectRatio,
                            child: VideoPlayer(_videoController!),
                          ),
                        )
                      : const Center(child: CircularProgressIndicator(color: AppColors.primary))
                  : Image.file(
                      File(widget.filePath),
                      fit: BoxFit.contain,
                    ),
            ),
            
            // Top Controls (Back Button)
            Positioned(
              top: MediaQuery.of(context).padding.top + 12,
              left: 14,
              child: Material(
                color: Colors.black.withValues(alpha: 0.48),
                shape: const CircleBorder(),
                child: InkWell(
                  customBorder: const CircleBorder(),
                  onTap: () => Navigator.of(context).pop(),
                  child: const SizedBox(
                    width: 42,
                    height: 42,
                    child: Icon(
                      Icons.close_rounded,
                      color: Colors.white,
                      size: 24,
                    ),
                  ),
                ),
              ),
            ),

            // Bottom Controls (Caption & Share)
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: Container(
                padding: EdgeInsets.only(
                  bottom: MediaQuery.of(context).padding.bottom + 18,
                  left: 16,
                  right: 16,
                  top: 24,
                ),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.bottomCenter,
                    end: Alignment.topCenter,
                    colors: [
                      Colors.black.withValues(alpha: 0.88),
                      Colors.black.withValues(alpha: 0.35),
                      Colors.transparent,
                    ],
                  ),
                ),
                child: Row(
                  children: [
                    // Caption Field (frosted dark glass pill, overrides global white InputDecorationTheme)
                    Expanded(
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(26),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.28),
                          ),
                        ),
                        child: TextField(
                          controller: _captionController,
                          cursorColor: Colors.white,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                          ),
                          decoration: InputDecoration(
                            filled: true,
                            fillColor: Colors.transparent,
                            isDense: true,
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 18,
                              vertical: 14,
                            ),
                            hintText: Localizations.localeOf(context).languageCode == 'ar'
                                ? 'أضف وصفاً للقصة...'
                                : 'Add a caption...',
                            hintStyle: TextStyle(
                              color: Colors.white.withValues(alpha: 0.7),
                              fontSize: 14,
                            ),
                            border: InputBorder.none,
                            enabledBorder: InputBorder.none,
                            focusedBorder: InputBorder.none,
                            errorBorder: InputBorder.none,
                            disabledBorder: InputBorder.none,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),

                    // Share Button
                    BlocBuilder<HighlightCubit, HighlightState>(
                      builder: (context, state) {
                        final isLoading = state is HighlightUploading;
                        final isAr = Localizations.localeOf(context).languageCode == 'ar';
                        return Material(
                          color: AppColors.primary,
                          borderRadius: BorderRadius.circular(26),
                          elevation: 2,
                          child: InkWell(
                            borderRadius: BorderRadius.circular(26),
                            onTap: isLoading ? null : _shareToStory,
                            child: SizedBox(
                              height: 48,
                              child: Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 20),
                                child: Center(
                                  child: isLoading
                                      ? const SizedBox(
                                          width: 22,
                                          height: 22,
                                          child: CircularProgressIndicator(
                                            color: Colors.white,
                                            strokeWidth: 2,
                                          ),
                                        )
                                      : Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Text(
                                              isAr ? 'نشر' : 'Share',
                                              style: const TextStyle(
                                                color: Colors.white,
                                                fontWeight: FontWeight.w700,
                                                fontSize: 14,
                                              ),
                                            ),
                                            const SizedBox(width: 8),
                                            const Icon(
                                              Icons.send_rounded,
                                              color: Colors.white,
                                              size: 18,
                                            ),
                                          ],
                                        ),
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
