// import 'package:easy_localization/easy_localization.dart';
// import 'package:flutter/material.dart';
// import 'package:google_fonts/google_fonts.dart';

// class MyBookingsScreen extends StatelessWidget {
//   const MyBookingsScreen({super.key});

//   @override
//   Widget build(BuildContext context) {
//     return DefaultTabController(
//       length: 2,
//       child: Scaffold(
//         backgroundColor: const Color(0xFFF9FAFF),
//         body: SafeArea(
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               const SizedBox(height: 12),
//               Padding(
//                 padding: const EdgeInsets.symmetric(horizontal: 16),
//                 child: Row(
//                   children: [
//                     Container(
//                       decoration: BoxDecoration(
//                         color: const Color(0xFFF2ECF9),
//                         borderRadius: BorderRadius.circular(12),
//                         boxShadow: [
//                           BoxShadow(
//                             color: Colors.black.withOpacity(0.05),
//                             blurRadius: 4,
//                             offset: const Offset(0, 2),
//                           ),
//                         ],
//                       ),
//                       child: IconButton(
//                         icon: const Icon(Icons.arrow_back_ios_new_rounded,
//                             size: 18, color: Colors.purple),
//                         onPressed: () => Navigator.pop(context),
//                       ),
//                     ),
//                     const SizedBox(width: 12),
//                     Text(
//                       'My_Bookings'.tr(),
//                       style: GoogleFonts.signika(
//                           fontSize: 20, fontWeight: FontWeight.w600),
//                     ),
//                   ],
//                 ),
//               ),
//               const SizedBox(height: 24),
//               TabBar(
//                 indicatorColor: Colors.purple.shade400,
//                 indicatorWeight: 3,
//                 labelColor: Colors.purple.shade700,
//                 unselectedLabelColor: Colors.grey.shade500,
//                 labelStyle: GoogleFonts.mavenPro(
//                     fontSize: 16, fontWeight: FontWeight.bold),
//                 unselectedLabelStyle:
//                 GoogleFonts.mavenPro(fontWeight: FontWeight.w600),
//                 tabs: [
//                   Tab(text: 'Upcoming_Events'.tr()),
//                   Tab(text: 'Past_Events'.tr()),
//                 ],
//               ),
//               const SizedBox(height: 10),

//               Expanded(
//                 child: TabBarView(
//                   children: [
//                     _buildEmptyState(context),
//                     _buildEmptyState(context),
//                   ],
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }

//   Widget _buildEmptyState(BuildContext context) {
//     return SingleChildScrollView(
//       padding: const EdgeInsets.symmetric(horizontal: 24),
//       child: Column(
//         children: [
//           const SizedBox(height: 50),
//           Image.asset(
//             'assets/icons/Noeventsbooked.png', // Replace with your actual image path
//             width: 220,
//           ),
//           const SizedBox(height: 30),
//           Text(
//             'No_Booked_Events_Yet'.tr(),
//             style: GoogleFonts.signika(
//                 fontSize: 20, fontWeight: FontWeight.w600),
//           ),
//           const SizedBox(height: 10),
//           Text(
//             'Start_exploring_now_and_be_part_of_upcoming_spiritual_journeys'.tr(),
//             textAlign: TextAlign.center,
//             style: GoogleFonts.mavenPro(
//               fontSize: 14,
//               color: Colors.grey.shade600,
//               fontWeight: FontWeight.w500,
//             ),
//           ),
//           const SizedBox(height: 28),
//           ElevatedButton(
//             onPressed: () {},
//             style: ElevatedButton.styleFrom(
//               backgroundColor: const Color(0xFFA753A9),
//               shape: RoundedRectangleBorder(
//                 borderRadius: BorderRadius.circular(16),
//               ),
//               padding: const EdgeInsets.symmetric(
//                 horizontal: 36,
//                 vertical: 14,
//               ),
//             ),
//             child: Text(
//               'Discover_Events'.tr(),
//               style: GoogleFonts.mavenPro(
//                   fontSize: 15, fontWeight: FontWeight.w600,color: Colors.white),
//             ),
//           ),
//           const SizedBox(height: 40),
//           Opacity(
//             opacity: 0.06,
//             child: Text(
//               'EVERY_STEP_TOWARD_KRISHNA_IS_A_STEP_TOWARDS_JOY'.tr(),
//               textAlign: TextAlign.center,
//               style: GoogleFonts.mavenPro(
//                 fontSize: 25,
//                 fontWeight: FontWeight.w800,
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }
