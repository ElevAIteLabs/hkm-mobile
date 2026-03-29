import 'dart:io';

import 'package:dio/dio.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:open_filex/open_filex.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:share_plus/share_plus.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:photo_view/photo_view.dart';

class ImageViewerWidget extends StatelessWidget {
  final String imageUrl;
  final String? fileName;
  final bool isMyMessage;
  final List<String>? imageUrls; // New: list of images
  final int? initialIndex; // New: index of tapped image

  const ImageViewerWidget({
    Key? key,
    required this.imageUrl,
    this.fileName,
    this.isMyMessage = false,
    this.imageUrls,
    this.initialIndex,
  }) : super(key: key);

  Widget _buildImageContent(BuildContext context, String imageUrl) {
    return GestureDetector(
      onTap: () => _openFullScreenView(context),
      child: Hero(
        tag: imageUrl,
        child: Container(
          height: 250,
          width: 500,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: CachedNetworkImage(
              imageUrl: imageUrl,
              fit: BoxFit.fitWidth,
              placeholder: (context, url) => Container(
                height: 200,
                width: double.infinity,
                color: Colors.grey[300],
                child: const Center(
                  child: CircularProgressIndicator(),
                ),
              ),
              errorWidget: (context, url, error) => Container(
                height: 200,
                width: double.infinity,
                color: Colors.grey[300],
                child: const Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.error, color: Colors.red, size: 48),
                    SizedBox(height: 8),
                    Text(
                      'Failed to load image',
                      style: TextStyle(color: Colors.red),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _openFullScreenView(BuildContext context) {
    Navigator.of(context).push(
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) =>
            FullScreenImageView(
          imageUrls: imageUrls ?? [imageUrl],
          initialIndex: initialIndex ?? 0,
          fileName: fileName,
        ),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return FadeTransition(opacity: animation, child: child);
        },
        transitionDuration: const Duration(milliseconds: 300),
        opaque: false,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return _buildImageContent(context, imageUrl);
  }
}

class FullScreenImageView extends StatefulWidget {
  final List<String> imageUrls;
  final int initialIndex;
  final String? fileName;

  const FullScreenImageView({
    Key? key,
    required this.imageUrls,
    required this.initialIndex,
    this.fileName,
  }) : super(key: key);

  @override
  State<FullScreenImageView> createState() => _FullScreenImageViewState();
}

class _FullScreenImageViewState extends State<FullScreenImageView>
    with TickerProviderStateMixin {
  late AnimationController _animationController;
  bool _isVisible = true;
  bool _isDownloading = false;
  double _downloadProgress = 0.0;
  late PageController _pageController;
  late int _currentIndex;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 200),
      vsync: this,
    );
    _animationController.forward();
    _currentIndex = widget.initialIndex;
    _pageController = PageController(initialPage: widget.initialIndex);
  }

  @override
  void dispose() {
    _animationController.dispose();
    _pageController.dispose();
    super.dispose();
  }

  void _toggleUI() {
    setState(() {
      _isVisible = !_isVisible;
    });
    if (_isVisible) {
      _animationController.forward();
    } else {
      _animationController.reverse();
    }
  }

  Future<void> _downloadImage() async {
    final imageUrl = widget.imageUrls[_currentIndex];
    try {
      final hasPermission = await _requestStoragePermission();
      if (!hasPermission) {
        _showSnackBar('Storage permission is required to download images', isError: true);
        return;
      }

      final String? selectedFolder = await _showFolderPickerDialog();

      if (selectedFolder == null) {
        // User cancelled folder selection
        return;
      }

      setState(() {
        _isDownloading = true;
        _downloadProgress = 0.0;
      });

      final dio = Dio();

      final fileName = widget.fileName ??
          'image_${DateTime.now().millisecondsSinceEpoch}.jpg';
      final filePath = '$selectedFolder/$fileName';

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Downloading image...')),
      );

      await dio.download(
        imageUrl,
        filePath,
        onReceiveProgress: (received, total) {
          if (total != -1) {
            setState(() {
              _downloadProgress = received / total;
            });
          }
        },
      );

      final file = File(filePath);
      if (await file.exists()) {
        HapticFeedback.lightImpact();
        _showDownloadSuccessDialog(filePath, selectedFolder);
      } else {
        _showSnackBar('Failed to save image', isError: true);
      }
    } catch (e) {
      _showSnackBar('Error downloading image:  ${e.toString()}', isError: true);
      print('Download error: $e');
    } finally {
      if (mounted) {
        setState(() {
          _isDownloading = false;
          _downloadProgress = 0.0;
        });
      }
    }
  }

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
        final folderController = TextEditingController(text: defaultFolderPath);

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
              final pickedDir = await FilePicker.platform.getDirectoryPath();
              if (pickedDir != null) {
                folderController.text = pickedDir;
              }
            },
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(null),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.of(context).pop(folderController.text),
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
            const Text('Image saved successfully!'),
            const SizedBox(height: 8),
            const Text('Location:', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 4),
            Text(
              folderPath,
              style: const TextStyle(fontSize: 12, color: Colors.grey),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _openFileOrFolder(filePath);
            },
            child: const Text('Open Folder'),
          ),
        ],
      ),
    );
  }

  void _openFileOrFolder(String filePath) async {
    final result = await OpenFilex.open(filePath);
    if (result.type != ResultType.done) {
      _showSnackBar('Could not open folder or file', isError: true);
    }
  }

  Future<bool> _requestStoragePermission() async {
    if (Platform.isAndroid) {
      final status = await Permission.storage.status;
      if (status.isGranted) return true;

      if (status.isDenied) {
        final result = await Permission.storage.request();
        return result.isGranted;
      }

      if (status.isPermanentlyDenied) {
        _showPermissionDialog();
        return false;
      }
    }
    return true;
  }

  void _showPermissionDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Permission Required'),
        content: const Text(
            'Storage permission is required to download images. Please enable it in app settings.'),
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
            child: const Text('Open Settings'),
          ),
        ],
      ),
    );
  }

  void _showSnackBar(String message, {bool isError = false}) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: isError ? Colors.red : Colors.green,
          behavior: SnackBarBehavior.floating,
          margin: const EdgeInsets.all(16),
        ),
      );
    }
  }

  Future<void> _shareImage() async {
    final imageUrl = widget.imageUrls[_currentIndex];
    try {
      await Share.share(
        imageUrl,
        subject: widget.fileName ?? 'Shared Image',
      );
    } catch (e) {
      _showSnackBar('Error sharing image: ${e.toString()}', isError: true);
    }
  }

  void _showImageInfo() {
    final imageUrl = widget.imageUrls[_currentIndex];
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.black87,
      builder: (context) => Container(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Image Information',
              style: TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            if (widget.fileName != null) ...[
              _buildInfoRow('File Name', widget.fileName!),
              const SizedBox(height: 8),
            ],
            _buildInfoRow('URL', imageUrl),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () {
                      Navigator.pop(context);
                      _downloadImage();
                    },
                    icon: const Icon(Icons.download),
                    label: const Text('Download'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue,
                      foregroundColor: Colors.white,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () {
                      Navigator.pop(context);
                      _shareImage();
                    },
                    icon: const Icon(Icons.share),
                    label: const Text('Share'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      foregroundColor: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 80,
          child: Text(
            '$label:',
            style: const TextStyle(
              color: Colors.white70,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(color: Colors.white),
            overflow: TextOverflow.ellipsis,
            maxLines: 2,
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      extendBodyBehindAppBar: true,
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(kToolbarHeight),
        child: AnimatedBuilder(
          animation: _animationController,
          builder: (context, child) {
            return Transform.translate(
              offset: Offset(0, -50 * (1 - _animationController.value)),
              child: Opacity(
                opacity: _animationController.value,
                child: AppBar(
                  backgroundColor: Colors.black87,
                  elevation: 0,
                  leading: IconButton(
                    icon: const Icon(Icons.close, color: Colors.white),
                    onPressed: () => Navigator.pop(context),
                  ),
                  actions: [
                    if (_isDownloading)
                      Padding(
                        padding: const EdgeInsets.all(16),
                        child: SizedBox(
                          width: 24,
                          height: 24,
                          child: CircularProgressIndicator(
                            value: _downloadProgress,
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        ),
                      )
                    else ...[
                      IconButton(
                        icon: const Icon(Icons.download, color: Colors.white),
                        onPressed: _downloadImage,
                        tooltip: 'Download Image',
                      ),
                      IconButton(
                        icon: const Icon(Icons.share, color: Colors.white),
                        onPressed: _shareImage,
                        tooltip: 'Share Image',
                      ),
                      IconButton(
                        icon: const Icon(Icons.info_outline, color: Colors.white),
                        onPressed: _showImageInfo,
                        tooltip: 'Image Info',
                      ),
                    ],
                  ],
                ),
              ),
            );
          },
        ),
      ),
      body: GestureDetector(
        onTap: _toggleUI,
        child: PageView.builder(
          controller: _pageController,
          itemCount: widget.imageUrls.length,
          onPageChanged: (index) {
            setState(() {
              _currentIndex = index;
            });
          },
          itemBuilder: (context, index) {
            final imageUrl = widget.imageUrls[index];
            return Hero(
              tag: imageUrl,
              child: PhotoView(
                imageProvider: CachedNetworkImageProvider(imageUrl),
                minScale: PhotoViewComputedScale.contained,
                maxScale: PhotoViewComputedScale.covered * 3,
                initialScale: PhotoViewComputedScale.contained,
                loadingBuilder: (context, event) => Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const CircularProgressIndicator(color: Colors.white),
                      const SizedBox(height: 16),
                      Text(
                        event == null
                            ? 'Loading...'
                            : '${((event.cumulativeBytesLoaded / (event.expectedTotalBytes ?? 1)) * 100).toInt()}%',
                        style: const TextStyle(color: Colors.white),
                      ),
                    ],
                  ),
                ),
                errorBuilder: (context, error, stackTrace) => const Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.error, color: Colors.red, size: 64),
                      SizedBox(height: 16),
                      Text(
                        'Failed to load image',
                        style: TextStyle(color: Colors.white),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
