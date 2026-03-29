import 'dart:async';

import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import 'package:sizer/sizer.dart';
import 'package:video_player/video_player.dart';
import 'package:visibility_detector/visibility_detector.dart';

class VideoPost extends StatefulWidget {
  final String videoUrl;

  const VideoPost({super.key, required this.videoUrl});

  @override
  State<VideoPost> createState() => _VideoPostState();
}

class _VideoPostState extends State<VideoPost> {
  late VideoPlayerController _controller;
  bool _isPlaying = false;
  bool _isMuted = false;
  bool _isEnded = false;
  bool _showControls = false;
  Timer? _hideTimer;

  @override
  void initState() {
    super.initState();

    if (widget.videoUrl.startsWith('http')) {
      _controller = VideoPlayerController.network(widget.videoUrl);
    } else {
      _controller = VideoPlayerController.asset(widget.videoUrl);
    }

    _controller.initialize().then((_) {
      _controller.setVolume(1.0);
      setState(() {});
    });

    _controller.addListener(() {
      final isFinished = _controller.value.position >= _controller.value.duration &&
          !_controller.value.isPlaying &&
          _controller.value.isInitialized;

      if (isFinished && !_isEnded) {
        setState(() {
          _isEnded = true;
          _isPlaying = false;
          _showControls = true;
        });
      } else if (!isFinished && _isEnded) {
        setState(() {
          _isEnded = false;
        });
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    _hideTimer?.cancel();
    super.dispose();
  }

  void _togglePlay() {
    if (_isEnded) {
      _controller.seekTo(Duration.zero);
      _controller.play();
      setState(() {
        _isEnded = false;
        _isPlaying = true;
        _showControls = false;
      });
    } else {
      if (_isPlaying) {
        _controller.pause();
      } else {
        _controller.play();
        _startHideTimer();
      }
      setState(() => _isPlaying = !_isPlaying);
    }
  }

  void _toggleMute() {
    setState(() {
      _isMuted = !_isMuted;
      _controller.setVolume(_isMuted ? 0.0 : 1.0);
    });
  }

  void _handleVisibilityChange(VisibilityInfo info) {
    if (!_controller.value.isInitialized) return;

    if (info.visibleFraction == 0 && _controller.value.isPlaying) {
      _controller.pause();
      setState(() => _isPlaying = false);
    } else if (info.visibleFraction > 0.5 &&
        !_controller.value.isPlaying &&
        !_isEnded) {
      _controller.play();
      setState(() => _isPlaying = true);
      _startHideTimer();
    }
  }

  void _startHideTimer() {
    _hideTimer?.cancel();
    _hideTimer = Timer(const Duration(seconds: 2), () {
      if (mounted && !_isEnded) {
        setState(() => _showControls = false);
      }
    });
  }

  void _handleVideoTap() {
    setState(() => _showControls = true);
    _startHideTimer();
  }

  @override
  Widget build(BuildContext context) {
    return VisibilityDetector(
      key: Key(widget.videoUrl),
      onVisibilityChanged: _handleVisibilityChange,
      child: _controller.value.isInitialized
          ? GestureDetector(
        onTap: _handleVideoTap,
        child: Stack(
          children: [
            AspectRatio(
              aspectRatio: _controller.value.aspectRatio,
              child: ClipRRect(
                child: VideoPlayer(_controller),
              ),
            ),

            // Play/Pause/Replay icon (center)
            if (_showControls || _isEnded)
              Positioned.fill(
                child: GestureDetector(
                  onTap: _togglePlay,
                  child: Center(
                    child: CircleAvatar(
                      radius: 30,
                      backgroundColor: Colors.black45,
                      child: Icon(
                        _isEnded
                            ? Icons.replay
                            : _isPlaying
                            ? Icons.pause
                            : Icons.play_arrow,
                        color: Colors.white,
                        size: 30,
                      ),
                    ),
                  ),
                ),
              ),

            // Mute toggle (bottom-right)
            if (_showControls)
              Positioned(
                bottom: 10,
                right: 8,
                child: GestureDetector(
                  onTap: _toggleMute,
                  child: CircleAvatar(
                    backgroundColor: Colors.black45,
                    child: Icon(
                      _isMuted ? Icons.volume_off : Icons.volume_up,
                      color: Colors.white,
                      size: 20,
                    ),
                  ),
                ),
              ),

            // Progress bar (always visible)
            Positioned(
              bottom: 2,
              left: 0,
              right: 0,
              child: VideoProgressIndicator(
                _controller,
                allowScrubbing: true,
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                colors: VideoProgressColors(
                  playedColor: Colors.deepPurple,
                  bufferedColor: Colors.grey.shade400,
                  backgroundColor: Colors.grey.shade300,
                ),
              ),
            ),
          ],
        ),
      )
          : Container(
        height: 200,
        alignment: Alignment.center,
        child:    Center(
                              child: Lottie.asset(
                                                'assets/Lottie/HKM-Icon.json',
                                              width: 55,
                                          height: 55,
                                                fit: BoxFit.cover,
                                                repeat: true, // or false if you want to play only once
                                                animate: true, // enable animation
                              
                                              ),
                            )
      ),
    );
  }
}
