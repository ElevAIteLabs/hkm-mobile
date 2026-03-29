import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hkmcommunity.app/globla_function/globalFunctions.dart';
import 'package:hkmcommunity.app/screens/Booking_details/Booking_confirmation.dart';
import 'package:sizer/sizer.dart';
import 'package:skeletonizer/skeletonizer.dart';

import '../../../api_service/user_api_service.dart';
import '../../../constants/constants.dart';
import '../../../constants/imageConstant.dart';
import '../../../globalwidget/global_text.dart';
import '../../responsive.dart';
import '../festival_card/booked_events_card.dart';
import '../upcomingEvents/upcoming_events.dart';

class BookedEventsPage extends StatefulWidget {
  @override
  _BookedEventsPageState createState() => _BookedEventsPageState();
}

class _BookedEventsPageState extends State<BookedEventsPage> {
  bool isLoading = true;
  List<Map<String, dynamic>> bookedEvents = [];

  @override
  void initState() {
    super.initState();
    fetchBookedEvents();
  }

  Future<void> fetchBookedEvents() async {
    try {
      final response = await UserAPI().BookedEventsApi(context);
      print('fetchBookedEvents Response: $response'); // Debug print
      if (!mounted) return;

      if (response != null && response['success'] == true) {
        final List<dynamic>? bookings = response['data']?['bookings'];
        if (bookings == null) {
          print('Error: response["data"]["bookings"] is null');
          setState(() {
            isLoading = false;
          });
          return;
        }

        setState(() {
          bookedEvents = bookings.map<Map<String, dynamic>>((booking) {
            final event = booking['event'];
            print('Processing booking: $booking'); // Debug print
            return {
              'image': event['image']?.toString() ?? '',
              'title': event['title']?.toString() ?? '',
              'dateTime': _formatDate(event['date']?.toString()),
              'duration': event['duration']?.toString() ?? '0',
              'location': event['location']?.toString() ?? '',
              'id': booking['booking_id']?.toString() ?? '0',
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
      print('Error in fetchBookedEvents: $e');
      setState(() {
        isLoading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to load booked events')),
      );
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
              'Booked_Events'.tr(),
              style: GoogleFonts.signika(
                fontSize: isTab(context) ? 14.sp : 16.sp,
                fontWeight: FontWeight.w500,
                color: tBlack1,
              ),
            ),
            TextWidget(
              text: "Your Booked Events".tr(),
              fontSize: isTab(context) ? 8.sp : 10.sp,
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
                    value: 'Upcoming Events',
                    child: Text('Upcoming_Events'.tr()),
                    onTap: () {
                      Estu.navigateTo(context, UpcomingEventsPage());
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
        padding: EdgeInsets.all(.0),
        child: Column(
          children: [
            SizedBox(height: 1.5.h),
            Expanded(
              child: isLoading
                  ? Skeletonizer(
                justifyMultiLineText: true,
                enabled: true,
                child: ListView.builder(
                  padding: EdgeInsets.only(left: 0.w, right: 0.w),
                  itemCount: 3,
                  itemBuilder: (context, index) {
                    return Padding(
                      padding: EdgeInsets.only(left: 0.w, right: 0.5.w, bottom: 1.h),
                      child: BookedEventShimmerCard(),
                    );
                  },
                ),
              )
                  : bookedEvents.isEmpty
                  ? _buildNoEventsText('No_bookedEvents_available'.tr())
                  : ListView.builder(
                padding: EdgeInsets.only(left: 0.w, right: 0.w),
                itemCount: bookedEvents.length,
                itemBuilder: (context, index) {
                  final event = bookedEvents[index];
                  return Padding(
                    padding: EdgeInsets.only(left: 1.w, right: 0.5.w, bottom: 1.h),
                    child: InkWell(
                      onTap: () {
                        Estu.navigateTo(
                          context,
                          BookingConfirmationScreen(bookingId: event['id'].toString()),
                        );
                      },
                      child: SizedBox(
                        width: isTab(context) ? 80.w : 85.w,
                        height: 45.h,
                        child: BookedEventsCard(
                          image: event['image'],
                          title: event['title'],
                          dateTime: event['dateTime'],
                          duration: event['duration'],
                          location: event['location'],
                          id: event['id'],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNoEventsText(String text) {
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
}