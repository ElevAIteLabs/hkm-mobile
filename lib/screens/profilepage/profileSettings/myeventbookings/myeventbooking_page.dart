import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:sizer/sizer.dart';
import 'package:skeletonizer/skeletonizer.dart';

import '../../../../api_service/user_api_service.dart';
import '../../../../constants/constants.dart';
import '../../../../constants/imageConstant.dart';
import '../../../homePage/festival_card/booked_events_card.dart';
import '../../../responsive.dart';

class MyeventbookingPage extends StatefulWidget {
  const MyeventbookingPage({super.key});

  @override
  State<MyeventbookingPage> createState() => _MyeventbookingPageState();
}

class _MyeventbookingPageState extends State<MyeventbookingPage> {
  bool isLoading = true;
  List<Map<String, dynamic>> bookedEvents = [];

  @override
  void initState() {
    super.initState();
    fetchBookedEvents();
  }

  Future<void> fetchBookedEvents() async {
    final response = await UserAPI().BookedEventsApi(context);
    if (!mounted) return; // Prevent calling setState after dispose

    if (response != null && response['success'] == true) {
      final List<dynamic> bookings = response['data']['bookings'];

      if (mounted) {
        setState(() {
      bookedEvents = bookings.map<Map<String, dynamic>>((booking) {
  final event = booking['event'];
  return {
    'image': event['image'] ?? '',
    'title': event['title'] ?? '',
    'dateTime': _formatDate(event['date']),
    'duration': event['duration'] ?? '',
    'location': event['location'] ?? '',
    'booking_id': booking['booking_id'] ?? '',   // <-- Use booking_id from your API response
  };
}).toList();

          isLoading = false;
        });
      }
    } else {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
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
          'My Booked Events'.tr(),
          style: GoogleFonts.signika(
            fontSize: isTab(context) ? 12.sp : 14.sp,
            fontWeight: FontWeight.w600,
            color: BlackColour,
          ),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: isLoading
                ? Skeletonizer(
                    justifyMultiLineText: true,
                    enabled: true,
                    child: ListView.builder(
                      scrollDirection: Axis.vertical,
                      itemCount: 3,
                      itemBuilder: (context, index) {
                        return Padding(
                          padding: EdgeInsets.only(left: 1.w, right: 0.7.w),
                          child: BookedEventShimmerCard(),
                        );
                      },
                    ),
                  )
                : bookedEvents.isEmpty
                    ? Center(
                        child: Text(
                          'No booked events available.',
                          style: TextStyle(
                            fontSize: 16,
                            color: Colors.grey[600],
                          ),
                        ),
                      )
                    : ListView.builder(
                        scrollDirection: Axis.vertical,
                        shrinkWrap: true,
                        physics: const BouncingScrollPhysics(),
                        itemCount: bookedEvents.length,
                        padding: EdgeInsets.only(left: 3.5.w, right: 3.5.w),
                        itemBuilder: (context, index) {
                          final fest = bookedEvents[index];
                          return SizedBox(
                            width: isTab(context) ? 80.w : 95.w,
                            child: BookedEventsCard(
                              image: fest['image'],
                              title: fest['title'],
                              dateTime: fest['dateTime'],
                              duration: fest['duration'],
                              location: fest['location'],
                             id: fest['booking_id'],

                            ),
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }
}
//m: The updated code should resolve the layout issue. If you encounter further issues, please provide more details (e.g., the `BookedEventsCard` or `BookedEventShimmerCard` implementation), and I can assist further. Let me know if you need additional help!
