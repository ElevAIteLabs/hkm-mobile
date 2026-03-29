import 'package:easy_localization/easy_localization.dart';
import 'package:figma_squircle/figma_squircle.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hkmcommunity.app/api_service/user_api_service.dart';
import 'package:hkmcommunity.app/constants/constants.dart';
import 'package:hkmcommunity.app/globla_function/globalFunctions.dart';
import 'package:hkmcommunity.app/screens/Booking_details/Booking_confirmation.dart';
import 'package:hkmcommunity.app/screens/Booking_details/select_attendance_screen.dart';
import 'package:hkmcommunity.app/screens/responsive.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:razorpay_flutter/razorpay_flutter.dart';

class BookingDetailsScreen extends StatefulWidget {
  final String bookingId;
  const BookingDetailsScreen({
    Key? key,
    required this.bookingId,
  }) : super(key: key);

  @override
  State<BookingDetailsScreen> createState() => _BookingDetailsScreenState();
}

class _BookingDetailsScreenState extends State<BookingDetailsScreen> {
  bool isLoading = true;
  bool _isProcessing = false;
  Map<String, dynamic>? bookingData;
  Map<String, dynamic>? eventData;
  Map<String, dynamic>? userData;
  List<dynamic>? attendees;

  late Razorpay _razorpay;

  @override
  void initState() {
    super.initState();
    print('Received Event ID: ${widget.bookingId}');
    getEventBookingDetailsApi();

    // Initialize Razorpay - FIXED
    _razorpay = Razorpay();
    _razorpay.on(Razorpay.EVENT_PAYMENT_SUCCESS, _handlePaymentSuccess);
    _razorpay.on(Razorpay.EVENT_PAYMENT_ERROR, _handlePaymentError);
    _razorpay.on(Razorpay.EVENT_EXTERNAL_WALLET, _handleExternalWallet);
  }

  @override
  void dispose() {
    _razorpay.clear();
    super.dispose();
  }

