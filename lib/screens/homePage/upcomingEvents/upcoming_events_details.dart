import 'dart:convert';
import 'dart:math';

import 'package:figma_squircle/figma_squircle.dart';
import 'package:flutter/material.dart';
import 'package:flutter_html/flutter_html.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hkmcommunity.app/api_service/user_api_service.dart';
import 'package:hkmcommunity.app/globla_function/globalFunctions.dart';
import 'package:hkmcommunity.app/screens/Booking_details/Booking_confirmation.dart';
import 'package:hkmcommunity.app/screens/Booking_details/booking_details.dart';
import 'package:sizer/sizer.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../constants/constants.dart';
import '../../../constants/imageConstant.dart';
import '../../../globalwidget/global_text.dart';
import '../../responsive.dart'; // ← if you use isTab() in TextWidget sizes

class EventDetailPage extends StatelessWidget {
  final Map<String, dynamic> event;
  const EventDetailPage({Key? key, required this.event}) : super(key: key);

  // ──────────────────────────── DATA HELPERS ────────────────────────────────
  String _formatDate(String date) {
    if (date.isEmpty) return '';
    final d = DateTime.tryParse(date);
    if (d == null) return '';
    return '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';
  }

  @override
  Widget build(BuildContext context) {
    // Raw fields
    
    final image = event['image'] ?? '';
    final title = event['title'] ?? '';
    final dateRaw = event['date'] ?? '';
    final time = event['dateTime'] ?? '';
    final duration = event['duration'] ?? '';
    final location = event['location'] ?? '';
    final host = event['hosted_by'] ?? '';
    final phone = event['phone_no'] ?? '';
    final email = event['email'] ?? '';
    final about = event['about'] ?? '';
    final isPaid = event['is_paid'] == true;
    final amount = event['amount'] ?? 0;
    final isOnline = event['event_type'] == 1;

    // UI helpers
    final priceLabel = isPaid ? '₹$amount' : 'Free';
    final typeLabel = isOnline ? 'Online' : 'Offline';
    final instructions = isOnline
        ? [
            'You’ll receive a live link after booking',
            'Join 5 minutes early with good internet.',
          ]
        : [
            'Please carry your ID and arrive 30 minutes before.',
          ];

    return Scaffold(
      backgroundColor: const Color(0xFFF7F8FC),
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
        title: Text(
          'Events Details',
          style: GoogleFonts.signika(
            fontSize: isTab(context) ? 16 : 18,
            fontWeight: FontWeight.w600,
            color: Color(0xFF202831),
          ),
        ),
        actions: [],
      ),

      // ----- BODY -----------------------------------------------------------
      body: SingleChildScrollView(
        child: Column(
          children: [
            Container(
              height: 33.h,
              child: Stack(
                children: [
                  ClipRRect(
                    child: image.isNotEmpty
                        ? Image.network(
                            image,
                            width: double.infinity,
                            height: 28.h,
                            fit: BoxFit.cover,
                            loadingBuilder: (context, child, loadingProgress) {
                              if (loadingProgress == null) return child;
                              return Container(
                                width: double.infinity,
                                height: 28.h,
                                color: tGrey300[300],
                                child: Center(
                                  child: CircularProgressIndicator(),
                                ),
                              );
                            },
                            errorBuilder: (context, error, stackTrace) {
                              return Container(
                                width: double.infinity,
                                height: 28.h,
                                color: tGrey300[300],
                                child: Center(
                                  child: Icon(Icons.broken_image,
                                      size: 45.sp, color: tGrey300),
                                ),
                              );
                            },
                          )
                        : Container(
                            width: double.infinity,
                            height: 28.h,
                            color: tGrey300[300],
                            child: Center(
                              child: Icon(Icons.image_not_supported,
                                  size: 45.sp, color: tGrey300),
                            ),
                          ),
                  ),

                  // Title card overlay
                  Positioned(
                    bottom: 0,
                    left: 16,
                    right: 16,
                    child: _TitleCard(
                      title: title,
                      isOnline: isOnline,
                      isPaid: isPaid,
                      typeLabel: typeLabel,
                      priceLabel: priceLabel,
                    ),
                  ),
                ],
              ),
            ),

            SizedBox(height: 2.h),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 4.w),
              child: _InfoBlock(
                children: [
                  _InfoRow(
                    iconPath: isOnline ? Images.globe : Images.location1,
                    // icon: isOnline ? Icons.map : Icons.location_on,
                    title: isOnline ? 'Platform' : 'Location',
                    value: isOnline
                        ? 'Zoom (Link will be sent on email/WhatsApp)'
                        : location,
                  ),
                  _InfoRow(
                    iconPath: 'assets/icons/Calendar-2.png',
                    title: 'Date & Time',
                    value: '${_formatDate(dateRaw)}',
                  ),
                  _InfoRow(
                    iconPath: 'assets/icons/clock.png',
                    title: 'Duration',
                    value: '$duration',
                  ),
                  _InfoRow(
                    iconPath: 'assets/icons/clock.png',
                    title: 'Time',
                    value: '${event['start_time'] ?? ''} - ${event['end_time'] ?? ''}',
                  ),


                 
                
                  Padding(
                    padding: EdgeInsets.only(  bottom: 2.h),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                       width: 28,
                              height: 28,
                          child: Padding(
                            padding: EdgeInsets.symmetric(vertical: 0.5.h),
                            child: Image.asset(
                              'assets/icons/clock.png',
                              width: 18,
                              height: 18,
                              fit: BoxFit.contain,
                            ),
                          ),
                        ),
                        SizedBox(width: 2.w),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              TextWidget(
                                text: 'hosted by',
                                fontSize: isTab(context) ? 10.sp : 12.sp,
                                fontWeight: FontWeight.w500,
                                color: LiteGrey,
                                fontFamily: AppFontFamily.mavenPro,
                              ),
                                 Text(
                                   () {
                                     try {
                                       final hostedByList = jsonDecode(event['hosted_by'] ?? '[]');
                                       if (hostedByList is List) {
                                         return hostedByList.map((host) => host['name']).join(', ');
                                       }
                                       return 'Hosted by not available';
                                     } catch (e) {
                                       return 'Hosted by not available';
                                     }
                                   }(),
                                   style: GoogleFonts.inter(
                                     fontSize: 14,
                                     fontWeight: FontWeight.w400,
                                     color: Colors.grey[700],
                                   ),
                                 )
                        
                            // Container(
                            //   height: 200.h,
                            //   child: ListView.builder(
                            //     shrinkWrap: true,
                            //     padding: EdgeInsets.zero,
                                
                            //     physics: NeverScrollableScrollPhysics(),
                            //     itemBuilder: (context, index) {
                            //       return TextWidget(
                            //       text: '${event['hosted_by'] ?? ''}',
                            //       fontSize: isTab(context) ? 10.sp : 12.sp,
                            //       fontWeight: FontWeight.w400,
                            //       color: LiteGrey,
                            //       fontFamily: AppFontFamily.mavenPro,
                            //     );
                            //   }),
                            // )
                            ],
                          ),
                        ),
                      ]),
                  ),
                ],
              ),
            ),
   
            !isOnline
                ? Container(
                    margin:
                        EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.5.h),
                    padding:
                        EdgeInsets.symmetric(horizontal: 2.w, vertical: 1.h),
                    decoration: ShapeDecoration(
                      color: tWhite,
                      shadows: [
                        BoxShadow(
                          color: appDropShadowColor,
                          blurRadius: 6,
                          offset: Offset(0, 3),
                        ),
                      ],
                      shape: SmoothRectangleBorder(
                        borderRadius: SmoothBorderRadius(
                          cornerRadius: isTab(context) ? 10 : 20,
                          cornerSmoothing: 1.0,
                        ),
                      ),
                    ),
                    child: !isOnline
                        ? _InfoRow(
                            iconPath: Images.location1,
                            title: location,
                            value: '',
                            trailing: InkWell(
                              onTap: () {
                                // Open Google Maps or any map app
                                final url =
                                    'https://www.google.com/maps/search/?api=1&query=$location';
                                launchUrl(Uri.parse(url));
                              },
                              child: Container(
                                padding: EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(10),
                                  color: Colors.purple.withOpacity(0.04),
                                ),
                                child: const Icon(Icons.send,
                                    size: 16, color: Colors.purple),
                              ),
                            ),
                          )
                        : SizedBox.shrink(),
                  )
                : SizedBox.shrink(),

            // ── ABOUT THE FESTIVAL ─────────────────────────────────────
            about.isNotEmpty
                ? Padding(
                    padding:
                        EdgeInsets.symmetric(horizontal: 16, vertical: 2.h),
                    child: _InfoBlock(
                      title: '',
                      children: [
                        about.isNotEmpty
                            ? Html(
                                data: about,
                                style: {
                                  "body": Style(
                                    fontFamily:
                                        GoogleFonts.mavenPro().fontFamily,
                                    fontSize: FontSize(11.5.sp),
                                    color: Color.fromARGB(255, 161, 180, 200),
                                    lineHeight: LineHeight(1.4),
                                  ),
                                },
                              )
                            : SizedBox.shrink(),
                      ],
                    ),
                  )
                : SizedBox.shrink(),
            SizedBox(height: 1.h),
            // ── CONTACT SUPPORT ────────────────────────────────────────
            Padding(
                padding: EdgeInsets.symmetric(horizontal: 16),
                child: Container(
                  padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
                  decoration: ShapeDecoration(
                    color: tWhite,
                    shadows: [
                      BoxShadow(
                        color:
                            const Color(0x0A000000), // equivalent to #0000000A
                        offset: const Offset(0, 4), // x: 0, y: 4
                        blurRadius: 10,
                        spreadRadius: 0,
                      )
                    ],
                    shape: SmoothRectangleBorder(
                      borderRadius: SmoothBorderRadius(
                        cornerRadius: isTab(context) ? 10 : 20,
                        cornerSmoothing: 1.0,
                      ),
                    ),
                  ),
                  // decoration: BoxDecoration(
                  //   color: Colors.white,
                  //   borderRadius: BorderRadius.circular(20),
                  //   boxShadow: [
                  //     BoxShadow(
                  //       color: Colors.black.withOpacity(0.1),
                  //       blurRadius: 4,
                  //       offset: Offset(0, 2), // changes position of shadow
                  //     ),
                  //   ],
                  // ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      TextWidget(
                        text: 'Contact Support',
                        fontSize: 13.sp,
                        fontWeight: FontWeight.w600,
                        color: tBlack,
                        fontFamily: AppFontFamily.mavenPro,
                      ),
                      SizedBox(height: 1.h),
                      if (phone.isNotEmpty)
                        _IconTextRow(icon: Icons.call_outlined, text: phone),
                      if (email.isNotEmpty)
                        _IconTextRow(icon: Icons.email_outlined, text: email),
                    ],
                  ),
                )),
            SizedBox(height: 1.h),

            // ── HOW TO JOIN / IMPORTANT ───────────────────────────────
            if (isOnline)
              _Ribbon(
                background: Color(0xFF1C80C6).withOpacity(0.06),
                title: 'How to Join',
                message: instructions[0],
              ),
            _Ribbon(
              background: isOnline
                  ? Color(0xFFFFECE3).withOpacity(0.5)
                  : const Color(0xFFE9F8EE),
              title: isOnline ? instructions[1] : 'Important Instructions',
              message: isOnline ? null : instructions[0],
              imagePath:
                  isOnline ? Images.informationOrange : Images.informationBlue,
            ),
            SizedBox(height: 12.h), // leave room above bottom bar
          ],
        ),
      ),

      // ----- BOTTOM NAV BAR --------------------------------------------------
      bottomNavigationBar: _BottomBar(
          isPaid: isPaid,
          priceLabel: priceLabel,
          onBookNow: () async {
            // Use appropriate API based on event type
            final response = event['is_paid'] == true
                ? await UserAPI()
                    .bookPaidEventApi(context, event['id'].toString())
                : await UserAPI()
                    .bookFreeEventApi(context, event['id'].toString());

            if (response == null) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                      'No response received. Please check your connection.'),
                  backgroundColor: Colors.red,
                  duration: Duration(seconds: 4),
                ),
              );
              return;
            }

            if (response['success'] == true) {
              final data = response['data'];

              if (data != null && data['id'] != null) {
                print("Booking Data: $data");

                // Navigate based on event type
                if (isPaid) {
                  print("Navigating to BookingDetailsScreen isPaid");
                  Estu.navigateTo(
                    context,
                    BookingDetailsScreen(bookingId: data['id'].toString()),
                  );
                } else {
                       print("Navigating to BookingDetailsScreen free");
                  Estu.navigateTo(
                    context,
                    BookingConfirmationScreen(bookingId: data['id'].toString()),
                  );
                }

                // Show success message based on event type
                final eventType = event['is_paid'] == true ? 'paid' : 'free';
                // ScaffoldMessenger.of(context).showSnackBar(
                //   SnackBar(
                //     content: Text(
                //         '${eventType.toUpperCase()} booking for ${event['title']} confirmed!'),
                //     backgroundColor: Colors.green,
                //     duration: Duration(seconds: 3),
                //   ),
                // );
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                        'Booking data is incomplete. Please contact support.'),
                    backgroundColor: Colors.red,
                    duration: Duration(seconds: 4),
                  ),
                );
              }
            } else {
              // Handle API error response
              final errorMessage = response['message'] ??
                  response['error'] ??
                  'Booking failed. Please try again.';
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(errorMessage),
                  backgroundColor: Colors.red,
                  duration: Duration(seconds: 4),
                ),
              );
            }
          }),
    );
  }
}

