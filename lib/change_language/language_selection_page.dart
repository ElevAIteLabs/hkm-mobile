import 'dart:io';

import 'package:figma_squircle/figma_squircle.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:easy_localization/easy_localization.dart' hide TextDirection;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sizer/sizer.dart';

import '../bottom_navigation_bar/bottom_navigation_bar.dart';
import '../constants/constants.dart';
import '../constants/imageConstant.dart';
import '../globalwidget/global_text.dart';
import '../screens/introScreens/intro_page.dart';
import '../screens/responsive.dart';
import '../screens/signUp/sign_up_page.dart';
// Import your navigation screens
// import 'package:nacl_managment_app/view/homeScreen/homeScreen.dart';
// import 'package:nacl_managment_app/views/homePage/home_screen.dart';
// import 'package:nacl_managment_app/views/loginPage/login_page.dart';
class LanguageSelectionScreen extends StatefulWidget {
  final bool fromHomePage;

  // Constructor with optional parameter
  LanguageSelectionScreen({Key? key, required this.fromHomePage}) : super(key: key);

  @override
  _LanguageSelectionScreenState createState() => _LanguageSelectionScreenState();
}
class _LanguageSelectionScreenState extends State<LanguageSelectionScreen> {
  String selectedLanguage = 'English';
  bool _isLoading = false;  // Add this in your widget state class

  Locale selectedLocale = const Locale('en'); // Default to English

