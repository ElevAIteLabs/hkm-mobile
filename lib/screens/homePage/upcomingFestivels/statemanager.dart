import 'package:flutter/material.dart';

class FestivalStateManager {
  static final FestivalStateManager _instance = FestivalStateManager._internal();
  factory FestivalStateManager() => _instance;
  FestivalStateManager._internal();

  final Map<String, ValueNotifier<bool>> _isInterestedNotifiers = {};
  final Map<String, ValueNotifier<bool>> _isLoadingNotifiers = {};

  ValueNotifier<bool> getIsInterestedNotifier(String festivalId, bool initialValue) {
    if (!_isInterestedNotifiers.containsKey(festivalId)) {
      _isInterestedNotifiers[festivalId] = ValueNotifier<bool>(initialValue);
    }
    return _isInterestedNotifiers[festivalId]!;
  }

  ValueNotifier<bool> getIsLoadingNotifier(String festivalId) {
    if (!_isLoadingNotifiers.containsKey(festivalId)) {
      _isLoadingNotifiers[festivalId] = ValueNotifier<bool>(false);
    }
    return _isLoadingNotifiers[festivalId]!;
  }

  void dispose(String festivalId) {
    _isInterestedNotifiers[festivalId]?.dispose();
    _isLoadingNotifiers[festivalId]?.dispose();
    _isInterestedNotifiers.remove(festivalId);
    _isLoadingNotifiers.remove(festivalId);
  }
}