// ══════════════════════════════ RE‑USED SUB‑WIDGETS ═══════════════════════════

// — Title card + chips
class _TitleCard extends StatelessWidget {
  const _TitleCard({
    required this.title,
    required this.typeLabel,
    required this.priceLabel,
    required this.isPaid,
    required this.isOnline,
  });

  final String title, typeLabel, priceLabel;
  final bool isPaid, isOnline;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: ShapeDecoration(
        color: tWhite,
        shadows: [
          BoxShadow(
            color: const Color(0x0A000000), // equivalent to #0000000A
            offset: const Offset(0, 4), // x: 0, y: 4
            blurRadius: 10,
            spreadRadius: 0,
          ),
        ],
        shape: SmoothRectangleBorder(
          borderRadius: SmoothBorderRadius(
            cornerRadius: isTab(context) ? 10 : 20,
            cornerSmoothing: 1.0,
          ),
        ),
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.5.h),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextWidget(
              text: title,
              fontSize: isTab(context) ? 12.sp : 14.sp,
              fontWeight: FontWeight.w600,
              maxLines: 2,
              fontFamily: AppFontFamily.mavenPro,
              overflow: TextOverflow.ellipsis,
            ),
            SizedBox(height: 1.h),
            Row(
              children: [
                _Chip(
                  label: typeLabel,
                  icon: isOnline ? Images.blueglobe : Images.orangeglobe,
                  color: isOnline
                      ? const Color(0xFFE8F1FF)
                      : const Color(0xFFFFF5EE),
                  textColor: isOnline
                      ? const Color(0xFF2D7BFF)
                      : const Color(0xFFFE865E),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: isPaid
                        ? Color(0xFF202831).withOpacity(0.06)
                        : Color(0xFF0CC90C).withOpacity(0.05),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    children: [
                      Image.asset(
                        'assets/icons/ticket.png',
                        width: 14,
                        height: 14,
                        color: isPaid ? Color(0xFF202831) : Color(0xFF0CC90C),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        isPaid ? priceLabel : 'Free',
                        style: TextStyle(
                          color: isPaid ? Color(0xFF202831) : Color(0xFF0CC90C),
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                )
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// — Generic coloured chip
class _Chip extends StatelessWidget {
  const _Chip({
    required this.label,
    required this.icon,
    required this.color,
    required this.textColor,
  });

  final String label;
  final dynamic icon; // IconData or asset path
  final Color color, textColor;

  @override
  Widget build(BuildContext context) {
    final Widget iconWidget = icon is String
        ? Image.asset(icon as String, width: 14, height: 14)
        : Icon(icon as IconData, size: 14, color: textColor);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: ShapeDecoration(
        color: color,
        // shadows: [tButtonBoxShadow],
        shape: SmoothRectangleBorder(
          borderRadius: SmoothBorderRadius(
            cornerRadius: isTab(context) ? 10 : 20,
            cornerSmoothing: 1.0,
          ),
        ),
      ),
      // decoration: BoxDecoration(
      //   borderRadius: BorderRadius.circular(30),
      //   color: color,
      // ),
      child: Row(
        children: [
          iconWidget,
          const SizedBox(width: 4),
          TextWidget(
            text: label,
            fontSize: 10.sp,
            fontWeight: FontWeight.w600,
            color: textColor,
          ),
        

        ],
      ),
    );
  }
}

// — Rounded info container
class _InfoBlock extends StatelessWidget {
  const _InfoBlock({this.title, required this.children});
  final String? title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: ShapeDecoration(
        color: tWhite,
        shadows: [
          BoxShadow(
            color: const Color(0x0A000000), // equivalent to #0000000A
            offset: const Offset(0, 4), // x: 0, y: 4
            blurRadius: 10,
            spreadRadius: 0,
          )
        ],
        shape: SmoothRectangleBorder(
          borderRadius: SmoothBorderRadius(
            cornerRadius: isTab(context) ? 10 : 20,
            cornerSmoothing: 1.0,
          ),
        ),
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: 2.w,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // if (title != null) ...[
            //   // TextWidget(
            //   //   text: title!,
            //   //   fontSize: 13.sp,
            //   //   fontWeight: FontWeight.w500,
            //   //   color:  Color(0xFF0C0212),
            //   //   fontFamily: AppFontFamily.mavenPro,
            //   //
            //   // ),
            //   SizedBox(height: 1.h),
            // ],
            ...children,
          ],
        ),
      ),
    );
  }
}

// — One line inside _InfoBlock
class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.iconPath,
    required this.title,
    required this.value,
    this.trailing,
  });

  final String iconPath;
  final String title, value;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: 1.5.h, top: 11),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
         Container(
                            width: 28,
                              height: 28,
                          child: Padding(
              padding: EdgeInsets.symmetric(vertical: 0.5.h),
              child: Image.asset(
                iconPath,
                width: 18,
                height: 18,
                fit: BoxFit.contain,
              ),
            ),
          ),
          SizedBox(width: 2.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextWidget(
                  text: title,
                  fontSize: isTab(context) ? 10.sp : 12.sp,
                  fontWeight: FontWeight.w500,
                  color: LiteGrey,
                  fontFamily: AppFontFamily.mavenPro,
                ),
                TextWidget(
                  text: value,
                  fontSize: 11.5.sp,
                  fontWeight: FontWeight.w600,
                  color: tBlack,
                  fontFamily: AppFontFamily.mavenPro,
                ),
              ],
            ),
          ),
          if (trailing != null) trailing!,
        ],
      ),
    );
  }
}

