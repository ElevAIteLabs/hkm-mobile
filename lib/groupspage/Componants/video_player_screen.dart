import 'dart:io';

import 'package:dio/dio.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:open_filex/open_filex.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:share_plus/share_plus.dart';
import 'package:video_player/video_player.dart';

class VideoPlayerScreen extends StatefulWidget {
  final String videoUrl;

  const VideoPlayerScreen({Key? key, required this.videoUrl}) : super(key: key);

  @override
  State<VideoPlayerScreen> createState() => _VideoPlayerScreenState();
}

class _VideoPlayerScreenState extends State<VideoPlayerScreen> {
  late VideoPlayerController _controller;
  bool _isLoading = true;
  bool _hasError = false;

  @override
  void initState() {
    super.initState();
    _initializeVideoPlayer();
  }

  Future<void> _initializeVideoPlayer() async {
    try {
      _controller = VideoPlayerController.network(widget.videoUrl);
      await _controller.initialize();
      _controller.setLooping(false);
      setState(() {
        _isLoading = false;
      });
      _controller.play();
    } catch (e) {
      print('Video player error: $e');
      setState(() {
        _isLoading = false;
        _hasError = true;
      });
    }
  }

  // Main download function with folder picker and success dialog
  Future<void> _downloadVideo() async {
    try {
      final status = await Permission.storage.request();
      if (!status.isGranted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Storage permission is required to download the video.'),
        ));
        return;
      }

      // Show folder picker dialog to select folder
      String? selectedFolder = await _showFolderPickerDialog();

      if (selectedFolder == null) {
        // User cancelled folder selection
        return;
      }

      final fileName = widget.videoUrl.split('/').last.split('?').first;
      final savePath = '$selectedFolder/$fileName';

      final dio = Dio();

      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('Starting download...'),
      ));

      await dio.download(
        widget.videoUrl,
        savePath,
        onReceiveProgress: (received, total) {
          if (total != -1) {
            final progress = (received / total * 100).toStringAsFixed(0);
            // Optionally, update UI or show progress
            // print('Downloading: $progress %');
          }
        },
      );

      // Show success dialog
      _showDownloadSuccessDialog(savePath, selectedFolder);
    } catch (e) {
      print('Download error: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to download video: $e')),
      );
    }
  }

  // Show a dialog to pick or confirm the folder to save the video
  Future<String?> _showFolderPickerDialog() async {
    String defaultFolderPath = '';

    if (Platform.isAndroid) {
      defaultFolderPath = '/storage/emulated/0/Download';
    } else if (Platform.isIOS) {
      final directory = await getApplicationDocumentsDirectory();
      defaultFolderPath = directory.path;
    } else {
      final directory = await getDownloadsDirectory();
      defaultFolderPath = directory?.path ?? '';
    }

    return showDialog<String>(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        TextEditingController folderController = TextEditingController(text: defaultFolderPath);

        return AlertDialog(
          title: const Text('Select Save Folder'),
          content: TextField(
            controller: folderController,
            readOnly: true,
            decoration: const InputDecoration(
              labelText: 'Save location',
              suffixIcon: Icon(Icons.folder_open),
            ),
            onTap: () async {
              // Open folder picker
              String? pickedDir = await FilePicker.platform.getDirectoryPath();
              if (pickedDir != null) {
                folderController.text = pickedDir;
              }
            },
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop(null);
              },
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.of(context).pop(folderController.text);
              },
              child: const Text('Save Here'),
            ),
          ],
        );
      },
    );
  }

  // Success dialog with option to open folder
  void _showDownloadSuccessDialog(String filePath, String folderPath) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Download Complete'),
        content: Text('Your video has been saved at:\n$folderPath'),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
            },
            child: const Text('Close'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(context).pop();
              _openFolderOrFile(filePath);
            },
            child: const Text('Open Folder'),
          ),
        ],
      ),
    );
  }

  // Open the saved video file to let native file explorer open folder
  void _openFolderOrFile(String filePath) async {
    final result = await OpenFilex.open(filePath);
    if (result.type != ResultType.done) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not open folder or file')),
      );
    }
  }

  void _shareVideoUrl() {
    Share.share(widget.videoUrl);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        iconTheme: const IconThemeData(color: Colors.white),
        title: const Text('Video Player', style: TextStyle(color: Colors.white)),
        actions: [
          IconButton(
            icon: const Icon(Icons.file_download),
            tooltip: 'Download Video',
            onPressed: _isLoading || _hasError ? null : _downloadVideo,
          ),
          IconButton(
            icon: const Icon(Icons.share),
            tooltip: 'Share Video URL',
            onPressed: _isLoading || _hasError ? null : _shareVideoUrl,
          ),
        ],
      ),
      body: Center(
        child: _isLoading
            ? const CircularProgressIndicator(color: Colors.white)
            : _hasError
                ? const Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.error, color: Colors.white, size: 64),
                      SizedBox(height: 16),
                      Text(
                        'Unable to load video',
                        style: TextStyle(color: Colors.white, fontSize: 18),
                      ),
                    ],
                  )
                : AspectRatio(
                    aspectRatio: _controller.value.aspectRatio,
                    child: Stack(
                      children: [
                        VideoPlayer(_controller),
                        VideoPlayerControls(controller: _controller),
                      ],
                    ),
                  ),
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }
}

