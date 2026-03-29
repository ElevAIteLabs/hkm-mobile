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
import '../festival_card/all_booked_events_page.dart';

class UpcomingEventsPage extends StatefulWidget {
  @override
  _UpcomingEventsPageState createState() => _UpcomingEventsPageState();
}

class _UpcomingEventsPageState extends State<UpcomingEventsPage> {
  String selectedFilter = 'All';
  bool isLoading = true;
  bool isWishlisted = false;
  List<Map<String, dynamic>> upcomingEvents = [];

  @override
  void initState() {
    super.initState();
    fetchUpcomingEvents();
  //  isWishlisted = fest['is_fav'] ?? false;
  }

  Future<void> fetchUpcomingEvents() async {
    final response = await UserAPI().UpcomingEventsApi(context);
    if (response != null && response['success'] == true) {
      final List<dynamic> data = response['data'];

      setState(() {
        upcomingEvents = data.map<Map<String, dynamic>>((item) {
          return {
            ...item,
            'dateTime': _formatDate(item['date']),
            'wishlist': item['is_fav']==false, // for local toggle
            'mode': item['event_type'] == 1 ? 'Online' : 'Offline',
            'type': item['is_paid'] == true ? 'Paid' : 'Free',
            'price': item['amount']?.toString() ?? '0',
'startTime': item['start_time'] ?? '',
      'endTime': item['end_time'] ?? '',
          };
        }).toList();

        isLoading = false;
        print("Upcoming Events: ${upcomingEvents.length} events fetched");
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

  final filters = ['All', 'Online', 'Offline', 'Free', 'Paid'];

  List<Map<String, dynamic>> getFilteredEvents() {
    if (selectedFilter == 'All') return upcomingEvents;
    return upcomingEvents.where((event) {
      return event['mode'] == selectedFilter || event['type'] == selectedFilter;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final filteredFestivals = getFilteredEvents();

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
              'Upcoming_Events'.tr(), // ✅ localized
              style: GoogleFonts.signika(
                fontSize: isTab(context) ? 14.sp : 16.sp,
                fontWeight: FontWeight.w500,
                color: tBlack1,
              ),
            ),
            TextWidget(
              text: "Discover_&_Join_Now".tr(), // ✅ localized
              fontSize: isTab(context) ? 8.sp : 9.sp,
              fontWeight: FontWeight.w500,
              fontFamily: AppFontFamily.mavenPro,
              color: tGrey.withOpacity(0.8),
            ),
          ],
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
                color: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                position: RelativeRect.fromLTRB(100, 100, 0, 0),
                items: [
                  PopupMenuItem<String>(
                    value: 'Booked Festivals',
                    child: Text('Booked_Events'.tr()),
                    onTap: () {
                      Estu.navigateTo(context,BookedEventsPage());
                    },
                  ),
                ],
              );

              if (result != null) {
                print('Selected: $result');
              }
            },
          ),
          SizedBox(width: 1.w),
        ],
      ),
      body: Padding(
        padding: EdgeInsets.all(8.0),
        child: Column(
          children: [
            _buildFilterTabs(),
            SizedBox(height: 1.5.h),
            Expanded(
              child: isLoading
                  ? Center(child: CircularProgressIndicator())
                  : filteredFestivals.isEmpty
                  ? _buildNoEventsText('${selectedFilter.tr()} Events_Empty'.tr()) // 🔁 optional pattern
                  : ListView.builder(
                padding: EdgeInsets.only(left: 3.w, right: 3.w),
                itemCount: filteredFestivals.length,
                itemBuilder: (context, index) {
                  final fest = filteredFestivals[index];
                  return InkWell(
                    onTap: () {
                      final eventId = upcomingEvents[index]['id'].toString();
                      // Estu.navigateTo(context, EventDetailPage(event: fest));
                    },
                    child: _buildFestivalCard(context, fest, index),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );

  }

  Widget _buildFilterTabs() {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 1.h,horizontal: 0.5.w),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: filters.map((filter) {
            final isSelected = selectedFilter == filter;
            return GestureDetector(
              onTap: () {
                setState(() {
                  selectedFilter = filter;
                });
              },
              child: Container(
                margin: EdgeInsets.symmetric(horizontal: 1.w),
                padding: EdgeInsets.symmetric(horizontal: 3.w, vertical: 0.5.h),
                decoration: BoxDecoration(
                  color: isSelected ? skite : Colors.transparent,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color:
                    isSelected ? Colors.transparent : appBordarColor,
                  ),
                ),
                child: Text(
                  filter,
                  style: GoogleFonts.mavenPro(
                    fontWeight:
                    isSelected ? FontWeight.w500 : FontWeight.w400,
                    fontSize: isTab(context) ? 8.sp : 10.sp,
                    color: isSelected ? tWhite: Black1Colour,
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }

  Widget _buildFestivalCard(
      BuildContext context, Map<String, dynamic> fest, int index) {
    return InkWell(
      onTap: (){
        Estu.navigateTo(
          context,
          EventDetailPage(event: fest),
        );
      },
      child: Container(
        margin:  EdgeInsets.only(bottom: 1.h),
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
            // if (fest['image'] != null && fest['image'].toString().isNotEmpty)
              Stack(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
                    child: fest['image'].isNotEmpty
                        ? Image.network(
                      fest['image'],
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
                        final response = await UserAPI().PostEventsWishlist(context, fest['id']);

                        if (response != null && response['success'] == true) {
                          setState(() {
                            fest['is_fav'] = !(fest['is_fav'] ?? false);
                          });

                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(fest['is_fav']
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
                          (fest['is_fav'] ?? false)
                              ? Images.wishlistfilled
                              : Images.wishlistUnfilled,
                          width: 5.w,
                          color: (fest['is_fav'] ?? false) ? skite : tWhite,
                        ),
                      ),
                    ),
                  ),


                ],
              ),
            Padding(
              padding:EdgeInsets.all(12.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    fest['title'] ?? '',
                    style: GoogleFonts.mavenPro(
                      fontSize: isTab(context) ? 11.sp : 13.sp,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  SizedBox(height: 0.5.h),
                  Row(
                    children: [
                      Image.asset(Images.calender,
                          width: 3.w, height: 3.h),
                     SizedBox(width: 0.8.w),
                      Text(fest['dateTime'] ?? '',
                          style: GoogleFonts.mavenPro(
                              fontSize: isTab(context) ? 7.sp : 9.sp,
                              color: Black1Colour)),
                      SizedBox(width: 2.w),
                      Row(
                        children: [
                          Icon(Icons.access_time_outlined,
                              size: 11.sp, color: Colors.grey),
                          const SizedBox(width: 4),
      Text('Duration: ${fest['duration']}'.tr(),
                              style: GoogleFonts.mavenPro(
                                  fontSize: isTab(context) ? 7.sp : 9.sp,
                                  color: Black1Colour)),
                        ],
                      ),
                    ],
                  ),
                SizedBox(height: 0.5.h),
                  if ((fest['location'] ?? '').isNotEmpty)
                    Container(
                      width: double.infinity, // ensures Row has a width to work within
                      child: Row(
                        children: [
                          Image.asset(
                            Images.location2,
                          width: 3.w, height: 3.h,
                            color:Black1Colour ,
                          ),
                          SizedBox(width: 0.5.w),
                          Expanded(
                            child: Text(
                              fest['location'],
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
                          color: fest['mode'] == 'Online'
                              ? tBluelight.withOpacity(0.06)
                              : tOrange1.withOpacity(0.06),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          children: [
                            Image.asset(
                              fest['mode'] == 'Online'
                                  ? Images.blueglobe
                                  : Images.orangeglobe,
                              width: 3.w,
                              height: 3.h,
                            ),
                            SizedBox(width: 0.7.w),
                            Text(
                              fest['mode'],
                              style: TextStyle(
                                color: fest['mode'] == 'Online'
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
                          color: fest['type'] == 'Free'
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
                              color: fest['type'] == 'Free'
                                  ?Green
                                  : tBlack1,
                            ),
                        SizedBox(width: 1.w),
                            Text(
                              fest['type'] == 'Free'
                                  ? 'Free'.tr()
                                  : '₹${fest['price']}/person',
                              style: TextStyle(
                                color: fest['type'] == 'Free'
                                    ? Green
                                    : tBlack1,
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
                            EventDetailPage(event: fest),
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Color(0xFF1C80C6),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          padding: EdgeInsets.symmetric(
                              horizontal: 3.w),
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
                      )
                    ],
                  )
                ],
              ),
            )
          ],
        ),
      ),
    );
  }

  Widget _buildNoEventsText(String text) {
    return Padding(
      padding:  EdgeInsets.symmetric(vertical: 4.h),
      child: Center(
        child: Text(
          text,
          style: TextStyle(fontSize: 12.sp, color: tGrey300.shade600),
        ),
      ),
    );
  }
}
