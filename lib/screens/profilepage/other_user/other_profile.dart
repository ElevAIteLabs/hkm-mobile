import 'package:carousel_slider_plus/carousel_slider_plus.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:full_screen_image/full_screen_image.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hkmcommunity.app/screens/feedpage/create_post_page.dart';
import 'package:hkmcommunity.app/screens/profilepage/other_user/followingPage.dart';
import 'package:hkmcommunity.app/screens/profilepage/profile_Settings.dart';
import 'package:hkmcommunity.app/screens/profilepage/user_posts/user_posts.dart';
import 'package:hkmcommunity.app/screens/signUp/signupDetails/skills&hobbies_page.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shimmer/shimmer.dart';
import 'package:sizer/sizer.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';

import '../../../api_service/user_api_service.dart';
import '../../../bottom_navigation_bar/bottom_navigation_bar.dart';
import '../../../constants/constants.dart';
import '../../../constants/imageConstant.dart';
import '../../../globalwidget/global_text.dart';
import '../../../globla_function/globalFunctions.dart';
import '../../../services/review_service.dart';
import '../../responsive.dart';
import 'followersPage.dart';
import 'other_user_posts.dart';

class CategoryData {
  final String title;
  final List<String> items;

  CategoryData({required this.title, required this.items});
}

class OtherProfileScreen extends StatefulWidget {
  final int userId;

  const OtherProfileScreen({Key? key, required this.userId})
      : super(key: key); // 👈 pass via constructor

