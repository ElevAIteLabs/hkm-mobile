import 'package:cached_network_image/cached_network_image.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:hkmcommunity.app/api_service/user_api_service.dart';
import 'package:hkmcommunity.app/screens/profilepage/user_posts/all_mentees_list.dart';
import 'package:sizer/sizer.dart';
import 'package:skeletonizer/skeletonizer.dart';

import '../../constants/constants.dart';
import '../../constants/imageConstant.dart';
import '../../globla_function/globalFunctions.dart';
import '../responsive.dart';
import '../../globalwidget/global_text.dart';
import 'other_user/other_profile.dart';

class ContactsWidget extends StatefulWidget {
  final double height;

  const ContactsWidget({
    Key? key,
    this.height = 24,
  }) : super(key: key);

  @override
  _ContactsWidgetState createState() => _ContactsWidgetState();
}

class _ContactsWidgetState extends State<ContactsWidget> {
  bool isLoadingContacts = true;
  bool hideWidget = false;
  List<Map<String, dynamic>> contacts = [];

  @override
  void initState() {
    super.initState();
    fetchContacts();
  }

  // Fetch contacts using GetMenteeListApi
  Future<void> fetchContacts() async {
    setState(() {
      isLoadingContacts = true;
      hideWidget = false;
    });

    final response = await UserAPI().GetMenteeListApi(
      context,
      type: 'limited',
      offset: 0,
    );

    if (!mounted) return;

    if (response != null && response['success'] == true) {
      setState(() {
        // Safely extract the list from response['data']
        // API may return a List or a Map (with keys like 'mentee_info')
        List<dynamic> dataList = [];
        final rawData = response['data'];
        if (rawData is List) {
          dataList = rawData;
        } else if (rawData is Map) {
          // If data is a map, try to find a list inside it
          if (rawData['mentee_info'] is List) {
            dataList = rawData['mentee_info'];
          } else {
            // Fallback: collect all list values from the map
            for (var value in rawData.values) {
              if (value is List) {
                dataList = value;
                break;
              }
            }
          }
        }

        contacts = List<Map<String, dynamic>>.from(dataList.map((item) {
          final user = item is Map ? (item['user'] ?? item) : {};
          final name = (user['name']?.toString().isNotEmpty == true)
              ? user['name']
              : '${user['fname'] ?? ''} ${user['lname'] ?? ''}'.trim();

          return {
            'id': user['id'] ?? 0,
            'name': name,
            'image': user['profile_avatar'] ?? user['avatar'] ?? '',
            'contact_number': user['contact_number'] ?? user['mobile'] ?? '',
          };
        }));
        isLoadingContacts = false;
      });
    } else {
      setState(() {
        contacts = [];
        isLoadingContacts = false;
        if (response != null &&
            response['success'] == false &&
            response['message'] == 'Only mentors can access mentee information') {
          hideWidget = true;
        }
      });
      if (!hideWidget) {
        // ScaffoldMessenger.of(context).showSnackBar(
        //   SnackBar(content: Text('Failed to load contacts'.tr())),
        // );
      }
    }
  }

  // Default person icon
  Widget _buildDefaultPersonIcon(double radius) {
    return CircleAvatar(
      radius: radius,
      backgroundImage: AssetImage(Images.DummmyProfile),
      backgroundColor: Colors.grey[200],
    );
  }

  // Validate contact number (basic validation for display)
  String _validateContactNumber(String? number) {
    if (number == null || number.trim().isEmpty) {
      return 'N/A';
    }
    // Basic validation: ensure it's a string of digits, max 15 characters
    if (RegExp(r'^\d{1,15}$').hasMatch(number)) {
      return number;
    }
    return 'Invalid';
  }

