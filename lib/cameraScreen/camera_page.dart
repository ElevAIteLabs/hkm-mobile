import 'dart:io';
import 'package:camera/camera.dart';
import 'package:flutter/material.dart';

class CustomCameraScreen extends StatefulWidget {
  @override
  _CustomCameraScreenState createState() => _CustomCameraScreenState();
}

class _CustomCameraScreenState extends State<CustomCameraScreen> {
  CameraController? _cameraController;
  XFile? _capturedImage;
  late List<CameraDescription> _cameras;
  bool _isCameraInitialized = false;
  bool _isFrontCamera = false;

  @override
  void initState() {
    super.initState();
    _initializeCamera();
  }

  Future<void> _initializeCamera() async {
    _cameras = await availableCameras();
    final frontCamera = _cameras.firstWhere(
          (camera) => camera.lensDirection == CameraLensDirection.front,
      orElse: () => _cameras.first,
    );

    _isFrontCamera = frontCamera.lensDirection == CameraLensDirection.front;

    _cameraController = CameraController(frontCamera, ResolutionPreset.high);
    await _cameraController!.initialize();
    if (!mounted) return;
    setState(() {
      _isCameraInitialized = true;
    });
  }

  Future<void> _capturePhoto() async {
    if (!_cameraController!.value.isInitialized) return;
    final photo = await _cameraController!.takePicture();
    setState(() {
      _capturedImage = photo;
    });
  }

  @override
  void dispose() {
    _cameraController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_isCameraInitialized) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return SafeArea(
      child: Scaffold(
        body: _capturedImage == null
            ? Stack(
          fit: StackFit.expand,
          children: [
            CameraPreview(_cameraController!),
            Positioned(
              bottom: 50,
              left: 0,
              right: 0,
              child: Center(
                child: FloatingActionButton(
                  onPressed: _capturePhoto,
                  backgroundColor: Colors.white,
                  child: const Icon(Icons.camera_alt_outlined, color: Colors.black),
                ),
              ),
            ),
          ],
        )
            : Stack(
          fit: StackFit.expand,
          children: [
            // Flip the image horizontally if it's a front camera
            Transform(
              alignment: Alignment.center,
              transform: _isFrontCamera
                  ? Matrix4.rotationY(3.1415926535)
                  : Matrix4.identity(),
              child: Image.file(
                File(_capturedImage!.path),
                fit: BoxFit.cover,
                width: double.infinity,
                height: double.infinity,
              ),
            ),
            Positioned(
              bottom: 30,
              left: 30,
              right: 30,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  OutlinedButton.icon(
                    onPressed: () {
                      setState(() => _capturedImage = null);
                    },
                    icon: const Icon(Icons.refresh,color: Colors.white),
                    label: const Text("Retake",
                        style: TextStyle(color: Colors.white)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Color(0xFFA753A9),
                    ),
                  ),
                  ElevatedButton.icon(
                    onPressed: () {
                      Navigator.pop(context, _capturedImage!.path);
                    },
                    icon: const Icon(Icons.check, color: Colors.white),
                    label: const Text("Confirm",
                        style: TextStyle(color: Colors.white)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Color(0xFFA753A9),
                    ),
                  ),
                ],
              ),
            )
          ],
        ),
      ),
    );
  }
}