  @override
  _ProfileScreenState createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<OtherProfileScreen> {
  Map<String, dynamic>? profileData;
  bool? isFollow;
  bool? isFollowBack;
  bool isLoading = true;

  bool _isFollowLoading = false;
  List<Map<String, dynamic>> posts = [];
  List<CarouselSliderController> _carouselControllers = [];

// Add this variable to your state class
  List<Map<String, dynamic>>? skillsHobbiesData;
  bool isSkillsHobbiesLoading = true;
  Future<void> _loadLimitedPosts() async {
    final resp = await UserAPI().FeedGetOtherFeedsApi(
      id: widget.userId,
      context,
      type: "infinite", // ✅ same as OtherUserPosts screen
      offset: 0,
    );

    if (!mounted) return;

    if (resp != null && resp['success'] == true) {
      final List<dynamic> feeds = (resp['feeds'] as List<dynamic>?) ?? [];

      // Map into your local preview format
      final preview = feeds
          // OPTIONAL: keep only image posts if your preview UI is image-only
          .where((item) => (item['file_type'] ?? 0) == 0)
          .map<Map<String, dynamic>>((item) {
            final images = (item['files'] as List<dynamic>? ?? [])
                .map((f) => f['file_uri']?.toString() ?? '')
                .where(
                    (u) => u.startsWith('http://') || u.startsWith('https://'))
                .toList();

            return {
              'id': item['id'], // ✅ needed for jump
              'title': item['title'] ?? '',
              'description': item['description'] ?? item['caption'] ?? '',
              'created_at': item['created_at'] ?? '',
              'images': images,
            };
          })
          .where((p) => (p['images'] as List).isNotEmpty)
          .take(10) // preview count
          .toList();

      setState(() {
        posts = preview;
        _carouselControllers =
            List.generate(posts.length, (_) => CarouselSliderController());
        activeIndexes = List.generate(posts.length, (_) => 0);
      });
    }
  }

// Modified function to fetch and cache skills/hobbies data
  Future<void> _fetchSkillsHobbies() async {
    final response = await UserAPI().FeedGetOtherSkillsApi(
      context,
      id: widget.userId ?? 0,
    );

    if (response == null || response['data'] == null) {
      setState(() {
        skillsHobbiesData = [];
        isSkillsHobbiesLoading = false;
      });
      return;
    }

    final data = response['data'];
    List<Map<String, dynamic>> categories = [];

    // ✅ Skills
    List<String> skills = [];
    for (var item in data['skills']) {
      if (item['name'] != null) {
        skills.add(item['name']);
      }
    }
    categories.add({'title': 'SKILLS', 'items': skills});

    // ✅ Hobbies
    List<String> hobbies = [];
    for (var item in data['hobbies']) {
      if (item['name'] != null) {
        hobbies.add(item['name']);
      }
    }
    categories.add({'title': 'HOBBIES', 'items': hobbies});

    // ✅ Languages
    List<String> languages = [];
    for (var item in data['languages']) {
      if (item['name'] != null) {
        languages.add(item['name']);
      }
    }
    categories.add({'title': 'LANGUAGES', 'items': languages});

    setState(() {
      skillsHobbiesData = categories;
      isSkillsHobbiesLoading = false;
    });
  }

// Helper method to extract data from skillsHobbiesData
  List<String> _getSkillsFromData() {
    if (skillsHobbiesData == null || skillsHobbiesData!.isEmpty) return [];

    final skillsCategory = skillsHobbiesData!.firstWhere(
      (category) => category['title'] == 'SKILLS',
      orElse: () => {'items': <String>[]},
    );

    return List<String>.from(skillsCategory['items'] ?? []);
  }

  List<String> _getHobbiesFromData() {
    if (skillsHobbiesData == null || skillsHobbiesData!.isEmpty) return [];

    final hobbiesCategory = skillsHobbiesData!.firstWhere(
      (category) => category['title'] == 'HOBBIES',
      orElse: () => {'items': <String>[]},
    );

    return List<String>.from(hobbiesCategory['items'] ?? []);
  }

  List<String> _getLanguagesFromData() {
    if (skillsHobbiesData == null || skillsHobbiesData!.isEmpty) return [];

    final languagesCategory = skillsHobbiesData!.firstWhere(
      (category) => category['title'] == 'LANGUAGES',
      orElse: () => {'items': <String>[]},
    );

    return List<String>.from(languagesCategory['items'] ?? []);
  }

  Future<void> _onRefresh() async {
    setState(() {
      isLoading = true;
      isSkillsHobbiesLoading = true;
      posts.clear(); // Clear posts to reset carousel
      _carouselControllers.clear();
      activeIndexes.clear();
    });
    await Future.wait([
      _fetchProfile(),
      _fetchSkillsHobbies(),
      _loadLimitedPosts(),
    ]);
  }

// Updated navigation method
  void _navigateToSkillsHobbies() async {
    // Extract existing data
    final existingSkills = _getSkillsFromData();
    final existingHobbies = _getHobbiesFromData();
    final existingLanguages = _getLanguagesFromData();

    // Navigate to the screen
    final result = await Estu.navigateTo(
      context,
      SkillsHobbiesScreen(
        preSelectedSkills: existingSkills,
        preSelectedHobbies: existingHobbies,
        preSelectedLanguages: existingLanguages,
        isFromProfile: true,
      ),
    );

    // Handle the returned data and refresh the UI
    if (result != null && result is Map<String, dynamic>) {
      // Refresh the skills and hobbies data from the server
      await _fetchSkillsHobbies();

      // Or alternatively, update the local data directly:
      /*
    setState(() {
      // Update skillsHobbiesData with the returned data
      skillsHobbiesData = [
        {'title': 'SKILLS', 'items': result['skills'] ?? []},
        {'title': 'HOBBIES', 'items': result['hobbies'] ?? []},
        {'title': 'LANGUAGES', 'items': result['languages'] ?? []},
      ];
    });
    */
    }
  }

// Usage in your onTap:
//   onTap: () {
//   _navigateToSkillsHobbies();
// }

// Alternative: If you prefer inline navigation without separate method
//
// onTap: () async {
// // Extract existing data
// final existingSkills = skillsHobbiesData?.firstWhere(
//       (category) => category['title'] == 'SKILLS',
//   orElse: () => {'items': <String>[]},
// )['items'] as List<String>? ?? [];
//
// final existingHobbies = skillsHobbiesData?.firstWhere(
//       (category) => category['title'] == 'HOBBIES',
//   orElse: () => {'items': <String>[]},
// )['items'] as List<String>? ?? [];
//
// final existingLanguages = skillsHobbiesData?.firstWhere(
//       (category) => category['title'] == 'LANGUAGES',
//   orElse: () => {'items': <String>[]},
// )['items'] as List<String>? ?? [];
//
// // Navigate with existing data
// final result = await Estu.navigateTo(
// context,
// SkillsHobbiesScreen(
// preSelectedSkills: existingSkills,
// preSelectedHobbies: existingHobbies,
// preSelectedLanguages: existingLanguages,
// isFromProfile: true,
// ),
// );
//
// // Refresh data after returning
// if (result != null) {
// await _fetchSkillsHobbies();
// }
// }

  List<int> activeIndexes = [];
  int _carouselRefreshKey = 0; // Added to trigger FutureBuilder refresh

  Future<void> _fetchProfile() async {
    final response = await UserAPI().FeedGetOtherProfileApi(context,
        id: widget.userId ??
            0); // Replace '1' with the actual user ID if needed
    if (response != null && response['success'] == true) {
      setState(() {
        profileData = response['data'];
        isFollow = response['is_follow'] == true;
        isFollowBack = response['is_followback'] == true;

        isLoading = false;
      });
    } else {
      setState(() {
        isLoading = false;
      });
    }
  }

  @override
  void initState() {
    super.initState();
    _fetchProfile();
    _fetchSkillsHobbies();
    _loadLimitedPosts();
    // for (var i = 0; i < posts.length; i++) {
    //   _carouselControllers.add(CarouselController());
    //   activeIndexes.add(0);
    // }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        backgroundColor: appScaffoldBg,
        appBar: AppBar(
          forceMaterialTransparency: false,
          automaticallyImplyLeading: false,
          scrolledUnderElevation: 0.0,

          backgroundColor: appBgColor,
          leading: Padding(
            padding: EdgeInsets.all(8.0),
            child: InkWell(
              onTap: () => Navigator.pop(context),
              //   Navigator.push(
              // context,
              // MaterialPageRoute(
              //   builder: (context) => BottomNavigation(selectedIndex: 0),
              // ),
              // ),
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
                  Text(
                    "Profile".tr(),
                    style: GoogleFonts.poppins(
                        color: Colors.black,
                        fontWeight: FontWeight.w500,
                        fontSize: isTab(context) ? 14.sp : 16.sp),
                  ),
                ],
              ),
            ],
          ),
          actions: [
            IconButton(
              icon: Image.asset(
                Images.Settings,
                color: Colors.black,
                width: 24,
                height: 24,
              ),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => ProfileSettings(),
                  ),
                );
              },
            )
          ],
          // elevation: 1,
        ),
        body: RefreshIndicator(
          onRefresh: _onRefresh,
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Profile Header
                _buildProfileHeader(),

                SizedBox(height: 1.h),

                // Sadhana Stats
                _buildSadhanaStats(),

                SizedBox(height: 1.h),

                // Posts Section
                _buildPostsSection(),

                SizedBox(height: 1.h),

                // Skills & Hobbies
                _buildSkillsHobbies(),
                SizedBox(height: 1.h),
                // Groups Section
                // _buildGroupsSection(),
              ],
            ),
          ),
        ));
  }
