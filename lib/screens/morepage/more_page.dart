// more_page.dart
import 'package:flutter/material.dart';
import 'package:hkmcommunity.app/constants/constants.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:lottie/lottie.dart';
import '../../connectvity/connectvity_wrapper.dart';

class MorePage extends StatefulWidget {
  const MorePage({Key? key}) : super(key: key);

  @override
  State<MorePage> createState() => _MorePageState();
}

class _MorePageState extends State<MorePage> {
  late final WebViewController _controller;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _initializeWebView();
  }

  void _initializeWebView() {
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageStarted: (String url) {
            setState(() {
              _isLoading = true;
            });
          },
          onPageFinished: (String url) {
            setState(() {
              _isLoading = false;
            });
          },
          onWebResourceError: (WebResourceError error) {
            setState(() {
              _isLoading = false;
            });
          },
        ),
      )
      ..loadRequest(Uri.parse('https://community-buttons.netlify.app'));
  }

  void _reloadWebView() {
    setState(() {
      _isLoading = true;
    });
    _controller.reload();
  }

  Widget _buildLoader() {
    return Container(
      color: tWhite,
      child: Center(
        child: Lottie.asset(
          'assets/Lottie/HKM-Icon.json',
          width: 55,
          height: 55,
          fit: BoxFit.cover,
          repeat: true, // or false if you want to play only once
          animate: true, // enable animation
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ConnectivityWrapper(
      onConnectionRestored: _reloadWebView,
      child: Scaffold(
        backgroundColor: tWhite,
        body: Container(
          decoration: const BoxDecoration(
            color: tWhite,
          ),
          child: Stack(
            children: [
              WebViewWidget(controller: _controller),
              if (_isLoading) _buildLoader(),
            ],
          ),
        ),
      ),
    );
  }
}