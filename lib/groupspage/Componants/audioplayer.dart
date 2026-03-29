import 'dart:io';

import 'package:audioplayers/audioplayers.dart';
import 'package:dio/dio.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:open_filex/open_filex.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:sizer/sizer.dart';

class AudioPlayerWidget extends StatefulWidget {
  final String audioUrl;
  final String? fileName;
  final bool isMyMessage; // To style differently if needed

  const AudioPlayerWidget({
    Key? key,
    required this.audioUrl,
    this.fileName,
    this.isMyMessage = false,
  }) : super(key: key);

  @override
  State<AudioPlayerWidget> createState() => _AudioPlayerWidgetState();
}

class _AudioPlayerWidgetState extends State<AudioPlayerWidget> {
  late AudioPlayer _audioPlayer;
  PlayerState _playerState = PlayerState.stopped;
  Duration _duration = Duration.zero;
  Duration _position = Duration.zero;

  @override
  void initState() {
    super.initState();
    _audioPlayer = AudioPlayer();

    _audioPlayer.onPlayerStateChanged.listen((playerState) {
      if (mounted) {
        setState(() {
          _playerState = playerState;
        });
      }
    });

    _audioPlayer.onDurationChanged.listen((newDuration) {
      if (mounted) {
        setState(() {
          _duration = newDuration;
        });
      }
    });

    _audioPlayer.onPositionChanged.listen((newPosition) {
      if (mounted) {
        setState(() {
          _position = newPosition;
        });
      }
    });

    _audioPlayer.onPlayerComplete.listen((event) {
      if (mounted) {
        setState(() {
          _playerState = PlayerState.completed;
          _position = _duration;
        });
      }
    });
  }

  @override
  void dispose() {
    _audioPlayer.dispose();
    super.dispose();
  }

  Future<void> _togglePlayPause() async {
    try {
      if (_playerState == PlayerState.playing) {
        await _audioPlayer.pause();
      } else {
        await _audioPlayer.play(UrlSource(widget.audioUrl));
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Audio playback error: $e')),
      );
    }
  }

  String _formatDuration(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    final minutes = twoDigits(duration.inMinutes.remainder(60));
    final seconds = twoDigits(duration.inSeconds.remainder(60));
    return "$minutes:$seconds";
  }

  Future<void> _handleDownload() async {
    // Checking permission
    bool hasPermission = await _requestStoragePermission();
    if (!hasPermission) {
      _showPermissionDeniedDialog();
      return;
    }

    String? selectedPath = await _selectFolder();
    if (selectedPath == null) return; // User cancelled folder picking

    String fileName = widget.fileName ?? widget.audioUrl.split('/').last;
    String savePath = '$selectedPath/$fileName';

    final dio = Dio();
    try {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Downloading audio...')),
      );

      await dio.download(
        widget.audioUrl,
        savePath,
        onReceiveProgress: (received, total) {
          // Optional: Update progress indicator here
        },
      );

      final file = File(savePath);
      if (await file.exists()) {
        HapticFeedback.lightImpact();
        _showDownloadSuccessDialog(savePath, selectedPath);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content: Text('Failed to save audio file'),
              backgroundColor: Colors.red),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Download failed: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<bool> _requestStoragePermission() async {
    if (Platform.isAndroid) {
      PermissionStatus status;
      if (await _isAndroid13OrHigher()) {
        // Scoped storage makes the permission not mandatory for specific folders.
        return true;
      } else {
        status = await Permission.storage.status;
      }

      if (status.isGranted) return true;

      if (status.isDenied) {
        status = await Permission.storage.request();
        return status.isGranted;
      }

      if (status.isPermanentlyDenied) {
        _showGoToSettingsDialog();
        return false;
      }

      return false;
    }
    // iOS usually doesn't require storage permission
    return true;
  }

  Future<bool> _isAndroid13OrHigher() async {
    // Optionally implement via device_info_plus to check SDK version
    return false;
  }

  void _showPermissionDeniedDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Permission Required'),
        content: const Text(
            'Storage permission is required to download files. Please grant permission to continue.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _requestStoragePermission();
            },
            child: const Text('Try Again'),
          ),
        ],
      ),
    );
  }

  void _showGoToSettingsDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Permission Required'),
        content: const Text(
            'Storage permission has been permanently denied. Please go to app settings and enable storage permission manually.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              openAppSettings();
            },
            child: const Text('Go to Settings'),
          ),
        ],
      ),
    );
  }

  Future<String?> _selectFolder() async {
    String defaultFolder = '';
    if (Platform.isAndroid) {
      defaultFolder = '/storage/emulated/0/Download';
    } else if (Platform.isIOS) {
      final dir = await getApplicationDocumentsDirectory();
      defaultFolder = dir.path;
    } else {
      final dir = await getDownloadsDirectory();
      defaultFolder = dir?.path ?? '';
    }

    return showDialog<String>(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        final folderController = TextEditingController(text: defaultFolder);
        return AlertDialog(
          title: const Text('Select Save Folder'),
          content: TextField(
            controller: folderController,
            readOnly: true,
            decoration: const InputDecoration(
              labelText: 'Save Location',
              suffixIcon: Icon(Icons.folder_open),
            ),
            onTap: () async {
              final selected = await FilePicker.platform.getDirectoryPath();
              if (selected != null) {
                folderController.text = selected;
              }
            },
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, null),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(context, folderController.text),
              child: const Text('Save Here'),
            ),
          ],
        );
      },
    );
  }

  void _showDownloadSuccessDialog(String filePath, String folderPath) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Download Complete'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('File saved successfully!'),
            const SizedBox(height: 8),
            const Text('Location:', style: TextStyle(fontWeight: FontWeight.bold)),
            Text(folderPath, style: const TextStyle(fontSize: 12, color: Colors.grey)),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              OpenFilex.open(filePath);
            },
            child: const Text('Open File'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isMyMessage = widget.isMyMessage;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: isMyMessage ? Colors.purple.shade200 : Colors.grey.shade300,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            iconSize: 32,
            icon: Icon(
              _playerState == PlayerState.playing
                  ? Icons.pause_circle_filled
                  : Icons.play_circle_filled,
              color: isMyMessage ? Colors.white : Colors.black54,
            ),
            onPressed: _togglePlayPause,
          ),
          if (widget.fileName != null) ...[
            const SizedBox(width: 8),
            Flexible(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.fileName!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: isMyMessage ? Colors.white : Colors.black,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                    Text(
            "${_formatDuration(_position)} / ${_formatDuration(_duration)}",
            style: TextStyle(
              color: isMyMessage ? Colors.white70 : Colors.black87,
              fontSize: 8.sp,
            ),
          ),
                ],
              ),
            ),
          ],
        
        
            IconButton(
            iconSize: 28,
            icon: Icon(
              Icons.download,
              color: isMyMessage ? Colors.white : Colors.black54,
            ),
            tooltip: 'Download audio',
            onPressed: _handleDownload,
          ),
         
        ],
      ),
    );
  }
}
