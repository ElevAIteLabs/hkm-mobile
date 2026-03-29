import 'package:easy_localization/easy_localization.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:hkmcommunity.app/screens/profilepage/feedbackpage.dart';
import 'package:hkmcommunity.app/screens/profilepage/profileSettings/accouts&profile/accounts_profile_page.dart';
import 'package:hkmcommunity.app/screens/profilepage/profileSettings/myeventbookings/myeventbooking_page.dart';
import 'package:hkmcommunity.app/screens/profilepage/savedposts/savedfeeds.dart';
import 'package:hkmcommunity.app/screens/signUp/signupDetails/DevotionalSelfieScreen.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sizer/sizer.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../services/review_service.dart';

import '../../api_service/user_api_service.dart';
import '../../change_language/language_selection_page.dart';
import '../../constants/constants.dart';
import '../../constants/imageConstant.dart';
import '../../globla_function/globalFunctions.dart';
import '../homePage/upcomingEvents/fav_events.dart';
import '../responsive.dart';
import 'notification_settings/notification_settings.dart';
class ProfileSettings extends StatefulWidget {
  const ProfileSettings({super.key});

  @override
  State<ProfileSettings> createState() => _ProfileSettingsState();
}

class _ProfileSettingsState extends State<ProfileSettings> {

  Widget _buildItem(BuildContext ctx, String icon, String text,
      VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: 12, horizontal: 16),
        child: Row(
          children: [
            Image.asset(icon, width: 34, height: 34),
            SizedBox(width: 1.5.w),
            Text(text, style: GoogleFonts.mavenPro(
                fontSize: isTab(ctx) ? 10.sp : 12.sp,
                color: tBlack1,
                fontWeight: FontWeight.w500)),
          ],
        ),
      ),
    );
  }

  Widget _buildSection(BuildContext ctx, List<Widget> items) {
    return Container(
      margin: EdgeInsets.symmetric(vertical: 0.2.h),
      decoration: BoxDecoration(
        color: tWhite,
        borderRadius: BorderRadius.circular(0),
        boxShadow: [
          BoxShadow(
            color: tdropShadow.withOpacity(0.04), // subtle shadow
            spreadRadius: 0,
            blurRadius: 10,
            offset: Offset(0, 4), // horizontal & vertical movement
          ),
        ],
      ),
      child: Column(children: items),
    );
  }
