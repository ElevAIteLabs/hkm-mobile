import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hkmcommunity.app/globla_function/globalFunctions.dart';
import 'package:hkmcommunity.app/screens/homePage/upcomingEvents/upcoming_events_details.dart';
import 'package:sizer/sizer.dart';

import '../../../api_service/user_api_service.dart';
import '../../../constants/constants.dart';
import '../../../constants/imageConstant.dart';
import '../../../globalwidget/global_text.dart';
import '../../responsive.dart';

class WishlistScreen extends StatefulWidget {
  @override
  _WishlistScreenState createState() => _WishlistScreenState();
}

class _WishlistScreenState extends State<WishlistScreen> {
  bool isLoading = true;
  List<Map<String, dynamic>> wishlistEvents = [];

  @override
  void initState() {
    super.initState();
    fetchWishlistEvents();
  }

  Future<void> fetchWishlistEvents() async {
    final response = await UserAPI().GetWishlistEventsApi(context);
    if (response != null && response['success'] == true) {
      final List<dynamic> data = response['data'];

      setState(() {
        wishlistEvents = data.map<Map<String, dynamic>>((item) {
          return {
            ...item,
            'dateTime': _formatDate(item['date']),
            'wishlist': item['is_fav'] == true,
            'mode': item['event_type'] == 1 ? 'Online' : 'Offline',
            'type': item['is_paid'] == true ? 'Paid' : 'Free',
            'price': item['amount']?.toString() ?? '0',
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

  String _formatDate(String? dateStr) {
    if (dateStr == null || dateStr.isEmpty) return '';
    final date = DateTime.tryParse(dateStr);
    if (date == null) return '';
    final formatted =
        "${_monthName(date.month)} ${date.day}, ${_formatTime(date)}";
    return formatted;
  }

  String _monthName(int month) {
    const months = [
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
              'Wishlist'.tr(),
              style: GoogleFonts.signika(
                fontSize: isTab(context) ? 14.sp : 16.sp,
                fontWeight: FontWeight.w500,
                color: tBlack1,
              ),
            ),
            TextWidget(
              text: "Your Favorite Events".tr(),
              fontSize: isTab(context) ? 8.sp : 9.sp,
              fontWeight: FontWeight.w500,
              fontFamily: AppFontFamily.mavenPro,
              color: tGrey.withOpacity(0.8),
            ),
          ],
        ),
        actions: [
          // IconButton(
          //   icon: Image.asset(
          //     Images.menuIcon,
          //     fit: BoxFit.cover,
          //     height: 7.h,
          //     width: 9.w,
          //   ),
          //   onPressed: () async {
          //     final result = await showMenu<String>(
          //       context: context,
          //       color: Colors.white,
          //       shape: RoundedRectangleBorder(
          //         borderRadius: BorderRadius.circular(14),
          //       ),
          //       position: RelativeRect.fromLTRB(100, 100, 0, 0),
          //       items: [
          //         PopupMenuItem<String>(
          //           value: 'Booked Events',
          //           child: Text('Booked_Events'.tr()),
          //         ),
          //       ],
          //     );
          //
          //     if (result != null) {
          //       print('Selected: $result');
          //     }
          //   },
          // ),
          SizedBox(width: 1.w),
        ],
      ),
      body: Padding(
        padding: EdgeInsets.all(8.0),
        child: Column(
          children: [
            SizedBox(height: 1.5.h),
            Expanded(
              child: isLoading
                  ? Center(child: CircularProgressIndicator())
                  : wishlistEvents.isEmpty
                  ? _buildNoEventsText('No_Wishlist_Events'.tr())
                  : ListView.builder(
                padding: EdgeInsets.only(left: 3.w, right: 3.w),
                itemCount: wishlistEvents.length,
                itemBuilder: (context, index) {
                  final event = wishlistEvents[index];
                  return InkWell(
                    onTap: () {
                      Estu.navigateTo(
                        context,
                        EventDetailPage(event: event),
                      );
                    },
                    child: _buildEventCard(context, event, index),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEventCard(
      BuildContext context, Map<String, dynamic> event, int index) {
    return Container(
      margin: EdgeInsets.only(bottom: 1.h),
      decoration: BoxDecoration(
        color: tWhite,
        borderRadius: BorderRadius.circular(12),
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
          Stack(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
                child: event['image'].isNotEmpty
                    ? Image.network(
                  event['image'],
                  height: 17.h,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Container(
                    height: 17.h,
                    color: tGrey300.shade300,
                    width: double.infinity,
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
              Positioned(
                top: 10,
                right: 10,
                child: GestureDetector(
                  onTap: () async {
                    final response =
                    await UserAPI().PostEventsWishlist(context, event['id']);
                    if (response != null && response['success'] == true) {
                      setState(() {
                        event['is_fav'] = !(event['is_fav'] ?? false);
                        if (!event['is_fav']) {
                          wishlistEvents.removeAt(index);
                        }
                      });
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(event['is_fav']
                              ? 'Added to wishlist'
                              : 'Removed from wishlist'),
                        ),
                      );
                    } else {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Failed to update wishlist')),
                      );
                    }
                  },
                  child: Container(
                    decoration: BoxDecoration(
                      color: tWhite.withOpacity(0.7),
                      shape: BoxShape.rectangle,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    padding: EdgeInsets.all(6),
                    child: Image.asset(
                      (event['is_fav'] ?? false)
                          ? Images.wishlistfilled
                          : Images.wishlistUnfilled,
                      width: 5.w,
                      color: (event['is_fav'] ?? false) ? skite : tWhite,
                    ),
                  ),
                ),
              ),
            ],
          ),
          Padding(
            padding: EdgeInsets.all(12.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  event['title'] ?? '',
                  style: GoogleFonts.mavenPro(
                    fontSize: isTab(context) ? 11.sp : 13.sp,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(height: 0.5.h),
                Row(
                  children: [
                    Image.asset(Images.calender, width: 3.w, height: 3.h),
                    SizedBox(width: 0.8.w),
                    Text(
                      event['dateTime'] ?? '',
                      style: GoogleFonts.mavenPro(
                        fontSize: isTab(context) ? 7.sp : 9.sp,
                        color: Black1Colour,
                      ),
                    ),
                    SizedBox(width: 2.w),
                    Row(
                      children: [
                        Icon(Icons.access_time_outlined,
                            size: 11.sp, color: Colors.grey),
                        const SizedBox(width: 4),
                        Text(
                          'Duration: ${event['duration']}'.tr(),
                          style: GoogleFonts.mavenPro(
                            fontSize: isTab(context) ? 7.sp : 9.sp,
                            color: Black1Colour,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                SizedBox(height: 0.5.h),
                if ((event['location'] ?? '').isNotEmpty)
                  Container(
                    width: double.infinity,
                    child: Row(
                      children: [
                        Image.asset(
                          Images.location2,
                          width: 3.w,
                          height: 3.h,
                          color: Black1Colour,
                        ),
                        SizedBox(width: 0.5.w),
                        Expanded(
                          child: Text(
                            event['location'],
                            style: GoogleFonts.mavenPro(
                              fontSize: isTab(context) ? 7.sp : 9.sp,
                              color: Black1Colour,
                            ),
                            overflow: TextOverflow.ellipsis,
                            maxLines: 1,
                          ),
                        ),
                      ],
                    ),
                  ),
                SizedBox(height: 1.h),
                Row(
                  children: [
                    Container(
                      padding:
                      EdgeInsets.symmetric(horizontal: 1.5.w, vertical: 0.1.h),
                      decoration: BoxDecoration(
                        color: event['mode'] == 'Online'
                            ? tBluelight.withOpacity(0.06)
                            : tOrange1.withOpacity(0.06),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        children: [
                          Image.asset(
                            event['mode'] == 'Online'
                                ? Images.blueglobe
                                : Images.orangeglobe,
                            width: 3.w,
                            height: 3.h,
                          ),
                          SizedBox(width: 0.7.w),
                          Text(
                            event['mode'],
                            style: TextStyle(
                              color: event['mode'] == 'Online'
                                  ? appBlue50Colour
                                  : tOrange1,
                              fontSize: 9.sp,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(width: 2.w),
                    Container(
                      padding:
                      EdgeInsets.symmetric(horizontal: 2.w, vertical: 0.1.h),
                      decoration: BoxDecoration(
                        color: event['type'] == 'Free'
                            ? Green.withOpacity(0.05)
                            : tBlack1.withOpacity(0.06),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        children: [
                          Image.asset(
                            Images.ticketicon,
                            width: 3.w,
                            height: 3.h,
                            color: event['type'] == 'Free' ? Green : tBlack1,
                          ),
                          SizedBox(width: 1.w),
                          Text(
                            event['type'] == 'Free'
                                ? 'Free'.tr()
                                : '₹${event['price']}/person',
                            style: TextStyle(
                              color: event['type'] == 'Free' ? Green : tBlack1,
                              fontSize: 9.sp,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Spacer(),
                    ElevatedButton(
                      onPressed: () {
                        Estu.navigateTo(
                          context,
                          EventDetailPage(event: event),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Color(0xFF1C80C6),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        padding: EdgeInsets.symmetric(horizontal: 3.w),
                        elevation: 0,
                      ),
                      child: Text(
                        'Book_Now'.tr(),
                        style: GoogleFonts.mavenPro(
                          color: Colors.white,
                          fontSize: 11.sp,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNoEventsText(String text) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 4.h),
      child: Center(
        child: Text(
          text,
          style: TextStyle(fontSize: 12.sp, color: tGrey300.shade600),
        ),
      ),
    );
  }
}