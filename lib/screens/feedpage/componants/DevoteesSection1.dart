
  import 'package:flutter/material.dart';

Widget buildSuggestedDevoteesSection1() {
    return SizedBox();
    // return Padding(
    //   padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 20),
    //   child: Column(
    //     crossAxisAlignment: CrossAxisAlignment.start,
    //     children: [
    //       // Title Row
    //       Row(
    //         mainAxisAlignment: MainAxisAlignment.spaceBetween,
    //         children: [
    //           ShaderMask(
    //             shaderCallback: (bounds) => const LinearGradient(
    //               colors: [Color(0xFFA855F7), Color(0xFFEC4899)],
    //               begin: Alignment.topLeft,
    //               end: Alignment.bottomRight,
    //             ).createShader(
    //                 Rect.fromLTWH(0, 0, bounds.width, bounds.height)),
    //             child: Text(
    //               'Groups You May Like',
    //               style: GoogleFonts.signika(
    //                 fontSize: 20,
    //                 fontWeight: FontWeight.w500,
    //                 color: Colors.white,
    //               ),
    //             ),
    //           ),
    //           Row(
    //             children: [
    //               Text(
    //                 'See all',
    //                 style: GoogleFonts.mavenPro(
    //                   fontSize: 14,
    //                   fontWeight: FontWeight.w500,
    //                   color: Color(0xFF1C80C6),
    //                 ),
    //               ),
    //               const SizedBox(width: 4),
    //               Image.asset(
    //                 'assets/icons/arrow-forward.png',
    //                 width: 14,
    //                 height: 14,
    //                 color: const Color(0xFF1C80C6),
    //               )
    //             ],
    //           ),
    //         ],
    //       ),
    //       const SizedBox(height: 2),
    //       Text(
    //         'Discover & join devotional communities',
    //         style: GoogleFonts.mavenPro(
    //           fontSize: 12,
    //           fontWeight: FontWeight.w400,
    //           color: Color(0xFF5B6F84),
    //         ),
    //       ),
    //       const SizedBox(height: 12),
    //       SizedBox(
    //         height: 230,
    //         child: ListView.builder(
    //           scrollDirection: Axis.horizontal,
    //           itemCount: groupsYouMayLike.length,
    //           padding: const EdgeInsets.only(right: 8),
    //           itemBuilder: (context, index) {
    //             final star = groupsYouMayLike[index];
    //             return Container(
    //               margin: EdgeInsets.only(left: index == 0 ? 0 : 12),
    //               width: 160,
    //               child: Stack(
    //                 alignment: Alignment.topCenter,
    //                 children: [
    //                   // Card
    //                   Positioned(
    //                     top: 40,
    //                     child: Container(
    //                       width: 160,
    //                       height: 170,
    //                       padding: const EdgeInsets.only(
    //                           top: 40, left: 12, right: 12, bottom: 16),
    //                       decoration: BoxDecoration(
    //                         color: Colors.white,
    //                         borderRadius: BorderRadius.circular(20),
    //                         boxShadow: const [
    //                           BoxShadow(
    //                             color: Color(0x14000000),
    //                             blurRadius: 6,
    //                             offset: Offset(0, 2),
    //                           ),
    //                         ],
    //                       ),
    //                       child: Column(
    //                         children: [
    //                           Text(star['name'] ?? '',
    //                               textAlign: TextAlign.center,
    //                               style: GoogleFonts.mavenPro(
    //                                   fontSize: 14,
    //                                   fontWeight: FontWeight.w600,
    //                                   color: const Color(0xFF202831))),
    //                           const SizedBox(height: 4),
    //                           Text(star['followers'] ?? '',
    //                               textAlign: TextAlign.center,
    //                               style: GoogleFonts.mavenPro(
    //                                   fontSize: 12,
    //                                   fontWeight: FontWeight.w500,
    //                                   color: const Color(0xFF5B6F84))),
    //                           const SizedBox(height: 10),
    //                           Container(
    //                             decoration: BoxDecoration(
    //                               gradient: const LinearGradient(
    //                                 colors: [
    //                                   Color(0xFF3A86FF),
    //                                   Color(0xFF06D6A0)
    //                                 ], // Blue to Teal gradient
    //                                 begin: Alignment.centerLeft,
    //                                 end: Alignment.centerRight,
    //                               ),
    //                               borderRadius: BorderRadius.circular(12),
    //                               boxShadow: [
    //                                 BoxShadow(
    //                                   color: Colors.black.withOpacity(0.1),
    //                                   blurRadius: 4,
    //                                   offset: const Offset(0, 2),
    //                                 ),
    //                               ],
    //                             ),
    //                             child: ElevatedButton(
    //                               style: ElevatedButton.styleFrom(
    //                                 backgroundColor: Colors.transparent,
    //                                 shadowColor: Colors.transparent,
    //                                 shape: RoundedRectangleBorder(
    //                                   borderRadius: BorderRadius.circular(12),
    //                                 ),
    //                                 padding: const EdgeInsets.symmetric(
    //                                     horizontal: 24, vertical: 12),
    //                               ),
    //                               onPressed: () {
    //                                 // Handle follow action
    //                               },
    //                               child: const Text(
    //                                 "Join",
    //                                 style: TextStyle(
    //                                   fontSize: 16,
    //                                   color: Colors.white,
    //                                   fontWeight: FontWeight.w600,
    //                                 ),
    //                               ),
    //                             ),
    //                           ),
    //                         ],
    //                       ),
    //                     ),
    //                   ),
    //
    //                   // Avatar Image with white border
    //                   Container(
    //                     width: 80, // consistent width and height
    //                     height: 80,
    //                     padding: const EdgeInsets.all(4),
    //                     decoration: const BoxDecoration(
    //                       color: Colors.white,
    //                       borderRadius: BorderRadius.all(Radius.circular(40)),
    //                     ),
    //                     child: ClipOval(
    //                       child: Image.asset(
    //                         star['image'],
    //                         fit: BoxFit
    //                             .contain, // 🔥 Fills the circle without padding space
    //                       ),
    //                     ),
    //                   ),
    //                 ],
    //               ),
    //             );
    //           },
    //         ),
    //       ),
    //     ],
    //   ),
    // );
  }
// }
