import 'dart:io';
import 'dart:math';

import 'package:easy_localization/easy_localization.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:hkmcommunity.app/screens/signUp/signupGoogle_page.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sizer/sizer.dart';

import '../../api_service/user_api_service.dart';
import '../../change_language/language_selection_page.dart';
import '../../constants/constants.dart';
import '../../constants/imageConstant.dart';
import '../../globalwidget/button.dart';
import '../../globalwidget/global_text.dart';
import '../../globla_function/globalFunctions.dart';
import '../responsive.dart';
import 'otpScreen/otp_screen.dart';

class SignupScreen extends StatefulWidget {
  final bool isFromProfile;
  const SignupScreen({Key? key, this.isFromProfile = false}) : super(key: key);

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final TextEditingController _phoneController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool isLoading = false;
  String generateRandomKey(int length) {
    const chars = 'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789';
    Random rnd = Random();
    return String.fromCharCodes(Iterable.generate(
      length,
          (_) => chars.codeUnitAt(rnd.nextInt(chars.length)),
    ));
  }
  @override
  Widget build(BuildContext context) {

    return WillPopScope(

        onWillPop: () async {
          if (widget.isFromProfile) {
            return true;
          }

          final shouldExit = await showDialog<bool>(
            context: context,
            builder: (context) => AlertDialog(
              backgroundColor: appWhiteColour,
              title: Text("Exit_App".tr()), // ✅ Localized
              content: Text("Exit_App_Confirmation".tr()), // ✅ Localized
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(false),
                  child: Text("Cancel".tr()), // ✅ Localized
                ),
                TextButton(
                  onPressed: () => Navigator.of(context).pop(true),
                  child: Text("Exit".tr()), // ✅ Localized
                ),
              ],
            )
            ,
          );

          if (shouldExit == true) {
            if (Platform.isAndroid) {
              SystemNavigator.pop();
            } else if (Platform.isIOS) {
              exit(0);
            }
          }

          return false;
        },

