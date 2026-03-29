import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hkmcommunity.app/api_service/user_api_service.dart';
import 'package:hkmcommunity.app/screens/profilepage/other_user/other_profile.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sizer/sizer.dart';
import 'package:easy_localization/easy_localization.dart'; // ✅ Added

import '../../../constants/constants.dart';
import '../../../constants/imageConstant.dart';
import '../../../globla_function/globalFunctions.dart';
import '../../responsive.dart';

class OtherFollowingPage extends StatefulWidget {
  final int userId;
  const OtherFollowingPage({super.key, required this.userId});

  @override
  State<OtherFollowingPage> createState() => _OtherFollowingPageState();
}

class _OtherFollowingPageState extends State<OtherFollowingPage> {
  List<dynamic> followers = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchFollowers();
  }

  Future<void> fetchFollowers() async {
    final response = await UserAPI().GetOtherUserFollowingsApi(
      context,
      id: widget.userId,
    );

    if (response != null && response['success'] == true) {
      setState(() {
        followers = response['data'];
        isLoading = false;
      });
    } else {
      setState(() {
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: appScaffoldBg,
      appBar: AppBar(
        backgroundColor: appScaffoldBg,
        scrolledUnderElevation: 0,
        leading: Padding(
          padding: const EdgeInsets.all(8.0),
          child: InkWell(
            onTap: () => Navigator.pop(context),
            child: Image.asset(
              Images.backArrowIcon,
              height: 5.h,
              width: 5.w,
            ),
          ),
        ),
        title: Text(
          'Following'.tr(), // ✅ localized
          style: GoogleFonts.signika(
            fontSize: isTab(context) ? 12.sp : 14.sp,
            fontWeight: FontWeight.w600,
            color: BlackColour,
          ),
        ),
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : followers.isEmpty
          ? Center(
        child: Text(
          'No_Following_Found'.tr(), // ✅ localized
          style: const TextStyle(fontSize: 18, color: Colors.grey),
        ),
      )
          : ListView.builder(
        itemCount: followers.length,
        itemBuilder: (context, index) {
          final follower = followers[index];
          return InkWell(
            onTap: () {
              Estu.navigateTo(
                context,
                OtherProfileScreen(userId: follower['id'] ?? ''),
              );
            },
            child: Card(
              elevation: 0.5,
              margin: const EdgeInsets.symmetric(
                  vertical: 1, horizontal: 4),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              child: ListTile(
                leading: CircleAvatar(
                  radius: 30,
                  backgroundImage: (follower['profile_avatar'] != null &&
                      follower['profile_avatar']
                          .toString()
                          .isNotEmpty)
                      ? NetworkImage(follower['profile_avatar'])
                      : const AssetImage(Images.DummmyProfile)
                  as ImageProvider,
                  onBackgroundImageError: (_, __) {},
                ),
                title: Text(
                  follower['name'] ?? 'Unknown'.tr(), // ✅ localized
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                contentPadding: const EdgeInsets.all(8),
              ),
            ),
          );
        },
      ),
    );
  }
}
