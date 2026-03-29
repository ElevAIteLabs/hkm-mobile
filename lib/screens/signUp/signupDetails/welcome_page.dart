import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:sizer/sizer.dart';

import '../../../api_service/user_api_service.dart';
import '../../../bottom_navigation_bar/bottom_navigation_bar.dart';
import '../../../constants/constants.dart';
import '../../../constants/imageConstant.dart';
import '../../../globalwidget/button.dart';
import '../../../globalwidget/global_text.dart';
import '../../../globla_function/globalFunctions.dart';
import '../../responsive.dart';
import 'package:easy_localization/easy_localization.dart';
class WelcomePage extends StatefulWidget {
const WelcomePage({super.key});

@override
State<WelcomePage> createState() => _WelcomePageState();
}

class _WelcomePageState extends State<WelcomePage> {
  String? _name;
  Future<void> _fetchProfile() async {
    final response = await UserAPI().UpdateProfileApi(context);
    if (response != null && response['success'] == true) {
      setState(() {
        _name = response['data']['name']?? "";
      });
    }
  }
  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    _fetchProfile();
  }
  @override
  Widget build(BuildContext context) {

    return WillPopScope(

        onWillPop: () async {
      final shouldExit = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          backgroundColor: appWhiteColour,
          title: Text("Exit App"),
          content: Text("Are you sure you want to exit the app?"),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: Text("Cancel"),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: Text("Exit"),
            ),
          ],
        ),
      );

      if (shouldExit == true) {
        if (Platform.isAndroid) {
          SystemNavigator.pop(); // Closes the app on Android
        } else if (Platform.isIOS) {
          exit(0); // Force quit on iOS (not recommended by Apple)
        }
      }

      return false; // Prevent default pop behavior
    },

    child:Scaffold(
      backgroundColor: appWhiteColour,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 4.w),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SizedBox(height: 1.h),

                  Image.asset(
                    Images.welcomepng,
                    height: 45.h,
                    width: 65.w,
                    fit: BoxFit.cover,
                  ),

                  SizedBox(height: 5.h),

                  TextWidget(
                    text: "Hare_Krishna!".tr(),
                    fontSize: isTab(context) ? 14.sp : 16.sp,
                    fontWeight: FontWeight.w500,
                    fontFamily: AppFontFamily.mavenPro,
                    color: tGrey,
                  ),

                  TextWidget(
                    text: _name.toString(), // This is likely dynamic; keep as-is or localize if needed
                    fontSize: isTab(context) ? 15.sp : 17.sp,
                    fontWeight: FontWeight.w500,
                    fontFamily: AppFontFamily.mavenPro,
                    color: appBlue50Colour,
                  ),

                  SizedBox(height: 2.h),

                  TextWidget(
                    text: "Welcome_To_The_HKM_Community!".tr(),
                    fontSize: isTab(context) ? 16.sp : 18.sp,
                    fontWeight: FontWeight.w700,
                    fontFamily: AppFontFamily.signika,
                    color: Orange,
                    textAlign: TextAlign.center,
                  ),

                  TextWidget(
                    text: "A_space_to_grow,_share,_and_serve_together.".tr(),
                    fontSize: isTab(context) ? 10.sp : 12.sp,
                    fontWeight: FontWeight.w400,
                    fontFamily: AppFontFamily.mavenPro,
                    color: tGrey,
                    textAlign: TextAlign.center,
                  ),

                  SizedBox(height: 1.5.h),

                  TextWidget(
                    text: "Connect_with_fellow_devotees,_explore_spiritual_festivals,_and_deepen_your_Bhakti_journey.".tr(),
                    fontSize: isTab(context) ? 8.sp : 10.sp,
                    fontWeight: FontWeight.w400,
                    fontFamily: AppFontFamily.mavenPro,
                    color: tGrey,
                    textAlign: TextAlign.center,
                  ),

                  SizedBox(height: 5.h),

                  Center(
                    child: Button(
                      height: 5.5.h,
                      width: 60.w,
                      textcolor: appWhiteColour,
                      bottonText: 'Enter_To_Your_Divine_Space'.tr(),
                      onTap: (startLoading, stopLoading, btnState) {
                        startLoading();
                        Future.delayed(Duration(milliseconds: 300), () {
                          Estu.navigateTo(context, BottomNavigation());
                          stopLoading();
                        });
                      },
                    ),
                  ),

                  SizedBox(height: 1.h),

                  TextWidget(
                    text: "(Take_me_to_the_Community)".tr(),
                    fontSize: isTab(context) ? 7.sp : 9.sp,
                    fontWeight: FontWeight.w400,
                    fontFamily: AppFontFamily.mavenPro,
                    color: tGrey,
                    decoration: TextDecoration.underline,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    ));
  }
}
