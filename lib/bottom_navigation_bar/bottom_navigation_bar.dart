import 'dart:async';

import 'package:flutter/material.dart';

import 'package:easy_localization/easy_localization.dart'; // <- Add this
import 'package:google_fonts/google_fonts.dart';
import 'package:hkmcommunity.app/change_language/language_selection_page.dart';
import 'package:hkmcommunity.app/constants/constants.dart';
// import 'package:hkmcommunity.app/screens/eventspage/events_page.dart';
// import 'package:hkmcommunity.app/screens/groupspage/groups_page.dart';
import 'package:hkmcommunity.app/screens/morepage/more_page.dart';
import 'package:hkmcommunity.app/screens/responsive.dart';
import 'package:lottie/lottie.dart';
import 'package:sizer/sizer.dart';
import '../api_service/user_api_service.dart';
import '../constants/imageConstant.dart';
import '../globla_function/globalFunctions.dart';
import '../groupspage/groups_page.dart';
import '../screens/Booking_details/booking_details.dart';
import '../screens/donation_page/donation_history.dart';
import '../screens/donation_page/donation_page.dart';
import '../screens/feedpage/feed_page.dart';
import '../screens/homePage/home_page.dart';

import '../screens/notification/notification_page.dart';
import '../screens/profilepage/profileSettings/accouts&profile/edit_profile_Page.dart';
import '../screens/profilepage/profilepage.dart';
import '../screens/sadhanapage/sadhana_page.dart';
import '../screens/search/search_page.dart';

class BottomNavigation extends StatefulWidget {
  final int selectedIndex;

  const BottomNavigation({Key? key, this.selectedIndex = 0}) : super(key: key);

  @override
  State<BottomNavigation> createState() => _BottomNavigationState();
}

class _BottomNavigationState extends State<BottomNavigation> {
  late int _selectedIndex;
  String? _profileAvatarUrl = profileAvatarNotifier.value;
  int notificationCount = 0;

  Future<void> _fetchProfile() async {
    final response = await UserAPI().UpdateProfileApi(context);
    if (response != null && response['success'] == true) {
      setState(() {
        _profileAvatarUrl = response['data']['profile_avatar'];
      });
    }
  }
  Future<void> _fetchNotificationCount() async {
    await UserAPI().NotificationCountApi(context);
  }

  @override
  void initState() {
    super.initState();
    _selectedIndex = widget.selectedIndex;
    _fetchProfile();
    _fetchNotificationCount();
    profileAvatarNotifier.addListener(() {
      setState(() {
        _profileAvatarUrl = profileAvatarNotifier.value;
      });
    });
  }

