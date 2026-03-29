import 'dart:io';

import 'package:dio/dio.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:open_filex/open_filex.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';

class DocumentWidget extends StatelessWidget {
  final String documentUrl; // Could be remote URL or local file path
  final String fileName;
  final bool isMyMessage;

  const DocumentWidget({
    Key? key,
    required this.documentUrl,
    required this.fileName,
    required this.isMyMessage,
  }) : super(key: key);

  bool get _isLocalFile {
    // Simple check if the url looks like a file path on device (adjust if needed)
    return !documentUrl.startsWith('http') && !documentUrl.startsWith('https');
  }

  Widget _buildDocumentContent(
      BuildContext context, String documentUrl, String fileName, bool isMyMessage) {
    final extension = fileName.split('.').last.toLowerCase();
    IconData icon;
    Color iconColor;

    switch (extension) {
      case 'pdf':
        icon = Icons.picture_as_pdf;
        iconColor = Colors.red;
        break;
      case 'doc':
      case 'docx':
        icon = Icons.description;
        iconColor = Colors.blue;
        break;
      case 'xls':
      case 'xlsx':
        icon = Icons.table_chart;
        iconColor = Colors.green;
        break;
      case 'jpg':
      case 'jpeg':
      case 'png':
      case 'gif':
      case 'bmp':
      case 'webp':
        icon = Icons.image;
        iconColor = Colors.orange;
        break;
      case 'mp4':
      case 'mov':
      case 'avi':
      case 'mkv':
      case 'flv':
        icon = Icons.videocam;
        iconColor = Colors.purple;
        break;
      default:
        icon = Icons.insert_drive_file;
        iconColor = Colors.grey;
    }

    // If local file, tapping anywhere opens file; if remote, tapping icon downloads
    return GestureDetector(
      onTap: _isLocalFile
          ? () => _openLocalFile(context, documentUrl)
          : null, // disable container tap if remote
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isMyMessage ? Colors.white.withOpacity(0.2) : Colors.grey[100],
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: iconColor, size: 32),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    fileName,
                    style: TextStyle(
                      color: isMyMessage ? Colors.white : Colors.black87,
                      fontWeight: FontWeight.w500,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    extension.toUpperCase(),
                    style: TextStyle(
                      color: isMyMessage ? Colors.white70 : Colors.grey[600],
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),

            // Show download icon only if remote URL
            if (!_isLocalFile)
              GestureDetector(
                onTap: () => _handleDocumentTap(context, documentUrl, fileName),
                child: Icon(
                  Icons.download,
                  color: isMyMessage ? Colors.white : Colors.grey[600],
                  size: 24,
                ),
              ),

            // Show open icon for local files
            if (_isLocalFile)
              GestureDetector(
                onTap: () => _openLocalFile(context, documentUrl),
                child: Icon(
                  Icons.open_in_new,
                  color: isMyMessage ? Colors.white : Colors.grey[600],
                  size: 24,
                ),
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _openLocalFile(BuildContext context, String filePath) async {
    final result = await OpenFilex.open(filePath);
    if (result.type != ResultType.done) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not open file: ${result.message}')),
      );
    }
  }

  Future<void> _handleDocumentTap(BuildContext context, String url, String fileName) async {
    final hasPermission = await _requestStoragePermission(context);
    if (!hasPermission) {
      _showPermissionDeniedDialog(context);
      return;
    }

    await _downloadFile(context, url, fileName);
  }

  Future<bool> _requestStoragePermission(BuildContext context) async {
    if (Platform.isAndroid) {
      PermissionStatus status;
      // You can improve this check using device_info_plus package to check Android version
      if (await _isAndroid13OrHigher()) {
        // Scoped storage by default, so permission unnecessary for downloads to public folder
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
        _showGoToSettingsDialog(context);
        return false;
      }

      return false;
    }
    // For iOS or others, generally no extra permission needed for download to app docs.
    return true;
  }

  Future<bool> _isAndroid13OrHigher() async {
    // Optional: Implement with device_info_plus to check SDK version
    return false;
  }

  void _showPermissionDeniedDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Permission Required'),
          content: const Text(
              'Storage permission is required to download files. Please grant permission to continue.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                _requestStoragePermission(context);
              },
              child: const Text('Try Again'),
            ),
          ],
        );
      },
    );
  }

  void _showGoToSettingsDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Permission Required'),
          content: const Text(
              'Storage permission has been permanently denied. Please go to app settings and enable storage permission manually.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                openAppSettings();
              },
              child: const Text('Go to Settings'),
            ),
          ],
        );
      },
    );
  }

  Future<String?> _selectFolder(BuildContext context) async {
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

  Future<void> _downloadFile(BuildContext context, String url, String fileName) async {
    try {
      final selectedFolder = await _selectFolder(context);
      if (selectedFolder == null) return; // User cancelled folder selection

      final dio = Dio();
      final path = '$selectedFolder/$fileName';

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Downloading...')),
      );

      await dio.download(
        url,
        path,
        onReceiveProgress: (received, total) {
          // Optionally show progress here via setState or Notifications
        },
      );

      final file = File(path);
      if (await file.exists()) {
        HapticFeedback.lightImpact();
        _showDownloadSuccessDialog(context, path, selectedFolder);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content: Text('Failed to save file'), backgroundColor: Colors.red),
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

  void _showDownloadSuccessDialog(
      BuildContext context, String filePath, String folderPath) {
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
    return _buildDocumentContent(context, documentUrl, fileName, isMyMessage);
  }
}
