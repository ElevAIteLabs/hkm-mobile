// connectivity_service.dart
import 'dart:async';
import 'dart:io';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';

class ConnectivityService {
  static final ConnectivityService _instance = ConnectivityService._internal();
  factory ConnectivityService() => _instance;
  ConnectivityService._internal();

  StreamSubscription<ConnectivityResult>? _connectivitySubscription;
  final StreamController<bool> _connectionController = StreamController<bool>.broadcast();
  bool _isConnected = true;

  Stream<bool> get connectionStream => _connectionController.stream;
  bool get isConnected => _isConnected;

  void initialize() {
    _checkInitialConnectivity();
    _setupConnectivityListener();
  }

  Future<void> _checkInitialConnectivity() async {
    final connectivityResult = await Connectivity().checkConnectivity();
    final hasInternet = await _hasInternetConnection();

    _isConnected = connectivityResult != ConnectivityResult.none && hasInternet;
    _connectionController.add(_isConnected);
  }

  void _setupConnectivityListener() {
    _connectivitySubscription = Connectivity().onConnectivityChanged.listen(
          (ConnectivityResult result) async {
        final hasInternet = await _hasInternetConnection();
        final isConnected = result != ConnectivityResult.none && hasInternet;

        if (_isConnected != isConnected) {
          _isConnected = isConnected;
          _connectionController.add(_isConnected);
        }
      },
    );
  }

  Future<bool> _hasInternetConnection() async {
    try {
      final result = await InternetAddress.lookup('google.com').timeout(
        const Duration(seconds: 5),
      );
      return result.isNotEmpty && result[0].rawAddress.isNotEmpty;
    } on SocketException catch (_) {
      return false;
    } on TimeoutException catch (_) {
      return false;
    }
  }

  Future<bool> checkConnection() async {
    final connectivityResult = await Connectivity().checkConnectivity();
    final hasInternet = await _hasInternetConnection();
    _isConnected = connectivityResult != ConnectivityResult.none && hasInternet;
    _connectionController.add(_isConnected);
    return _isConnected;
  }

  void dispose() {
    _connectivitySubscription?.cancel();
    _connectionController.close();
  }
}