import 'dart:io';
import 'dart:ui' as ui;
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hkmcommunity.app/api_service/user_api_service.dart';
import 'package:image_picker/image_picker.dart';
import 'package:sizer/sizer.dart';
import 'package:video_player/video_player.dart';

import '../../constants/constants.dart';
import '../../constants/imageConstant.dart';
import '../../globalwidget/button.dart';
import '../responsive.dart';
import '../../services/review_service.dart';


const imageIcon = Images.GallaryIcon2;
const videoIcon = Images.GallaryIcon2;
const removeIcon = Images.camera;

class ImageCropData {
  final XFile originalImage;
  double offsetX;
  double offsetY;
  double scale;
  ui.Image? decodedImage;

  ImageCropData({
    required this.originalImage,
    this.offsetX = 0.0,
    this.offsetY = 0.0,
    this.scale = 1.0,
    this.decodedImage,
  });
}

class CreatePostPage extends StatefulWidget {
  final String? initialText;
  final int? rejectedFeedId;

  const CreatePostPage({Key? key, this.initialText, this.rejectedFeedId}) : super(key: key);

  @override
  State<CreatePostPage> createState() => _CreatePostPageState();
}

class _CreatePostPageState extends State<CreatePostPage> {
  final TextEditingController _textController = TextEditingController();
  final ImagePicker _picker = ImagePicker();

  // Store video controllers to properly dispose them
  final Map<String, VideoPlayerController> _videoControllers = {};

  // Store image crop data
  List<ImageCropData> _imageCropData = [];
  XFile? _video;

  bool get canPost =>
      _textController.text.trim().isNotEmpty ||
      _imageCropData.isNotEmpty ||
      _video != null;

  @override
  void initState() {
    super.initState();
    if (widget.initialText != null) {
      _textController.text = widget.initialText!;
    }
    _textController.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _textController.dispose();
    // Dispose all video controllers
    _videoControllers.values.forEach((controller) {
      controller.dispose();
    });
    _videoControllers.clear();
    super.dispose();
  }

  String _normalizeTextForLinks(String input) {
    final text = input.trim();
    if (text.isEmpty) return text;

    final isSingleToken = !text.contains(RegExp(r'\s'));
    if (isSingleToken) {
      if (text.startsWith('www.')) return 'https://$text';
      if (text.contains('.') &&
          !text.startsWith('http://') &&
          !text.startsWith('https://')) {
        return 'https://$text';
      }
    }

    final replaced = text.replaceAllMapped(
      RegExp(r'(^|\s)(www\.[^\s]+)', caseSensitive: false),
      (m) => '${m.group(1)}https://${m.group(2)}',
    );

    return replaced;
  }

  // Fixed video controller initialization with proper error handling
  Future<VideoPlayerController?> _initializeVideoController(
      String videoPath) async {
    try {
      // Check if controller already exists
      if (_videoControllers.containsKey(videoPath)) {
        return _videoControllers[videoPath];
      }

      final controller = VideoPlayerController.file(File(videoPath));
      await controller.initialize();
      _videoControllers[videoPath] = controller;
      return controller;
    } catch (e) {
      print('Error initializing video controller: $e');
      return null;
    }
  }

  // Load and decode image
  Future<ui.Image> _loadImage(String path) async {
    final data = await File(path).readAsBytes();
    final codec = await ui.instantiateImageCodec(data);
    final frame = await codec.getNextFrame();
    return frame.image;
  }

