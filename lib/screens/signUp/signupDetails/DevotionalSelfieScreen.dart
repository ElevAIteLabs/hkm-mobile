import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hkmcommunity.app/api_service/user_api_service.dart';
import 'package:hkmcommunity.app/screens/signUp/signupDetails/welcome_page.dart';
import 'package:image_picker/image_picker.dart';
import 'package:sizer/sizer.dart';
import 'package:easy_localization/easy_localization.dart';
import '../../../cameraScreen/camera_page.dart';
import '../../../constants/constants.dart';
import '../../../constants/imageConstant.dart';
import '../../../globalwidget/global_text.dart';
import '../../responsive.dart';

class DevotionalSelfieScreen extends StatefulWidget {
  @override
  _DevotionalSelfieScreenState createState() => _DevotionalSelfieScreenState();
}

class _DevotionalSelfieScreenState extends State<DevotionalSelfieScreen> {
  File? _profileImage;

  Future<void> _pickImage() async {
    final ImagePicker picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      setState(() {
        _profileImage = File(pickedFile.path);
      });
    }
  }

  void _updateImage() async {
    final response = await UserAPI().updateImage(context, _profileImage!);
    if (response['success'] == true) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Profile_Photo_Uploaded'.tr())), // ✅ localized
      );
      // await _fetchProfile();
      //
      // // ✅ Notify globally
      // profileAvatarNotifier.value = _profileAvatarUrl;

      Navigator.pop(context);
    }
  }
  @override
  Widget build(BuildContext context) {

    return WillPopScope(

        onWillPop: () async {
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
          SystemNavigator.pop(); // Closes the app on Android
        } else if (Platform.isIOS) {
          exit(0); // Force quit on iOS (not recommended by Apple)
        }
      }

      return false; // Prevent default pop behavior
    },

    child: Scaffold(
      backgroundColor: appBackgroundColour,
      appBar: AppBar(
        backgroundColor: appBackgroundColour,
        scrolledUnderElevation: 0,
        leading: Padding(
          padding: EdgeInsets.all(8.0),
          child: InkWell(
            onTap: () async {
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
                  SystemNavigator.pop();
                } else if (Platform.isIOS) {
                  exit(0);
                }
              }
            },
            // },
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
          padding: EdgeInsets.all(14.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: 3.h),
              TextWidget(
                text: "Capture_Your_Devotional_Selfie".tr(),
                fontSize: isTab(context) ? 17.sp : 19.sp,
                fontWeight: FontWeight.w700,
                fontFamily: AppFontFamily.mavenPro,
                color: appbodarColour,
              ),
              SizedBox(height: 1.h),
              TextWidget(
                text: "Let_others_recognize_you_in_the_community.".tr(),
                fontSize: isTab(context) ? 9.sp : 11.sp,
                fontWeight: FontWeight.w500,
                fontFamily: AppFontFamily.mavenPro,
                color: tGrey,
              ),
              SizedBox(height: 5.h),
              Center(
                child: TextWidget(
                  text: "Capture_Photo".tr(),
                  fontSize: isTab(context) ? 11.sp : 13.sp,
                  fontWeight: FontWeight.w500,
                  fontFamily: AppFontFamily.mavenPro,
                  color: appPrimaryTextColour,
                ),
              ),
              SizedBox(height: 5.h),
              GestureDetector(
                onTap: () async {
                  final imagePath = await Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => CustomCameraScreen()),
                  );
                  if (imagePath != null && mounted) {
                    setState(() {
                      _profileImage = File(imagePath);
                    });
                  }
                },
                child: Column(
                  children: [
                    Center(
                      child: ClipOval(
                        child: Container(
                          height: 28.h,
                          width: 43.w,
                          color: skite.withOpacity(0.03),
                          child: _profileImage == null
                              ? Center(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Image.asset(
                                  Images.camera,
                                  height: 6.h,
                                  width: 9.w,
                                  fit: BoxFit.contain,
                                ),
                                SizedBox(height: 0.4.h),
                                TextWidget(
                                  text: "Camera".tr(),
                                  fontSize: isTab(context) ? 11.sp : 13.sp,
                                  fontWeight: FontWeight.w500,
                                  fontFamily: AppFontFamily.mavenPro,
                                  color: appPrimaryTextColour,
                                ),
                              ],
                            ),
                          )
                              : ClipOval(
                            child: Transform(
                              alignment: Alignment.center,
                              transform: Matrix4.rotationY(3.1415926535),
                              child: Image.file(
                                _profileImage!,
                                fit: BoxFit.cover,
                                width: 29.w,
                                height: 30.h,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    SizedBox(height: 5.h),
                    Center(
                      child: InkWell(
                        onTap: () {
                          _pickImage();
                        },
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            TextWidget(
                              text: "Upload_From_Gallary".tr(),
                               fontSize:
                              isTab(context) ? 11.sp : 13.sp,
                                fontWeight: FontWeight.w500,
                                color: appbodarColour,
                              ),
                            SizedBox(width: 2.w),
                            Image.asset(
                              Images.GallaryIcon2,
                              height: isTab(context) ? 4.h : 4.h,
                              width: isTab(context) ? 4.w : 4.w,
                            ),
                           ] ),
                      ),
                    ),
                    // SizedBox(height: 1.h),





                    // TextWidget(
                    //   text: "Only_a_selfie_is_allowed_to_keep_it_simple_and_pure.".tr(),
                    //   fontSize: isTab(context) ? 7.sp : 9.sp,
                    //   fontWeight: FontWeight.w400,
                    //   fontFamily: AppFontFamily.mavenPro,
                    //   color: tGrey,
                    // ),
                  ],
                ),
              ),
              SizedBox(height: 2.h),
              Center(
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 4.w),
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: appbodarColour,
                      minimumSize: Size(190.sp, 37.sp),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    onPressed: () async {
                      if (_profileImage == null) {
                        final imagePath = await Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => CustomCameraScreen()),
                        );
                        if (imagePath != null && mounted) {
                          setState(() {
                            _profileImage = File(imagePath);
                          });
                        }
                      } else {
                        final response = await UserAPI().updateImage(context, _profileImage!);
                        if (response['success'] == true) {
                          Navigator.pushReplacement(
                            context,
                            MaterialPageRoute(builder: (context) => WelcomePage()),
                          );
                        } else {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text('Image_upload_failed._Please_try_again.'.tr())),
                          );
                        }
                      }
                    },
                    child: Text(
                      _profileImage == null ? "Take_Selfie".tr() : "Continue".tr(),
                      style: TextStyle(
                        fontSize: isTab(context) ? 11.sp : 13.sp,
                        color: appWhiteColour,
                      ),
                    ),
                  ),
                ),
              ),
              SizedBox(height: 3.h),
              Center(
                child: TextButton(
                  onPressed: () {
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(builder: (context) => WelcomePage()),
                    );
                  },
                  child: Text(
                    "Skip".tr(),
                    style: TextStyle(
                      fontSize: isTab(context) ? 11.sp : 13.sp,
                      fontWeight: FontWeight.w500,
                      color: appbodarColour,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    ));
  }
}