// — icon + text row (used in Contact Support)
class _IconTextRow extends StatelessWidget {
  const _IconTextRow({required this.icon, required this.text});
  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: 0.5.h),
      child: Row(
        children: [
          Icon(icon, size: 18),
          SizedBox(width: 2.w),
          TextWidget(text: text, fontSize: 11.sp),
        ],
      ),
    );
  }
}

// — Coloured ribbon section
class _Ribbon extends StatelessWidget {
  const _Ribbon({
    required this.background,
    required this.title,
    this.imagePath,
    this.message,
    this.iconColor,
  });

  final Color background;
  final String title;
  final String? imagePath;
  final String? message;
  final Color? iconColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
      decoration: ShapeDecoration(
        color: background,
        // shadows: [tButtonBoxShadow],
        shape: SmoothRectangleBorder(
          borderRadius: SmoothBorderRadius(
            cornerRadius: isTab(context) ? 10 : 20,
            cornerSmoothing: 1.0,
          ),
        ),
      ),
      // decoration: BoxDecoration(
      //   borderRadius: BorderRadius.circular(20),
      //   color: background,
      // ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (imagePath != null)
            Padding(
              padding: EdgeInsets.only(right: 3.w),
              child: Image.asset(
                imagePath!,
                width: 20,
                height: 20,
                fit: BoxFit.contain,
              ),
            ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextWidget(
                  text: title,
                  fontSize: 11.sp,
                  fontWeight: FontWeight.w600,
                  height: 1.3,
                ),
                if (message != null)
                  TextWidget(
                    text: message!,
                    fontSize: 10.sp,
                    height: 1.3,
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// — Bottom booking / price bar
class _BottomBar extends StatelessWidget {
  const _BottomBar({
    required this.isPaid,
    required this.priceLabel,
    required this.onBookNow,
  });
  final bool isPaid;
  final String priceLabel;
  final VoidCallback onBookNow;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 16.0, vertical: 2.h),
        child: Row(
          children: [
            Container(
              padding: EdgeInsets.symmetric(horizontal: 20, vertical: 1.8.h),
              decoration: ShapeDecoration(
                color: isPaid
                    ? Color(0xFF202831).withOpacity(0.06)
                    : Color(0xFF0CC90C).withOpacity(0.05),
                shape: SmoothRectangleBorder(
                  borderRadius: SmoothBorderRadius(
                    cornerRadius: isTab(context) ? 10 : 15,
                    cornerSmoothing: 1.0,
                  ),
                ),
              ),
              child: Row(
                children: [
                  Image.asset(
                    'assets/icons/ticket.png',
                    width: 14,
                    height: 14,
                    color: isPaid ? Color(0xFF202831) : Color(0xFF0CC90C),
                  ),
                  const SizedBox(width: 4),
                  Text(
                    isPaid ? priceLabel : 'Free',
                    style: TextStyle(
                      color: isPaid ? Color(0xFF202831) : Color(0xFF0CC90C),
                      fontSize: 10.sp,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: SizedBox(
                height: 50,
                child: ElevatedButton(
                  onPressed: onBookNow,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: tPrimaryColor,
                    shape: SmoothRectangleBorder(
                      borderRadius: SmoothBorderRadius(
                        cornerRadius: isTab(context) ? 10 : 15,
                        cornerSmoothing: 1.0,
                      ),
                    ),
                  ),
                  child: TextWidget(
                    text: 'Book Now',
                    fontSize: 11.5.sp,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
