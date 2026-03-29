import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hkmcommunity.app/constants/constants.dart';
import 'package:sizer/sizer.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../constants/imageConstant.dart';
import '../../../responsive.dart';

class AccountDeletionPage extends StatelessWidget {
  const AccountDeletionPage({Key? key}) : super(key: key);

  // Helper to launch email client
  Future<void> _sendEmail() async {
    final Uri emailUri = Uri(
      scheme: 'mailto',
      path: 'techsupport@hkmhyderabad.org',
      query: 'subject=Account Deletion Request&body=My registered email is: ',
    );
    if (await canLaunchUrl(emailUri)) {
      await launchUrl(emailUri);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
       appBar: AppBar(
        backgroundColor: appScaffoldBg,
        scrolledUnderElevation: 0,
        leading: Padding(
          padding: const EdgeInsets.all(8.0),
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
          'Account Deletion Request'.tr(), // ✅ localized
          style: GoogleFonts.signika(
            fontSize: isTab(context) ? 12.sp : 14.sp,
            fontWeight: FontWeight.w600,
            color: BlackColour,
          ),
        ),
      ),
      // appBar: AppBar(
      //   title: const Text('Account Deletion Request'),
      // ),
      body: Container(
         decoration: BoxDecoration(
                  color: tWhite,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: appDropShadowColor.withOpacity(0.05),
                      blurRadius: 6,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
                Text(
                "We're sorry to see you go!",
              style: GoogleFonts.mavenPro(
                fontSize: isTab(context)? 14.sp : 16.sp,
                fontWeight: FontWeight.w800,
                color: tBlack,
              ),
              ),
              const SizedBox(height: 18),
                Text(
                "To delete your account and all associated data, please contact our support team:",
             style: GoogleFonts.mavenPro(
                fontSize: isTab(context)? 10.sp : 12.sp,
                fontWeight: FontWeight.w500,
                color: tBlack,
              ),
              ),
              const SizedBox(height: 18),
              Row(
                children: [
                  const Icon(Icons.email, color: Colors.blue),
                  const SizedBox(width: 9),
                  const Text(
                    "techsupport@hkmhyderabad.org",
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.blue,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
                Text(
                'Subject: Account Deletion Request',
                style:   GoogleFonts.mavenPro(
                fontSize: isTab(context)? 10.sp : 12.sp,
                fontWeight: FontWeight.w500,
                color: tBlack,
              ),
              ),
              const SizedBox(height: 6),
              const Text(
                "Include your registered email address in the email.",
              ),
              const SizedBox(height: 26),
              ElevatedButton.icon(
                onPressed: _sendEmail,
                icon: const Icon(Icons.send),
                label: const Text('Contact Support'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: tPrimaryColor,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 28),
                ),
              ),
              const SizedBox(height: 32),
                Text(
                "• We will process your request within 48 hours.\n"
                "• You will receive a confirmation once your account is permanently deleted.",
              style: GoogleFonts.mavenPro(
                fontSize: isTab(context)? 10.sp : 12.sp,
                fontWeight: FontWeight.w500,
                color: tBlack,
              ),
              ),
              const Spacer(),
                Text(
                "If you have any questions or need assistance, feel free to reach out to our support team.",
              style: GoogleFonts.mavenPro(
                fontSize: isTab(context)? 10.sp : 12.sp,
                fontWeight: FontWeight.w500,
                color: tBlack,
              ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
