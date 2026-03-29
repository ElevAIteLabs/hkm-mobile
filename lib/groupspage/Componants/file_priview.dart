import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import 'dart:io';

class FilePreviewWidget extends StatefulWidget {
  final File selectedFile;
  final String fileType;
  final TextEditingController messageController;
  final bool isUploading;
  final VoidCallback onRemove;
  final VoidCallback onSend;

  const FilePreviewWidget({
    Key? key,
    required this.selectedFile,
    required this.fileType,
    required this.messageController,
    required this.isUploading,
    required this.onRemove,
    required this.onSend,
  }) : super(key: key);

  @override
  _FilePreviewWidgetState createState() => _FilePreviewWidgetState();
}

class _FilePreviewWidgetState extends State<FilePreviewWidget> {
  VideoPlayerController? _videoController;
  Future<void>? _initializeVideoPlayerFuture;
  bool _isPlaying = false;

  @override
  void initState() {
    super.initState();
    if (widget.fileType.startsWith('video/')) {
      _videoController = VideoPlayerController.file(widget.selectedFile);
      _initializeVideoPlayerFuture = _videoController!.initialize().then((_) {
        setState(() {}); // Ensure widget rebuilds with initialized player
      });
      _videoController!.setLooping(true);

      _videoController!.addListener(() {
        if (mounted) {
          setState(() {
            // Track playing state and update play/pause UI
            _isPlaying = _videoController!.value.isPlaying;
          });
        }
      });
    }
  }

  @override
  void dispose() {
    _videoController?.dispose();
    super.dispose();
  }

  void _handlePlayPause() {
    if (_videoController != null && _videoController!.value.isInitialized) {
      if (_videoController!.value.isPlaying) {
        _videoController!.pause();
      } else {
        _videoController!.play();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(8),
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: Colors.grey[100],
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.black, width: 2),
      ),
      child: Column(
        children: [
          Container(
            width: 250,
            height: 410,
            decoration: BoxDecoration(
              color: Colors.grey[300],
              borderRadius: BorderRadius.circular(8),
            ),
            child: _buildFilePreview(),
          ),
          Row(
            children: [
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.selectedFile.path.split('/').last,
                      style: const TextStyle(fontWeight: FontWeight.w500),
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      _getFileTypeLabel(),
                      style: TextStyle(color: Colors.grey[600], fontSize: 12),
                    ),
                  ],
                ),
              ),
              IconButton(
                icon: const Icon(Icons.close, color: Colors.red),
                onPressed: widget.onRemove,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFilePreview() {
    if (widget.fileType.startsWith('image/')) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: Image.file(widget.selectedFile, fit: BoxFit.cover),
      );
    } else if (widget.fileType.startsWith('video/')) {
      if (_initializeVideoPlayerFuture == null) {
        return const Center(child: CircularProgressIndicator());
      }
      return FutureBuilder(
        future: _initializeVideoPlayerFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.done) {
            return Stack(
              alignment: Alignment.center,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: AspectRatio(
                    aspectRatio: _videoController!.value.aspectRatio,
                    child: VideoPlayer(_videoController!),
                  ),
                ),
                if (!_isPlaying)
                  GestureDetector(
                    onTap: _handlePlayPause,
                    child: Container(
                      color: Colors.black.withOpacity(0.3),
                      child: const Icon(
                        Icons.play_arrow,
                        size: 64,
                        color: Colors.white,
                      ),
                    ),
                  ),
                if (_isPlaying)
                  GestureDetector(
                    onTap: _handlePlayPause,
                    child: Container(
                      color: Colors.transparent,
                    ),
                  ),
              ],
            );
          } else {
            return const Center(child: CircularProgressIndicator());
          }
        },
      );
    } else {
      return const Icon(Icons.insert_drive_file, size: 30, color: Colors.blue);
    }
  }

  String _getFileTypeLabel() {
    if (widget.fileType.startsWith('image/')) {
      return 'Image';
    } else if (widget.fileType.startsWith('video/')) {
      return 'Video';
    } else {
      return 'Document';
    }
  }
}