  @override
  void initState() {
    super.initState();
    // Set the initial locale
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.setLocale(selectedLocale);
    });
  }
  void _setLanguage(String language, Locale locale) async {
    await context.setLocale(locale); // Set the locale
    setState(() {
      selectedLanguage = language;
      selectedLocale = locale;
    });


    await context.setLocale(locale);
  }

  @override
  Widget build(BuildContext context) {
    final height = MediaQuery.of(context).size.height;

    return WillPopScope(

        onWillPop: () async {
          if (widget.fromHomePage== true) {
            return true; // Allow back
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

        child:Scaffold(
     appBar:   widget.fromHomePage== true?
      AppBar(
      
            scrolledUnderElevation: 0,
            backgroundColor: appBackgroundColour,
            automaticallyImplyLeading: false,
            leading: Padding(
              padding: EdgeInsets.all(8.0),
              child: InkWell(
                onTap: () async {
                  if (widget.fromHomePage== true) {
                    Navigator.pop(context);
                  } else {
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
            title: TextWidget(
              text: "Language_page".tr(),
              fontSize: isTab(context) ? 15.sp : 17.sp,
              fontWeight: FontWeight.w700,
              fontFamily: AppFontFamily.mavenPro,
              color: appbodarColour,
            ),
          )
 
 
 : AppBar(
  automaticallyImplyLeading: false,
    scrolledUnderElevation: 0,
            backgroundColor: appBackgroundColour,
  centerTitle: true,
    title: TextWidget(
              text: "Language_page".tr(),
              fontSize: isTab(context) ? 15.sp : 17.sp,
              fontWeight: FontWeight.w700,
              fontFamily: AppFontFamily.mavenPro,
              color: appbodarColour,
            ),
 ),
      body: Stack(
        children: [
          SizedBox(
            height: height * 0.8.h,
            width: double.infinity,
            child: Image.asset('assets/images/lang-page-bg.png',
                fit: BoxFit.cover),
          ),
    
          // Foreground content
          Align(
            alignment: Alignment.bottomCenter,
            child: Container(
              width: double.infinity,
              padding: EdgeInsets.symmetric(horizontal: 2.w, vertical: 3.h),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    appBlueColour.shade50,
                    appWhiteColour.withOpacity(0.9),
                  ],
                ),
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(30),
                  topRight: Radius.circular(30),
                ),
                border: Border.all(
                  color: appWhiteColour,
                  width: 0.1.w,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Black26,
                    blurRadius: 4,
                    offset: Offset(0, 3),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    selectedLocale.languageCode == 'en'
                        ? "Please choose your language"
                        : "దయచేసి మీ భాషను ఎంచుకోండి",
                    style: GoogleFonts.signika(
                      fontWeight: FontWeight.w500,
                      fontSize: isTab(context) ? 17.sp : 19.sp,
                    ),
                  ),
                  SizedBox(height: 1.h),
                  Text(
                    selectedLocale.languageCode == 'en'
                        ? "Let the path of Bhakti unfold in the language of your soul"
                        : "భక్తి మార్గం మీ ఆత్మ భాషలో విశదీకరించబడనివ్వండి",
                    textAlign: TextAlign.center,
                    style: GoogleFonts.mavenPro(
                      fontWeight: FontWeight.w400,
                      fontSize: isTab(context) ? 10.sp : 12.sp,
                    ),
                  ),
                  SizedBox(height: 2.h),
    
                  // Language selection row
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _languageButton("తెలుగు (Telugu)", const Locale('te')),
                      _languageButton("English", const Locale('en')),
                    ],
                  ),
    
                  // If you want to add Arabic option, uncomment below:
                  // SizedBox(height: 2.h),
                  // _languageButton("العربية (Arabic)", const Locale('ar')),
    
                  SizedBox(height: 4.5.h),
                 ElevatedButton(
  onPressed: _isLoading
      ? null
      : () async {
          setState(() {
            _isLoading = true;
          });

          // Save selected language code
          SharedPreferences prefs = await SharedPreferences.getInstance();
          await prefs.setString('selected_language', selectedLocale.languageCode);

          print('Saved Language Code: ${prefs.getString('selected_language')}');

          // Navigate accordingly
          if (widget.fromHomePage == true) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (context) => BottomNavigation()),
            );
            print("Navigating to Dashboard Screen");
          } else {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (context) => IntroMainScreen()),
            );
            print("Navigating to Intro Screen");
          }

          // If you want to reset loading after navigation uncomment below
          // setState(() {
          //   _isLoading = false;
          // });
        },
  style: ElevatedButton.styleFrom(
    backgroundColor: skite.withOpacity(0.7),
    padding: EdgeInsets.symmetric(horizontal: 22.w, vertical: 1.5.h),
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(12),
    ),
  ),
  child: _isLoading
      ? SizedBox(
          height: 20,
          width: 20,
          child: CircularProgressIndicator(
            color: appWhiteColour,
            strokeWidth: 2,
          ),
        )
      : Text(
          selectedLocale.languageCode == 'en' ? "Next" : "తదుపరి",
          style: GoogleFonts.mavenPro(
            fontSize: isTab(context) ? 10.sp : 12.sp,
            color: appWhiteColour,
            fontWeight: FontWeight.w500,
          ),
        ),
),
    
                ],
              ),
            ),
          ),
    
          // Top globe with language icon
          Positioned(
            top: 130,
            left: 0,
            right: 0,
            child: Column(
              children: [
                Image.asset(
                  'assets/icons/lang-page-image.png',
                  width: 80.w,
                ),
                SizedBox(height: 1.h),
              ],
            ),
          ),
        ],
      ),
    ));
  }

  Widget _languageButton(String language, Locale locale) {
    final isSelected = selectedLanguage == language;

    return GestureDetector(
      onTap: () {
        _setLanguage(language, locale);
      },
      child: Container(
        width: 40.w,
        height: 13.h,
        decoration: ShapeDecoration(
  shape: SmoothRectangleBorder(
            borderRadius: SmoothBorderRadius(
              cornerRadius: isTab(context) ? 10 : 15,
              cornerSmoothing: 2.0,
            ),
          ),
          gradient: isSelected
              ? LinearGradient(
                  colors: [Red.withOpacity(0.3), YELLOW.withOpacity(0.3)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                )
              : null,
       
           shadows: [
            isSelected
                ? BoxShadow(
                    color: redorange.withOpacity(0.3),
                    blurRadius: 10,
                    offset: Offset(0, 3),
                  )
                : BoxShadow(
                    color: appBlue50Colour.withOpacity(0.17),
                    blurRadius: 8,
                    offset: Offset(0, 3),
                  )
          ],
        ),
        padding: EdgeInsets.all(2),
        child: AnimatedContainer(
          duration: Duration(milliseconds: 200),
          decoration: BoxDecoration(
            color: appWhiteColour,
            borderRadius: BorderRadius.circular(12),
          ),
          alignment: Alignment.center,
          child: isSelected
              ? ShaderMask(
                  shaderCallback: (bounds) => LinearGradient(
                    colors: [Color(0xFFFF006E), Color(0xFFFFBE0B)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ).createShader(bounds),
                  child: Text(
                    language,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: tWhite,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                )
              : Text(
                  language,
                  textAlign: TextAlign.center,
                  style: GoogleFonts.mavenPro(
                    color: Black1Colour,
                    fontWeight: FontWeight.w400,
                  ),
                ),
        ),
      ),
    );
  }
}
