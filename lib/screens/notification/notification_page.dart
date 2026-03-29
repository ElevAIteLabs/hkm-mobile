import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hkmcommunity.app/api_service/user_api_service.dart';
import 'package:hkmcommunity.app/bottom_navigation_bar/bottom_navigation_bar.dart';
import 'package:hkmcommunity.app/constants/constants.dart';
import 'package:hkmcommunity.app/globla_function/globalFunctions.dart';
import 'package:hkmcommunity.app/groupspage/groups_page.dart';
import 'package:hkmcommunity.app/screens/profilepage/other_user/other_profile.dart';
import 'package:sizer/sizer.dart';
import 'package:timeago/timeago.dart' as timeago;

import '../../constants/imageConstant.dart';
import '../feed_details_screen/feed_details_page.dart';
import '../feedpage/feed_page.dart';
import '../responsive.dart';

// Custom short time messages class
class ShortTimeMessages1 implements timeago.LookupMessages {
  @override
  String prefixAgo() => '';
  @override
  String prefixFromNow() => '';
  @override
  String suffixAgo() => '';
  @override
  String suffixFromNow() => '';
  @override
  String lessThanOneMinute(int seconds) => '${seconds}s';
  @override
  String aboutAMinute(int minutes) => '1m';
  @override
  String minutes(int minutes) => '${minutes}m';
  @override
  String aboutAnHour(int minutes) => '1h';
  @override
  String hours(int hours) => '${hours}h';
  @override
  String aDay(int hours) => '1d';
  @override
  String days(int days) => '${days}d';
  @override
  String aboutAMonth(int days) => '4w';
  @override
  String months(int months) => '${months}mo';
  @override
  String aboutAYear(int year) => '1y';
  @override
  String years(int years) => '${years}y';
  @override
  String wordSeparator() => ' ';
}

class NotificationPage extends StatefulWidget {
  const NotificationPage({Key? key}) : super(key: key);

  @override
  State<NotificationPage> createState() => _NotificationPageState();
}

class _NotificationPageState extends State<NotificationPage> {
  int selectedTab = 1; // 1: All, 2: Posts, 3: Requests, 4: Groups
  bool isLoading = true;
  List<Map<String, dynamic>> notifications = [];
  int notificationCount = 0;
  @override
  void initState() {
    super.initState();
    // Register the custom locale
    timeago.setLocaleMessages('short', ShortTimeMessages1());
    fetchNotifications();
    _fetchNotificationCount();
  }

  Future<void> fetchNotifications() async {
    setState(() => isLoading = true);

    // Map your tab to API type
    final type = selectedTab - 1; // 0=All,1=Posts,2=Req,3=Groups

    final response = await UserAPI().GetNotificationsApi(
      context,
      type: type,
    );

    if (response != null && response['success'] == true) {
      final List<dynamic> data = response['data'] ?? [];

      setState(() {
        notifications = data.map((item) {
          return {
            'user_id': item['user']?['id'] ?? 0,
            'id': item['id'],
            'title': item['title'] ?? '',
            'subtitle': item['description'] ?? '',
            'timestamp':
            formatTimestamp(item['created_at'], debugContext: item),
            'status': item['status'] ?? 0, // status: 1=post, 2=req, 3=group
            'notification_type': item['notification_type'],
            'user_name': item['user']?['name'] ?? '',
            'avatar': item['user']?['profile_avatar'] ?? '',
            'notification_id': item['notification_id'], // feed id
          };
        }).toList();
        isLoading = false;
      });
    } else {
      setState(() => isLoading = false);
    }
  }

  Future<void> _fetchNotificationCount() async {
    await UserAPI().NotificationCountApi(context);
  }

  String formatTimestamp(String? timestamp,
      {required Map<String, dynamic> debugContext}) {
    if (timestamp == null || timestamp.isEmpty) {
      print('Invalid timestamp for: $debugContext');
      return 'Unknown';
    }
    try {
      final dateTime = DateTime.parse(timestamp).toLocal();
      return timeago.format(dateTime, locale: 'short');
    } catch (e) {
      print('Error parsing timestamp: $e');
      return 'Unknown';
    }
  }

  List<Map<String, dynamic>> get filteredNotifications => notifications;

  String getActionText(Map<String, dynamic> item) {
    final notificationType = item['notification_type'];
    final status = item['status'];

    // Customize action text based on notification type
    if (notificationType?.contains('follow') == true) {
      return 'Start following';
    } else if (notificationType?.contains('like') == true) {
      return 'View Post';
    } else if (notificationType?.contains('comment') == true) {
      return 'View Post';
    } else if (notificationType?.contains('reel') == true) {
      return 'Watch Reel';
    } else if (status == 1) {
      return 'View Post';
    } else if (status == 2) {
      return 'View Request';
    } else if (status == 3) {
      return 'View Group';
    }

    return 'View';
  }