  @override
  Widget build(BuildContext context) {
    if (hideWidget) {
      return SizedBox.shrink();
    }

    return contacts.isNotEmpty || isLoadingContacts
        ? Padding(
      padding: EdgeInsets.symmetric(horizontal: 1.w, vertical: 2.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              ShaderMask(
                shaderCallback: (bounds) => LinearGradient(
                  colors: appPgradient,
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ).createShader(Rect.fromLTWH(0, 0, bounds.width, bounds.height)),
                child: TextWidget(
                  text: 'Mentees'.tr(),
                  fontSize: isTab(context) ? 14.sp : 16.sp,
                  fontWeight: FontWeight.w500,
                  color: appWhiteColour,
                  fontFamily: AppFontFamily.signika,
                ),
              ),
              InkWell(
                onTap: () {
                  Estu.navigateTo(context, MenteesListPage());
                },
                child: Row(
                  children: [
                    TextWidget(
                      text: 'See_all'.tr(),
                      fontSize: isTab(context) ? 10.sp : 11.sp,
                      fontWeight: FontWeight.w500,
                      color: appBlue50Colour,
                      fontFamily: AppFontFamily.mavenPro,
                    ),
                    SizedBox(width: 1.w),
                    Image.asset(
                      Images.forwardArrow,
                      width: isTab(context) ? 10.sp : 11.sp,
                      height: isTab(context) ? 10.sp : 11.sp,
                      color: appBlue50Colour,
                    ),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: 2.4.h),
          SizedBox(
            height: widget.height.h,
            child: isLoadingContacts
                ? Skeletonizer(
              justifyMultiLineText: true,
              enabled: true,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: 3,
                itemBuilder: (context, index) {
                  return Container(
                    width: 42.w,
                    child: Stack(
                      alignment: Alignment.topCenter,
                      children: [
                        Positioned(
                          top: 40,
                          child: Container(
                            width: 42.w,
                            height: 17.h,
                            decoration: BoxDecoration(
                              color: appWhiteColour,
                              borderRadius: BorderRadius.circular(20),
                              boxShadow: [
                                BoxShadow(
                                  color: BoxshadowColour,
                                  blurRadius: 6,
                                  offset: Offset(0, 2),
                                ),
                              ],
                            ),
                          ),
                        ),
                        Container(
                          width: isTab(context) ? 78 : 80,
                          height: isTab(context) ? 78 : 80,
                          padding: EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            color: appWhiteColour,
                            borderRadius: BorderRadius.all(Radius.circular(40)),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            )
                : contacts.isEmpty
                ? Center(
              child: Text(
                'No_contacts_available'.tr(),
                style: TextStyle(
                  fontSize: isTab(context) ? 10.sp : 12.sp,
                  color: tGrey300[600],
                ),
              ),
            )
                : ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: contacts.length,
              itemBuilder: (context, index) {
                final contact = contacts[index];
                final validatedNumber = _validateContactNumber(contact['contact_number']);
                return InkWell(
                  onTap: () {
                    print('Tapped on id: ${contact['id']}');
                    if (contact['id'] != 0) {
                      Estu.navigateTo(
                        context,
                        OtherProfileScreen(userId: contact['id']),
                      );
                    }
                  },
                  child: Container(
                    margin: EdgeInsets.only(left: index == 0 ? 0 : 12),
                    width: 42.w,
                    child: Stack(
                      alignment: Alignment.topCenter,
                      children: [
                        Positioned(
                          top: 40,
                          child: Container(
                            width: 42.w,
                            height: 17.h,
                            padding: EdgeInsets.only(top: 40, bottom: 16),
                            decoration: BoxDecoration(
                              color: appWhiteColour,
                              borderRadius: BorderRadius.circular(20),
                              boxShadow: [
                                BoxShadow(
                                  color: BoxshadowColour,
                                  blurRadius: 6,
                                  offset: Offset(0, 2),
                                ),
                              ],
                            ),
                            child: Column(
                              children: [
                                SizedBox(height: 3.5.h),
                                TextWidget(
                                  text: contact['name'],
                                  textAlign: TextAlign.center,
                                  fontSize: isTab(context) ? 12 : 14,
                                  fontWeight: FontWeight.w800,
                                  color: Black1Colour,
                                  fontFamily: AppFontFamily.signika,
                                ),
                                SizedBox(height: 1.h),
                                TextWidget(
                                  text: validatedNumber,
                                  textAlign: TextAlign.center,
                                  fontSize: isTab(context) ? 10 : 12,
                                  fontWeight: FontWeight.bold,
                                  color: Black1Colour,
                                  fontFamily: AppFontFamily.mavenPro,
                                ),
                              ],
                            ),
                          ),
                        ),
                        CircleAvatar(
                          radius: (isTab(context) ? 44 : 50),
                          backgroundColor: Colors.transparent,
                          child: Container(
                            width: (isTab(context) ? 44 : 50) * 2,
                            height: (isTab(context) ? 44 : 50) * 2,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: appWhiteColour,
                              border: Border.all(
                                color: appWhiteColour,
                                width: 4,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.grey.withOpacity(0.2),
                                  spreadRadius: 2,
                                  blurRadius: 6,
                                  offset: Offset(0, 2),
                                ),
                              ],
                            ),
                            child: ClipOval(
                              child: (contact['image'] != null &&
                                  contact['image'].toString().trim().isNotEmpty)
                                  ? CachedNetworkImage(
                                imageUrl: contact['image'],
                                width: (isTab(context) ? 44 : 50) * 2,
                                height: (isTab(context) ? 44 : 50) * 2,
                                fit: BoxFit.cover,
                                placeholder: (context, url) =>
                                    _buildDefaultPersonIcon(
                                        isTab(context) ? 44 : 50),
                                errorWidget: (context, url, error) =>
                                    _buildDefaultPersonIcon(
                                        isTab(context) ? 44 : 50),
                              )
                                  : _buildDefaultPersonIcon(
                                  isTab(context) ? 44 : 50),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    )
        : SizedBox.shrink();
  }
}