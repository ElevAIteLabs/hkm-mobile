import 'dart:convert';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_html/flutter_html.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hkmcommunity.app/screens/homePage/upcomingFestivels/statemanager.dart';
import 'package:path/path.dart' as path;
import 'package:sizer/sizer.dart';
import '../../../api_service/user_api_service.dart';
import '../../../constants/constants.dart';
import '../../../constants/imageConstant.dart';
import '../../../globalwidget/global_text.dart';
import '../../responsive.dart';


class FestivalDetailPage extends StatefulWidget {
  final Map<String, dynamic> festivalData;

  const FestivalDetailPage({super.key, required this.festivalData});

  @override
  State<FestivalDetailPage> createState() => _FestivalDetailPageState();
}

class _FestivalDetailPageState extends State<FestivalDetailPage> {
  bool isLoading = true;
  List<Map<String, dynamic>> upcomingFestivals = [];

  @override
  void initState() {
    super.initState();
    fetchUpcomingFestivals();
  }

Future<void> fetchUpcomingFestivals() async {
    final response = await UserAPI().UpcomingFestivelsApi(context);
    if (response != null && response['success'] == true) {
      final List<dynamic> data = response['data'];
      setState(() {
        upcomingFestivals = data.map<Map<String, dynamic>>((item) {
          if (item['id'].toString() == widget.festivalData['id'].toString()) {
            FestivalStateManager()
                .getIsInterestedNotifier(item['id'].toString(), item['is_interested'] ?? false)
                .value = item['is_interested'] ?? false;
          }
          return {
         
          };
        }).toList();
        isLoading = false;
      });
    } else {
      setState(() {
        isLoading = false;
      });
    }
  }
  String _formatDateWithTime(String? dateStr, String? startTimeStr, String? endTimeStr) {
  if (dateStr == null || dateStr.isEmpty) return '';

  // Parse date
  final date = DateTime.tryParse(dateStr);
  if (date == null) return '';

  String formattedDate = "${_monthName(date.month)} ${date.day}";

  // Format start time
  String formattedStartTime = '';
  if (startTimeStr != null && startTimeStr.isNotEmpty) {
    formattedStartTime = _formatTimeFromString(startTimeStr);
  }

  // Format end time
  String formattedEndTime = '';
  if (endTimeStr != null && endTimeStr.isNotEmpty) {
    formattedEndTime = _formatTimeFromString(endTimeStr);
  }

  if (formattedStartTime.isNotEmpty && formattedEndTime.isNotEmpty) {
    return "$formattedDate, $formattedStartTime - $formattedEndTime";
  } else if (formattedStartTime.isNotEmpty) {
    return "$formattedDate, $formattedStartTime";
  } else {
    return formattedDate;
  }
}

// Convert "13:45" or "01:00 PM" to proper 12-hour format
String _formatTimeFromString(String timeStr) {
  try {
    // If time already contains AM/PM, return as is
    if (timeStr.toUpperCase().contains("AM") || timeStr.toUpperCase().contains("PM")) {
      return timeStr;
    }

    // Parse HH:mm format
    final parts = timeStr.split(":");
    if (parts.length < 2) return timeStr;

    int hour = int.tryParse(parts[0]) ?? 0;
    int minute = int.tryParse(parts[1]) ?? 0;

    final suffix = hour >= 12 ? "PM" : "AM";
    hour = hour > 12 ? hour - 12 : (hour == 0 ? 12 : hour);

    return "$hour:${minute.toString().padLeft(2, '0')} $suffix";
  } catch (e) {
    return timeStr;
  }
}


