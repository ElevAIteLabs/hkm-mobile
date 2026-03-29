import 'dart:async';
import 'dart:math';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:pin_code_fields/pin_code_fields.dart';
import 'package:sizer/sizer.dart';
import 'package:sms_autofill/sms_autofill.dart';
import 'package:firebase_messaging/firebase_messaging.dart';

import '../../../api_service/user_api_service.dart';
import '../../../constants/constants.dart';
import '../../../constants/imageConstant.dart';
import '../../../globalwidget/button.dart';
import '../../../globalwidget/global_text.dart';
import '../../../globla_function/globalFunctions.dart';
import '../../profilepage/profileSettings/accouts&profile/accounts_profile_page.dart';
import '../../responsive.dart';
import '../signupDetails/basic_details.dart';
import '../signupDetails/SpiritualFamily.dart';
import '../../../bottom_navigation_bar/bottom_navigation_bar.dart';

class OtpVerificationScreen extends StatefulWidget {
  final String mobileNumber;
  final bool isFromProfile;

  const OtpVerificationScreen(
      {Key? key, required this.mobileNumber, this.isFromProfile = false})
      : super(key: key);

  @override
  State<OtpVerificationScreen> createState() => _OtpVerificationScreenState();
}

class _OtpVerificationScreenState extends State<OtpVerificationScreen>
    with CodeAutoFill {
  TextEditingController _otpController = TextEditingController();
  StreamController<ErrorAnimationType>? errorController;
  bool hasError = false;
  String currentText = "";
  final _formKey = GlobalKey<FormState>();
  int secondsRemaining = 30;
  late Timer _timer;
  bool isResendVisible = false;
  bool isLoading = false;

  String generateRandomKey(int length) {
    const chars =
        'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789';
    Random rnd = Random();
    return String.fromCharCodes(Iterable.generate(
      length,
      (_) => chars.codeUnitAt(rnd.nextInt(chars.length)),
    ));
  } // Add these changes to your existing code:

  @override
  void initState() {
    super.initState();
    errorController = StreamController<ErrorAnimationType>();
    startTimer();
    _getAppSignature(); // Add this
    //  _listenForCode(); // Add this (uncommented)
  }

// Add this method to get app signature
  Future<void> _getAppSignature() async {
    try {
      final signature = await SmsAutoFill().getAppSignature;
      print('App Signature for SMS: $signature');
    } catch (e) {
      print('Error getting app signature: $e');
    }
  }

// Add this method to listen for SMS
//   void _listenForCode() {
//     SmsAutoFill().listenForCode();
//   }

  @override
  void codeUpdated() {
    if (code != null && code!.length == 4) {
      setState(() {
        _otpController.text = code!;
        currentText = code!;
        hasError = false;
      });
      print('Auto-filled OTP: $code'); // Debug log
    }
  }

  @override
  void dispose() {
    _timer.cancel();
    errorController?.close();
    cancel(); // This cancels the SMS listener
    _otpController.dispose();
    super.dispose();
  }
  // @override
  // void codeUpdated() {
  //   if (code != null) {
  //     setState(() {
  //       _otpController.text = code!;
  //       currentText = code!;
  //       hasError = false;
  //     });
  //   }
  // }
  //
  // @override
  // void dispose() {
  //   _timer.cancel();
  //   errorController?.close();
  //   cancel();
  //   _otpController.dispose();
  //   super.dispose();
  // }

  void startTimer() {
    _timer = Timer.periodic(Duration(seconds: 1), (timer) {
      if (secondsRemaining == 0) {
        setState(() {
          isResendVisible = true;
        });
        timer.cancel();
      } else {
        setState(() {
          secondsRemaining--;
        });
      }
    });
  }

  String? validateOtp(String? value) {
    if (value == null || value.isEmpty) {
      return 'please_enter_otp'.tr();
    }
    if (value.length != 4) {
      return 'otp_must_be_4_digits'.tr();
    }
    return null;
  }

  void _navigateToAppropriateScreen(
      BuildContext context, Map<String, dynamic> userData) {
    if (userData['is_otp_verified'] == false) {
      Estu.navigateTo(
          context, OtpVerificationScreen(mobileNumber: widget.mobileNumber));
    } else if (userData['is_basic_details_added'] == false) {
      Estu.navigateTo(context, BasicDetailsScreen());
    } else if (userData['is_department_added'] == false) {
      Estu.navigateTo(context, SpiritualFamilyScreen());
    } else {
      Estu.navigateTo(context, BottomNavigation());
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: appBackgroundColour,
      appBar: AppBar(
        backgroundColor: appBackgroundColour,
        leading: Padding(
          padding: EdgeInsets.all(8.0),
          child: InkWell(
            onTap: () => Navigator.pop(context),
            child: Image.asset(
              Images.backArrowIcon,
              height: 4.h,
              width: 4.w,
            ),
          ),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 14, vertical: 0),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(height: isTab(context) ? 22 : 24),
                Text(
                  "otp_verification".tr(),
                  style: GoogleFonts.mavenPro(
                    fontSize: isTab(context) ? 20 : 22,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFFA753A9),
                  ),
                ),
                SizedBox(height: isTab(context) ? 3 : 5),
                Text(
                  "enter_otp_sent".tr(),
                  style: GoogleFonts.mavenPro(
                    fontSize: isTab(context) ? 12 : 14,
                    fontWeight: FontWeight.w500,
                    color: Color(0xFF5B6F84),
                  ),
                ),
                Text(
                  "+91 ${widget.mobileNumber}",
                  style: GoogleFonts.mavenPro(
                    fontSize: isTab(context) ? 12 : 14,
                    fontWeight: FontWeight.w500,
                    color: Color(0xFF5B6F84),
                  ),
                ),
                SizedBox(height: isTab(context) ? 40 : 42),
                PinCodeTextField(
                  appContext: context,
                  blinkDuration: Duration(milliseconds: 500),
                  cursorColor: tPrimaryColor,
                  cursorHeight: isTab(context) ? 20 : 22,
                  length: 4,
                  obscureText: false,
                  animationType: AnimationType.fade,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  validator: validateOtp,
                  pinTheme: PinTheme(
                    shape: PinCodeFieldShape.box,
                    borderRadius: BorderRadius.circular(12),
                    fieldHeight: isTab(context) ? 48 : 50,
                    fieldWidth: isTab(context) ? 48 : 50,
                    inactiveColor: appWhiteColour,
                    inactiveFillColor: appWhiteColour,
                    activeFillColor: appWhiteColour,
                    selectedFillColor: appWhiteColour,
                    selectedColor: appWhiteColour,
                    activeColor: hasError ? Colors.red : appWhiteColour,
                    borderWidth: hasError ? 2 : 1,
                  ),
                  textStyle: TextStyle(
                    color: tPrimaryColor,
                    fontWeight: FontWeight.bold,
                    fontSize: isTab(context) ? 12 : 14,
                  ),
                  animationDuration: Duration(milliseconds: 300),
                  controller: _otpController,
                  enableActiveFill: true,
                  errorAnimationController: errorController,
                  onChanged: (value) {
                    setState(() {
                      currentText = value;
                      if (hasError && value.length == 4) {
                        hasError = false;
                      }
                    });
                  },
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                ),
                SizedBox(height: isTab(context) ? 6 : 8),
                if (hasError)
                  TextWidget(
                    text: "invalid_otp".tr(),
                    color: Colors.red,
                    fontSize: isTab(context) ? 12 : 14,
                    fontWeight: FontWeight.w500,
                  ),
                SizedBox(height: isTab(context) ? 14 : 16),
                Center(
                  child: isResendVisible
                      ? InkWell(
                          onTap: () async {
                            setState(() {
                              secondsRemaining = 30;
                              isResendVisible = false;
                              hasError = false;
                            });
                            startTimer();
                            final randomKey = generateRandomKey(6);
                            try {
                              await UserAPI().sendOtp(
                                  context, widget.mobileNumber, randomKey);

                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                    content:
                                        Text("otp_sent_successfully".tr())),
                              );
                            } catch (e) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                    content: Text("failed_to_send_otp".tr())),
                              );
                            }
                          },
                          child: TextWidget(
                            text: "resend_otp".tr(),
                            color: appBlue50Colour,
                            fontWeight: FontWeight.w500,
                            fontSize: 13,
                          ),
                        )
                      : TextWidget(
                          text:
                              "${"resend_otp_in".tr()} [ ${secondsRemaining.toString().padLeft(2, '0')} ${"seconds".tr()} ]",
                          color: Colors.grey,
                          fontWeight: FontWeight.normal,
                          fontSize: 14,
                        ),
                ),
                SizedBox(height: isTab(context) ? 40 : 42),
                Button(
                  height: 6.h,
                  width: isTab(context) ? 40.w : 60.w,
                  textcolor: tWhite,
                  bottonText: 'verify_otp'.tr(),
                  onTap: (startLoading, stopLoading, btnState) async {
                    if (_formKey.currentState!.validate()) {
                      var otp = _otpController.text.trim();
                      if (otp.length != 4) {
                        setState(() {
                          hasError = true;
                        });
                        errorController?.add(ErrorAnimationType.shake);
                        return;
                      }

                      FirebaseMessaging _firebaseMessaging =
                          FirebaseMessaging.instance;
                      _firebaseMessaging.getToken().then((token) async {
                        startLoading();
                        final response = await UserAPI().verifyOtp(
                            context, widget.mobileNumber, otp, token!);

                        if (response['success'] == true) {
                          setState(() {
                            hasError = false;
                          });
                          if (widget.isFromProfile == true) {
                            Navigator.popUntil(
                                context, (route) => route.isFirst);
                            //Estu.navigateTo(context, AccountsProfilePage());
                          } else {
                            // Navigate to appropriate screen based on user completion status
                            final userData =
                                response['data'] ?? response['user'] ?? {};
                            _navigateToAppropriateScreen(context, userData);
                          }

                          stopLoading();
                        } else {
                          setState(() {
                            hasError = true;
                            stopLoading();
                          });
                          errorController?.add(ErrorAnimationType.shake);
                          final errorMessage = response['message'] ??
                              'otp_verification_failed'.tr();
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text(errorMessage)),
                          );
                        }
                      });
                    }
                  },
                ),
                SizedBox(height: isTab(context) ? 42 : 44),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