  final List<Widget> _screens = [
    HomePage(),
    SadhanaPage(),
    FeedPage(),
    GroupsPage(),
    MorePage(),
  ];

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        bool shouldExit = await showDialog(
          context: context,
          builder: (context) => AlertDialog(
            title: Text('Exit App'.tr()),
            content: Text('Are you sure you want to exit the app?'.tr()),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(false),
                child: Text('Cancel'.tr()),
              ),
              TextButton(
                onPressed: () => Navigator.of(context).pop(true),
                child: Text('Exit'.tr()),
              ),
            ],
          ),
        );
        return shouldExit;
      },
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: Color(0xFFF9FAFF),
          elevation: 0,
          scrolledUnderElevation: 0,
          leadingWidth: 120,
          leading: Padding(
            padding: EdgeInsets.all(11.0),
            child: Center(
              child: Image.asset(
                'assets/images/sign_up_bg.png',
                fit: BoxFit.contain,
              ),
            ),
          ),
          centerTitle: false,
          title: BlinkingDonateButton(),
          actions: [
           // BlinkingDonateButton(),

            InkWell(
              onTap: () {
                Estu.navigateTo(context, SearchPage());
              },
              child: Container(
                margin: EdgeInsets.symmetric(horizontal: 0),
                padding: EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black12,
                      blurRadius: 4,
                      offset: Offset(0, 2),
                    ),
                  ],
                ),
                child: Image.asset(
                  'assets/icons/search.png',
                  width: 20,
                  height: 20,
                  color: tBlack,
                  fit: BoxFit.contain,
                ),
              ),
            ),
            SizedBox(
              width: 1.w,
            ),
            InkWell(
              onTap: () async{
               await Estu.navigateTo(context, NotificationPage());
                await UserAPI().NotificationCountApi(context);
              },
              child:  ValueListenableBuilder<int>(
                valueListenable: UserAPI.notificationCountNotifier,
                builder: (context, count, _) {
                  return Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black12,
                              blurRadius: 4,
                              offset: Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Lottie.asset(
                          'assets/Lottie/notification.json',
                          width: 35,
                          height: 35,
                          fit: BoxFit.cover,
                          repeat: true,
                          animate: true,
                        ),
                      ),

                      // 🔔 show badge only if > 0
                      if (count > 0)
                        Positioned(
                          right: -2,
                          top: -2,
                          child: Container(
                            padding: EdgeInsets.all(4),
                            decoration: BoxDecoration(
                              color: Colors.red,
                              shape: BoxShape.circle,
                            ),
                            constraints: BoxConstraints(minWidth: 20, minHeight: 20),
                            child: Center(
                              child: Text(
                                count.toString(),
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                        ),
                    ],
                  );
                },
              ),
            ),
            SizedBox(
              width: 1.w,
            ),
            InkWell(
              onTap: () {
                Estu.navigateTo(context, ProfileScreen());
              },
              child: Padding(
                padding: const EdgeInsets.only(right: 10, left: 6),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: (_profileAvatarUrl != null &&
                          _profileAvatarUrl!.isNotEmpty)
                      ? Image.network(
                          _profileAvatarUrl!,
                          width: 30,
                          height: 30,
                          fit: BoxFit.cover,
                          loadingBuilder: (context, child, loadingProgress) {
                            if (loadingProgress == null) return child;
                            return SizedBox(
                              width: 10,
                              height: 10,
                              child: Center(
                                child: CircularProgressIndicator(
                                  value: loadingProgress.expectedTotalBytes !=
                                          null
                                      ? loadingProgress.cumulativeBytesLoaded /
                                          (loadingProgress.expectedTotalBytes ??
                                              1)
                                      : null,
                                  strokeWidth: 2,
                                ),
                              ),
                            );
                          },
                          errorBuilder: (context, error, stackTrace) {
                            return Image.asset(
                              Images.DummmyProfile,
                              width: 30,
                              height: 30,
                              fit: BoxFit.cover,
                            );
                          },
                        )
                      : Image.asset(
                          Images.DummmyProfile,
                          width: 30,
                          height: 30,
                          fit: BoxFit.cover,
                        ),
                ),
              ),
            ),
          ],
        ),
        body: _screens[_selectedIndex],
        bottomNavigationBar: BottomNavigationBar(
          backgroundColor: const Color(0xFFFAFAFC),
          currentIndex: _selectedIndex,
          type: BottomNavigationBarType.fixed,
          selectedFontSize: 12,
          unselectedFontSize: 12,
          showUnselectedLabels: true,
          onTap: _onItemTapped,
          selectedItemColor: const Color(0xFF9C27B0),
          unselectedItemColor: Colors.grey,
          items: [
            BottomNavigationBarItem(
              icon: Image.asset(
                _selectedIndex == 0
                    ? 'assets/icons/home-bnb.png'
                    : 'assets/icons/home.png',
                width: 24,
                height: 24,
              ),
              label: 'Home'.tr(),
            ),
            BottomNavigationBarItem(
              icon: Image.asset(
                _selectedIndex == 1
                    ? 'assets/icons/japa-active.png'
                    : 'assets/icons/japa-bnb.png',
                width: 24,
                height: 24,
              ),
              label: 'Shadhana'.tr(),
            ),
            BottomNavigationBarItem(
              icon: Image.asset(
                _selectedIndex == 2
                    ? 'assets/icons/feed-bnb-active.png'
                    : 'assets/icons/feed-bnb.png',
                width: 24,
                height: 24,
              ),
              label: 'Feed'.tr(),
            ),
            BottomNavigationBarItem(
              icon: Image.asset(
                _selectedIndex == 3
                    ? 'assets/icons/groups-bnb-active.png'
                    : 'assets/icons/people-bnb.png',
                width: 24,
                height: 24,
              ),
              label: 'Chats'.tr(),
            ),
            BottomNavigationBarItem(
              icon: Image.asset(
                _selectedIndex == 4
                    ? 'assets/icons/more-bnb-active.png'
                    : 'assets/icons/more-bnb.png',
                width: 24,
                height: 24,
              ),
              label: 'More'.tr(),
            ),
          ],
        ),
      ),
    );
  }
}

class BlinkingDonateButton extends StatefulWidget {
  @override
  _BlinkingDonateButtonState createState() => _BlinkingDonateButtonState();
}

class _BlinkingDonateButtonState extends State<BlinkingDonateButton> {
  double _opacity = 1.0;
  late final Timer _timer;

  @override
  void initState() {
    super.initState();
    // Toggle opacity every 100ms
    _timer = Timer.periodic(Duration(milliseconds: 600), (timer) {
      setState(() {
        _opacity = _opacity == 1.0 ? 0.85 : 1.0;
      });
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedOpacity(
      duration: Duration(milliseconds: 200),
      opacity: _opacity,
      child: InkWell(
        onTap: () {
          Estu.navigateTo(context, DonationHistoryScreen());
        },
        child: Container(
          margin: EdgeInsets.symmetric(horizontal: 6),
          padding: EdgeInsets.symmetric(vertical: 6, horizontal: 14),
          decoration: BoxDecoration(
            color: skite,
            borderRadius: BorderRadius.circular(8),
            boxShadow: [
              BoxShadow(
                color: Colors.black12,
                blurRadius: 4,
                offset: Offset(0, 2),
              ),
            ],
          ),
          child: Text(
            "Donate".tr(),
            style: GoogleFonts.sahitya(
              color: tWhite,
              fontSize: isTab(context) ? 10.sp : 12.sp,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }
}