bool isLoggingOut = false;
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: appBackgroundColour,
        appBar: AppBar(
          automaticallyImplyLeading: false,
          scrolledUnderElevation: 0.0,
          backgroundColor:appBgColor,
          leading: Padding(
            padding: const EdgeInsets.all(8.0),
            child: InkWell(
              onTap: () => Navigator.pop(context
              ),
              child: Image.asset(
                'assets/icons/back_appbar.png',
                height: 20,
                width: 20,
              ),
            ),
          ),
          title: Row(
            children: [

              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("Profile_Settings".tr(),
                      style: GoogleFonts.poppins(
                          color: Colors.black,
                          fontWeight: FontWeight.w500,
                          fontSize: isTab(context) ? 14.sp : 16.sp)),

                ],
              ),
            ],
          ),

          
        ),
      body: SafeArea(
        bottom: false,
        child: Padding(
          padding: EdgeInsets.only(bottom: 2.h),
          child: SingleChildScrollView(
            child: Column(
              children: [
                _buildSection(context, [
                  _buildItem(context, Images.EventBookings,
                      'My_Event_Bookings'.tr(), () {
                        Estu.navigateTo(context, MyeventbookingPage());
                      }),
                  _buildItem(
                      context, Images.FavEvents, 'Favorites_Events'.tr(), (){
                    Estu.navigateTo(context, WishlistScreen());
                  }),


                  _buildItem(context, Images.FavEvents, 'Saved_Posts'.tr(), () {
                    Estu.navigateTo(context, Savedfeeds());
                  }),
                ]),
                _buildSection(context, [
                  _buildItem(context, Images.AccountProfile,
                      'Account_&_Profile'.tr(), () {
                        Estu.navigateTo(context, AccountAndProfilePage());
                      }),
                ]),
                _buildSection(context, [
                  _buildItem(context, Images.AccountProfile,
                      'Notification_Settings'.tr(), () {
                        Estu.navigateTo(context, NotificationSettingsPage());
                      }


                  )   ]),
                _buildSection(context, [
                  _buildItem(context, Images.AccountProfile,
                      'Change_language'.tr(), () {
                        Estu.navigateTo(context, LanguageSelectionScreen( fromHomePage:true));
                      }
                  )]),
                _buildSection(context, [
                  _buildItem(context, Images.AccountProfile,
                      'Feedback'.tr(), () {
                      Estu.navigateTo(context, FeedbackPageStyled());
                      }
                  )]),
                _buildSection(context, [
                  Padding(
                    padding: EdgeInsets.only(left: 18, top: 16, bottom: 8),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.start,
                      children: [
                        Text("More_Options".tr(), style: GoogleFonts.mavenPro(
                            fontSize: isTab(context) ? 12.sp : 14.sp,
                            fontWeight: FontWeight.w400,
                            color: tGrey)),
                      ],
                    ),
                  ),
                  _buildItem1(context, Images.AboutUs, 'Enjoying the app? Rate us on Play Store', () =>
                      ReviewService.openStoreListing()),
                  _buildItem1(context, Images.AboutUs, 'About_Us'.tr(), () =>
                      _launchURL('https://hkmhyderabad.org/about-hkm')),
                  _buildItem1(context, Images.ClipBoard, 'Privacy_Policy'.tr(), () =>
                      _launchURL(PRIVACYPOLICY)),
                  _buildItem1(context, Images.ClipBoard, 'Terms_and_Conditions'.tr(), () =>
                      _launchURL(TERM_AND_CONDITION)),

                ]),

                SizedBox(height: 1.h),

 ElevatedButton.icon(
  onPressed: isLoggingOut // disable button when logging out
      ? null
      : () async {
          final shouldLogout = await showDialog<bool>(
            context: context,
            builder: (context) => AlertDialog(
              backgroundColor: Colors.white,
              title: Text('Confirm_Logout'.tr()),
              content: Text('Are_you_sure_you_want_to_logout?'.tr()),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(false),
                  child: Text('No'.tr()),
                ),
                TextButton(
                  onPressed: () => Navigator.of(context).pop(true),
                  child: Text(
                    'Yes'.tr(),
                    style: TextStyle(color: Colors.red),
                  ),
                ),
              ],
            ),
          );

          if (shouldLogout == true) {
            setState(() {
              isLoggingOut = true;  // start loader & disable button
            });

            // Call your logout API
            final response = await UserAPI().Logout(context);

            setState(() {
              isLoggingOut = false; // stop loader & re-enable button if needed
            });

            if (response != null && response['success'] == true) {
              final prefs = await SharedPreferences.getInstance();
              await prefs.remove('auth_token');
              await prefs.remove('authCode');
              await FirebaseAuth.instance.signOut();
              await GoogleSignIn().signOut();

              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Logout successful')),
              );

              Navigator.of(context).pushReplacement(
                MaterialPageRoute(
                  builder: (context) =>
                      LanguageSelectionScreen(fromHomePage: false),
                ),
              );
            } else {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(response?['message'] ?? 'Logout failed')),
              );
            }
          } else {
            print('Logout canceled');
          }
        },
  icon: isLoggingOut // show loader icon when logging out
      ? SizedBox(
          width: 24,
          height: 24,
          child: CircularProgressIndicator(
            strokeWidth: 2,
            color: skite, // or any color you want for the loader 
          ),
        )
      : Image.asset(Images.Logout, width: 24, height: 24),
  label: Text(
    isLoggingOut ? 'Logging out...'.tr() : 'Logout'.tr(),
    style: GoogleFonts.mavenPro(
      fontSize: isTab(context) ? 10.sp : 12.sp,
      fontWeight: FontWeight.w500,
    ),
  ),
  style: ElevatedButton.styleFrom(
    foregroundColor: skite,
    backgroundColor: Colors.white,
    elevation: 2,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(10),
    ),
    padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 24),
  ),
),

                SizedBox(height: 6.h),
                Text("Version:".tr() + "0.2",
                    style: GoogleFonts.inter(fontSize: 14, color: Colors.grey)),
                SizedBox(height: 2.h),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildItem1(BuildContext ctx, String icon, String text,
      VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
        child: Row(
          children: [
            Image.asset(icon, width: 24, height: 24), // smaller icon
            SizedBox(width: 12),
            Text(text, style: GoogleFonts.mavenPro(
                fontSize: isTab(ctx) ? 10.sp : 12.sp,
                fontWeight: FontWeight.w400,
                color: tGrey)),
          ],
        ),
      ),
    );
  }
  void _launchURL(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else {
      throw 'Could not launch $url';
    }
  }

}