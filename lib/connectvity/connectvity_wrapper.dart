// connectivity_wrapper.dart
import 'package:flutter/material.dart';

import 'connectvity_service.dart';


class ConnectivityWrapper extends StatefulWidget {
  final Widget child;
  final VoidCallback? onConnectionRestored;

  const ConnectivityWrapper({
    Key? key,
    required this.child,
    this.onConnectionRestored,
  }) : super(key: key);

  @override
  State<ConnectivityWrapper> createState() => _ConnectivityWrapperState();
}

class _ConnectivityWrapperState extends State<ConnectivityWrapper> {
  final ConnectivityService _connectivityService = ConnectivityService();
  bool _isConnected = true;
  bool _isDialogShowing = false;

  @override
  void initState() {
    super.initState();
    _connectivityService.initialize();
    _listenToConnectivity();
  }

  void _listenToConnectivity() {
    _connectivityService.connectionStream.listen((bool isConnected) {
      if (mounted) {
        if (_isConnected != isConnected) {
          setState(() {
            _isConnected = isConnected;
          });

          if (!isConnected && !_isDialogShowing) {
            _showNoInternetDialog();
          } else if (isConnected && _isDialogShowing) {
            Navigator.of(context, rootNavigator: true).pop();
            _isDialogShowing = false;
            widget.onConnectionRestored?.call();
          }
        }
      }
    });
  }

  void _showNoInternetDialog() {
    if (_isDialogShowing) return;

    _isDialogShowing = true;
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return WillPopScope(
          onWillPop: () async => false, // Prevent back button dismiss
          child: AlertDialog(
            title: const Row(
              children: [
                Icon(Icons.wifi_off, color: Colors.red, size: 24),
                SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'No Internet Connection',
                    style: TextStyle(fontSize: 18),
                  ),
                ),
              ],
            ),
            content: const Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Please check your internet connection:',
                  style: TextStyle(fontWeight: FontWeight.w500),
                ),
                SizedBox(height: 12),
                Row(
                  children: [
                    Icon(Icons.signal_cellular_alt, size: 16, color: Colors.grey),
                    SizedBox(width: 8),
                    Text('Turn on mobile data'),
                  ],
                ),
                SizedBox(height: 8),
                Row(
                  children: [
                    Icon(Icons.wifi, size: 16, color: Colors.grey),
                    SizedBox(width: 8),
                    Text('Connect to Wi-Fi'),
                  ],
                ),
                SizedBox(height: 8),
                Row(
                  children: [
                    Icon(Icons.settings, size: 16, color: Colors.grey),
                    SizedBox(width: 8),
                    Text('Check network settings'),
                  ],
                ),
              ],
            ),
            actions: [
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () async {
                    await _retryConnection();
                  },
                  icon: const Icon(Icons.refresh),
                  label: const Text('Retry'),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    ).then((_) {
      _isDialogShowing = false;
    });
  }

  Future<void> _retryConnection() async {
    // Show loading state
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(
        child: Card(
          child: Padding(
            padding: EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CircularProgressIndicator(),
                SizedBox(height: 16),
                Text('Checking connection...'),
              ],
            ),
          ),
        ),
      ),
    );

    // Wait and check connection
    await Future.delayed(const Duration(seconds: 2));
    final isConnected = await _connectivityService.checkConnection();

    if (mounted) {
      Navigator.of(context).pop(); // Close loading dialog
      Navigator.of(context).pop(); // Close no internet dialog
      _isDialogShowing = false;

      if (isConnected) {
        setState(() {
          _isConnected = true;
        });
        widget.onConnectionRestored?.call();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Row(
              children: [
                Icon(Icons.check_circle, color: Colors.white),
                SizedBox(width: 8),
                Text('Connection restored!'),
              ],
            ),
            backgroundColor: Colors.green,
            duration: Duration(seconds: 2),
          ),
        );
      } else {
        // Show dialog again if still no connection
        Future.delayed(const Duration(milliseconds: 500), () {
          if (mounted) _showNoInternetDialog();
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return widget.child;
  }

  @override
  void dispose() {
    super.dispose();
  }
}