  String _monthName(int month) {
    const months = ['', 'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    return months[month];
  }

  String _formatTime(DateTime dateTime) {
    final hour = dateTime.hour > 12 ? dateTime.hour - 12 : dateTime.hour;
    final suffix = dateTime.hour >= 12 ? "PM" : "AM";
    final minute = dateTime.minute.toString().padLeft(2, '0');
    return "$hour:$minute $suffix";
  }

  @override
  Widget build(BuildContext context) {
    final festivalData = widget.festivalData;
    final festivalId = festivalData['id']?.toString() ?? '';
    final title = festivalData['title'] ?? '';
    final image = festivalData['image'] ?? '';
    final location = festivalData['location'] ?? '';
 final date = _formatDateWithTime(
  festivalData['date'],
  festivalData['start_time'],
  festivalData['end_time'],
);

    final duration = festivalData['duration'] ?? '';
    final hostedByRaw = festivalData['hosted_by'] ?? '';
    final about = festivalData['about'] ?? '';
    final phone = festivalData['phone_no'] ?? '';
    final email = festivalData['email'] ?? '';

    // Decode hosted_by JSON string into readable names
    String hostedByNames = '';
    try {
      final List<dynamic> hostedList = jsonDecode(hostedByRaw);
      hostedByNames = hostedList.map((e) => e['name'].toString()).join(', ');
    } catch (e) {
      hostedByNames = hostedByRaw.toString();
    }

    final ValueNotifier<bool> isInterestedNotifier =
        FestivalStateManager().getIsInterestedNotifier(festivalId, festivalData['is_interested'] ?? false);
    final ValueNotifier<bool> isLoadingNotifier = FestivalStateManager().getIsLoadingNotifier(festivalId);

    return Scaffold(
      backgroundColor: appBackgroundColour,
      appBar: AppBar(
        backgroundColor: appBackgroundColour,
        scrolledUnderElevation: 0,
        elevation: 0,
        leading: Padding(
          padding: EdgeInsets.all(8.0),
          child: InkWell(
            onTap: () {
              fetchUpcomingFestivals();
              Navigator.pop(context);
            },
            child: Image.asset(
              Images.appBar,
              height: 3.h,
              width: 3.w,
            ),
          ),
        ),
        title: Text(
          'Festival_Details'.tr(),
          style: GoogleFonts.signika(
            fontSize: isTab(context) ? 16 : 18,
            fontWeight: FontWeight.w600,
            color: Color(0xFF202831),
          ),
        ),
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              height: 32.h,
              child: Stack(
                children: [
                ClipRRect(
  child: image.isNotEmpty
      ? CachedNetworkImage(
          imageUrl: image,
          width: double.infinity,
          height: 28.h,
          fit: BoxFit.cover,
          placeholder: (context, url) => Container(
            width: double.infinity,
            height: 28.h,
            color: tGrey300[300],
            child: const Center(
              child: CircularProgressIndicator(),
            ),
          ),
          errorWidget: (context, url, error) => Container(
            width: double.infinity,
            height: 28.h,
            color: tGrey300[300],
            child: Icon(Icons.broken_image, size: 45.sp, color: tGrey300),
          ),
        )
      : Container(
          width: double.infinity,
          height: 28.h,
          color: tGrey300[300],
          child: Icon(Icons.image_not_supported, size: 45.sp, color: tGrey300),
        ),
)
,
                  Positioned(
                    bottom: 0,
                    left: 16,
                    right: 16,
                    child: Container(
                      padding: EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: tWhite,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: appDropShadowColor,
                            blurRadius: 6,
                            offset: Offset(0, 3),
                          ),
                        ],
                      ),
                      child: Text(
                        title,
                        style: GoogleFonts.mavenPro(
                          fontSize: isTab(context) ? 16 : 18,
                          color: BlackColour,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: 2.h),
            // Info Card
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 4.w),
              child: Container(
                padding: EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: appWhiteColour,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: appDropShadowColor,
                      blurRadius: 6,
                      offset: Offset(0, 3),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    infoRow(Images.location1, "Location".tr(), location, context),
                    SizedBox(height: 1.h),
                    // infoRow(Images.calender, "Date_&_Time".tr(), starttime, context),
                       Row(
               crossAxisAlignment: CrossAxisAlignment.start,
               mainAxisAlignment: MainAxisAlignment.start,
            children: [

 Image.asset(
          Images.calender,
          height: 3.h,
          width: 4.w,
        ),

         SizedBox(width: 2.w),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
             "Date_&_Time".tr(),
              style: GoogleFonts.mavenPro(fontSize: 10.sp, color: LiteGrey),
            ),
            SizedBox(height: 0.3.h),
          Container(
            width: MediaQuery.of(context).size.width * 0.7,
            child: Text(
                                _formatDateWithTime(
                                  festivalData['date'],
                                  festivalData['start_time'],
                                  festivalData['end_time'],
                                ),
                                style: GoogleFonts.mavenPro(
                                  fontSize: isTab(context) ? 8.sp : 10.sp,
                                  fontWeight: FontWeight.w500,
                                  color: BlackColour,
                                ),
                              ),
          ),
          ],
        ),
            ],
           )
        ,
                    SizedBox(height: 1.h),
                    infoRow(Images.clock, "Duration".tr(), "$duration", context),
                    SizedBox(height: 1.h),
                    // infoRow(Images.crown, "Hosted_by".tr(), hostedBy, context),
           Row(
               crossAxisAlignment: CrossAxisAlignment.start,
               mainAxisAlignment: MainAxisAlignment.start,
            children: [

 Image.asset(
          Images.crown,
          height: 3.h,
          width: 4.w,
        ),

         SizedBox(width: 2.w),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Hosted_by".tr(),
              style: GoogleFonts.mavenPro(fontSize: 10.sp, color: LiteGrey),
            ),
            SizedBox(height: 0.3.h),
          Container(
            width: MediaQuery.of(context).size.width * 0.7,
            child: Text(
                                hostedByNames,
                                style: GoogleFonts.mavenPro(
                                  fontSize: isTab(context) ? 8.sp : 10.sp,
                                  fontWeight: FontWeight.w500,
                                  color: BlackColour,
                                ),
                              ),
          ),
          ],
        ),
            ],
           )
        
                  ],
                ),
              ),
            ),
            SizedBox(height: 2.h),
            // About Festival
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 2.h),
              child: Container(
                padding: EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: appDropShadowColor,
                      blurRadius: 6,
                      offset: Offset(0, 3),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Html(
                      shrinkWrap: true,
                      data: about,
                      style: {
                        "body": Style(
                          fontFamily: GoogleFonts.mavenPro().fontFamily,
                          fontSize: FontSize(11.sp),
                          fontWeight: FontWeight.w500,
                          color: Black1Colour,
                          lineHeight: LineHeight(1.3),
                          margin: Margins.zero,
                        ),
                      },
                    )
                  ],
                ),
              ),
            ),
            SizedBox(height: 2.h),
            // Contact Support
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 4.w),
              child: Container(
                padding: EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: appDropShadowColor,
                      blurRadius: 6,
                      offset: Offset(0, 3),
                    ),
                  ],
                ),
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 3.w),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      sectionTitle("Contact_Support".tr()),
                      SizedBox(height: 1.h),
                      Row(
                        children: [
                          Icon(Icons.phone_outlined, size: 17.sp, color: tGrey300),
                          SizedBox(width: 1.w),
                          Text(
                            "+91 $phone",
                            style: GoogleFonts.mavenPro(
                                fontSize: isTab(context) ? 8.sp : 10.sp,
                                fontWeight: FontWeight.w500,
                                color: Black1Colour),
                          ),
                        ],
                      ),
                      SizedBox(height: 0.5.h),
                      Row(
                        children: [
                          Icon(Icons.mail_outline, size: 16.sp, color: tGrey300),
                          SizedBox(width: 1.w),
                          Text(
                            email,
                            style: GoogleFonts.mavenPro(
                                fontSize: isTab(context) ? 8.sp : 10.sp,
                                fontWeight: FontWeight.w500,
                                color: Black1Colour),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
            SizedBox(height: 2.h),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 2.w, vertical: 1.5.h),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Expanded(
              //   child: Container(
              //     height: 5.5.h,
              //     padding: EdgeInsets.symmetric(horizontal: 15.w),
              //     decoration: BoxDecoration(
              //       color: Black1Colour.withOpacity(0.06),
              //       borderRadius: BorderRadius.circular(12),
              //     ),
              //     alignment: Alignment.center,
              //     child: TextWidget(
              //       text: "Share".tr(),
              //       fontSize: isTab(context) ? 8.sp : 10.sp,
              //       fontWeight: FontWeight.w600,
              //       color: Black1Colour,
              //     ),
              //   ),
              // ),
              // SizedBox(width: 2.5.w),
              Expanded(
                child: ValueListenableBuilder<bool>(
                  valueListenable: isInterestedNotifier,
                  builder: (context, isInterested, child) {
                    return ValueListenableBuilder<bool>(
                      valueListenable: isLoadingNotifier,
                      builder: (context, isLoading, child) {
                        return InkWell(
                          onTap: isLoading
                              ? null
                              : () async {
                            isLoadingNotifier.value = true;
                            isInterestedNotifier.value = !isInterestedNotifier.value;
                            final response = await UserAPI().FestivelinterestedApi(context, festivalId);
                            if (response != null && response['success'] == true) {
                              await fetchUpcomingFestivals();
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text('Preference updated successfully')),
                              );
                            } else {
                              isInterestedNotifier.value = !isInterestedNotifier.value;
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text('Failed to update preference')),
                              );
                            }
                            isLoadingNotifier.value = false;
                          },
                          child: Container(
                            height: 5.5.h,
                            padding: EdgeInsets.symmetric(horizontal: 0.w),
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: isInterested ? appPgradient : appPgradient1,
                                begin: Alignment.centerLeft,
                                end: Alignment.centerRight,
                              ),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            alignment: Alignment.center,
                            child: isLoading
                                ? CircularProgressIndicator(
                              valueColor: AlwaysStoppedAnimation<Color>(appWhiteColour),
                              strokeWidth: 2,
                            )
                                : isInterested
                                ? Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  "Interested".tr(),
                                  style: GoogleFonts.mavenPro(
                                    color: Colors.white,
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                SizedBox(width: 4),
                                Icon(
                                  Icons.check_circle,
                                  color: Colors.white,
                                  size: 16,
                                ),
                              ],
                            )
                                : Text(
                              "Interested".tr(),
                              style: GoogleFonts.mavenPro(
                                color: Colors.white,
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                              ),
                            )

                          ),
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget infoRow(String image, String label, String value, BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Image.asset(
          image,
          height: 3.h,
          width: 4.w,
        ),
        SizedBox(width: 2.w),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: GoogleFonts.mavenPro(fontSize: 10.sp, color: LiteGrey),
              ),
              SizedBox(height: 0.3.h),
              Text(
                value,
                style: GoogleFonts.mavenPro(
                    fontSize: isTab(context) ? 8.sp : 10.sp,
                    fontWeight: FontWeight.w500,
                    color: BlackColour),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget sectionTitle(String text) {
    return Text(
      text,
      style: GoogleFonts.mavenPro(
        fontSize: 14.sp,
        fontWeight: FontWeight.w600,
      ),
    );
  }
}