Widget _buildProfileHeader() {
    if (isLoading) {
      return _buildProfileSkeleton();
    }

    final user = profileData?['user'];
    final stats = profileData?['stats'];
    final moreInfo = profileData?['more_info']?['user'] ??
        profileData?['more_info']?['mentor'];

    // ✅ Mentor Data extraction for navigation
    final mentorData = profileData?['more_info']?['mentor'];
    final dynamic mentorIdRaw = mentorData?['id'] ?? mentorData?['user_id'];
    int? mentorId;
    if (mentorIdRaw != null) {
      if (mentorIdRaw is int) {
        mentorId = mentorIdRaw;
      } else {
        try {
          mentorId = int.parse(mentorIdRaw.toString());
        } catch (_) {
          mentorId = null;
        }
      }
    }

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: tWhite,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            spreadRadius: 1,
            blurRadius: 5,
          ),
        ],
      ),
      child: Padding(
        padding: EdgeInsets.all(8.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // User Avatar
                Container(
                  width: 26.w,
                  height: 12.h,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: RedPink,
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  padding: EdgeInsets.all(1.5),
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: FullScreenWidget(
                      disposeLevel: DisposeLevel.High,
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(20),
                        child: Image.network(
                          user?['avatar'] ?? '',
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) =>
                              Image.asset(Images.DummmyProfile, fit: BoxFit.cover),
                        ),
                      ),
                    ),
                  ),
                ),
                SizedBox(width: 1.5.w),
                // User Stats
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        user?['name'] ?? '',
                        style: GoogleFonts.mavenPro(
                          fontSize: isTab(context) ? 15.sp : 17.sp,
                          fontWeight: FontWeight.w600,
                          color: tBlack,
                        ),
                      ),
                      SizedBox(height: 0.3.h),
                      Text(
                        user?['below_title'] ?? '',
                        style: GoogleFonts.mavenPro(
                          fontSize: isTab(context) ? 8.sp : 10.sp,
                          fontWeight: FontWeight.w400,
                          color: tGrey300,
                        ),
                      ),
                      SizedBox(height: 1.5.h),
                      Row(
                        children: [
                          _buildStatColumn('${stats?['posts'] ?? 0}', 'Posts'.tr()),
                          SizedBox(width: 1.w),
                          InkWell(
                            onTap: () => Estu.navigateTo(context, OtherFollowersPage(userId: widget.userId)),
                            child: _buildStatColumn('${stats?['followers'] ?? 0}', 'Followers'.tr()),
                          ),
                          SizedBox(width: 1.w),
                          InkWell(
                            onTap: () => Estu.navigateTo(context, OtherFollowingPage(userId: widget.userId)),
                            child: _buildStatColumn('${stats?['following'] ?? 0}', 'Following'.tr()),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
            SizedBox(height: 16),
            FutureBuilder<Widget>(
              future: _buildActionButtons(),
              builder: (context, snapshot) => snapshot.data ?? SizedBox(),
            ),
            SizedBox(height: 1.h),

            // --- More Info / Mentor Section ---
            if (moreInfo != null || mentorData != null) ...[
              Divider(),
              SizedBox(height: 8),
              Text(
                "More Info".tr(),
                style: GoogleFonts.mavenPro(
                  fontSize: isTab(context) ? 12.sp : 14.sp,
                  fontWeight: FontWeight.w600,
                  color: tBlack,
                ),
              ),
              SizedBox(height: 8),

              // ✅ CLICKABLE MENTOR SECTION
              if (mentorData != null) ...[
                InkWell(
                  onTap: () {
                    if (mentorId != null) {
                      // Navigate to the Mentor's profile
                      Estu.navigateTo(
                        context,
                        OtherProfileScreen(userId: mentorId!),
                      );
                    }
                  },
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildInfoRow("Mentor Name", mentorData['name']),
                      SizedBox(height: 6),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Image.network(
                          mentorData['image'] ?? mentorData['avatar'] ?? '',
                          height: 100,
                          width: 100,
                          fit: BoxFit.cover,
                          errorBuilder: (ctx, _, __) => SizedBox(),
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 8),
              ],

              if (profileData?['more_info']?['user'] != null) ...[
                _buildInfoRow("Contact Number", moreInfo['contact_number']),
                _buildInfoRow("Address", moreInfo['address']),
                _buildInfoRow("Marital Status", moreInfo['marital_status']),
                _buildInfoRow("Date of Birth", moreInfo['dob']),
                _buildInfoRow("Gender", moreInfo['gender']),
              ],
            ],
          ],
        ),
      ),
    );
  }
  /// Helper widget for showing rows
  Widget _buildInfoRow(String label, dynamic value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "$label: ",
            style: GoogleFonts.mavenPro(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: Colors.black87,
            ),
          ),
          Expanded(
            child: Text(
              value?.toString().isNotEmpty == true ? value.toString() : "N/A",
              style: GoogleFonts.mavenPro(
                fontSize: 12,
                fontWeight: FontWeight.w400,
                color: Colors.black54,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProfileSkeleton() {
    return Shimmer.fromColors(
      baseColor: Colors.grey.shade300,
      highlightColor: Colors.grey.shade100,
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          color: tWhite,
          borderRadius: BorderRadius.circular(12),
        ),
        padding: EdgeInsets.all(8.0),
        child: Row(
          children: [
            // Circle shimmer for profile image
            Container(
              width: 23.w,
              height: 12.h,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
              ),
            ),
            SizedBox(width: 1.5.w),
            // Text shimmers
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(height: 16, width: 100, color: Colors.white),
                  SizedBox(height: 8),
                  Container(height: 12, width: 150, color: Colors.white),
                  SizedBox(height: 12),
                  Row(
                    children: [
                      Container(height: 12, width: 40, color: Colors.white),
                      SizedBox(width: 20),
                      Container(height: 12, width: 40, color: Colors.white),
                      SizedBox(width: 20),
                      Container(height: 12, width: 40, color: Colors.white),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatColumn(String number, String label) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.only(left: 4.w),
          child: Text(
            number,
            style: GoogleFonts.mavenPro(
              fontSize: isTab(context) ? 14.sp : 16.sp,
              fontWeight: FontWeight.w500,
              color: tBlack,
            ),
          ),
        ),
        SizedBox(
            width: 22.w,
            child: Text(
              overflow: TextOverflow.ellipsis,
              maxLines: 2,
              label,
              style: GoogleFonts.mavenPro(
                fontSize: isTab(context) ? 10.sp : 12.sp,
                fontWeight: FontWeight.w400,
                color: tGrey300,
              ),
            )),
      ],
    );
  }

  Future<Widget> _buildActionButtons() async {
    // bool isFollow = profileData?['is_follow'] == true;
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? userid = prefs.getString('userid');
    return Row(
      children: [
        if (widget.userId.toString() == userid)
          Expanded(
            child: ElevatedButton(
              onPressed: () {
                Estu.navigateTo(context, CreatePostPage());
              },
              style: ElevatedButton.styleFrom(
                padding: EdgeInsets.zero,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(18),
                ),
                elevation: 4,
                backgroundColor: Colors.transparent,
                shadowColor: Colors.black26,
              ),
              child: Ink(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: BlueGreen,
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Container(
                  padding: EdgeInsets.symmetric(vertical: 1.5.h),
                  alignment: Alignment.center,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.add, color: tWhite),
                      SizedBox(width: 1.w),
                      Text(
                        'Create_Post'.tr(),
                        style: GoogleFonts.mavenPro(
                          fontSize: isTab(context) ? 10.sp : 12.sp,
                          fontWeight: FontWeight.w600,
                          color: tWhite,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          )
        else
          Expanded(
            child: ElevatedButton(
              onPressed: _isFollowLoading
                  ? null
                  : () async {
                      setState(() => _isFollowLoading = true);

                      final previousState = isFollow ?? false;
                      setState(
                          () => isFollow = !previousState); // Optimistic update

                      try {
                        final response = await UserAPI().FollowUserApi(
                          context,
                          widget.userId ?? 0,
                        );

                        if (response != null &&
                            (response['status'] == true ||
                                response['status'] == 'true' ||
                                response['success'] == true ||
                                response['success'] == 'true')) {
                          await _fetchProfile(); // Refresh
                          // Trigger Review Prompt on positive moment (following a user)
                          if (isFollow == true) {
                            ReviewService.maybeShowReviewPrompt(isPositiveMoment: true);
                          }
                        } else {
                          setState(() => isFollow = previousState);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                                content:
                                    Text('Failed to update follow status.')),
                          );
                        }
                      } catch (e) {
                        setState(() => isFollow = previousState);
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('Error: $e')),
                        );
                        print('Error in FollowUserApi: $e');
                      } finally {
                        setState(() => _isFollowLoading = false);
                      }
                    },
              style: ElevatedButton.styleFrom(
                padding: EdgeInsets.zero,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(18),
                ),
                elevation: 4,
                backgroundColor: Colors.transparent,
                shadowColor: Colors.black26,
              ),
              child: Ink(
                decoration: BoxDecoration(
                  color: isFollow == true ? const Color(0xFFEFEFEF) : appBlue50Colour,
                  borderRadius: BorderRadius.circular(18),
                  border: isFollow == true
                      ? Border.all(color: Colors.grey.shade300, width: 0.5)
                      : null,
                ),
                child: Container(
                  padding: EdgeInsets.symmetric(vertical: 1.h),
                  alignment: Alignment.center,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Image.asset(
                        Images.FollowPerson,
                        color: isFollow == true ? Colors.black87 : tWhite,
                        width: 5.w,
                        height: 4.h,
                      ),
                      SizedBox(width: 2.w),
                      Text(
                        isFollow == true
                            ? 'Following'.tr()
                            : (isFollowBack == true
                                ? 'Follow Back'.tr()
                                : 'Follow'.tr()),
                        style: GoogleFonts.mavenPro(
                          fontSize: isTab(context) ? 10.sp : 12.sp,
                          fontWeight: FontWeight.w600,
                          color: isFollow == true ? Colors.black87 : tWhite,
                        ),
                      )
                    ],
                  ),
                ),
              ),
            ),
          ),

        SizedBox(width: 2.w),
        Expanded(
          child: TextButton.icon(
            onPressed: () async {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Feed sharing coming soon!'),
                  backgroundColor: Colors.green,
                ),
              );
              // try {
              //   await _updateFeedCounts(context, item);

              //   final response = await UserAPI().share_feed(
              //     context,
              //     item.id.toString(),
              //     "whatsapp",
              //     1,
              //   ).timeout(
              //     const Duration(seconds: 10),
              //     onTimeout: () => throw TimeoutException('Request timeout'),
              //   );

              //   if (response != null && response['success'] == true) {
              //     final shareContent = _createFeedShareContent(response, item.id);
              //     Share.share(shareContent);

              //     if (mounted) {
              //       setState(() {
              //         // Optional: update share count UI
              //       });
              //     }

              //     ScaffoldMessenger.of(context).showSnackBar(
              //       const SnackBar(
              //         content: Text('Feed shared successfully!'),
              //         backgroundColor: Colors.green,
              //       ),
              //     );
              //   } else {
              //     final error = response?['message'] ?? 'Failed to share feed';
              //     ScaffoldMessenger.of(context).showSnackBar(
              //       SnackBar(
              //         content: Text(error),
              //         backgroundColor: Colors.red,
              //       ),
              //     );
              //   }
              // } on TimeoutException {
              //   ScaffoldMessenger.of(context).showSnackBar(
              //     const SnackBar(
              //       content: Text('Request timed out. Please try again.'),
              //       backgroundColor: Colors.orange,
              //     ),
              //   );
              // } on SocketException {
              //   ScaffoldMessenger.of(context).showSnackBar(
              //     const SnackBar(
              //       content: Text('No internet connection.'),
              //       backgroundColor: Colors.red,
              //     ),
              //   );
              // } catch (e) {
              //   ScaffoldMessenger.of(context).showSnackBar(
              //     SnackBar(
              //       content: Text('Error sharing feed: ${e.toString()}'),
              //       backgroundColor: Colors.red,
              //     ),
              //   );
              // }
            },
            icon: Image.asset(
              Images.Share2, // 🖼️ Replace with your image path
              width: 5.w,
              height: 4.h,
            ),
            label: Text(
              'Share_Profile'.tr(),
              style: GoogleFonts.mavenPro(
                fontSize: isTab(context) ? 10.sp : 12.sp,
                fontWeight: FontWeight.w500,
                color: skite,
              ),
            ),
            style: TextButton.styleFrom(
              padding: EdgeInsets.symmetric(vertical: 0.8.h),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18),
              ),
              backgroundColor: skite.withOpacity(0.06), // No background color
            ),
          ),
        ),
        SizedBox(width: 1.w),
        // IconButton(
        //   onPressed: () {},
        //   icon: Icon(Icons.more_vert, color: tBlack),
        // ),
      ],
    );
  }

  Widget _buildSadhanaStats() {
    if (isLoading || profileData == null) {
      return Shimmer.fromColors(
        baseColor: Colors.grey.shade300,
        highlightColor: Colors.grey.shade100,
        child: Container(
          width: double.infinity,
          height: 10.h,
          decoration: BoxDecoration(
            color: tWhite,
            borderRadius: BorderRadius.circular(12),
          ),
          padding: const EdgeInsets.all(8.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(height: 16, width: 100, color: Colors.white),
              const SizedBox(height: 8),
              Row(
                children: [
                  Container(height: 12, width: 40, color: Colors.white),
                  const SizedBox(width: 20),
                  Container(height: 12, width: 40, color: Colors.white),
                ],
              ),
            ],
          ),
        ),
      );
    }

    final sadhana = profileData?['sadhanaStats'];

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: tWhite,
        borderRadius: BorderRadius.circular(0),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            spreadRadius: 1,
            blurRadius: 5,
          ),
        ],
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 2.w, vertical: 3.h),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Sadhana_Stats'.tr(), // ✅ localized
              style: GoogleFonts.mavenPro(
                fontSize: isTab(context) ? 16.sp : 13.sp,
                fontWeight: FontWeight.w400,
                color: tGrey300,
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _buildSadhanaCard(
                    '${sadhana?['todaysChants'] ?? 0}',
                    'Todays_Chants'.tr(), // ✅ localized
                  ),
                ),
                SizedBox(width: 1.w),
                Text("|", style: TextStyle(color: skite, fontSize: 22)),
                Expanded(
                  child: _buildSadhanaCard(
                    '${sadhana?['dayStreak'] ?? 0}',
                    'Day_Streak'.tr(), // ✅ localized
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSadhanaCard(String number, String labelKey) {
    return Column(
      children: [
        Text(
          number,
          style: GoogleFonts.mavenPro(
            fontSize: isTab(context) ? 16.sp : 18.sp,
            fontWeight: FontWeight.w600,
            color: tBlack,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          labelKey.tr(), // ✅ Localized label
          style: GoogleFonts.nunito(
            fontSize: 12,
            color: Colors.grey[600],
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _buildPostsSection() {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: tWhite,
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            spreadRadius: 1,
            blurRadius: 5,
          ),
        ],
      ),
      child: Padding(
        // Reduced vertical padding for a tighter look overall
        padding: EdgeInsets.symmetric(horizontal: 2.w, vertical: 0.8.h),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Posts'.tr(),
                  style: GoogleFonts.mavenPro(
                    fontSize: isTab(context) ? 16.sp : 14.sp,
                    fontWeight: FontWeight.w400,
                    color: tGrey300,
                  ),
                ),
                InkWell(
                  onTap: () {
                    Estu.navigateTo(
                      context,
                      OtherUserPosts(userId: widget.userId),
                    );
                  },
                  child: Row(
                    children: [
                      TextWidget(
                        text: 'See_all'.tr(),
                        fontSize: isTab(context) ? 8.sp : 10.sp,
                        fontWeight: FontWeight.w500,
                        color: appBlue50Colour,
                        fontFamily: AppFontFamily.mavenPro,
                      ),
                      SizedBox(width: 1.w),
                      Image.asset(
                        Images.forwardArrow,
                        width: 3.w,
                        height: 3.h,
                        color: appBlue50Colour,
                      )
                    ],
                  ),
                ),
              ],
            ),

            // Reduced the gap between heading and posts
            SizedBox(height: 0.2.h),

            if (posts.isNotEmpty)
              SizedBox(
                // Match image + dots area more closely to eliminate extra whitespace
                height: posts.isNotEmpty ? 22.h : 4.h,
                child: posts.isEmpty
                    ? Center(child: Text('No_Posts_Found'.tr()))
                    : ListView.builder(
                        scrollDirection: Axis.horizontal,
                        itemCount: posts.length,
                        itemBuilder: (context, index) {
                          final post = posts[index];
                          final List<String> images =
                              List<String>.from(post['images'] ?? []);
                          final int postId =
                              int.tryParse(post['id']?.toString() ?? '') ?? 0;

                          return _buildPostCard(
                            images,
                            index,
                            postId,
                          );
                        },
                      ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildPostCard(
    List<String> imagePaths,
    int cardIndex,
    int postId,
  ) {
    final validImagePaths =
        imagePaths.where((path) => path.isNotEmpty).toList();
    final bool hasImages = validImagePaths.isNotEmpty;
    final bool isMultiple = validImagePaths.length > 1;

    Widget buildImage(String url) {
      return Image.network(
        url,
        width: 40.w,
        height: 20.h,
        fit: BoxFit.cover, // ✅ fills box
        alignment: Alignment.topCenter, // ✅ keeps top visible
        errorBuilder: (_, __, ___) =>
            const Center(child: Icon(Icons.broken_image)),
      );
    }

    return Container(
      // ✅ Reduced margin to just 4px to minimize gap between items
      margin: const EdgeInsets.only(right: 4.0),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () {
          Estu.navigateTo(
            context,
            OtherUserPosts(
              userId: widget.userId,
              initialPostId: postId,
            ),
          );
        },
        child: ClipRRect(
          borderRadius: BorderRadius.circular(0),
          child: Stack(
            alignment: Alignment.bottomCenter,
            children: [
              SizedBox(
                width: 40.w,
                height: 20.h,
                child: hasImages
                    ? (isMultiple
                        ? CarouselSlider.builder(
                            itemCount: validImagePaths.length,
                            controller: _carouselControllers[cardIndex],
                            itemBuilder: (context, index, realIndex) {
                              return buildImage(validImagePaths[index]);
                            },
                            options: CarouselOptions(
                              height: 20.h,
                              autoPlay: false,
                              viewportFraction: 1.0,
                              enableInfiniteScroll: false,
                              onPageChanged: (index, reason) {
                                setState(
                                    () => activeIndexes[cardIndex] = index);
                              },
                            ),
                          )
                        : buildImage(validImagePaths[0]))
                    : Container(
                        width: 40.w,
                        height: 20.h,
                        color: Colors.grey[300],
                        child: Center(
                          child: Icon(Icons.image_not_supported,
                              color: Colors.grey[600], size: 40),
                        ),
                      ),
              ),

              // dots
              if (hasImages && isMultiple && activeIndexes.length > cardIndex)
                Padding(
                  // ✅ Reduced bottom padding to minimize wasted space over image
                  padding: const EdgeInsets.only(bottom: 6.0),
                  child: AnimatedSmoothIndicator(
                    activeIndex: activeIndexes[cardIndex],
                    count: validImagePaths.length,
                    effect: ExpandingDotsEffect(
                      // ✅ Made dots slightly more compact
                      dotHeight: 6.0,
                      dotWidth: 6.0,
                      spacing: 4.0,
                      activeDotColor: appBlueColour,
                      dotColor: appwhite54Colour,
                    ),
                    onDotClicked: (index) {
                      _carouselControllers[cardIndex].animateToPage(index);
                    },
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSkillsHobbies() {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: tWhite,
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            spreadRadius: 1,
            blurRadius: 5,
          ),
        ],
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 2.w, vertical: 3.h),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Skills_&_Hobbies'.tr(), // ✅ localized
                  style: GoogleFonts.mavenPro(
                    fontSize: isTab(context) ? 11.sp : 13.sp,
                    fontWeight: FontWeight.w400,
                    color: tGrey300,
                  ),
                ),
                if (isSkillsHobbiesLoading)
                  SvgPicture.asset(
                    'assets/images/HKM-Icon.svg',
                    height: 60,
                    width: 60,
                  ),
              ],
            ),
            SizedBox(height: 1.h),
            Text(
              'Every_skill_is_a_gift'.tr(), // ✅ localized
              style: GoogleFonts.mavenPro(
                fontSize: isTab(context) ? 10.sp : 12.sp,
                fontWeight: FontWeight.w400,
                color: tBlack,
              ),
            ),
            SizedBox(height: 1.h),
            SizedBox(height: 16),
            _buildSkillsHobbiesContent(),
          ],
        ),
      ),
    );
  }

// New function to build skills/hobbies content without FutureBuilder
  Widget _buildSkillsHobbiesContent() {
    if (isSkillsHobbiesLoading) {
      return Center(
        child: SvgPicture.asset(
          'assets/images/HKM-Icon.svg',
          height: 60,
          width: 60,
        ),
      );
    } else if (skillsHobbiesData == null || skillsHobbiesData!.isEmpty) {
      Container(
        width: double.infinity,
        color: skite.withOpacity(0.06),
        child: Container(
          alignment: Alignment.center,
          padding: EdgeInsets.symmetric(vertical: 1.5.h),
          child: ElevatedButton(
            onPressed: () {
              //Estu.navigateTo(context, SkillsHobbiesScreen());
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: skite,
              padding: EdgeInsets.symmetric(vertical: 14, horizontal: 24),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              elevation: 0,
            ),
            child: Text(
              'No  skills & hobbies Found',
              style: GoogleFonts.mavenPro(
                fontSize: isTab(context) ? 10.sp : 12.sp,
                fontWeight: FontWeight.w500,
                color: tWhite,
              ),
            ),
          ),
        ),
      );
    }

    return buildCategoryList(skillsHobbiesData!);
  }

  Widget _buildSkillButton(String label, String imagePath) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Image.asset(
          imagePath,
          width: 5.w,
          height: 5.h,
          // color: Colors.grey[600], // Optional: tint the image
        ),
        SizedBox(width: 1.w),
        Text(
          label,
          style: GoogleFonts.mavenPro(
            fontSize: isTab(context) ? 16.sp : 13.sp,
            fontWeight: FontWeight.w500,
            color: tGrey300,
          ),
        ),
      ],
    );
  }

  Widget _buildGroupsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'GROUPS',
              style: GoogleFonts.nunito(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: Colors.grey[600],
                letterSpacing: 0.5,
              ),
            ),
            TextButton(
              onPressed: () {},
              child: Text(
                'See all groups →',
                style: GoogleFonts.nunito(
                  fontSize: 12,
                  color: Colors.blue,
                ),
              ),
            ),
          ],
        ),
        SizedBox(height: 16),
        _buildGroupItem('Gita Study Circle', '20K Members'),
        _buildGroupItem('Prasadam Volunteers', '20K Members'),
        _buildGroupItem('Kids Krishna Story Hour', '20K Members'),
        _buildGroupItem('Kids Krishna Story Hour', '20K Members'),
      ],
    );
  }

  Widget buildCategoryList(List<Map<String, dynamic>> categories) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.08),
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: categories.map((category) {
          final title = category['title'] as String;
          final items = category['items'] as List<String>;

          return Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: Container(
              width: double.infinity,
              padding: EdgeInsets.all(0),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: double.infinity,
                    color: skite.withOpacity(0.06),
                    child: Padding(
                      padding: EdgeInsets.symmetric(
                          vertical: 1.5.h, horizontal: 2.w),
                      child: Row(
                        children: [
                          Image.asset(
                            Images.SkillsHobbies,
                            width: 20,
                            height: 20,
                          ),
                          SizedBox(width: 8),
                          Text(
                            '$title (${items.length})',
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF91268E),
                              fontSize: 16,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: items.map((item) {
                      return Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 8),
                        decoration: BoxDecoration(
                          color: Color(0xFFF8EDF9),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          item,
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.black87,
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildGroupItem(String name, String members) {
    return Padding(
      padding: EdgeInsets.only(bottom: 16),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: Colors.orange[100],
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.group,
              color: Colors.orange,
              size: 20,
            ),
          ),
          SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: GoogleFonts.nunito(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Colors.black,
                  ),
                ),
                Text(
                  members,
                  style: GoogleFonts.nunito(
                    fontSize: 12,
                    color: Colors.grey[600],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