  Future<void> getEventBookingDetailsApi() async {
    try {
      setState(() {
        isLoading = true;
      });
      final response =
          await UserAPI().getEventBookingDetailsApi(context, widget.bookingId);
      if (response != null && response['success'] == true) {
        final Map<String, dynamic> data = response['data'];
        print('Booking Details: $data');
        setState(() {
          bookingData = data;
          eventData = data['event'];
          userData = data['user'];
          attendees = data['attendees'] ?? [];
          isLoading = false;
        });
      } else {
        setState(() {
          isLoading = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("error_load_booking".tr())),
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

  String _formatDate(String? dateString) {
    if (dateString == null || dateString.isEmpty) return '';
    try {
      DateTime date = DateTime.parse(dateString);
      List<String> months = [
        'January',
        'February',
        'March',
        'April',
        'May',
        'June',
        'July',
        'August',
        'September',
        'October',
        'November',
        'December'
      ];
      String suffix = _getOrdinalSuffix(date.day);
      return '${date.day}$suffix ${months[date.month - 1]}, ';
    } catch (e) {
      return dateString;
    }
  }

  String _formatTime(DateTime date) {
    String hour = date.hour.toString().padLeft(2, '0');
    String minute = date.minute.toString().padLeft(2, '0');
    return '$hour:$minute ${date.hour >= 12 ? 'PM' : 'AM'}';
  }

  String _getOrdinalSuffix(int day) {
    if (day >= 11 && day <= 13) return 'th';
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

  // Method to handle navigation after attendee selection
  void _navigateToAttendeeSelection() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => SelectAttendeesScreen(
          BookingId: bookingData?['id']?.toString() ?? '',
        ),
      ),
    );
    // If attendees were added/modified, refresh the booking details
    if (result == true) {
      await getEventBookingDetailsApi();
      // After refreshing, navigate to confirm booking if attendees exist
      if (attendees != null && attendees!.isNotEmpty) {
        _navigateToConfirmBooking();
      }
    }
  }

  // Method to navigate to booking confirmation
  void _navigateToConfirmBooking() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => BookingConfirmationScreen(
          bookingId: bookingData?['id']?.toString() ?? '',
        ),
      ),
    );
  }

  // Payment Success Handler
  Future<void> _handlePaymentSuccess(PaymentSuccessResponse response) async {
    if (!mounted) return;

    print("Payment ID: ${response.paymentId}");
    print("Order ID: ${response.orderId}");
    print("Signature: ${response.signature}");
    var paymentID = response.paymentId ?? '';
    var orderID = response.orderId ?? '';
    var signature = response.signature ?? '';

    try {
      // Show loading indicator
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => const Center(
          child: CircularProgressIndicator(
            color: Color(0xFF5E437F),
          ),
        ),
      );

      // Call your payment success API here
      final paymentResponse = await UserAPI().razorpaypayment(
        context,
        paymentID,
        signature,
        orderID,
      );

      // Close loading dialog
      if (mounted) Navigator.of(context).pop();

      // Show success dialog
      if (mounted) {
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (context) {
            return WillPopScope(
              onWillPop: () async => false,
              child: AlertDialog(
                backgroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20)),
                contentPadding:
                    const EdgeInsets.symmetric(vertical: 30, horizontal: 24),
                content: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.green.shade100,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.check_circle,
                        color: Colors.green,
                        size: 80,
                      ),
                    ),
                    const SizedBox(height: 24),
                    const Text(
                      'Payment Successful!',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'Your booking has been confirmed. Thank you for your payment.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 16,
                        color: Colors.black54,
                        height: 1.3,
                      ),
                    ),
                  ],
                ),
                actionsAlignment: MainAxisAlignment.center,
                actions: [
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8)),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        backgroundColor: const Color(0xFF5E437F),
                      ),
                      onPressed: () {
                        Navigator.of(context).pop();
                        // Refresh booking details
                        if (mounted) {
                          getEventBookingDetailsApi();
                        }
                      },
                      child: const Text(
                        'OK',
                        style: TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.w600),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      }
    } catch (e) {
      // Close loading dialog if still open
      if (mounted && Navigator.canPop(context)) {
        Navigator.of(context).pop();
      }

      print('Error during payment success: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
                "Error processing payment success. Please contact support."),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  // Payment Error Handler
  void _handlePaymentError(PaymentFailureResponse response) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text("Payment Failed: ${response.message}"),
        backgroundColor: Colors.red,
      ),
    );
    print("Payment Error: ${response.code} - ${response.message}");
  }

  // External Wallet Handler
  void _handleExternalWallet(ExternalWalletResponse response) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text("External Wallet: ${response.walletName}"),
        backgroundColor: Colors.blue,
      ),
    );
    print("External Wallet: ${response.walletName}");
  }

  // Open Razorpay Payment - FIXED
  void _openRazorpay(
    String orderId,
    int amount,
    String razorpayKey,
  ) {
    if (_isProcessing) return; // Prevent multiple calls

    // Validate parameters
    if (orderId.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Invalid order ID"),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    if (amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Invalid amount"),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    if (razorpayKey.isEmpty || razorpayKey == 'rzp_test_YOUR_KEY_HERE') {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Please configure Razorpay key"),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() {
      _isProcessing = true;
    });

    var options = {
      'key': razorpayKey,
      'amount': amount, // amount in paise (already converted by backend)
      'order_id': orderId,
      'name': 'Event Booking',
      'description': 'Booking for ${eventData?['title'] ?? 'Event'}',
      'prefill': {
        'contact': userData?['contact_number'] ?? '',
        'email': userData?['email'] ?? '',
        'name': userData?['name'] ?? '',
      },
    };

    try {
      print('Opening Razorpay with options: $options');
      _razorpay.open(options);
    } catch (e) {
      print('Error opening Razorpay: $e');
      print('Error type: ${e.runtimeType}');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Error opening payment gateway: ${e.toString()}"),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isProcessing = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF8F9FA),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new,
              color: Color(0xFF5E437F), size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'booking_details'.tr(),
          style: GoogleFonts.inter(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: Colors.black,
          ),
        ),
        centerTitle: false,
      ),
      body: isLoading
          ? const Center(
              child: CircularProgressIndicator(
                color: Color(0xFF5E437F),
              ),
            )
          : SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _eventDetailsSection(),
                    const SizedBox(height: 24),
                    _eventLocationSection(),
                    const SizedBox(height: 24),
                    _attendeeDetailsSection(),
                    const SizedBox(height: 24),
                    // Only show billing summary if attendees exist
                    if (attendees != null && attendees!.isNotEmpty) ...[
                      _billingSummarySection(),
                      const SizedBox(height: 24),
                    ],
                    const SizedBox(height: 80),
                  ],
                ),
              ),
            ),
      bottomNavigationBar: _bottomBookingBar(),
    );
  }

  Widget _eventDetailsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "event_details".tr(),
          style: GoogleFonts.inter(
            fontSize: 16,
            fontWeight: FontWeight.w400,
            color: Colors.grey[600],
          ),
        ),
        const SizedBox(height: 12),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 8,
                offset: const Offset(0, 2),
              )
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                eventData?['title']?.toString() ?? 'Event Title',
                style: GoogleFonts.inter(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Colors.black,
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFF6B35).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.location_on,
                          size: 12,
                          color: Color(0xFFFF6B35),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          eventData?['event_type'] == 1 ? 'Offline' : 'Online',
                          style: GoogleFonts.inter(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            color: const Color(0xFFFF6B35),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.grey[100],
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.currency_rupee,
                          size: 12,
                          color: Colors.black,
                        ),
                        Text(
                          eventData?['is_paid'] == true
                              ? '${eventData?['amount']?.toString() ?? '0'}/person'
                              : 'Free',
                          style: GoogleFonts.inter(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            color: Colors.black,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  const Icon(
                    Icons.calendar_today,
                    size: 16,
                    color: Colors.grey,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    _formatDate(eventData?['date']?.toString()) != ''
                        ? _formatDate(eventData?['date']?.toString())
                        : 'Date not available',
                    style: GoogleFonts.inter(
                      fontSize: 14,
                      fontWeight: FontWeight.w400,
                      color: Colors.grey[700],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.location_on_outlined,
                    size: 16,
                    color: Colors.grey,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      eventData?['location']?.toString() ??
                          'Location not available',
                      style: GoogleFonts.inter(
                        fontSize: 14,
                        fontWeight: FontWeight.w400,
                        color: Colors.grey[700],
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _eventLocationSection() {
    String location = eventData?['location']?.toString() ?? '';
    String hostedBy = eventData?['hosted_by']?.toString() ?? '';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Event_Location'.tr(),
          style: GoogleFonts.inter(
            fontSize: 16,
            fontWeight: FontWeight.w400,
            color: Colors.grey[600],
          ),
        ),
        const SizedBox(height: 12),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 8,
                offset: const Offset(0, 2),
              )
            ],
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(
                Icons.location_on_outlined,
                size: 20,
                color: Color(0xFF5E437F),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      location != '' ? location : 'Location not available',
                      style: GoogleFonts.inter(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: Colors.black,
                      ),
                    ),
                    if (hostedBy != '') ...[
                      const SizedBox(height: 4),
                      Text(
                        hostedBy,
                        style: GoogleFonts.inter(
                          fontSize: 12,
                          fontWeight: FontWeight.w400,
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              GestureDetector(
                onTap: () async {
                  if (location.isNotEmpty) {
                    final Uri uri = Uri.parse(
                        'https://www.google.com/maps/search/?api=1&query=${Uri.encodeComponent(location)}');
                    if (await canLaunchUrl(uri)) {
                      await launchUrl(uri,
                          mode: LaunchMode.externalApplication);
                    } else {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Could not launch map')),
                      );
                    }
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Location_not_available'.tr())),
                    );
                  }
                },
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: const Color(0xFF5E437F).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(
                    Icons.send,
                    size: 16,
                    color: Color(0xFF5E437F),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _attendeeDetailsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "Enter_Attendee_Details".tr(),
          style: GoogleFonts.inter(
            fontSize: 16,
            fontWeight: FontWeight.w400,
            color: Colors.grey[600],
          ),
        ),
        const SizedBox(height: 12),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 8,
                offset: const Offset(0, 2),
              )
            ],
          ),
          child: Column(
            children: [
              // Attendees List
              if (attendees != null && attendees!.isNotEmpty) ...[
                ...attendees!.map((attendee) {
                  final member = attendee['member'];
                  final name = member?['name']?.toString() ?? 'No Name';
                  final phone = member?['contact_number']?.toString() ?? '';
                  return Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                name,
                                style: GoogleFonts.inter(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.black,
                                ),
                              ),
                              if (phone != '') ...[
                                const SizedBox(height: 2),
                                Text(
                                  phone,
                                  style: GoogleFonts.inter(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w400,
                                    color: Colors.grey[600],
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                        Row(
                          children: [
                            GestureDetector(
                              onTap: () {
                                _navigateToAttendeeSelection();
                              },
                              child: Container(
                                padding: const EdgeInsets.all(8),
                                child: const Icon(
                                  Icons.edit_outlined,
                                  size: 20,
                                  color: Color(0xFF2196F3),
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            GestureDetector(
                              onTap: () {
                                _showDeleteConfirmation(
                                    context, attendee['id'], name);
                              },
                              child: Container(
                                padding: const EdgeInsets.all(8),
                                child: const Icon(
                                  Icons.close,
                                  size: 20,
                                  color: Colors.grey,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  );
                }).toList(),
                const SizedBox(height: 12),
              ],
              // Add Attendee Button
              GestureDetector(
                onTap: () {
                  _navigateToAttendeeSelection();
                },
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  decoration: ShapeDecoration(
                    color: tBluelight.withOpacity(0.11),
                    shape: SmoothRectangleBorder(
                      borderRadius: SmoothBorderRadius(
                        cornerRadius: isTab(context) ? 10 : 15,
                        cornerSmoothing: 1.0,
                      ),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.add,
                        color: Color(0xFF2196F3),
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Add_attendee'.tr(),
                        style: GoogleFonts.inter(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          color: const Color(0xFF2196F3),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              // Info Text
              Text(
                "attendee_info_note".tr(),
                style: GoogleFonts.inter(
                  fontSize: 12,
                  fontWeight: FontWeight.w400,
                  color: Colors.grey[500],
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _billingSummarySection() {
    double eventAmount = eventData?['amount']?.toDouble() ?? 0.0;
    double totalPrice = bookingData?['total_price']?.toDouble() ?? 0.0;
    double gstAmount = bookingData?['gst_amount']?.toDouble() ?? 0.0;
    int totalAttendees = bookingData?['total_attendee']?.toInt() ?? 0;
    String eventTitle = eventData?['title']?.toString() ?? 'Event';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Billing Summary',
          style: GoogleFonts.inter(
            fontSize: 16,
            fontWeight: FontWeight.w400,
            color: Colors.grey[600],
          ),
        ),
        const SizedBox(height: 12),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 8,
                offset: const Offset(0, 2),
              )
            ],
          ),
          child: Column(
            children: [
              _billingRow(eventTitle, '₹${eventAmount.toInt()}/person'),
              const SizedBox(height: 12),
              _billingRow('No. of Attendees', '$totalAttendees attendees'),
              const SizedBox(height: 16),
              const Divider(color: Colors.grey, height: 1),
              const SizedBox(height: 16),
              _billingRow(
                  'Amount', '₹${(eventAmount * totalAttendees).toInt()}'),
              const SizedBox(height: 12),
              _billingRow('GST', '₹${gstAmount.toInt()}'),
              const SizedBox(height: 16),
              const Divider(color: Colors.grey, height: 1),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Total_Amount'.tr(),
                    style: GoogleFonts.inter(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Colors.black,
                    ),
                  ),
                  Text(
                    '₹${totalPrice.toInt()}',
                    style: GoogleFonts.inter(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Colors.black,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _billingRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Flexible(
          child: Text(
            label,
            style: GoogleFonts.inter(
              fontSize: 14,
              fontWeight: FontWeight.w400,
              color: Colors.grey[700],
            ),
            overflow: TextOverflow.ellipsis,
            maxLines: 1,
          ),
        ),
        SizedBox(width: 10), // Add spacing between items
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.right,
            style: GoogleFonts.inter(
              fontSize: 14,
              fontWeight: FontWeight.w400,
              color: Colors.grey[700],
            ),
            overflow: TextOverflow.ellipsis,
            maxLines: 1,
          ),
        ),
      ],
    );
  }

  Widget _bottomBookingBar() {
    double totalPrice = bookingData?['total_price']?.toDouble() ?? 0.0;
    int paymentStatus = bookingData?['payment_status']?.toInt() ?? 0;
    bool hasAttendees = attendees != null && attendees!.isNotEmpty;

    // Show different states based on attendees and payment status
    String buttonText;
    Color buttonColor;
    bool isEnabled;

    if (!hasAttendees) {
      buttonText = "confirm_booking".tr();
      buttonColor = Colors.grey;
      isEnabled = false;
    } else if (paymentStatus == 1) {
      buttonText = "confirm_booking".tr();
      buttonColor = const Color(0xFF4CAF50);
      isEnabled = true;
    } else {
      buttonText = "proceed_to_payment".tr();
      buttonColor = const Color(0xFF8B5A9F);
      isEnabled = true;
    }

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, -2),
          )
        ],
      ),
      child: Row(
        children: [
          if (hasAttendees) ...[
            Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '₹${totalPrice.toInt()}',
                  style: GoogleFonts.inter(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: Colors.black,
                  ),
                ),
                Text(
                  "payable_amount".tr(),
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    fontWeight: FontWeight.w400,
                    color: Colors.grey[600],
                  ),
                ),
              ],
            ),
            const SizedBox(width: 16),
          ],
          Expanded(
            child: GestureDetector(
              onTap: isEnabled
                  ? () async {
                      if (!hasAttendees) {
                        _navigateToAttendeeSelection();
                        return;
                      }

                      if (paymentStatus == 1) {
                        // Confirm booking
                        final response = await UserAPI().confirmBookingApi(
                            context, widget.bookingId.toString());

                        if (response != null && response['success'] == true) {
                          var booking = response['booking'];
                          var razorpayOrder = response['razorpayOrder'];

                          print('Booking ID: ${booking['id']}');
                          print('User ID: ${booking['user_id']}');
                          print('Event Title: ${booking['event']['title']}');
                          print('Total Price: ${booking['total_price']}');
                          print('Payment Status: ${booking['payment_status']}');

                          print('Razorpay Order ID: ${razorpayOrder['id']}');
                          print('Razorpay Amount: ${razorpayOrder['amount']}');
                          print('Razorpay Status: ${razorpayOrder['status']}');

                          _openRazorpay(
                            booking['id'].toString(),
                            razorpayOrder['amount'],
                            razorpayOrder['id'],
                          );
                          // _navigateToConfirmBooking();
                        } else {
                          print('Booking failed');
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text("booking_failed".tr())),
                          );
                        }
                      } else {
                        // Create Razorpay order and proceed to payment
                        // _createRazorpayOrder();
                      }
                    }
                  : null,
              child: Container(
                height: 48,
                decoration: BoxDecoration(
                  color: isEnabled ? buttonColor : Colors.grey,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Center(
                  child: Text(
                    buttonText,
                    style: GoogleFonts.inter(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showDeleteConfirmation(
      BuildContext context, int attendeeId, String name) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(
            'Remove Attendee',
            style: GoogleFonts.inter(
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
          content: Text(
            'Are you sure you want to remove $name from this booking?',
            style: GoogleFonts.inter(
              fontSize: 14,
              fontWeight: FontWeight.w400,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: Text(
                'Cancel',
                style: GoogleFonts.inter(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: Colors.grey,
                ),
              ),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                _deleteAttendee(attendeeId);
              },
              child: Text(
                'Remove',
                style: GoogleFonts.inter(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: const Color(0xFFFF5252),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Future<void> _deleteAttendee(int attendeeId) async {
    try {
      // TODO: Add your delete attendee API call here
      await getEventBookingDetailsApi();

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Attendee removed successfully')),
      );
    } catch (e) {
      print('Error deleting attendee: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Failed to remove attendee')),
      );
    }
  }
}
