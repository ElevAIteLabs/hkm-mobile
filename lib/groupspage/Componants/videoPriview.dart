import 'package:flutter/material.dart';
import 'package:video_thumbnail/video_thumbnail.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'dart:io';
import 'dart:typed_data';

import 'video_player_screen.dart';

class VideoPreviewWidget extends StatefulWidget {
  final String videoUrl;
  final String fileName;
  final bool isMyMessage;

  const VideoPreviewWidget({
    Key? key,
    required this.videoUrl,
    required this.fileName,
    required this.isMyMessage,
  }) : super(key: key);

  @override
  State<VideoPreviewWidget> createState() => _VideoPreviewWidgetState();
}

class _VideoPreviewWidgetState extends State<VideoPreviewWidget> {
  String? _thumbnailPath;
  Uint8List? _thumbnailData;
  bool _isLoadingThumbnail = true;
  bool _thumbnailError = false;

  @override
  void initState() {
    super.initState();
    _generateThumbnail();
  }

  Future<void> _generateThumbnail() async {
    try {
      setState(() {
        _isLoadingThumbnail = true;
        _thumbnailError = false;
      });

      // Generate thumbnail from video URL
      final thumbnailData = await VideoThumbnail.thumbnailData(
        video: widget.videoUrl,
        imageFormat: ImageFormat.JPEG,
        maxHeight: 200,
        quality: 75,
        timeMs: 1000, // Get thumbnail from 1 second into the video
      );

      if (thumbnailData != null && mounted) {
        setState(() {
          _thumbnailData = thumbnailData;
          _isLoadingThumbnail = false;
        });
      } else if (mounted) {
        setState(() {
          _thumbnailError = true;
          _isLoadingThumbnail = false;
        });
      }
    } catch (e) {
      print('Error generating thumbnail: $e');
      if (mounted) {
        setState(() {
          _thumbnailError = true;
          _isLoadingThumbnail = false;
        });
      }
    }
  }

  Widget _buildVideoContent(String videoUrl, String fileName) {
    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => VideoPlayerScreen(videoUrl: videoUrl),
        ),
      ),
      child: Container(
        height: 200,
        width: double.infinity,
        decoration: BoxDecoration(
          color: Colors.black,
          borderRadius: BorderRadius.circular(8),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: Stack(
            fit: StackFit.expand,
            children: [
              // Video thumbnail background
              _buildThumbnailWidget(),
              
              // Gradient overlay for better text visibility
              Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.transparent,
                      Colors.black.withOpacity(0.7),
                    ],
                  ),
                ),
              ),
              
              // Play button
              Center(
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.6),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.play_arrow,
                    size: 48,
                    color: Colors.white,
                  ),
                ),
              ),
              
              // Video duration (if available)
              if (!_isLoadingThumbnail && !_thumbnailError)
                Positioned(
                  top: 8,
                  right: 8,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.7),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: const Icon(
                      Icons.videocam,
                      color: Colors.white,
                      size: 16,
                    ),
                  ),
                ),
              
              // File name
              Positioned(
                bottom: 8,
                left: 8,
                right: 8,
                child: Text(
                  fileName,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    shadows: [
                      Shadow(
                        offset: Offset(0, 1),
                        blurRadius: 2,
                        color: Colors.black,
                      ),
                    ],
                  ),
                  overflow: TextOverflow.ellipsis,
                  maxLines: 2,
                ),
              ),
              
              // Loading indicator
              if (_isLoadingThumbnail)
                Container(
                  color: Colors.black.withOpacity(0.3),
                  child: const Center(
                    child: CircularProgressIndicator(
                      color: Colors.white,
                      strokeWidth: 2,
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildThumbnailWidget() {
    if (_isLoadingThumbnail) {
      return Container(
        color: Colors.grey[900],
        child: const Center(
          child: Icon(
            Icons.video_file,
            size: 64,
            color: Colors.grey,
          ),
        ),
      );
    }

    if (_thumbnailError || _thumbnailData == null) {
      return Container(
        color: Colors.grey[900],
        child: const Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.video_file,
                size: 64,
                color: Colors.grey,
              ),
              SizedBox(height: 8),
              Text(
                'Video Preview\nUnavailable',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.grey,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),
      );
    }

    // Display the thumbnail
    return Image.memory(
      _thumbnailData!,
      fit: BoxFit.cover,
      errorBuilder: (context, error, stackTrace) {
        return Container(
          color: Colors.grey[900],
          child: const Center(
            child: Icon(
              Icons.broken_image,
              size: 64,
              color: Colors.grey,
            ),
          ),
        );
      },
    );
  }

   

  @override
  void dispose() {
    // Thumbnail data will be garbage collected automatically
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return _buildVideoContent(widget.videoUrl, widget.fileName);
  }
}

 