class VideoPlayerControls extends StatefulWidget {
  final VideoPlayerController controller;

  const VideoPlayerControls({Key? key, required this.controller}) : super(key: key);

  @override
  State<VideoPlayerControls> createState() => _VideoPlayerControlsState();
}

class _VideoPlayerControlsState extends State<VideoPlayerControls> {
  bool _showControls = true;
  bool _isFullscreen = false;

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(() {
      if (mounted) setState(() {});
    });
  }

  String _formatDuration(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    final minutes = twoDigits(duration.inMinutes.remainder(60));
    final seconds = twoDigits(duration.inSeconds.remainder(60));
    return '$minutes:$seconds';
  }

  void _toggleFullscreen() {
    setState(() {
      _isFullscreen = !_isFullscreen;
    });
    if (_isFullscreen) {
      Navigator.of(context).push(MaterialPageRoute(
          builder: (context) => Scaffold(
                backgroundColor: Colors.black,
                body: SafeArea(
                  child: Center(
                    child: AspectRatio(
                      aspectRatio: widget.controller.value.aspectRatio,
                      child: Stack(
                        children: [
                          VideoPlayer(widget.controller),
                          VideoPlayerControls(controller: widget.controller),
                        ],
                      ),
                    ),
                  ),
                ),
              )));
    } else {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        setState(() {
          _showControls = !_showControls;
        });
      },
      child: Container(
        color: Colors.transparent,
        child: AnimatedOpacity(
          opacity: _showControls ? 1.0 : 0.0,
          duration: const Duration(milliseconds: 300),
          child: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.black.withOpacity(0.3),
                  Colors.transparent,
                  Colors.black.withOpacity(0.3),
                ],
              ),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Expanded(
                  child: Center(
                    child: GestureDetector(
                      onTap: () {
                        setState(() {
                          if (widget.controller.value.isPlaying) {
                            widget.controller.pause();
                          } else {
                            widget.controller.play();
                          }
                        });
                      },
                      child: Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: Colors.black.withOpacity(0.5),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          widget.controller.value.isPlaying ? Icons.pause : Icons.play_arrow,
                          color: Colors.white,
                          size: 40,
                        ),
                      ),
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      VideoProgressIndicator(
                        widget.controller,
                        allowScrubbing: true,
                        colors: const VideoProgressColors(
                          playedColor: Colors.white,
                          bufferedColor: Colors.grey,
                          backgroundColor: Colors.black54,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            _formatDuration(widget.controller.value.position),
                            style: const TextStyle(color: Colors.white),
                          ),
                          Row(
                            children: [
                              IconButton(
                                icon: Icon(
                                  _isFullscreen ? Icons.fullscreen_exit : Icons.fullscreen,
                                  color: Colors.white,
                                ),
                                onPressed: _toggleFullscreen,
                              ),
                            ],
                          ),
                          Text(
                            _formatDuration(widget.controller.value.duration),
                            style: const TextStyle(color: Colors.white),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
