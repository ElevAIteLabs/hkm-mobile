import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:youtube_player_iframe/youtube_player_iframe.dart';

class YouTubePlayerScreen extends StatefulWidget {
  final String youtubeUrl;

  const YouTubePlayerScreen({super.key, required this.youtubeUrl});

  @override
  State<YouTubePlayerScreen> createState() => _YouTubePlayerScreenState();
}

class _YouTubePlayerScreenState extends State<YouTubePlayerScreen> {
  YoutubePlayerController? _controller;
  bool _canEmbed = true; // if false -> show "Open in YouTube"

  @override
  void initState() {
    super.initState();
    _initPlayer();
  }

  /// Remove tracking params like ?si=... to help ID extraction
  String _cleanYoutubeUrl(String url) {
    final uri = Uri.tryParse(url.trim());
    if (uri == null) return url.trim();
    return uri.replace(query: '', fragment: '').toString();
  }

  /// Robust extractor (supports: watch?v=, youtu.be/, /embed/, /shorts/, /live/)
  String? _extractVideoId(String url) {
    final cleaned = _cleanYoutubeUrl(url);

    // 1) Try package helper first
    final fromPkg = YoutubePlayerController.convertUrlToId(cleaned);
    if (fromPkg != null && fromPkg.isNotEmpty) return fromPkg;

    // 2) Fallback manual parsing
    try {
      final input = cleaned.trim();

      // If backend sends only video id
      if (RegExp(r'^[a-zA-Z0-9_-]{11}$').hasMatch(input)) return input;

      final uri = Uri.tryParse(input);
      if (uri == null) return null;

      if (uri.host == 'youtu.be' && uri.pathSegments.isNotEmpty) {
        return uri.pathSegments[0];
      }

      if (uri.host.contains('youtube.com')) {
        // watch?v=
        final v = uri.queryParameters['v'];
        if (v != null && v.isNotEmpty) return v;

        if (uri.pathSegments.isNotEmpty) {
          final first = uri.pathSegments[0];

          // /embed/ID
          if (first == 'embed' && uri.pathSegments.length > 1) {
            return uri.pathSegments[1];
          }

          // /shorts/ID
          if (first == 'shorts' && uri.pathSegments.length > 1) {
            return uri.pathSegments[1];
          }

          // /live/ID
          if (first == 'live' && uri.pathSegments.length > 1) {
            return uri.pathSegments[1];
          }
        }
      }
    } catch (_) {
      return null;
    }

    return null;
  }

  Future<void> _initPlayer() async {
    final videoId = _extractVideoId(widget.youtubeUrl);

    // If we couldn't get a valid ID, skip embed and show "Open in YouTube"
    if (videoId == null || !RegExp(r'^[a-zA-Z0-9_-]{11}$').hasMatch(videoId)) {
      setState(() => _canEmbed = false);
      return;
    }

    final controller = YoutubePlayerController.fromVideoId(
      videoId: videoId,
      autoPlay: false,
      params: const YoutubePlayerParams(
        showControls: true,
        showFullscreenButton: true,
        // You can add: enableJavaScript: true (not needed normally)
      ),
    );

    // Listen for errors. When embed is blocked, player throws error events.
    controller.listen((value) {
      // When YouTube blocks embed, you often see errors; we switch to external fallback.
      // Different versions expose error via value.playerState / value.errorCode.
      // We'll defensively check for "error" state.
      if (value.playerState == PlayerState.unknown) return;

      // Some builds surface error as: value.hasError
      if (value.hasError == true) {
        if (mounted) setState(() => _canEmbed = false);
      }
    });

    setState(() {
      _controller = controller;
      _canEmbed = true;
    });
  }

  Future<void> _openInYoutube() async {
    final url = _cleanYoutubeUrl(widget.youtubeUrl);
    final uri = Uri.parse(url);
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  @override
  void dispose() {
    _controller?.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: _canEmbed && _controller != null
            ? SingleChildScrollView(
                child: Column(
                  children: [
                    YoutubePlayer(
                      controller: _controller!,
                      aspectRatio: 16 / 9,
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      "Enjoy the video!",
                      style:
                          TextStyle(fontSize: 18, fontWeight: FontWeight.w500),
                    ),
                  ],
                ),
              )
            : Center(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.play_circle_outline, size: 60),
                      const SizedBox(height: 12),
                      const Text(
                        "This video can’t be played inside the app.",
                        textAlign: TextAlign.center,
                        style: TextStyle(
                            fontSize: 16, fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        "Open it in YouTube to watch.",
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 14),
                      ),
                      const SizedBox(height: 14),
                      ElevatedButton(
                        onPressed: _openInYoutube,
                        child: const Text("Watch on YouTube"),
                      ),
                    ],
                  ),
                ),
              ),
      ),
    );
  }
}
