import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hkmcommunity.app/globla_function/globalFunctions.dart';
import 'package:hkmcommunity.app/screens/homePage/festival_card/all_booked_events_page.dart';
import 'package:hkmcommunity.app/screens/profilepage/other_user/other_profile.dart';
import 'package:sizer/sizer.dart';
import 'package:skeletonizer/skeletonizer.dart';

import '../../../api_service/user_api_service.dart';
import '../../../constants/constants.dart';
import '../../../constants/imageConstant.dart';
import '../../../globalwidget/global_text.dart';
import '../../responsive.dart';

class CommunityStarsPage extends StatefulWidget {
  @override
  _CommunityStarsPageState createState() => _CommunityStarsPageState();
}

class _CommunityStarsPageState extends State<CommunityStarsPage> {
  bool isLoading = true;
  List<Map<String, dynamic>> communityStars = [];

  @override
  void initState() {
    super.initState();
    fetchCommunityStars();
  }

  Future<void> fetchCommunityStars() async {
    try {
      final response = await UserAPI().GetCommunityStarsApi(context);
      print('fetchCommunityStars Response: $response');
      if (!mounted) return;

      if (response != null && response['success'] == true) {
        final List<dynamic>? data = response['data'];
        if (data == null) {
          print('Error: response["data"] is null');
          setState(() {
            isLoading = false;
          });
          return;
        }

        setState(() {
          communityStars = data.map<Map<String, dynamic>>((item) {
            return {
              'name': item['name']?.toString() ?? '',
              'commentCount': item['commentCount']?.toString() ?? '',
              'likeCount': item['likeCount']?.toString() ?? '',
              'communityScore': item['communityScore']?.toString() ?? '',
              'postCount': item['postCount']?.toString() ?? '',
              'id': item['id'] ?? 0,
              'role': 'Community Star',
              'highlight': '${item['postCount']?.toString() ?? '0'} Posts',
              'image': item['profile_avatar']?.toString() ?? '',
            };
          }).toList();
          isLoading = false;
        });
      } else {
        print('Error: Response is null or success is false');
        setState(() {
          isLoading = false;
        });
      }
    } catch (e) {
      print('Error in fetchCommunityStars: $e');
      setState(() {
        isLoading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to load community stars')),
      );
    }
  }

  // Enhanced profile avatar widget with better default design
  Widget _buildProfileAvatar(String imageUrl, double radius) {
    bool hasValidImage = imageUrl.isNotEmpty &&
        (imageUrl.startsWith('http') || imageUrl.startsWith('https'));

    return Container(
      width: radius * 2,
      height: radius * 2,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: hasValidImage ? null : LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Colors.blue.shade400,
            Colors.purple.shade400,
          ],
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            spreadRadius: 1,
            blurRadius: 4,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: hasValidImage
          ? ClipRRect(
        borderRadius: BorderRadius.circular(radius),
        child: Image.network(
          imageUrl,
          width: radius * 2,
          height: radius * 2,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) {
            return _buildDefaultAvatar(radius);
          },
          loadingBuilder: (context, child, loadingProgress) {
            if (loadingProgress == null) return child;
            return _buildDefaultAvatar(radius);
          },
        ),
      )
          : _buildDefaultAvatar(radius),
    );
  }

  // Beautiful default avatar with person icon
  Widget _buildDefaultAvatar(double radius) {
    return Container(
      width: radius * 2,
      height: radius * 2,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Colors.blue.shade400,
            Colors.purple.shade400,
          ],
        ),
      ),
      child: Icon(
        Icons.person,
        size: radius * 1.2,
        color: Colors.white,
      ),
    );
  }

  Widget _buildNoStarsText(String text) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 4.h),
      child: Center(
        child: Text(
          text,
          style: TextStyle(
            fontSize: isTab(context) ? 10.sp : 12.sp,
            color: tGrey300.shade600,
          ),
        ),
      ),
    );
  }

  Widget _buildSkeletonLoader() {
    return Skeletonizer(
      justifyMultiLineText: true,
      enabled: true,
      child: ListView.builder(
        itemCount: 3,
        padding: EdgeInsets.symmetric(horizontal: 3.w, vertical: 2.h),
        itemBuilder: (context, index) {
          return Card(
            margin: EdgeInsets.symmetric(vertical: 1.5.h),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            elevation: 4,
            child: ListTile(
              contentPadding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
              leading: CircleAvatar(
                radius: isTab(context) ? 25 : 28,
                backgroundColor: Colors.grey.shade300,
              ),
              title: Container(
                width: 40.w,
                height: 15,
                color: Colors.grey.shade300,
              ),
              subtitle: Container(
                margin: EdgeInsets.only(top: 8),
                width: 25.w,
                height: 12,
                color: Colors.grey.shade300,
              ),
              trailing: Container(
                width: 60,
                height: 20,
                color: Colors.grey.shade300,
              ),
            ),
          );
        },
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
            onTap: () => Navigator.pop(context),
            child: Image.asset(
              Images.appBar,
              height: 3.h,
              width: 3.w,
            ),
          ),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Community_Stars'.tr(),
              style: GoogleFonts.signika(
                fontSize: isTab(context) ? 14.sp : 16.sp,
                fontWeight: FontWeight.w500,
                color: tBlack1,
              ),
            ),
            TextWidget(
              text: "Top_Community_Stars".tr(),
              fontSize: isTab(context) ? 8.sp : 9.sp,
              fontWeight: FontWeight.w500,
              fontFamily: AppFontFamily.mavenPro,
              color: tGrey.withOpacity(0.8),
            ),
          ],
        ),
      ),
      body: isLoading
          ? _buildSkeletonLoader()
          : communityStars.isEmpty
          ? _buildNoStarsText('No_community_stars_available'.tr())
          : ListView.builder(
        padding: EdgeInsets.symmetric(horizontal: 3.w, vertical: 1.h),
        itemCount: communityStars.length,
        itemBuilder: (context, index) {
          final star = communityStars[index];
          return InkWell(
            onTap: (){
              Estu.navigateTo(context, OtherProfileScreen(userId: star['id']));
            },
            child: Container(
              margin: EdgeInsets.symmetric(vertical: 1.h),
              padding: EdgeInsets.symmetric(vertical: 1.h, horizontal: 3.w),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.grey.withOpacity(0.2),
                    spreadRadius: 2,
                    blurRadius: 8,
                    offset: Offset(0, 1.5),
                  ),
                ],
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  _buildProfileAvatar(
                    star['image'] ?? '',
                    isTab(context) ? 40 : 50,
                  ),
                  SizedBox(width: 4.w),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          star['name'],
                          style: GoogleFonts.signika(
                            fontSize: isTab(context) ? 10.sp : 14.sp,
                            fontWeight: FontWeight.w500,
                            color: Black1Colour,
                          ),
                        ),
                        Row(
                          children: [
                            Text("Community Score: ",style: GoogleFonts.mavenPro(
                              fontWeight: FontWeight.w500,
                              fontSize: isTab(context) ? 8.sp : 9.sp,
                              color: tGrey300.shade700,
                            ),),
                            Text(
                              star['communityScore'].toString(),
                              style: GoogleFonts.mavenPro(
                                fontWeight: FontWeight.w500,
                                fontSize: isTab(context) ?8.sp : 9.sp,
                                color: tGrey300.shade700,
                              ),
                            ),
                          ],
                        ),
                        Row(
                          children: [
                            Text("Post: ",style: GoogleFonts.mavenPro(
                              fontWeight: FontWeight.w500,
                              fontSize: isTab(context) ?8.sp : 9.sp,
                              color: tGrey300.shade700,
                            ),),
                            Text(
                              star['postCount'].toString(),
                              style: GoogleFonts.mavenPro(
                                fontWeight: FontWeight.w500,
                                fontSize: isTab(context) ?8.sp : 9.sp,
                                color: tGrey300.shade700,
                              ),
                            ),
                          ],
                        ),
                        Row(
                          children: [
                            Text("Like : ",style: GoogleFonts.mavenPro(
                              fontWeight: FontWeight.w500,
                              fontSize: isTab(context) ?8.sp : 9.sp,
                              color: tGrey300.shade700,
                            ),),
                            Text(
                              star['likeCount'].toString(),
                              style: GoogleFonts.mavenPro(
                                fontWeight: FontWeight.w500,
                                fontSize: isTab(context) ?8.sp : 9.sp,
                                color: tGrey300.shade700,
                              ),
                            ),
                          ],
                        ),
                        Row(
                          children: [
                            Text("Comment Count : ",style: GoogleFonts.mavenPro(
                              fontWeight: FontWeight.w500,
                              fontSize: isTab(context) ?8.sp : 9.sp,
                              color: tGrey300.shade700,
                            ),),
                            Text(
                              star['commentCount'].toString(),
                              style: GoogleFonts.mavenPro(
                                fontWeight: FontWeight.w500,
                                fontSize: isTab(context) ?8.sp : 9.sp,
                                color: tGrey300.shade700,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}