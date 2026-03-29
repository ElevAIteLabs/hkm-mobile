import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hkmcommunity.app/screens/profilepage/profileSettings/accouts&profile/account_deletion_request_page.dart';
import 'package:hkmcommunity.app/screens/signUp/sign_up_page.dart';
import 'package:hkmcommunity.app/screens/signUp/signupDetails/basic_details.dart';
import 'package:sizer/sizer.dart';

import '../../../../constants/constants.dart';
import '../../../../constants/imageConstant.dart';
import '../../../../globla_function/globalFunctions.dart';
import '../../../responsive.dart';
import '../../../signUp/signupDetails/SpiritualFamily.dart';
import 'blocked_list_page.dart';
import 'edit_profile_Page.dart';

class AccountAndProfilePage extends StatelessWidget {
  const AccountAndProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: appScaffoldBg,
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
          'Account_&_Profile'.tr(), // ✅ localized
          style: GoogleFonts.signika(
            fontSize: isTab(context) ? 12.sp : 14.sp,
            fontWeight: FontWeight.w600,
            color: BlackColour,
          ),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
          
              // Container 1
              Container(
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
                child: Column(
                  children: [
                    _buildOption(context, 'Profile_Photo'.tr(), () {
                      Estu.navigateTo(context, EditProfilePhotoPage());
                    }),
                    _divider(),
                    _buildOption(context, 'Profile_Information'.tr(), () {
                      Estu.navigateTo(context, BasicDetailsScreen(isFromProfile: true));
                    }),
                    _divider(),
                    _buildOption(context, 'Change_Phone_Number'.tr(), () {
                      Estu.navigateTo(context, SignupScreen(isFromProfile: true));
                    }),
                    _divider(),
                    _buildOption(context, 'Spiritual_Information'.tr(), () {
                      Estu.navigateTo(context, SpiritualFamilyScreen( isFromProfile: true));
                    }),
                   
                  ],
                ),
              ),
                SizedBox(height: 0.8.h),
          
              // Container 2
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 6,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: _buildOption(context, 'Blocked_Accounts'.tr(), () {
                  Estu.navigateTo(context,  BlockedUsersPage());
                }),
              ),
                      SizedBox(height: 0.8.h),
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 6,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: _buildOption(context, 'Request for account deletion'.tr(), () {
                  Estu.navigateTo(context,  AccountDeletionPage());
                }),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _divider() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      height: 0.02.h,
      color: skite,
    );
  }

  Widget _buildOption(BuildContext context, String title, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
        child: Row(
          children: [
            Text(
              title,
              style: GoogleFonts.mavenPro(
                fontSize: isTab(context)? 10.sp : 12.sp,
                fontWeight: FontWeight.w500,
                color: tBlack,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
