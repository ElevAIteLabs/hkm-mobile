import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hkmcommunity.app/api_service/user_api_service.dart';
import 'package:hkmcommunity.app/globla_function/globalFunctions.dart';
import 'package:hkmcommunity.app/screens/profilepage/other_user/other_profile.dart';
import 'package:sizer/sizer.dart';
import 'package:skeletonizer/skeletonizer.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

import '../../../constants/constants.dart';
import '../../../constants/imageConstant.dart';
import '../../../globalwidget/global_text.dart';
import '../../responsive.dart';

class MenteesListPage extends StatefulWidget {
  @override
  _MenteesListPageState createState() => _MenteesListPageState();
}

class _MenteesListPageState extends State<MenteesListPage> {
  bool isLoading = true;
  bool isLoadingMore = false;
  List<Map<String, dynamic>> mentees = [];
  int offset = 0;
  bool hasMoreData = true;
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    fetchMentees();
    _scrollController.addListener(() {
      if (_scrollController.position.pixels >=
          _scrollController.position.maxScrollExtent - 100 &&
          !isLoadingMore &&
          hasMoreData) {
        fetchMentees(loadMore: true);
      }
    });
  }

  Future<void> fetchMentees({bool loadMore = false}) async {
    if (loadMore && !hasMoreData) return;

    if (loadMore) {
      setState(() {
        isLoadingMore = true;
      });
    } else {
      setState(() {
        isLoading = true;
      });
    }

    try {
      final response = await UserAPI().GetMenteeListApi(
        context,
        type: 'infinite',
        offset: offset,
      );

      if (!mounted) return;

      if (response != null && response['success'] == true) {
        // Safely extract the list from response['data']
        // API may return a List or a Map (with keys like 'mentee_info')
        List<dynamic> dataList = [];
        final rawData = response['data'];
        if (rawData is List) {
          dataList = rawData;
        } else if (rawData is Map) {
          if (rawData['mentee_info'] is List) {
            dataList = rawData['mentee_info'];
          } else {
            for (var value in rawData.values) {
              if (value is List) {
                dataList = value;
                break;
              }
            }
          }
        }

        if (dataList.isEmpty) {
          setState(() {
            hasMoreData = false;
          });
        } else {
          final List<Map<String, dynamic>> newMentees = dataList.map<Map<String, dynamic>>((item) {
            final user = item is Map ? (item['user'] ?? item) : {};
            final name = (user['name']?.toString().isNotEmpty == true)
                ? user['name']
                : '${user['fname'] ?? ''} ${user['lname'] ?? ''}'.trim();

            return {
              'id': user['id'] ?? 0,
              'name': name,
              'profile_avatar': user['profile_avatar'] ?? user['avatar'] ?? '',
              'contact_number': user['contact_number'] ?? user['mobile'] ?? '',
              'gender': user['gender'] ?? '',
              'dob': user['dob'] ?? '',
            };
          }).toList();

          setState(() {
            if (loadMore) {
              mentees.addAll(newMentees);
            } else {
              mentees = newMentees;
            }
            offset += 1; // Increment offset by 1 for the next page
          });
        }
      } else {
        setState(() {
          hasMoreData = false;
        });
      }
    } catch (e) {
      print('Error in fetchMentees: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to load mentees'.tr())),
      );
    } finally {
      setState(() {
        isLoading = false;
        isLoadingMore = false;
      });
    }
  }

  // GetMenteeListApi service


  // Enhanced profile avatar widget with better default design
  Widget _buildProfileAvatar(String imageUrl, double radius) {
    bool hasValidImage = imageUrl.isNotEmpty &&
        (imageUrl.startsWith('http') || imageUrl.startsWith('https'));

    return Container(
      width: radius * 2,
      height: radius * 2,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: hasValidImage
            ? null
            : LinearGradient(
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

  Widget _buildNoMenteesText(String text) {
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
              'Mentees'.tr(),
              style: GoogleFonts.signika(
                fontSize: isTab(context) ? 14.sp : 16.sp,
                fontWeight: FontWeight.w500,
                color: tBlack1,
              ),
            ),
            TextWidget(
              text: 'Your_Mentees_List'.tr(),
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
          : mentees.isEmpty
          ? _buildNoMenteesText('No_mentees_available'.tr())
          : ListView.builder(
        controller: _scrollController,
        padding: EdgeInsets.symmetric(horizontal: 3.w, vertical: 1.h),
        itemCount: mentees.length + (isLoadingMore ? 1 : 0),
        itemBuilder: (context, index) {
          if (index == mentees.length) {
            return Center(child: CircularProgressIndicator());
          }
          final mentee = mentees[index];
          return InkWell(
            onTap: () {
              Estu.navigateTo(context, OtherProfileScreen(userId: mentee['id']));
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
                    mentee['profile_avatar'] ?? '',
                    isTab(context) ? 40 : 50,
                  ),
                  SizedBox(width: 4.w),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          mentee['name'],
                          style: GoogleFonts.signika(
                            fontSize: isTab(context) ? 10.sp : 14.sp,
                            fontWeight: FontWeight.w500,
                            color: Black1Colour,
                          ),
                        ),
                        Row(
                          children: [
                            Text(
                              'Contact: ',
                              style: GoogleFonts.mavenPro(
                                fontWeight: FontWeight.w500,
                                fontSize: isTab(context) ? 8.sp : 9.sp,
                                color: tGrey300.shade700,
                              ),
                            ),
                            Text(
                              mentee['contact_number']?.toString() ?? 'N/A',
                              style: GoogleFonts.mavenPro(
                                fontWeight: FontWeight.w500,
                                fontSize: isTab(context) ? 8.sp : 9.sp,
                                color: tGrey300.shade700,
                              ),
                            ),
                          ],
                        ),
                        Row(
                          children: [
                            Text(
                              'Gender: ',
                              style: GoogleFonts.mavenPro(
                                fontWeight: FontWeight.w500,
                                fontSize: isTab(context) ? 8.sp : 9.sp,
                                color: tGrey300.shade700,
                              ),
                            ),
                            Text(
                              mentee['gender']?.toString() ?? 'N/A',
                              style: GoogleFonts.mavenPro(
                                fontWeight: FontWeight.w500,
                                fontSize: isTab(context) ? 8.sp : 9.sp,
                                color: tGrey300.shade700,
                              ),
                            ),
                          ],
                        ),
                        Row(
                          children: [
                            Text(
                              'DOB: ',
                              style: GoogleFonts.mavenPro(
                                fontWeight: FontWeight.w500,
                                fontSize: isTab(context) ? 8.sp : 9.sp,
                                color: tGrey300.shade700,
                              ),
                            ),
                            Text(
                              mentee['dob']?.toString() ?? 'N/A',
                              style: GoogleFonts.mavenPro(
                                fontWeight: FontWeight.w500,
                                fontSize: isTab(context) ? 8.sp : 9.sp,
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

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }
}