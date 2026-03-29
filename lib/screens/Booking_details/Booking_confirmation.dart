import 'dart:ui';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hkmcommunity.app/api_service/user_api_service.dart';
import 'package:hkmcommunity.app/bottom_navigation_bar/bottom_navigation_bar.dart';
import 'package:hkmcommunity.app/constants/constants.dart';
import 'package:hkmcommunity.app/screens/Booking_details/my_booking_screen.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../globla_function/globalFunctions.dart';

class BookingConfirmationScreen extends StatefulWidget {
  const BookingConfirmationScreen({
    Key? key,
    required this.bookingId,
  }) : super(key: key);

  final String bookingId;

  @override
  State<BookingConfirmationScreen> createState() =>
      _BookingConfirmationScreenState();
}

class _BookingConfirmationScreenState extends State<BookingConfirmationScreen> {
  bool isLoading = false;
  Map<String, dynamic> bookingData = {};

  @override
  void initState() {
    super.initState();
    getTicketDetailsApi();
  }

  Future<void> getTicketDetailsApi() async {
    try {
      setState(() {
        isLoading = true;
      });

      final response =
          await UserAPI().getTicketDetailsApi(context, widget.bookingId);

      if (response != null && response['success'] == true) {
        final Map<String, dynamic> data = response['data'] ?? {};
        setState(() {
          bookingData = data; // Store the whole `data` object
          isLoading = false;
        });
      } else {
        setState(() {
          isLoading = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
                response?['message'] ?? 'Failed_to_fetch_booking_details'.tr()),
          ),
        );
      }
    } catch (e) {
      print('Error fetching booking details: $e');
      setState(() {
        isLoading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("error_loading_booking".tr())),
      );
    }
  }

  // Helper methods to safely get data with null checks
  String getEventTitle() {
    return bookingData['event_details']?['title'] ??
        'Event_Details_Not_Available'.tr();
  }

  String getBookingRef() {
    final id = bookingData['booking_details']?['booking_id']?.toString() ?? '';
    return id.isNotEmpty ? '#HKM$id' : '#N/A';
  }

  String getTotalPrice() {
    final price = bookingData['booking_details']?['pricing']?['total_price'];
    return price != null ? '₹$price' : '₹0';
  }

  String getTotalAttendees() {
    final attendees = bookingData['booking_details']?['total_attendees'] ?? 0;
    return '$attendees attendee${attendees != 1 ? 's' : ''}';
  }

  List<Map<String, dynamic>> getAttendeesList() {
    final attendees = bookingData['attendees'];
    if (attendees != null && attendees is List) {
      return List<Map<String, dynamic>>.from(attendees);
    }
    return [];
  }

  String getBookingUserName() {
    return bookingData['booking_user']?['name'] ?? 'N/A';
  }

  String getBookingUserPhone() {
    final phone = bookingData['booking_user']?['phone'];
    if (phone != null &&
        phone.toString().isNotEmpty &&
        phone.toString() != 'n') {
      return phone.toString();
    }
    return 'Phone not available';
  }

  String getPaymentId() {
    final id = bookingData['booking_details']?['booking_id']?.toString() ?? '';
    return id.isNotEmpty
        ? 'HKM#${id}${DateTime.now().millisecondsSinceEpoch.toString().substring(8)}'
        : 'N/A';
  }

  String getEventType() {
    final eventType = bookingData['event_details']?['event_type'];
    final isPaid = bookingData['event_details']?['is_paid'] == true;

    String typeText = eventType == 2 ? 'Offline' : 'Online';
    String paidText = isPaid ? 'Paid' : 'Free';

    return '$typeText  •  $paidText  •  ${getTotalAttendees()}';
  }

  String getLocation() {
    return bookingData['event_details']?['location'] ??
        'Location not available';
  }

  String getFormattedDate() {
    final eventDate = bookingData['event_details']?['date'];
    if (eventDate != null) {
      try {
        final date = DateTime.parse(eventDate);
        final months = [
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
        return '${date.day}${_getDateSuffix(date.day)} ${months[date.month - 1]}, ${date.year}';
      } catch (e) {
        return 'Date not available';
      }
    }
    return 'Date not available';
  }

  String _getDateSuffix(int day) {
    if (day >= 11 && day <= 13) {
      return 'th';
    }
    switch (day % 10) {
      case 1:
        return 'st';
      case 2:
        return 'nd';
      case 3:
        return 'rd';
      default:
        return 'th';
    }
  }

  @override
  Widget build(BuildContext context) {
    return  WillPopScope(
      onWillPop: () async {
        Estu.forceNavigateTo(context, BottomNavigation(selectedIndex: 0));
        return false;
      },
      child: Scaffold(
        backgroundColor: const Color(0xFFF9FAFF),
        body: Container(
          decoration: BoxDecoration(gradient: kBookingBackgroundGradient),
          child: SafeArea(
            child: isLoading
                ? const Center(
                    child: CircularProgressIndicator(),
                  )
                : SingleChildScrollView(
                    padding: const EdgeInsets.only(bottom: 24),
                    child: Column(
                      children: [
                        const SizedBox(height: 24),
                        Image.asset("assets/icons/success.png", scale: 3.5),
                        const SizedBox(height: 16),
                        Text("Booking Confirmed!",
                            style: GoogleFonts.signika(
                                fontSize: 24,
                                fontWeight: FontWeight.w400,
                                color: Colors.black87)),
                        const SizedBox(height: 4),
                        Text("Hare Krishna!",
                            style: GoogleFonts.mavenPro(
                                fontSize: 16, color: Colors.black54)),
                        const SizedBox(height: 24),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          child: Container(
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: CustomPaint(
                              painter: DashedRectPainter(
                                color: Colors.orange,
                                strokeWidth: 1.5,
                                gap: 6,
                              ),
                              child: Container(
                                padding: const EdgeInsets.all(16),
                                child: Column(
                                  children: [
                                    // Booking Ref Section
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 12, vertical: 10),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFF3F5FB),
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          Text("Booking Ref:",
                                              style: GoogleFonts.mavenPro(
                                                  fontSize: 13,
                                                  color: Colors.black45)),
                                          Text(getBookingRef(),
                                              style: GoogleFonts.mavenPro(
                                                  fontWeight: FontWeight.w600)),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(height: 16),
      
                                    // Event + Venue + Attendees Container
                                    Container(
                                      padding: const EdgeInsets.all(12),
                                      decoration: BoxDecoration(
                                        color: Colors.white,
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          // Event Title
                                          Text(getEventTitle(),
                                              style: GoogleFonts.mavenPro(
                                                  fontSize: 15,
                                                  fontWeight: FontWeight.w700,
                                                  color: Colors.black87)),
                                          const SizedBox(height: 8),
      
                                          // Date and Location Row
                                          Row(
                                            children: [
                                              const Icon(Icons.calendar_today,
                                                  size: 16,
                                                  color: Colors.black45),
                                              const SizedBox(width: 8),
                                              Expanded(
                                                child: Text(getFormattedDate(),
                                                    style: GoogleFonts.mavenPro(
                                                        fontSize: 14,
                                                        color: Colors.black54,
                                                        fontWeight:
                                                            FontWeight.w500)),
                                              ),
                                            ],
                                          ),
                                          // const SizedBox(height: 6),
                                          // Row(
                                          //   children: [
                                          //     // const Icon(Icons.location_on_outlined, size: 16, color: Colors.black45),
                                          //     // const SizedBox(width: 8),
                                          //     // Expanded(
                                          //     //   child: Text("ISKCON Temple, Hyderabad", // Default location
                                          //     //       style: GoogleFonts.mavenPro(fontSize: 14, color: Colors.black54, fontWeight: FontWeight.w500)),
                                          //     // ),
                                          //   ],
                                          // ),
                                          const SizedBox(height: 6),
                                          Text(getEventType(),
                                              style: GoogleFonts.mavenPro(
                                                  fontSize: 13,
                                                  color: Colors.blue.shade700)),
                                          const SizedBox(height: 16),
      
                                          // Venue Section
                                          Row(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              const Icon(
                                                  Icons.location_on_rounded,
                                                  color: Colors.purple),
                                              const SizedBox(width: 8),
                                              Expanded(
                                                child: Column(
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.start,
                                                  children: [
                                                    Text(getLocation(),
                                                        overflow:
                                                            TextOverflow.ellipsis,
                                                        maxLines: 2,
                                                        style:
                                                            GoogleFonts.mavenPro(
                                                                fontSize: 14,
                                                                color: Colors
                                                                    .black54,
                                                                fontWeight:
                                                                    FontWeight
                                                                        .w500)),
                                                    // Text("Kondapur, Hyderabad, Telangana\n500081",
                                                    //     style: GoogleFonts.mavenPro(fontSize: 12, color: Colors.black54)),
                                                  ],
                                                ),
                                              ),
      
      
      
                                InkWell(
                                onTap: () async {
                          final locationQuery = Uri.encodeComponent(getLocation());
                          final url = Uri.parse(
                          'https://www.google.com/maps/search/?api=1&query=$locationQuery',
                          );
      
                          if (await canLaunchUrl(url)) {
                          await launchUrl(url, mode: LaunchMode.externalApplication);
                          } else {
                          print("Could not launch Google Maps");
                          }
                          },
                            child: Container(
                              height: 36,
                              width: 36,
                              decoration: BoxDecoration(
                                color: const Color(0xFFF3EFFF),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Icon(Icons.send_rounded, color: Colors.purple),
                            ),
                          )
                                            ],
                                          ),
                                          const SizedBox(height: 16),
      
                                          // Attendees Section
                                          Builder(
                                            builder: (context) {
                                              final attendeesList =
                                                  getAttendeesList();
                                              final bookingUserName =
                                                  getBookingUserName();
                                              final bookingUserPhone =
                                                  getBookingUserPhone();
      
                                              return Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  Text("Attendees",
                                                      style: GoogleFonts.mavenPro(
                                                          fontWeight:
                                                              FontWeight.bold)),
                                                  const SizedBox(height: 8),
      
                                                  // Show booking user first if available
                                                  //if (bookingUserName != 'N/A')
                                                  // Padding(
                                                  //   padding: const EdgeInsets.only(bottom: 4),
                                                  //   child: Row(
                                                  //     mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                                  //     children: [
                                                  //       Expanded(
                                                  //         child: Text(
                                                  //           bookingUserName,
                                                  //           style: GoogleFonts.mavenPro(fontSize: 13, fontWeight: FontWeight.w600),
                                                  //         ),
                                                  //       ),
                                                  //       Text(
                                                  //         formatPhoneNumber(bookingUserPhone),
                                                  //         style: GoogleFonts.mavenPro(fontSize: 13, color: Colors.grey[600]),
                                                  //       ),
                                                  //     ],
                                                  //   ),
                                                  // ),
      
                                                  // Show attendees from the list
                                                  if (attendeesList.isNotEmpty)
                                                    ...attendeesList
                                                        .map((attendee) {
                                                      final name =
                                                          attendee['name']
                                                                  ?.toString() ??
                                                              'Attendee';
                                                      final phone = attendee[
                                                                  'contact_number']
                                                              ?.toString() ??
                                                          '';
                                                      final ticketNumber =
                                                          attendee['ticket_number']
                                                                  ?.toString() ??
                                                              '';
      
                                                      return Padding(
                                                        padding:
                                                            const EdgeInsets.only(
                                                                bottom: 4),
                                                        child: Column(
                                                          crossAxisAlignment:
                                                              CrossAxisAlignment
                                                                  .start,
                                                          children: [
                                                            Row(
                                                              mainAxisAlignment:
                                                                  MainAxisAlignment
                                                                      .spaceBetween,
                                                              children: [
                                                                Expanded(
                                                                  child: Text(
                                                                    name,
                                                                    style: GoogleFonts
                                                                        .mavenPro(
                                                                            fontSize:
                                                                                13),
                                                                  ),
                                                                ),
                                                                Text(
                                                                  phone ?? "",
                                                                  style: GoogleFonts.mavenPro(
                                                                      fontSize:
                                                                          13,
                                                                      color: Colors
                                                                              .grey[
                                                                          600]),
                                                                ),
                                                              ],
                                                            ),
                                                            if (ticketNumber
                                                                .isNotEmpty)
                                                              Padding(
                                                                padding:
                                                                    const EdgeInsets
                                                                        .only(
                                                                        top: 2),
                                                                child: Text(
                                                                  'Ticket: $ticketNumber',
                                                                  style: GoogleFonts
                                                                      .mavenPro(
                                                                    fontSize: 11,
                                                                    color: Colors
                                                                            .blue[
                                                                        600],
                                                                    fontStyle:
                                                                        FontStyle
                                                                            .italic,
                                                                  ),
                                                                ),
                                                              ),
                                                          ],
                                                        ),
                                                      );
                                                    }).toList(),
      
                                                  // Fallback if no attendee data is available
                                                  if (attendeesList.isEmpty &&
                                                      bookingUserName == 'N/A')
                                                    for (int i = 0;
                                                        i <
                                                            (bookingData[
                                                                    'total_attendee'] ??
                                                                0);
                                                        i++)
                                                      Padding(
                                                        padding:
                                                            const EdgeInsets.only(
                                                                bottom: 4),
                                                        child: Row(
                                                          mainAxisAlignment:
                                                              MainAxisAlignment
                                                                  .spaceBetween,
                                                          children: [
                                                            Text(
                                                                "Attendee ${i + 1}",
                                                                style: GoogleFonts
                                                                    .mavenPro(
                                                                        fontSize:
                                                                            13)),
                                                            Text("900XX XXXXX",
                                                                style: GoogleFonts
                                                                    .mavenPro(
                                                                        fontSize:
                                                                            13,
                                                                        color: Colors
                                                                                .grey[
                                                                            600])),
                                                          ],
                                                        ),
                                                      ),
                                                ],
                                              );
                                            },
                                          ),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(height: 16),
      
                                    // Payment Info Container
                                    Container(
                                      width: double.infinity,
                                      padding: const EdgeInsets.all(12),
                                      decoration: BoxDecoration(
                                        color: Colors.white,
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text("Payment ID",
                                              style: GoogleFonts.mavenPro(
                                                  fontSize: 13,
                                                  color: Colors.black54)),
                                          Text(getPaymentId(),
                                              style: GoogleFonts.mavenPro(
                                                  fontSize: 14,
                                                  fontWeight: FontWeight.w600)),
                                          const SizedBox(height: 8),
                                          Text("Amount Paid",
                                              style: GoogleFonts.mavenPro(
                                                  fontSize: 13,
                                                  color: Colors.black54)),
                                          Text(getTotalPrice(),
                                              style: GoogleFonts.mavenPro(
                                                  fontSize: 14,
                                                  fontWeight: FontWeight.w600)),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(height: 16),
      
                                    // Note Section
                                    Align(
                                      alignment: Alignment.centerLeft,
                                      child: Text(
                                        "This is an electronic ticket. Please arrive 15 minutes before the event starts.",
                                        style: GoogleFonts.mavenPro(
                                            fontSize: 14,
                                            color: Colors.black,
                                            fontWeight: FontWeight.w500),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 24),
      
                        // Share and Download Buttons
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          child: Row(
                            children: [
                              Expanded(
                                child: InkWell(
                                  onTap: () {
                                    // Add share functionality
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                          content: Text(
                                              'Share functionality coming soon')),
                                    );
                                  },
                                  child: Container(
                                    height: 46,
                                    decoration: BoxDecoration(
                                      color: Colors.grey.shade300,
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Row(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        const Icon(Icons.share, size: 18),
                                        const SizedBox(width: 8),
                                        Text("Share Ticket",
                                            style: GoogleFonts.mavenPro(
                                                fontWeight: FontWeight.w600,
                                                fontSize: 14)),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: InkWell(
                                  onTap: () {
                                    // Add download functionality
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                          content: Text(
                                              'Download functionality coming soon')),
                                    );
                                  },
                                  child: Container(
                                    height: 46,
                                    decoration: BoxDecoration(
                                      color: const Color(0xFF7D8A98),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Row(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        const Icon(Icons.download,
                                            color: Colors.white, size: 18),
                                        const SizedBox(width: 8),
                                        Text("Download",
                                            style: GoogleFonts.mavenPro(
                                                fontWeight: FontWeight.w600,
                                                fontSize: 14,
                                                color: Colors.white)),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),
      
                        // Go Home Button
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          child: InkWell(
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => BottomNavigation(
                                    selectedIndex: 0,
                                  ),
                                ),
                              );
                              // Navigator.push(
                              //   context,
                              //   MaterialPageRoute(
                              //     builder: (context) => MyBookingsScreen(),
                              //   ),
                              // );
                            },
                            child: Container(
                              height: 46,
                              width: 180,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(12),
                                color: Colors.grey.shade300,
                              ),
                              child: Center(
                                child: Text("Go Home",
                                    style: GoogleFonts.mavenPro(
                                        fontWeight: FontWeight.w600,
                                        fontSize: 14)),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
          ),
        ),
      ),
    );
  }
}

// Dashed Border Painter with Curve Support
class DashedRectPainter extends CustomPainter {
  final double gap;
  final Paint _paint;

  DashedRectPainter({
    required Color color,
    required double strokeWidth,
    required this.gap,
  }) : _paint = Paint()
          ..color = color
          ..strokeWidth = strokeWidth
          ..style = PaintingStyle.stroke;

  @override
  void paint(Canvas canvas, Size size) {
    final double dashWidth = 4;
    final double borderRadius = 12.0;

    // Create rounded rectangle path
    final RRect rrect = RRect.fromRectAndRadius(
      Rect.fromLTWH(0, 0, size.width, size.height),
      Radius.circular(borderRadius),
    );

    final Path borderPath = Path()..addRRect(rrect);
    _drawDashedPath(canvas, borderPath, dashWidth);
  }

  void _drawDashedPath(Canvas canvas, Path path, double dashWidth) {
    final PathMetrics pathMetrics = path.computeMetrics();
    final Path dashedPath = Path();

    for (PathMetric pathMetric in pathMetrics) {
      double distance = 0.0;

      while (distance < pathMetric.length) {
        final double nextDistance = distance + dashWidth;

        if (nextDistance > pathMetric.length) {
          if (pathMetric.length - distance > 1) {
            final Path segment =
                pathMetric.extractPath(distance, pathMetric.length);
            dashedPath.addPath(segment, Offset.zero);
          }
          break;
        }

        final Path segment = pathMetric.extractPath(distance, nextDistance);
        dashedPath.addPath(segment, Offset.zero);

        distance = nextDistance + gap;
      }
    }

    canvas.drawPath(dashedPath, _paint);
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => false;
}