    child: Scaffold(
      backgroundColor: appBackgroundColour,
      resizeToAvoidBottomInset: true,
      appBar: AppBar(
        scrolledUnderElevation: 0,
        backgroundColor: appBackgroundColour,
        leading: Padding(
          padding: EdgeInsets.all(8.0),
          child: InkWell(
            onTap: () async {
              if (widget.isFromProfile) {
                Navigator.pop(context);
              } else {
                final shouldExit = await showDialog<bool>(
                  context: context,
                  builder: (context) =>AlertDialog(
                    backgroundColor: appWhiteColour,
                    title: Text("Exit_App".tr()), // ✅ Localized
                    content: Text("Exit_App_Confirmation".tr()), // ✅ Localized
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.of(context).pop(false),
                        child: Text("Cancel".tr()), // ✅ Localized
                      ),
                      TextButton(
                        onPressed: () => Navigator.of(context).pop(true),
                        child: Text("Exit".tr()), // ✅ Localized
                      ),
                    ],
                  )
                  ,
                );

                if (shouldExit == true) {
                  if (Platform.isAndroid) {
                    SystemNavigator.pop();
                  } else if (Platform.isIOS) {
                    exit(0);
                  }
                }
              }
            },
            child: Image.asset(
              Images.backArrowIcon,
              height: 4.h,
              width: 4.w,
            ),
          ),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.only(
            left: 3.w,
            right: 4.w,

            bottom: MediaQuery.of(context).viewInsets.bottom + 16,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    Image.asset(
                      Images.hareKrishnaIcon,
                      height: 7.h,
                    ),
                  ],
                ),
              ),
              SizedBox(height: 2.h),
              TextWidget(
                text: "Hare_Krishna".tr(),
                fontSize: isTab(context) ? 20.sp : 22.sp,
                fontWeight: FontWeight.w700,
                fontFamily: AppFontFamily.signika,
              ),
              TextWidget(
                text: "Begin_Your_Spiritual_Journey".tr(),
                fontSize: isTab(context) ? 13.sp : 15.sp,
                fontWeight: FontWeight.w400,
                fontFamily: AppFontFamily.signika,
              ),
              Center(
                child: Padding(
                  padding: EdgeInsets.all(8.0),
                  child: Image.asset(
                    Images.krishnaIcon,
                    height: 35.h,
                    width: 72.w,
                  ),
                ),
              ),
              SizedBox(height: 2.h),
              TextWidget(
                text: "Verify_Your_Mobile_Number".tr(),
                fontSize: isTab(context) ? 14.sp : 16.sp,
                fontWeight: FontWeight.w600,
                fontFamily: AppFontFamily.signika,
                color: tBlack,
              ),
              SizedBox(height: 0.2.h),
              TextWidget(
                text: "Confirm_Mobile_Info".tr(),
                fontSize: isTab(context) ? 9.sp : 11.sp,
                fontWeight: FontWeight.w400,
                color: tGrey,
                fontFamily: AppFontFamily.mavenPro,
              ),
              SizedBox(height: 3.h),
              Form(
                key: _formKey,
                child: TextFormField(
                  controller: _phoneController,
                  keyboardType: TextInputType.phone,
                  maxLength: 10,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(10),
                  ],
                  decoration: InputDecoration(
                    hintText: "Enter_Mobile_Number".tr(),
                    hintStyle: GoogleFonts.mavenPro(
                      fontSize: isTab(context) ? 9.sp : 11.sp,
                      color: tGrey,
                    ),
                    filled: true,
                    fillColor: Colors.white,
                    contentPadding:
                    EdgeInsets.symmetric(vertical: 1.h, horizontal: 3.w),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                  ),
                  validator: (value) {
                    if (value == null ||
                        value.isEmpty ||
                        value.length != 10 ||
                        !RegExp(r'^[0-9]+$').hasMatch(value)) {
                      return 'Invalid_Mobile_Number'.tr();
                    }
                    return null;
                  },
                ),
              ),
              SizedBox(height: 4.h),
              Center(
                child: Button(
                  height: 6.h,
                  width: 60.w,
                  textcolor: tWhite,
                  bottonText: 'Get_OTP'.tr(),
                  onTap: (startLoading, stopLoading, btnState) {
                    if (_formKey.currentState!.validate()) {
                      startLoading();
                      Future.delayed(const Duration(milliseconds: 300),
                              () async {
                            try {
                              final mobile = _phoneController.text.trim();
                              final randomKey = generateRandomKey(6);
                              final response =
                              await UserAPI().sendOtp(context, mobile,randomKey);

                              if (response != null && response['success'] == true) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                        content:
                                        Text("OTP_Sent_Successfully".tr())));

                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => OtpVerificationScreen(

                                        mobileNumber: mobile,
                                        isFromProfile: widget.isFromProfile,
                                    ),
                                  ),
                                );
                                stopLoading();
                              } else {
                                showDialog(
                                  context: context,
                                  barrierDismissible: false,
                                  builder: (context) => AlertDialog(
                                    backgroundColor: Colors.white,
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                    title: Text(
                                      "This Phone Number already register with this  ${response?['data']['email'] ?? '****'.tr()} account ",
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    content: Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                                      children: [
                                        ElevatedButton(
                                          onPressed: () {
                                            // Navigator.pop(context); // close dialog
                                            // Navigate to edit number screen or go back
                                            Navigator.pop(context);
                                          },
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor: tBlue,
                                            padding: EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                                            shape: RoundedRectangleBorder(
                                              borderRadius: BorderRadius.circular(8),
                                            ),
                                          ),
                                          child: Text(
                                            'Edit Number',
                                            style: TextStyle(color: Colors.white),
                                          ),
                                        ),
                                        ElevatedButton(
                                          onPressed: () async {
                                            final response = await UserAPI().Logout(context);

                                            if (response != null && response['success'] == true) {
                                              // ✅ Clear stored credentials and logout
                                              final prefs = await SharedPreferences.getInstance();
                                              await prefs.remove('auth_token');
                                              await prefs.remove('authCode');
                                              await FirebaseAuth.instance.signOut();
                                              await GoogleSignIn().signOut();

                                              // ✅ Navigate to LanguageSelectionScreen
                                              Navigator.of(context).pushAndRemoveUntil(
                                                MaterialPageRoute(
                                                  builder: (context) => SignupgooglePage(),
                                                ),
                                                    (route) => false,
                                              );
                                            } else {
                                              // ❌ Show error popup instead of snackbar
                                              showDialog(
                                                context: context,
                                                builder: (context) => AlertDialog(
                                                  title: Text('Logout Failed'),
                                                  content: Text(response?['message'] ?? 'Something went wrong.'),
                                                  actions: [
                                                    TextButton(
                                                      onPressed: () => Navigator.of(context).pop(),
                                                      child: Text('OK'),
                                                    ),
                                                  ],
                                                ),
                                              );
                                            }
                                          },
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor: skite,
                                            padding: EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                                            shape: RoundedRectangleBorder(
                                              borderRadius: BorderRadius.circular(8),
                                            ),
                                          ),
                                          child: Text(
                                            'Back to login',
                                            style: TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w500),
                                          ),
                                        ),

                                      ],
                                    ),
                                  ),
                                );

                              }
                              stopLoading();
                            } catch (e) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                    content: Text("Something_Went_Wrong".tr())),
                              );
                              stopLoading();
                            }
                          });
                    }
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    ));
  }
}
