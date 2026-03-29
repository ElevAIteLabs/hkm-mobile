import 'package:in_app_review/in_app_review.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/material.dart';

class ReviewService {
  static final InAppReview _inAppReview = InAppReview.instance;

  // Keys for SharedPreferences
  static const String _keyFirstOpenDate = 'first_open_date';
  static const String _keySessionCount = 'session_count';
  static const String _keyLastReviewPromptDate = 'last_review_prompt_date';
  static const String _keyReviewFlowCompleted = 'review_flow_completed';

  /// Initializes the service and increments the session count.
  /// Should be called during app app initialization (e.g. in main.dart).
  static Future<void> initAndIncrementSession() async {
    final prefs = await SharedPreferences.getInstance();

    // Set first open date if not exists
    if (prefs.getString(_keyFirstOpenDate) == null) {
      await prefs.setString(
          _keyFirstOpenDate, DateTime.now().toIso8601String());
    }

    // Increment session count
    int currentSessions = prefs.getInt(_keySessionCount) ?? 0;
    await prefs.setInt(_keySessionCount, currentSessions + 1);

    debugPrint(
        'ReviewService: Session count incremented to ${currentSessions + 1}');
  }

  /// Checks conditions and potentially shows the in-app review prompt.
  /// [isPositiveMoment] should be true if the user just completed a meaningful action.

  static Future<void> maybeShowReviewPrompt(
      {required bool isPositiveMoment}) async {
    if (!isPositiveMoment) return;

    try {
      final prefs = await SharedPreferences.getInstance();

      // 1. Check if already completed
      if (prefs.getBool(_keyReviewFlowCompleted) ?? false) {
        debugPrint('ReviewService: Review flow already completed once.');
        return;
      }

      // 2. Check availability
      final bool isAvailable = await _inAppReview.isAvailable();
      if (!isAvailable) {
        debugPrint(
            'ReviewService: In-app review is not available on this device/platform.');
        return;
      }

      // --- END TESTING BYPASS ---

      // 6. Show the prompt
      debugPrint('ReviewService: (TEST MODE) Requesting review now...');

      // Update last prompt date before showing to prevent double triggers
      await prefs.setString(
          _keyLastReviewPromptDate, DateTime.now().toIso8601String());

      await _inAppReview.requestReview();

      // We assume completion if it was successful (the API doesn't tell us if they actually rated)
      // but usually, we only set 'completed' if we want to stop auto-prompts forever.
      await prefs.setBool(_keyReviewFlowCompleted, true);
    } catch (e) {
      debugPrint('ReviewService: Error during review prompt logic: $e');
    }
  }

  /// Opens the store page for manual rating.
  static Future<void> openStoreListing() async {
    try {
      if (await _inAppReview.isAvailable()) {
        await _inAppReview.openStoreListing();
      }
    } catch (e) {
      debugPrint('ReviewService: Error opening store listing: $e');
    }
  }
}
