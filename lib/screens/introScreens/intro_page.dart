import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:hkmcommunity.app/constants/constants.dart';
import 'package:hkmcommunity.app/screens/Booking_details/Booking_confirmation.dart';
import 'package:hkmcommunity.app/screens/Booking_details/booking_details.dart';
import 'package:hkmcommunity.app/screens/homePage/home_page.dart';
import 'package:hkmcommunity.app/screens/signUp/signupDetails/SpiritualFamily.dart';
import 'package:hkmcommunity.app/screens/signUp/signupDetails/welcome_page.dart';
import 'package:introduction_screen/introduction_screen.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:sizer/sizer.dart';
// import '../../change_language/language_selection_page.dart'dar/t;
import '../../bottom_navigation_bar/bottom_navigation_bar.dart';
import '../../constants/imageConstant.dart';
import '../responsive.dart';
import '../signUp/sign_up_page.dart';
import '../signUp/signupGoogle_page.dart';

class IntroMainScreen extends StatefulWidget {
  const IntroMainScreen({super.key});

  @override
  State<IntroMainScreen> createState() => _IntroMainScreenState();
}

class _IntroMainScreenState extends State<IntroMainScreen> {
  int currentPage = 0;
  final introKey = GlobalKey<IntroductionScreenState>();

  @override
  Widget build(BuildContext context) {
    Locale selectedLocale = const Locale('te');
    return Scaffold(
      backgroundColor: tWhite,
      body: Padding(
        padding: EdgeInsets.only(top: 5.h),
        child: IntroductionScreen(
          key: introKey,
          globalBackgroundColor: tWhite,
          rtl: false,
          pages: [
            PageViewModel(
              titleWidget: _buildTitle(
                  context, "Welcome_To".tr(), "HKM_Community_App!".tr()),
              bodyWidget: _buildBody("Find_Events_Connect".tr(), context),
              image: buildImage('assets/icons/intro1.png'),
              decoration: getPageDecoration(),
            ),
            PageViewModel(
              titleWidget: _buildTitle(
                context,
                "Hare_Krishna_Devotees".tr(),
                "Tailored_For".tr(),
              ),
              bodyWidget: _buildBody("Join_Satsangs".tr(), context),
              image: buildImage('assets/icons/intro-icon2.png'),
              decoration: getPageDecoration(),
            ),
            PageViewModel(
              titleWidget: _buildTitle(
                context,
                "A_Post_or_Event".tr(),
                "Never_Miss".tr(),
              ),
              bodyWidget:
                  _buildBody("Personalized_Notifications_Text".tr(), context),
              image: buildImage('assets/icons/intro3.png'),
              decoration: getPageDecoration(),
            ),
          ],
          onDone: () {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (context) => SignupScreen(),
              ),
            );
          },
          onChange: (index) {
            setState(() {
              currentPage = index;
            });
          },
          showNextButton: false,
          showDoneButton: false,
          next: null,
          done: null,
          skip: null,
          dotsDecorator: DotsDecorator(
            color: tTransparent,
            activeColor: tTransparent,
          ),
          dotsContainerDecorator: BoxDecoration(
            color: tTransparent,
          ),
          globalFooter: Padding(
            padding: EdgeInsets.only(left: 4.w, right: 4.w, bottom: 4.h),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: List.generate(3, (index) {
                    return Row(
                      children: [
                        Image.asset(
                          currentPage == index
                              ? 'assets/icons/Rectangle-box1.png'
                              : 'assets/icons/Rectangle-box2.png',
                          width: 4.w,
                          height: 1.h,
                        ),
                        if (index != 2) SizedBox(width: 0.1.w),
                      ],
                    );
                  }),
                ),

                /// Right: Next / Start button
                GestureDetector(
                  onTap: () {
                    if (currentPage == 2) {
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(
                            builder: (context) => SignupgooglePage()),
                      );
                    } else {
                      introKey.currentState?.next();
                    }
                  },
                  child: _buildNextButton(
                      currentPage == 2 ? "get_started".tr() : "next".tr(),
                      context),
                ),
              ],
            ),
          ),
          curve: Curves.easeInOut,
        ),
      ),
    );
  }

  Widget _buildTitle(BuildContext context, String smallText, String boldText) {
    return Column(
      children: [
        SizedBox(height: 14.h),
        Text(
          smallText,
          style: GoogleFonts.signika(
            fontSize: isTab(context) ? 16.sp : 20.sp,
            color: hhh,
            fontWeight: FontWeight.w300,
          ),
        ),
        Text(
          boldText,
          style: GoogleFonts.signika(
            fontSize: isTab(context) ? 15.sp : 17.sp,
            color: hhh,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }

  Widget _buildBody(String content, BuildContext context) {
    return Text(
      content,
      textAlign: TextAlign.center,
      style: GoogleFonts.mavenPro(
        fontSize: isTab(context) ? 12.sp : 14.sp,
        color: BlackColour,
        fontWeight: FontWeight.w400,
      ),
    );
  }

  Widget buildImage(String path) => Stack(
        alignment: Alignment.center,
        children: [
          Image.asset(
            Images.introBg,
            fit: BoxFit.fill,
            width: 90.w,
            height: 120.h,
          ),
          Image.asset(path, height: 50.h),
        ],
      );

  Widget _buildNextButton(String text, BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        ShaderMask(
          shaderCallback: (bounds) => LinearGradient(
            colors: [Color(0xFF3A86FF), Color(0xFF06D6A0)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ).createShader(bounds),
          child: Text(
            text,
            style: TextStyle(
              fontSize: isTab(context) ? 12.sp : 14.sp,
              fontWeight: FontWeight.w600,
              color: tWhite,
            ),
          ),
        ),
        SizedBox(width: 1.w),
        Image.asset(Images.nextArrow, width: 4.w, height: 4.h),
      ],
    );
  }

  PageDecoration getPageDecoration() => PageDecoration(
        imagePadding: EdgeInsets.only(top: 5.h),
        contentMargin: EdgeInsets.all(16),
      );
}