  _submit() async {
    final title = _normalizeTextForLinks(_textController.text.trim());

    if (title.isEmpty && _imageCropData.isEmpty && _video == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text('Please add at least a title, image, or video.')),
      );
      return;
    }

    int fileType = 2;
    dynamic fileData;

    if (_imageCropData.isNotEmpty) {
      fileType = 0;
      // For now, using original paths. You can implement crop saving here
      fileData = _imageCropData.map((data) => data.originalImage.path).toList();
    } else if (_video != null) {
      fileType = 1;
      fileData = _video!.path;
    }

    print('POSTING...');
    print('Title: $title');
    print('File Type: $fileType');
    print('File Path(s): $fileData');

    try {
      final response = await UserAPI().CreateFeedApi(
        context,
        title,
        fileType,
        fileData,
      );

      if (response != null) {
        if (widget.rejectedFeedId != null) {
          try {
            await UserAPI().deleteFeedApi(context, widget.rejectedFeedId!);
          } catch (e) {
            print("Failed to delete old rejected post: $e");
          }
        }
        // 🔹 Hit IsMenteeApi immediately
        final isMenteeResponse = await UserAPI().IsMenteeApi(context);

        String message = widget.rejectedFeedId != null ? "Post updated successfully!" : "Post Request sent successfully!";

        if (isMenteeResponse != null && isMenteeResponse['isMentor'] == true) {
          message = "Posted Successfully!";
        }

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(message)),
        );

        ReviewService.maybeShowReviewPrompt(isPositiveMoment: true);

        Navigator.pop(context, true);

      }
    } catch (e) {
      print('Error creating post: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content:
                Text('Failed to send create post Request. Please try again.')),
      );
    }
  }

  Future<void> _pickImages() async {
    try {
      final picked = await _picker.pickMultiImage();
      if (picked != null) {
        final newImages = picked.take(10 - _imageCropData.length);

        for (XFile image in newImages) {
          final decodedImage = await _loadImage(image.path);
          final cropData = ImageCropData(
            originalImage: image,
            decodedImage: decodedImage,
          );

          // Calculate initial scale and offset for center crop
          final imageAspect = decodedImage.width / decodedImage.height;
          if (imageAspect > 1) {
            // Landscape image - scale to fit height
            cropData.scale = 1.0;
          } else {
            // Portrait image - scale to fit width
            cropData.scale = 1.0;
          }

          _imageCropData.add(cropData);

          // Show crop screen for multiple images
          if (_imageCropData.length > 1) {
            await _showCropScreen(cropData);
          }
        }

        setState(() {
          _video = null;
          _videoControllers.values
              .forEach((controller) => controller.dispose());
          _videoControllers.clear();
        });
      }
    } catch (e) {
      print('Error picking images: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to pick images')),
      );
    }
  }

  Future<void> _showCropScreen(ImageCropData cropData) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => CropScreen(cropData: cropData),
      ),
    );
  }

  Future<void> _editImage(ImageCropData cropData) async {
    await _showCropScreen(cropData);
    setState(() {}); // Refresh the UI after crop changes
  }

  Future<void> _pickVideo() async {
    try {
      final picked = await _picker.pickVideo(source: ImageSource.gallery);
      if (picked != null) {
        final tempController = VideoPlayerController.file(File(picked.path));
        await tempController.initialize();
        final duration = tempController.value.duration;
        tempController.dispose();

        if (duration.inMinutes >= 3) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Video length must be less than 3 minutes.'),
            ),
          );
          return;
        }

        setState(() {
          _video = picked;
          _imageCropData.clear();
          _videoControllers.values
              .forEach((controller) => controller.dispose());
          _videoControllers.clear();
        });
      }
    } catch (e) {
      print('Error picking video: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to pick video')),
      );
    }
  }

  Widget get _mediaRow {
    if (_video != null) {
      return _videoItem(_video!);
    } else {
      return Row(
        children: [
          ..._imageCropData
              .asMap()
              .entries
              .map((entry) => _imageItem(entry.value, entry.key)),
          if (_imageCropData.length < 10)
            _mediaAddButton(label: '${_imageCropData.length}/10'),
        ],
      );
    }
  }

  Widget _videoItem(XFile video) {
    return FutureBuilder<VideoPlayerController?>(
      future: _initializeVideoController(video.path),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.done) {
          if (snapshot.hasData && snapshot.data != null) {
            final controller = snapshot.data!;
            return Stack(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: AspectRatio(
                    aspectRatio: controller.value.aspectRatio,
                    child: VideoPlayer(controller),
                  ),
                ),
                Positioned.fill(
                  child: Center(
                    child: Icon(Icons.play_circle_fill,
                        size: 40, color: Colors.white),
                  ),
                ),
                Positioned(
                  top: 4,
                  right: 4,
                  child: GestureDetector(
                    onTap: () {
                      _videoControllers.remove(video.path)?.dispose();
                      setState(() => _video = null);
                    },
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                      ),
                      padding: EdgeInsets.all(2),
                      child: Image.asset(
                        Images.DeleteIcon,
                        width: 20,
                        height: 20,
                      ),
                    ),
                  ),
                ),
              ],
            );
          } else {
            return Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(8),
              ),
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.error_outline, color: Colors.red, size: 30),
                    SizedBox(height: 4),
                    Text(
                      'Video Error',
                      style: TextStyle(fontSize: 12, color: Colors.red),
                    ),
                  ],
                ),
              ),
            );
          }
        } else {
          return Container(
            width: 100,
            height: 100,
            decoration: BoxDecoration(
              color: Colors.grey[300],
              borderRadius: BorderRadius.circular(8),
            ),
            child: Center(child: CircularProgressIndicator()),
          );
        }
      },
    );
  }

  Widget _imageItem(ImageCropData cropData, int index) {
    final showCropControls = _imageCropData.length > 1;

    return Container(
      margin: EdgeInsets.only(left: 8.0),
      child: Stack(
        children: [
          GestureDetector(
            onTap: showCropControls ? () => _editImage(cropData) : null,
            child: Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.grey.shade300),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: showCropControls
                    ? _buildCropPreview(cropData)
                    : Image.file(
                        File(cropData.originalImage.path),
                        width: 100,
                        height: 100,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return Container(
                            width: 100,
                            height: 100,
                            color: Colors.grey[300],
                            child: Icon(Icons.error, color: Colors.red),
                          );
                        },
                      ),
              ),
            ),
          ),
          Positioned(
            top: 4,
            right: 4,
            child: GestureDetector(
              onTap: () => setState(() => _imageCropData.removeAt(index)),
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                ),
                padding: EdgeInsets.all(2),
                child: Image.asset(
                  Images.DeleteIcon,
                  width: 20,
                  height: 20,
                ),
              ),
            ),
          ),
          if (showCropControls)
            Positioned(
              bottom: 4,
              left: 4,
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                decoration: BoxDecoration(
                  color: Colors.black54,
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  'Edit',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 10,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildCropPreview(ImageCropData cropData) {
    if (cropData.decodedImage == null) {
      return Container(
        color: Colors.grey[300],
        child: Center(child: CircularProgressIndicator()),
      );
    }

    return CustomPaint(
      size: Size(100, 100),
      painter: CropPreviewPainter(
        image: cropData.decodedImage!,
        offsetX: cropData.offsetX,
        offsetY: cropData.offsetY,
        scale: cropData.scale,
      ),
    );
  }

  Widget _mediaAddButton({required String label}) {
    return GestureDetector(
      onTap: () async {
        if (_video == null) await _pickImages();
      },
      child: Padding(
        padding: EdgeInsets.only(left: 8.0, bottom: 8),
        child: Container(
          width: 25.w,
          height: 25.h,
          margin: EdgeInsets.only(right: 2),
          decoration: BoxDecoration(
            color: tLiteGrey.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.max,
              children: [
                Stack(
                  children: [
                    Image.asset(
                      Images.PlusIcon1,
                      width: 12.w,
                      height: 10.h,
                    ),
                    Positioned(
                      bottom: 2,
                      right: 4,
                      child: Text(
                        label,
                        style: GoogleFonts.mavenPro(
                          fontSize: isTab(context) ? 10.sp : 11.sp,
                          color: tGrey4,
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _uploadButton() {
    return Column(
      children: [
        ElevatedButton.icon(
          icon: Image.asset(imageIcon, width: 24, height: 24),
          label: Text('Upload Image'),
          onPressed: _pickImages,
          style: ElevatedButton.styleFrom(
            foregroundColor: Colors.black,
            backgroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
            padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          ),
        ),
        Text(
          'Max 10 images',
          style: GoogleFonts.mavenPro(
            fontSize: isTab(context) ? 10.sp : 12.sp,
            color: tGrey4,
            fontWeight: FontWeight.w400,
          ),
        ),
      ],
    );
  }

  Widget _uploadVideoButton() {
    return Column(
      children: [
        ElevatedButton.icon(
          icon: Image.asset(videoIcon, width: 24, height: 24),
          label: Text('Upload Video'),
          onPressed: _pickVideo,
          style: ElevatedButton.styleFrom(
            foregroundColor: Colors.black,
            backgroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
            padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          ),
        ),
        Text(
          'Max 1 video',
          style: GoogleFonts.mavenPro(
            fontSize: isTab(context) ? 10.sp : 12.sp,
            color: tGrey4,
            fontWeight: FontWeight.w400,
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: appBackgroundColour,
      appBar: AppBar(
        backgroundColor: appBackgroundColour,
        leading: Padding(
          padding: EdgeInsets.all(8.0),
          child: InkWell(
            onTap: () => Navigator.pop(context),
            child: Image.asset(
              Images.BackIcon1,
              height: 5.h,
              width: 5.w,
            ),
          ),
        ),
        title: Text(
          'Create Post',
          style: GoogleFonts.inter(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: Colors.black,
          ),
        ),
        centerTitle: false,
        actions: [
          Center(
            child: Button(
              height: 45.0,
              width: isTab(context) ? 100.w : 20.w,
              textcolor: Colors.white,
              bottonText: 'Post',
              color: canPost ? skite : tGrey3,
              onTap: (startLoading, stopLoading, btnState) {
                if (canPost) {
                  startLoading();
                  _submit().whenComplete(() {
                    stopLoading();
                  });
                }
              },
            ),
          ),
          SizedBox(width: 4.w),
        ],
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.all(8),
          child: Column(
            children: [
              Container(
                height: 320,
                padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: LitePink.withOpacity(0.04),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _textController,
                        maxLength: 1000,
                        maxLines: null,
                        style: TextStyle(fontSize: 14),
                        decoration: InputDecoration(
                          hintText: 'Share your spiritual journey...',
                          hintStyle: GoogleFonts.mavenPro(
                            color: Color(0xFF7D8A98),
                            fontSize: isTab(context) ? 10.sp : 12.sp,
                            fontWeight: FontWeight.w400,
                          ),
                          border: InputBorder.none,
                          counterText: '', // Hide default
                        ),
                      ),
                    ),
                    Align(
                      alignment: Alignment.bottomRight,
                      child: ValueListenableBuilder<TextEditingValue>(
                        valueListenable: _textController,
                        builder: (context, value, child) {
                          return Text(
                            ' ${value.text.length}/1000',
                            style: TextStyle(
                              color: Colors.grey,
                              fontSize: 12,
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),

              // Padding(
              //   padding: EdgeInsets.only(right: 8.0),
              //   child: Row(
              //     mainAxisAlignment: MainAxisAlignment.end,
              //     children: [
              //       Text(
              //         "Max 500 characters",
              //         style: GoogleFonts.mavenPro(
              //           fontSize: isTab(context) ? 10.sp : 11.sp,
              //           color: tGrey4,
              //           fontWeight: FontWeight.w400,
              //         ),
              //       )
              //     ],
              //   ),
              // ),
              SizedBox(height: 16),
              if (_video == null && _imageCropData.isEmpty)
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _uploadButton(),
                    SizedBox(width: 8),
                    _uploadVideoButton(),
                  ],
                ),
              SizedBox(height: 16),
              if (_imageCropData.isNotEmpty || _video != null)
                Container(
                  height: 13.h,
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: _mediaRow,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class CropScreen extends StatefulWidget {
  final ImageCropData cropData;

  const CropScreen({Key? key, required this.cropData}) : super(key: key);

  @override
  _CropScreenState createState() => _CropScreenState();
}

class _CropScreenState extends State<CropScreen> {
  late double _scale;
  late double _offsetX;
  late double _offsetY;
  late double _rotation;

  @override
  void initState() {
    super.initState();
    _scale = widget.cropData.scale;
    _offsetX = widget.cropData.offsetX;
    _offsetY = widget.cropData.offsetY;
    _rotation = 0.0;
  }

  void _onScaleStart(ScaleStartDetails details) {
    // Store initial values
  }

  void _onScaleUpdate(ScaleUpdateDetails details) {
    setState(() {
      // Update scale (zoom)
      _scale = (_scale * details.scale).clamp(0.5, 3.0);

      // Update position
      _offsetX += details.focalPointDelta.dx / 200;
      _offsetY += details.focalPointDelta.dy / 200;

      // Clamp offsets to prevent over-panning
      _offsetX = _offsetX.clamp(-1.0, 1.0);
      _offsetY = _offsetY.clamp(-1.0, 1.0);
    });
  }

  void _onScaleEnd(ScaleEndDetails details) {
    // Save the final values
    widget.cropData.scale = _scale;
    widget.cropData.offsetX = _offsetX;
    widget.cropData.offsetY = _offsetY;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.close, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Move and scale',
          style: TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.w500,
          ),
        ),
        centerTitle: true,
      ),
      body: Stack(
        children: [
          // Main crop area
          Center(
            child: Container(
              width: MediaQuery.of(context).size.width,
              height: MediaQuery.of(context).size.width, // Square for 1:1 ratio
              child: GestureDetector(
                onScaleStart: _onScaleStart,
                onScaleUpdate: _onScaleUpdate,
                onScaleEnd: _onScaleEnd,
                child: Stack(
                  children: [
                    // Background image (blurred)
                    Positioned.fill(
                      child: widget.cropData.decodedImage != null
                          ? CustomPaint(
                              painter: BackgroundImagePainter(
                                image: widget.cropData.decodedImage!,
                              ),
                            )
                          : Container(color: Colors.grey[800]),
                    ),
                    // Crop area
                    Center(
                      child: Container(
                        width: MediaQuery.of(context).size.width * 0.8,
                        height: MediaQuery.of(context).size.width * 0.8,
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: widget.cropData.decodedImage != null
                              ? CustomPaint(
                                  painter: CropPreviewPainter(
                                    image: widget.cropData.decodedImage!,
                                    offsetX: _offsetX,
                                    offsetY: _offsetY,
                                    scale: _scale,
                                  ),
                                )
                              : Container(color: Colors.grey[300]),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          // Bottom buttons
          Positioned(
            bottom: 50,
            left: 0,
            right: 0,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text(
                    'Cancel',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                TextButton(
                  onPressed: () {
                    // Save the crop data
                    widget.cropData.scale = _scale;
                    widget.cropData.offsetX = _offsetX;
                    widget.cropData.offsetY = _offsetY;
                    Navigator.pop(context);
                  },
                  child: Text(
                    'Choose',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class CropPreviewPainter extends CustomPainter {
  final ui.Image image;
  final double offsetX;
  final double offsetY;
  final double scale;

  CropPreviewPainter({
    required this.image,
    required this.offsetX,
    required this.offsetY,
    required this.scale,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..isAntiAlias = true;

    // Calculate the crop area (1:1 aspect ratio)
    final cropSize = size.width; // Square crop
    final rect = Rect.fromLTWH(0, 0, cropSize, cropSize);

    // Calculate image dimensions and positioning
    final imageAspectRatio = image.width / image.height;
    double drawWidth, drawHeight;

    if (imageAspectRatio > 1) {
      // Landscape image
      drawHeight = cropSize;
      drawWidth = drawHeight * imageAspectRatio;
    } else {
      // Portrait image
      drawWidth = cropSize;
      drawHeight = drawWidth / imageAspectRatio;
    }

    // Apply scale
    drawWidth *= scale;
    drawHeight *= scale;

    // Calculate position with offset
    final dx =
        (cropSize - drawWidth) / 2 + offsetX * (drawWidth - cropSize) / 2;
    final dy =
        (cropSize - drawHeight) / 2 + offsetY * (drawHeight - cropSize) / 2;

    // Clip to crop area
    canvas.clipRect(rect);

    // Draw the image
    final imageRect = Rect.fromLTWH(dx, dy, drawWidth, drawHeight);
    canvas.drawImageRect(
      image,
      Rect.fromLTWH(0, 0, image.width.toDouble(), image.height.toDouble()),
      imageRect,
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

class BackgroundImagePainter extends CustomPainter {
  final ui.Image image;

  BackgroundImagePainter({required this.image});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..isAntiAlias = true;

    // Draw blurred background
    final imageRect = Rect.fromLTWH(0, 0, size.width, size.height);
    canvas.drawImageRect(
      image,
      Rect.fromLTWH(0, 0, image.width.toDouble(), image.height.toDouble()),
      imageRect,
      paint,
    );

    // Add dark overlay
    canvas.drawRect(
      Rect.fromLTWH(0, 0, size.width, size.height),
      Paint()..color = Colors.black.withOpacity(0.7),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