  Widget buildTab(String label, int tabIndex) {
    bool isSelected = selectedTab == tabIndex;
    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() => selectedTab = tabIndex);
          fetchNotifications();
        },
        child: Container(
          margin: EdgeInsets.symmetric(horizontal: 1.w),
          padding: EdgeInsets.symmetric(vertical: 1.h),
          decoration: BoxDecoration(
            color: isSelected ? Color(0xFFAA5DAA) : Colors.transparent,
            border: Border.all(
              color:
              isSelected ? Color(0xFFAA5DAA) : Colors.grey.withOpacity(0.3),
            ),
            borderRadius: BorderRadius.circular(25),
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: isSelected ? Colors.white : Colors.grey[600],
              fontWeight: FontWeight.w500,
              fontSize: 10.sp,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNotificationCard(Map<String, dynamic> item) {
    return GestureDetector(
      onTap: () async {
      final feedId = item['notification_id'];
      final userId = item['user_id'];



      final notificationType = (item['notification_type'] ?? '').toString();

      if (notificationType == 'like' ||
          notificationType == 'comment' ||
          notificationType == 'feed') {
        if (feedId != null && feedId != 0) {
          Estu.navigateTo(context, FeedDetailsScreen(feedId: feedId));
        }


    } else if(notificationType == 'follow') {
        print('Follow notification for user ID: $userId');
          // Handle follow notification
          Estu.navigateTo(context, OtherProfileScreen(userId: userId));
        } else if (notificationType == 'group_request_accepted') {
          // Handle group notification
          Estu.navigateTo(context, BottomNavigation(
            selectedIndex: 3,
            )

          );



        } else {
          // Default action for other notifications


        }
      },
      child: Container(
        padding: EdgeInsets.symmetric(vertical: 2.h, horizontal: 4.w),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Title
                Text(
                  item['title'] ?? '',
                  overflow: TextOverflow.ellipsis,
                  maxLines: 1,
                  style: GoogleFonts.mavenPro(
                    fontWeight: FontWeight.w500,
                    fontSize: 13.sp,
                    color: BlackColour,
                  ),
                ),

                // Subtitle if exists
                if ((item['subtitle'] ?? '').toString().isNotEmpty)
                  Container(
                    width: 70.w,
                    child: Text(
                      item['subtitle'],
                      overflow: TextOverflow.ellipsis,
                      maxLines: 3,
                      style: GoogleFonts.mavenPro(
                        fontWeight: FontWeight.w400,
                        fontSize: 10.sp,
                        color: tGrey300,
                      ),
                    ),
                  ),
              ],
            ),
            Text(
              item['timestamp'],
              style: TextStyle(
                color: Colors.grey[500],
                fontSize: 12.sp,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: appBackgroundColour,
      appBar: AppBar(
        backgroundColor: appBackgroundColour,
        scrolledUnderElevation: 0,
        leading: Padding(
          padding: EdgeInsets.all(8.0),
          child: InkWell(
            onTap: () {
              Navigator.pop(context);
              _fetchNotificationCount();
            },
            child: Image.asset(
              Images.appBar,
              height: 3.h,
              width: 3.w,
            ),
          ),
        ),
        title: Text(
          'Notifications'.tr(),
          style: GoogleFonts.signika(
            fontSize: isTab(context) ? 16 : 18,
            fontWeight: FontWeight.w600,
            color: tBlack1,
          ),
        ),
        actions: [],
      ),
      body: Column(
        children: [
          // Tab Row
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 4.w),
            child: Column(
              children: [
                SizedBox(height: 2.h),
                Row(
                  children: [
                    buildTab("All", 1),
                    buildTab("Posts", 2),
                    buildTab("Requests", 3),
                    buildTab("Groups", 4),
                  ],
                ),
                SizedBox(height: 2.h),
              ],
            ),
          ),

          // Content
          Expanded(
            child: isLoading
                ? Center(child: CircularProgressIndicator())
                : filteredNotifications.isEmpty
                ? Center(
              child: Text(
                "No notifications",
                style: TextStyle(
                  color: Colors.grey[600],
                  fontSize: 16.sp,
                ),
              ),
            )
                : ListView.separated(
              padding: EdgeInsets.symmetric(horizontal: 0.w),
              itemCount: filteredNotifications.length,
              separatorBuilder: (context, index) => Container(
                height: 1,
                color: Colors.grey.withOpacity(0.2),
                margin: EdgeInsets.symmetric(horizontal: 4.w),
              ),
              itemBuilder: (context, index) {
                final item = filteredNotifications[index];
                return _buildNotificationCard(item);
              },
            ),
          ),
        ],
      ),
    );
  }
}
