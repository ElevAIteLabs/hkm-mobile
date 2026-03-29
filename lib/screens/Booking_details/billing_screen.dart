// import 'package:flutter/material.dart';
// import 'package:google_fonts/google_fonts.dart';
// import 'package:hkmcommunity.app/globla_function/globalFunctions.dart';
// import 'package:hkmcommunity.app/screens/Booking_details/select_attendance_screen.dart';
//
// import 'Booking_confirmation.dart';
//
// class BillingScreen extends StatefulWidget {
//   const BillingScreen({super.key});
//
//   @override
//   State<BillingScreen> createState() => _BillingScreenState();
// }
//
// class _BillingScreenState extends State<BillingScreen> {
//   List<Map<String, dynamic>> attendees =
//   [
//     {'name': 'Shravan Prajapati', 'phone': '900XX XXXXX', 'selected': false},
//     {'name': 'Suyog Dhobe', 'phone': '900XX XXXXX', 'selected': false},
//   ];
//
//
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: const Color(0xFFF9FAFF),
//       appBar: AppBar(
//         backgroundColor: const Color(0xFFF9F9FF),
//         elevation: 0,
//         leading: IconButton(
//           icon: const Icon(Icons.arrow_back_ios_new,
//               color: Color(0xFF5E437F), size: 20),
//           onPressed: () {},
//         ),
//         title: Text(
//           'Booking Details',
//           style: GoogleFonts.mavenPro(
//             fontSize: 18,
//             fontWeight: FontWeight.w700,
//             color: Colors.black,
//           ),
//         ),
//         centerTitle: false,
//       ),
//       bottomNavigationBar: Container(
//         padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
//         decoration: const BoxDecoration(
//           color: Colors.white,
//           border: Border(top: BorderSide(color: Colors.black12)),
//         ),
//         child: Row(
//           children: [
//             Expanded(
//               child: Text(
//                 '₹540\nPayable Amount',
//                 style: GoogleFonts.mavenPro(
//                   fontSize: 14,
//                   fontWeight: FontWeight.w700,
//                   color: Colors.black,
//                 ),
//               ),
//             ),
//             ElevatedButton(
//               style: ElevatedButton.styleFrom(
//                 backgroundColor: const Color(0xFF5E437F),
//                 padding:
//                 const EdgeInsets.symmetric(horizontal: 30, vertical: 14),
//                 shape: RoundedRectangleBorder(
//                   borderRadius: BorderRadius.circular(12),
//                 ),
//               ),
//               onPressed: () {
//                 Navigator.push(context, MaterialPageRoute(builder: (context) => BookingConfirmationScreen()));
//               },
//               child: Text(
//                 'Book Now',
//                 style: GoogleFonts.mavenPro(
//                   fontSize: 14,
//                   fontWeight: FontWeight.w700,
//                   color: Colors.white,
//                 ),
//               ),
//             )
//           ],
//         ),
//       ),
//       body: SingleChildScrollView(
//         child: Padding(
//           padding: const EdgeInsets.symmetric(horizontal: 16),
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               const SizedBox(height: 10),
//               _sectionTitle('Event Details'),
//               const SizedBox(height: 8),
//               _eventDetailsCard(),
//               const SizedBox(height: 20),
//               _sectionTitle('Event Location'),
//               const SizedBox(height: 8),
//               _locationCard(),
//               const SizedBox(height: 20),
//               _sectionTitle('Enter Attendee Details'),
//               const SizedBox(height: 8),
//               _attendeeCard(context),
//               const SizedBox(height: 12),
//               _addAttendeeCard(context),
//               const SizedBox(height: 20),
//               _sectionTitle("Billing Summary"),
//               const SizedBox(height: 8),
//               _billingCard(),
//               const SizedBox(height: 80),
//
//             ],
//           ),
//         ),
//       ),
//     );
//   }
//
//   Widget _sectionTitle(String title) {
//     return Text(
//       title,
//       style: GoogleFonts.mavenPro(
//         fontSize: 14,
//         fontWeight: FontWeight.w600,
//         color: const Color(0xFF1B1B1F),
//       ),
//     );
//   }
//
//   Widget _eventDetailsCard() {
//     return Container(
//       decoration: BoxDecoration(
//         borderRadius: BorderRadius.circular(16),
//         color: Colors.white,
//         boxShadow: [
//           BoxShadow(
//             color: Colors.black.withOpacity(0.05),
//             blurRadius: 10,
//             offset: const Offset(0, 4),
//           )
//         ],
//       ),
//       padding: const EdgeInsets.all(16),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Text(
//             'Janmashtami Celebration 2025',
//             style: GoogleFonts.mavenPro(
//               fontSize: 14,
//               fontWeight: FontWeight.w700,
//               color: const Color(0xFF1B1B1F),
//             ),
//           ),
//           const SizedBox(height: 12),
//           Row(
//             children: [
//               const Icon(Icons.location_on_outlined,
//                   color: Color(0xFFFF6A3D), size: 14),
//               const SizedBox(width: 6),
//               Text(
//                 'Offline',
//                 style: GoogleFonts.mavenPro(
//                   fontSize: 12,
//                   fontWeight: FontWeight.w600,
//                   color: const Color(0xFFFF6A3D),
//                 ),
//               ),
//               const SizedBox(width: 16),
//               const Icon(Icons.currency_rupee, size: 16, color: Colors.black),
//               Text(
//                 '250/person',
//                 style: GoogleFonts.mavenPro(
//                   fontSize: 12,
//                   fontWeight: FontWeight.w600,
//                   color: Colors.black,
//                 ),
//               ),
//             ],
//           ),
//           const SizedBox(height: 12),
//           Row(
//             children: [
//               const Icon(Icons.calendar_today_outlined,
//                   size: 16, color: Colors.black45),
//               const SizedBox(width: 6),
//               Text(
//                 '15th July, 06:00 AM',
//                 style: GoogleFonts.mavenPro(
//                     fontSize: 12, fontWeight: FontWeight.w500),
//               ),
//             ],
//           ),
//           const SizedBox(height: 8),
//           Row(
//             children: [
//               const Icon(Icons.location_on_outlined,
//                   size: 16, color: Colors.black45),
//               const SizedBox(width: 6),
//               Expanded(
//                 child: Text(
//                   'ISKCON Temple, Hyderabad',
//                   style: GoogleFonts.mavenPro(
//                       fontSize: 12, fontWeight: FontWeight.w500),
//                 ),
//               ),
//             ],
//           )
//         ],
//       ),
//     );
//   }
//
//   Widget _locationCard() {
//     return Container(
//       decoration: BoxDecoration(
//         borderRadius: BorderRadius.circular(16),
//         color: Colors.white,
//         boxShadow: [
//           BoxShadow(
//             color: Colors.black.withOpacity(0.05),
//             blurRadius: 10,
//             offset: const Offset(0, 4),
//           )
//         ],
//       ),
//       padding: const EdgeInsets.all(16),
//       child: Row(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           const Icon(Icons.location_on_outlined,
//               size: 20, color: Color(0xFF5E437F)),
//           const SizedBox(width: 8),
//           Expanded(
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Text('ISKCON Temple, Hyderabad',
//                     style: GoogleFonts.mavenPro(
//                         fontSize: 13,
//                         fontWeight: FontWeight.w700,
//                         color: Colors.black)),
//                 const SizedBox(height: 4),
//                 Text('Kondapur, Hyderabad, Telangana\n500081',
//                     style: GoogleFonts.mavenPro(
//                         fontSize: 11.5,
//                         fontWeight: FontWeight.w500,
//                         color: Colors.black54)),
//               ],
//             ),
//           ),
//           Container(
//             decoration: BoxDecoration(
//               color: const Color(0xFFF4EEFD),
//               borderRadius: BorderRadius.circular(10),
//             ),
//             padding: const EdgeInsets.all(8),
//             child: const Icon(Icons.send, size: 16, color: Color(0xFF5E437F)),
//           )
//         ],
//       ),
//     );
//   }
//
//   Widget _attendeeCard(BuildContext context) {
//     return Container(
//       decoration: BoxDecoration(
//         borderRadius: BorderRadius.circular(12),
//         color: Colors.white,
//         boxShadow: [
//           BoxShadow(
//             color: Colors.black.withOpacity(0.05),
//             blurRadius: 10,
//             offset: const Offset(0, 4),
//           )
//         ],
//       ),
//       child: ListView.separated(
//         shrinkWrap: true,
//         physics: const NeverScrollableScrollPhysics(),
//         itemCount: attendees.length,
//         separatorBuilder: (context, index) =>
//         const Divider(color: Colors.black12, thickness: 1, height: 1),
//         itemBuilder: (context, index) =>
//             _singleAttendeeTile(context, attendees[index], index),
//       ),
//     );
//   }
//
//
//
//   Widget _singleAttendeeTile(BuildContext context, Map<String, dynamic> attendee, int index) {
//     return Padding(
//       padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 12),
//       child: Row(
//         children: [
//           Expanded(
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Text(attendee['name'],
//                     style: GoogleFonts.mavenPro(
//                         fontSize: 13,
//                         fontWeight: FontWeight.w700,
//                         color: Colors.black)),
//                 const SizedBox(height: 4),
//                 Text(attendee['phone'],
//                     style: GoogleFonts.mavenPro(
//                         fontSize: 12, color: Colors.black54)),
//               ],
//             ),
//           ),
//           IconButton(
//             icon: const Icon(Icons.edit, size: 18, color:  Color(0xFF2196F3)),
//             onPressed: () {
//               _showAddAttendeeBottomSheet(
//                 context,
//                 attendee: attendee,
//                 index: index,
//               );
//             },
//           ),
//           Container(
//             child: IconButton(
//               icon: const Icon(Icons.close, size: 18, color: Colors.black45),
//               onPressed: () {
//                 setState(() {
//                   attendees.removeAt(index);
//                 });
//               },
//             ),
//           ),
//         ],
//       ),
//     );
//   }
//
//
//   Widget _addAttendeeCard(BuildContext context) {
//     return Container(
//       width: double.infinity,
//       decoration: BoxDecoration(
//         borderRadius: BorderRadius.circular(12),
//         color: Colors.white,
//         boxShadow: [
//           BoxShadow(
//             color: Colors.black.withOpacity(0.05),
//             blurRadius: 10,
//             offset: const Offset(0, 4),
//           )
//         ],
//       ),
//       padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 12),
//       child: Column(
//         children: [
//           TextButton.icon(
//             onPressed: () {
//               Estu.forceNavigateTo(context, const SelectAttendeesScreen());
//             },
//             icon: const Icon(Icons.add, color: Color(0xFF2196F3), size: 18),
//             label: Text(
//               'Add attendee',
//               style: GoogleFonts.mavenPro(
//                 fontSize: 14,
//                 fontWeight: FontWeight.w600,
//                 color: const Color(0xFF2196F3),
//               ),
//             ),
//           ),
//           const SizedBox(height: 6),
//           Text(
//             "*All attendee info must be accurate to ensure entry.",
//             style: GoogleFonts.mavenPro(
//               fontSize: 11,
//               fontWeight: FontWeight.w500,
//               color: Colors.black54,
//             ),
//             textAlign: TextAlign.center,
//           ),
//         ],
//       ),
//     );
//   }
//
//   Widget _billingCard() {
//     return Container(
//       decoration: BoxDecoration(
//         borderRadius: BorderRadius.circular(12),
//         color: Colors.white,
//         boxShadow: [
//           BoxShadow(
//             color: Colors.black.withOpacity(0.05),
//             blurRadius: 10,
//             offset: const Offset(0, 4),
//           )
//         ],
//       ),
//       padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
//       child: Column(
//         children: [
//           _billingRow("Janmashtami Mahotsav", "₹200/person"),
//           const SizedBox(height: 8),
//           _billingRow("No. of Attendees", "2 attendees"),
//           const Divider(height: 20),
//           _billingRow("Amount", "₹500"),
//           _billingRow("GST", "₹40"),
//           const Divider(height: 20),
//           _billingRow("Total Amount", "₹540", bold: true),
//         ],
//       ),
//     );
//   }
//
//   Widget _billingRow(String title, String value, {bool bold = false}) {
//     return Row(
//       mainAxisAlignment: MainAxisAlignment.spaceBetween,
//       children: [
//         Text(title,
//             style: GoogleFonts.mavenPro(
//                 fontSize: 13,
//                 fontWeight: bold ? FontWeight.w700 : FontWeight.w500)),
//         Text(value,
//             style: GoogleFonts.mavenPro(
//                 fontSize: 13,
//                 fontWeight: bold ? FontWeight.w700 : FontWeight.w500)),
//       ],
//     );
//   }
//   void _showAddAttendeeBottomSheet(BuildContext context, {Map<String, dynamic>? attendee, int? index}) {
//     final nameController = TextEditingController(text: attendee?['name'] ?? '');
//     final phoneController = TextEditingController(text: attendee?['phone'] ?? '');
//
//     showModalBottomSheet(
//       context: context,
//       isScrollControlled: true,
//       backgroundColor: Colors.white,
//       shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
//       builder: (context) {
//         return StatefulBuilder(
//           builder: (context, setModalState) {
//             String? errorText;
//
//             void showError(String message) {
//               setModalState(() => errorText = message);
//               Future.delayed(const Duration(seconds: 2), () {
//                 setModalState(() => errorText = null);
//               });
//             }
//
//             return Padding(
//               padding: MediaQuery.of(context).viewInsets,
//               child: SizedBox(
//                 height: 420,
//                 child: Padding(
//                   padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       Row(
//                         mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                         children: [
//                           Text(index != null ? 'Edit attendee' : 'Add attendee',
//                               style: GoogleFonts.mavenPro(fontSize: 16, fontWeight: FontWeight.w700, color: const Color(0xFF9A4DAB))),
//                           IconButton(
//                             icon: const Icon(Icons.close, color: Color(0xFF9A4DAB)),
//                             onPressed: () => Navigator.pop(context),
//                           ),
//                         ],
//                       ),
//                       const SizedBox(height: 20),
//                       Text('Full Name', style: GoogleFonts.mavenPro(fontSize: 16, fontWeight: FontWeight.w500)),
//                       const SizedBox(height: 8),
//                       TextFormField(
//                         controller: nameController,
//                         decoration: InputDecoration(
//                           filled: true,
//                           fillColor: const Color(0xFFF3F3F6),
//                           border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
//                           contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
//                         ),
//                       ),
//                       const SizedBox(height: 20),
//                       Text('Email or Mobile Number', style: GoogleFonts.mavenPro(fontSize: 16, fontWeight: FontWeight.w500)),
//                       const SizedBox(height: 8),
//                       TextFormField(
//                         controller: phoneController,
//                         keyboardType: TextInputType.number,
//                         maxLength: 10,
//                         decoration: InputDecoration(
//                           counterText: '',
//                           filled: true,
//                           fillColor: const Color(0xFFF3F3F6),
//                           border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
//                           contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
//                         ),
//                       ),
//                       AnimatedOpacity(
//                         opacity: errorText != null ? 1.0 : 0.0,
//                         duration: const Duration(milliseconds: 300),
//                         child: errorText != null
//                             ? Container(
//                           margin: const EdgeInsets.only(top: 10),
//                           padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
//                           decoration: BoxDecoration(
//                             color: Colors.white,
//                             border: Border.all(color: Colors.red),
//                             borderRadius: BorderRadius.circular(8),
//                           ),
//                           child: Row(
//                             children: [
//                               const Icon(Icons.error_outline, color: Colors.red, size: 20),
//                               const SizedBox(width: 8),
//                               Expanded(
//                                 child: Text(
//                                   errorText!,
//                                   style: const TextStyle(color: Colors.red, fontSize: 14),
//                                 ),
//                               ),
//                             ],
//                           ),
//                         )
//                             : const SizedBox.shrink(),
//                       ),
//
//                       const SizedBox(height: 20),
//                       Row(
//                         children: [
//                           Expanded(
//                             child: GestureDetector(
//                               onTap: () {
//                                 final name = nameController.text.trim();
//                                 final phone = phoneController.text.trim();
//                                 final isValidPhone = RegExp(r'^\d{10}$').hasMatch(phone);
//                                 if (name.isNotEmpty && isValidPhone) {
//                                   if (index != null) {
//                                     attendees[index] = {'name': name, 'phone': phone, 'selected': false};
//                                   } else {
//                                     attendees.add({'name': name, 'phone': phone, 'selected': false});
//                                   }
//                                   FocusScope.of(context).unfocus();
//                                   nameController.clear();
//                                   phoneController.clear();
//                                   setState(() {});
//                                 } else {
//                                   showError('Please enter a valid 10-digit phone number');
//                                 }
//                               },
//                               child: Container(
//                                 height: 44,
//                                 decoration: BoxDecoration(color: const Color(0xFFEFEFEF), borderRadius: BorderRadius.circular(12)),
//                                 child: Center(
//                                     child: Text('Save & Add Next',
//                                         style: GoogleFonts.mavenPro(fontSize: 14, fontWeight: FontWeight.w600))),
//                               ),
//                             ),
//                           ),
//                           const SizedBox(width: 20),
//                           Expanded(
//                             child: GestureDetector(
//                               onTap: () {
//                                 final name = nameController.text.trim();
//                                 final phone = phoneController.text.trim();
//                                 final isValidPhone = RegExp(r'^\d{10}$').hasMatch(phone);
//                                 if (name.isNotEmpty && isValidPhone) {
//                                   if (index != null) {
//                                     attendees[index] = {'name': name, 'phone': phone, 'selected': false};
//                                   } else {
//                                     attendees.add({'name': name, 'phone': phone, 'selected': false});
//                                   }
//                                   FocusScope.of(context).unfocus();
//                                   Navigator.pop(context);
//                                   setState(() {});
//                                 } else {
//                                   showError('Please enter a valid 10-digit phone number');
//                                 }
//                               },
//                               child: Container(
//                                 height: 44,
//                                 decoration: BoxDecoration(color: const Color(0xFF9A4DAB), borderRadius: BorderRadius.circular(12)),
//                                 child: Center(
//                                   child: Text('Save',
//                                       style: GoogleFonts.mavenPro(
//                                           fontSize: 14, fontWeight: FontWeight.w600, color: Colors.white)),
//                                 ),
//                               ),
//                             ),
//                           ),
//                         ],
//                       )
//                     ],
//                   ),
//                 ),
//               ),
//             );
//           },
//         );
//       },
//     );
//   }
// }
