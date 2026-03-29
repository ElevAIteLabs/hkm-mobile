import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hkmcommunity.app/constants/constants.dart';
import 'package:hkmcommunity.app/screens/responsive.dart';
import 'package:sizer/sizer.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:permission_handler/permission_handler.dart';

class NotificationSettingsPage extends StatefulWidget {
  const NotificationSettingsPage({super.key});

  @override
  State<NotificationSettingsPage> createState() =>
      _NotificationSettingsPageState();
}

class _NotificationSettingsPageState extends State<NotificationSettingsPage> {
  // Top-level
  bool allNotifications = false;

  bool userNotifications = false;
  bool groupNotifications = false;

  // Sub branches
  bool newFollower = false;
  bool eventUpdates = false;
  bool comments = false;
  bool likes = false;

  bool newGroupPost = false;
  bool groupMentions = false;
  bool groupRequests = false;

  bool _osNotificationsEnabled = true;
  bool _loading = true;

  // Keys
  static const _kAll = "ns_all";
  static const _kUser = "ns_user";
  static const _kGroup = "ns_group";
  static const _kNewFollower = "ns_newFollower";
  static const _kEventUpdates = "ns_eventUpdates";
  static const _kComments = "ns_comments";
  static const _kLikes = "ns_likes";
  static const _kNewGroupPost = "ns_newGroupPost";
  static const _kGroupMentions = "ns_groupMentions";
  static const _kGroupRequests = "ns_groupRequests";

  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    await _syncOsPermission();
    await _loadPrefs();
    // After loading, recompute parent switches correctly
    _recomputeParents();
    setState(() => _loading = false);
  }

  Future<void> _syncOsPermission() async {
    // Check current OS permission
    final status = await Permission.notification.status;
    setState(() {
      _osNotificationsEnabled = status.isGranted;
    });
  }

  Future<void> _requestOsPermissionIfNeeded() async {
    final status = await Permission.notification.status;

    if (status.isGranted) {
      setState(() => _osNotificationsEnabled = true);
      return;
    }

    final result = await Permission.notification.request();
    setState(() {
      _osNotificationsEnabled = result.isGranted;
    });
  }

  Future<void> _loadPrefs() async {
    final prefs = await SharedPreferences.getInstance();

    setState(() {
      allNotifications = prefs.getBool(_kAll) ?? false;

      userNotifications = prefs.getBool(_kUser) ?? false;
      groupNotifications = prefs.getBool(_kGroup) ?? false;

      newFollower = prefs.getBool(_kNewFollower) ?? false;
      eventUpdates = prefs.getBool(_kEventUpdates) ?? false;
      comments = prefs.getBool(_kComments) ?? false;
      likes = prefs.getBool(_kLikes) ?? false;

      newGroupPost = prefs.getBool(_kNewGroupPost) ?? false;
      groupMentions = prefs.getBool(_kGroupMentions) ?? false;
      groupRequests = prefs.getBool(_kGroupRequests) ?? false;
    });
  }

  Future<void> _savePrefs() async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setBool(_kAll, allNotifications);
    await prefs.setBool(_kUser, userNotifications);
    await prefs.setBool(_kGroup, groupNotifications);

    await prefs.setBool(_kNewFollower, newFollower);
    await prefs.setBool(_kEventUpdates, eventUpdates);
    await prefs.setBool(_kComments, comments);
    await prefs.setBool(_kLikes, likes);

    await prefs.setBool(_kNewGroupPost, newGroupPost);
    await prefs.setBool(_kGroupMentions, groupMentions);
    await prefs.setBool(_kGroupRequests, groupRequests);
  }

  // ✅ Fix: Parents should use OR, not AND.
  // Your current AND logic makes the parent appear OFF unless all children are ON. :contentReference[oaicite:3]{index=3}
  void _recomputeParents() {
    userNotifications = newFollower || eventUpdates || comments || likes;
    groupNotifications = newGroupPost || groupMentions || groupRequests;
    allNotifications = userNotifications || groupNotifications;
  }

  Future<void> _toggleAll(bool value) async {
    // If user tries to enable but OS permission is off -> request permission first
    if (value && !_osNotificationsEnabled) {
      await _requestOsPermissionIfNeeded();
      if (!_osNotificationsEnabled) {
        // user denied -> do not turn on toggles
        return;
      }
    }

    setState(() {
      allNotifications = value;

      userNotifications = value;
      groupNotifications = value;

      newFollower = value;
      eventUpdates = value;
      comments = value;
      likes = value;

      newGroupPost = value;
      groupMentions = value;
      groupRequests = value;
    });

    await _savePrefs();
  }

  Future<void> _toggleUserParent(bool value) async {
    if (value && !_osNotificationsEnabled) {
      await _requestOsPermissionIfNeeded();
      if (!_osNotificationsEnabled) return;
    }

    setState(() {
      newFollower = value;
      eventUpdates = value;
      comments = value;
      likes = value;

      _recomputeParents();
    });

    await _savePrefs();
  }

  Future<void> _toggleGroupParent(bool value) async {
    if (value && !_osNotificationsEnabled) {
      await _requestOsPermissionIfNeeded();
      if (!_osNotificationsEnabled) return;
    }

    setState(() {
      newGroupPost = value;
      groupMentions = value;
      groupRequests = value;

      _recomputeParents();
    });

    await _savePrefs();
  }

  Future<void> _toggleChild(Future<void> Function() action) async {
    // If enabling any child and OS is off -> request permission
    if (!_osNotificationsEnabled) {
      await _requestOsPermissionIfNeeded();
      if (!_osNotificationsEnabled) return;
    }

    await action();
    await _savePrefs();
  }

  Widget _buildCard({required Widget child}) {
    return Container(
      margin: EdgeInsets.only(bottom: 1.h),
      decoration: BoxDecoration(
        color: tWhite,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: appDropShadowColor.withOpacity(0.05),
            blurRadius: 6,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: child,
    );
  }

  Widget _buildSwitchTile({
    required String title,
    required bool value,
    required ValueChanged<bool> onChanged,
    bool enabled = true,
  }) {
    return SwitchListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16),
      title: Text(
        title,
        style: GoogleFonts.mavenPro(
          fontSize: isTab(context) ? 10.sp : 12.sp,
          fontWeight: FontWeight.w500,
          color: enabled ? tBlack : Colors.grey,
        ),
      ),
      value: value,
      activeColor: tBlue,
      activeTrackColor: tBlue.withOpacity(0.5),
      inactiveThumbColor: Colors.grey,
      inactiveTrackColor: Colors.grey.shade200,
      onChanged: enabled ? onChanged : null,
    );
  }

  Widget _osBanner() {
    if (_osNotificationsEnabled) return const SizedBox.shrink();

    return Container(
      margin: EdgeInsets.only(bottom: 1.h),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.orange.withOpacity(0.12),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.orange.withOpacity(0.35)),
      ),
      child: Row(
        children: [
          const Icon(Icons.notifications_off, color: Colors.orange),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              "Notifications are disabled in your phone settings. Enable them to receive alerts.",
              style: GoogleFonts.mavenPro(
                fontSize: isTab(context) ? 9.sp : 11.sp,
                fontWeight: FontWeight.w500,
                color: tBlack,
              ),
            ),
          ),
          TextButton(
            onPressed: () async {
              await openAppSettings();
              await _syncOsPermission(); // refresh after returning
            },
            child: const Text("Open Settings"),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final enabled = _osNotificationsEnabled; // disable toggles if OS is off

    return Scaffold(
      backgroundColor: appScaffoldBg,
      appBar: AppBar(
        backgroundColor: appScaffoldBg,
        scrolledUnderElevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          "Notification Settings",
          style: GoogleFonts.signika(
            fontSize: isTab(context) ? 12.sp : 14.sp,
            fontWeight: FontWeight.w600,
            color: BlackColour,
          ),
        ),
      ),
      body: SafeArea(
        child: _loading
            ? const Center(child: CircularProgressIndicator())
            : ListView(
                padding: const EdgeInsets.all(12),
                children: [
                  _osBanner(),

                  // ✅ All Notifications
                  _buildCard(
                    child: _buildSwitchTile(
                      title: "All Notifications",
                      value: allNotifications,
                      enabled: true, // allow ON -> will request permission
                      onChanged: (val) => _toggleAll(val),
                    ),
                  ),

                  // ✅ User Notifications
                  _buildCard(
                    child: ExpansionTile(
                      title: Row(
                        children: [
                          Expanded(
                            child: Text(
                              "User Notifications",
                              style: GoogleFonts.mavenPro(
                                fontSize: isTab(context) ? 10.sp : 12.sp,
                                fontWeight: FontWeight.w600,
                                color: tBlack,
                              ),
                            ),
                          ),
                          Switch(
                            value: userNotifications,
                            activeColor: tBlue,
                            activeTrackColor: tBlue.withOpacity(0.5),
                            inactiveThumbColor: Colors.grey,
                            inactiveTrackColor: Colors.grey.shade200,
                            onChanged: (val) => _toggleUserParent(val),
                          ),
                        ],
                      ),
                      children: [
                        _buildSwitchTile(
                          title: "New Follower Notification",
                          value: newFollower,
                          enabled: enabled,
                          onChanged: (val) => _toggleChild(() async {
                            setState(() {
                              newFollower = val;
                              _recomputeParents();
                            });
                          }),
                        ),
                        _buildSwitchTile(
                          title: "Event Bookings Updates",
                          value: eventUpdates,
                          enabled: enabled,
                          onChanged: (val) => _toggleChild(() async {
                            setState(() {
                              eventUpdates = val;
                              _recomputeParents();
                            });
                          }),
                        ),
                        _buildSwitchTile(
                          title: "Comments on My Posts",
                          value: comments,
                          enabled: enabled,
                          onChanged: (val) => _toggleChild(() async {
                            setState(() {
                              comments = val;
                              _recomputeParents();
                            });
                          }),
                        ),
                        _buildSwitchTile(
                          title: "Likes on My Posts",
                          value: likes,
                          enabled: enabled,
                          onChanged: (val) => _toggleChild(() async {
                            setState(() {
                              likes = val;
                              _recomputeParents();
                            });
                          }),
                        ),
                      ],
                    ),
                  ),

                  // ✅ Group Notifications
                  _buildCard(
                    child: ExpansionTile(
                      title: Row(
                        children: [
                          Expanded(
                            child: Text(
                              "Group Notifications",
                              style: GoogleFonts.mavenPro(
                                fontSize: isTab(context) ? 10.sp : 12.sp,
                                fontWeight: FontWeight.w600,
                                color: tBlack,
                              ),
                            ),
                          ),
                          Switch(
                            value: groupNotifications,
                            activeColor: tBlue,
                            activeTrackColor: tBlue.withOpacity(0.5),
                            inactiveThumbColor: Colors.grey,
                            inactiveTrackColor: Colors.grey.shade200,
                            onChanged: (val) => _toggleGroupParent(val),
                          ),
                        ],
                      ),
                      children: [
                        _buildSwitchTile(
                          title: "New Post in Joined Groups",
                          value: newGroupPost,
                          enabled: enabled,
                          onChanged: (val) => _toggleChild(() async {
                            setState(() {
                              newGroupPost = val;
                              _recomputeParents();
                            });
                          }),
                        ),
                        _buildSwitchTile(
                          title: "Group Mentions",
                          value: groupMentions,
                          enabled: enabled,
                          onChanged: (val) => _toggleChild(() async {
                            setState(() {
                              groupMentions = val;
                              _recomputeParents();
                            });
                          }),
                        ),
                        _buildSwitchTile(
                          title: "Group Join Requests",
                          value: groupRequests,
                          enabled: enabled,
                          onChanged: (val) => _toggleChild(() async {
                            setState(() {
                              groupRequests = val;
                              _recomputeParents();
                            });
                          }),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}
