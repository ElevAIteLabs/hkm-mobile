import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hkmcommunity.app/api_service/user_api_service.dart';
import 'package:hkmcommunity.app/constants/constants.dart';
import 'package:hkmcommunity.app/constants/imageConstant.dart';
import 'package:hkmcommunity.app/screens/homePage/upcomingFestivels/statemanager.dart';
import 'package:sizer/sizer.dart';
import 'package:skeletonizer/skeletonizer.dart';
import 'package:easy_localization/easy_localization.dart';
import '../../responsive.dart';
import 'festival_details.dart';


class UpcomingFestivalPage extends StatefulWidget {
  @override
  _UpcomingFestivalPageState createState() => _UpcomingFestivalPageState();
}

class _UpcomingFestivalPageState extends State<UpcomingFestivalPage> {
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
          FestivalStateManager().getIsInterestedNotifier(item['id'].toString(), item['is_interested'] ?? false).value = item['is_interested'] ?? false;
          return {
            ...item,
            'dateTime': _formatDate(item['date'], item['start_time']),
          };
        }).toList();
        isLoading = false;
      });
    } else {
      setState(() => isLoading = false);
    }
  }

  String _formatDate(String? dateStr, String? timeStr) {
    if (dateStr == null || dateStr.isEmpty) return '';
    final date = DateTime.tryParse('$dateStr ${timeStr ?? ''}');
    if (date == null) return '';
    final monthNames = [
      '',
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec'
    ];
    final suffix = date.hour >= 12 ? 'PM' : 'AM';
    final hour = date.hour > 12 ? date.hour - 12 : date.hour;
    final minute = date.minute.toString().padLeft(2, '0');
    return '${monthNames[date.month]} ${date.day}, $hour:$minute $suffix';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: appScaffoldBg,
      appBar: AppBar(
        backgroundColor: appScaffoldBg,
        scrolledUnderElevation: 0,
        leading: Padding(
          padding: EdgeInsets.all(8.0),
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
          'Upcoming_Festivals'.tr(),
          style: GoogleFonts.signika(
            fontSize: isTab(context) ? 12.sp : 14.sp,
            fontWeight: FontWeight.w600,
            color: BlackColour,
          ),
        ),
        actions: [
          IconButton(
            icon: Image.asset(
              Images.menuIcon,
              fit: BoxFit.cover,
              height: 7.h,
              width: 9.w,
            ),
            onPressed: () async {
              final result = await showMenu<String>(
                context: context,
                color: tWhite,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                position: RelativeRect.fromLTRB(100, 100, 0, 0),
                items: [
                  PopupMenuItem<String>(
                    value: 'Booked Festivals',
                    child: Text('Booked_Festivals'.tr()),
                  ),
                ],
              );
              if (result != null) print('Selected: $result');
            },
          ),
          SizedBox(width: 1.w),
        ],
      ),
      body: isLoading
          ? ListView.builder(
        padding: EdgeInsets.all(12),
        itemCount: 4,
        itemBuilder: (context, index) {
          return Skeletonizer(
            enabled: true,
            child: _buildFestivalCard(
              context,
              {
                'image': '',
                'title': 'Festival_Name'.tr(),
                'dateTime': 'Date,_Time'.tr(),
                'duration': '2',
                'location': 'Festival_Location'.tr(),
                'is_interested': false,
              },
            ),
          );
        },
      )
          : upcomingFestivals.isEmpty
          ? Center(
        child: Text(
          'No_upcoming_festivals_available.'.tr(),
        ),
      )
          : ListView.builder(
        padding: EdgeInsets.all(12),
        itemCount: upcomingFestivals.length,
        itemBuilder: (context, index) {
          final fest = upcomingFestivals[index];
          return _buildFestivalCard(context, fest);
        },
      ),
    );
  }

  Widget _buildFestivalCard(BuildContext context, Map<String, dynamic> fest) {
    final image = fest['image'] ?? '';
    final title = fest['title'] ?? '';
    final dateTime = fest['dateTime'] ?? '';
    final duration = "${fest['duration']}";
    final location = fest['location'] ?? '';
    final festivalId = fest['id'].toString();
    final ValueNotifier<bool> isInterestedNotifier = FestivalStateManager().getIsInterestedNotifier(festivalId, fest['is_interested'] ?? false);
    final ValueNotifier<bool> isLoadingNotifier = FestivalStateManager().getIsLoadingNotifier(festivalId);

    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => FestivalDetailPage(festivalData: fest),
          ),
        );
      },
      child: Container(
        margin: EdgeInsets.only(bottom: 3.w),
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
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
              child: image.isNotEmpty
                  ? Image.network(
                image,
                height: 17.h,
                width: double.infinity,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Container(
                  height: 17.h,
                  width: double.infinity,
                  color: tGrey300.shade300,
                  child: Icon(Icons.broken_image, size: 35.sp),
                ),
              )
                  : Container(
                height: 17.h,
                width: double.infinity,
                color: tGrey300.shade300,
                child: Icon(Icons.image, size: 35.sp),
              ),
            ),
            Padding(
              padding: EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: GoogleFonts.mavenPro(
                      fontSize: isTab(context) ? 10.sp : 12.sp,
                      fontWeight: FontWeight.w600,
                      color: BlackColour,
                    ),
                  ),
                  SizedBox(height: 0.5.h),
                  Row(
                    children: [
                      Image.asset(
                        Images.calender,
                        width: 9.sp,
                        height: 9.sp,
                        color: tGrey,
                      ),
                      SizedBox(width: 1.w),
                      Text(
                        dateTime,
                        style: GoogleFonts.mavenPro(
                          fontSize: isTab(context) ? 7.sp : 9.sp,
                          fontWeight: FontWeight.w500,
                          color: tGrey,
                        ),
                      ),
                      SizedBox(width: 12),
                      Icon(Icons.access_time, size: 11.sp, color: tGrey),
                      SizedBox(width: 1.w),
                      Text(
                        duration,
                        style: GoogleFonts.mavenPro(
                          fontSize: isTab(context) ? 7.sp : 9.sp,
                          color: tGrey300[700],
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 0.5.h),
                  Row(
                    children: [
                      Icon(Icons.location_on, size: 11.sp, color: tGrey300),
                      SizedBox(width: 1.w),
                      Expanded(
                        child: Text(
                          location,
                          style: GoogleFonts.mavenPro(
                            fontSize: isTab(context) ? 7.sp : 9.sp,
                            color: tGrey300[700],
                          ),
                          overflow: TextOverflow.ellipsis,
                          maxLines: 1,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 1.5.h),
                  ValueListenableBuilder<bool>(
                    valueListenable: isInterestedNotifier,
                    builder: (context, isInterested, child) {
                      return ValueListenableBuilder<bool>(
                        valueListenable: isLoadingNotifier,
                        builder: (context, isLoading, child) {
                          return GestureDetector(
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
                              width: double.infinity,
                              height: 4.h,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(10),
                                gradient: LinearGradient(
                                  colors: isInterested ? appPgradient : appPgradient1,
                                  begin: Alignment.centerLeft,
                                  end: Alignment.centerRight,
                                ),
                              ),
                              alignment: Alignment.center,
                              child: isLoading
                                  ? CircularProgressIndicator(
                                valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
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
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}