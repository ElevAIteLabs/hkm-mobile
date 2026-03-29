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

class FollowersPage extends StatefulWidget {
  const FollowersPage({super.key});

  @override
  State<FollowersPage> createState() => _FollowersPageState();
}

class _FollowersPageState extends State<FollowersPage> {
  List<dynamic> followers = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchFollowers();
  }

  Future<void> fetchFollowers() async {
    final response = await UserAPI().GetFollowersApi(context);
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
          'Followers'.tr(), // ✅ localized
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
          'No_Followers_Found'.tr(), // ✅ localized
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
              margin: const EdgeInsets.symmetric(vertical: 1, horizontal: 4),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              child: ListTile(
                leading: CircleAvatar(
                  radius: 30,
                  backgroundImage: (follower['profile_avatar'] != null &&
                          follower['profile_avatar'].toString().isNotEmpty)
                      ? NetworkImage(follower['profile_avatar'])
                      : const AssetImage(Images.DummmyProfile) as ImageProvider,
                  onBackgroundImageError: (_, __) {},
                ),
                title: Text(
                  follower['name'] ?? 'Unknown'.tr(), // ✅ localized fallback
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                subtitle: Text(
                  follower['is_followback'] == true ? 'Follows you'.tr() : '',
                  style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                ),
                trailing: SizedBox(
                  width: 110,
                  child: ElevatedButton(
                    onPressed: () async {
                      final previousStatus = follower['is_following'] ?? false;
                      setState(() {
                        follower['is_following'] = !previousStatus;
                      });

                      try {
                        final response = await UserAPI().FollowUserApi(
                          context,
                          follower['id'] ?? 0,
                        );

                        if (response == null ||
                            !(response['status'] == true ||
                                response['status'] == 'true' ||
                                response['success'] == true ||
                                response['success'] == 'true')) {
                          setState(() {
                            follower['is_following'] = previousStatus;
                          });
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text('Failed to update status'.tr())),
                          );
                        }
                      } catch (e) {
                        setState(() {
                          follower['is_following'] = previousStatus;
                        });
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: (follower['is_following'] == true)
                          ? const Color(0xFFEFEFEF) // Soft light grey for Following
                          : appBlueColour, // Viberant blue for Follow/Follow Back
                      foregroundColor: (follower['is_following'] == true)
                          ? Colors.black87
                          : Colors.white,
                      elevation: 0,
                      side: (follower['is_following'] == true)
                          ? BorderSide(color: Colors.grey.shade300, width: 0.5)
                          : BorderSide.none,
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: Text(
                      (follower['is_following'] == true)
                          ? 'Following'.tr()
                          : (follower['is_followback'] == true
                              ? 'Follow Back'.tr()
                              : 'Follow'.tr()),
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              ),
            ),
          );
        },
      ),
    );
  }
}
