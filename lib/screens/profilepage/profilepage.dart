import 'package:cached_network_image/cached_network_image.dart';
import 'package:share_plus/share_plus.dart';
import 'package:carousel_slider_plus/carousel_slider_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:hkmcommunity.app/screens/profilepage/other_user/other_profile.dart';
import 'package:flutter_svg/svg.dart';
import 'package:full_screen_image/full_screen_image.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hkmcommunity.app/screens/feedpage/create_post_page.dart';
import 'package:hkmcommunity.app/screens/profilepage/profile_Settings.dart';
import 'package:hkmcommunity.app/screens/profilepage/user_posts/followers.page.dart';
import 'package:hkmcommunity.app/screens/profilepage/user_posts/following_page.dart';
import 'package:hkmcommunity.app/screens/profilepage/user_posts/user_posts.dart';
import 'package:hkmcommunity.app/screens/signUp/signupDetails/skills&hobbies_page.dart';
import 'package:hkmcommunity.app/screens/signUp/signupDetails/basic_details.dart'; // ✅ Added this
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shimmer/shimmer.dart';
import 'package:sizer/sizer.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';

import '../../api_service/user_api_service.dart';
import '../../bottom_navigation_bar/bottom_navigation_bar.dart';
import '../../constants/constants.dart';
import '../../constants/imageConstant.dart';
import '../../globalwidget/global_text.dart';
import '../../globla_function/globalFunctions.dart';
import '../responsive.dart';
import 'mentees_list.dart';
import 'devotee_contacts/devotee_list_screen.dart';

class CategoryData {
  final String title;
  final List<String> items;

  CategoryData({required this.title, required this.items});
}

class ProfileScreen extends StatefulWidget {
  @override
  _ProfileScreenState createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  Map<String, dynamic>? profileData;
  bool isLoading = true;

  List<Map<String, dynamic>> posts = [];
  List<CarouselSliderController> _carouselControllers = [];

// Add this variable to your state class
  List<Map<String, dynamic>>? skillsHobbiesData;
  bool isSkillsHobbiesLoading = true;

  bool _isConnectingMentor = false;
  bool _mentorRequestSent = false;

  static const String _kMentorRequestKey = 'mentor_request_sent';

  Future<void> _loadMentorRequestStatus() async {
    final prefs = await SharedPreferences.getInstance();
    if (mounted) {
      setState(() {
        _mentorRequestSent = prefs.getBool(_kMentorRequestKey) ?? false;
      });
    }
  }

  Future<void> _connectToMentor() async {
    final user = profileData?['user'];
    final userName = user?['name'] ?? 'Unknown User';
    final userEmail = user?['email'] ?? 'No Email Supplied';

    final feedbackMessage = "Connect me to a mentor\nName: $userName";

    setState(() {
      _isConnectingMentor = true;
    });

    try {
      var response = await UserAPI().fetchfeedbackapi(
        context,
        feedbackMessage,
        "",
      );

      if (response != null && response['success'] == true) {
        // Persist request sent state
        final prefs = await SharedPreferences.getInstance();
        await prefs.setBool(_kMentorRequestKey, true);

        // ── Cache a local feedback entry so it shows in "My Feedbacks" ──
        final mentorFeedbackEntry = {
          'feedback': feedbackMessage,
          'image': '',
          'status': 'pending',
          'created_at': DateTime.now().toIso8601String(),
          '_is_local_mentor_request': true,
        };
        await prefs.setString(
            'mentor_request_feedback_entry',
            Uri.encodeFull(mentorFeedbackEntry.entries
                .map((e) => '${e.key}=${e.value}')
                .join('||')));
        // Store as simple JSON-like via dart:convert
        await prefs.setString(
          'mentor_request_feedback_json',
          '{"feedback":"${feedbackMessage.replaceAll('"', '\\"').replaceAll('\n', '\\n')}","image":"","status":"pending","created_at":"${DateTime.now().toIso8601String()}","_is_local_mentor_request":true}',
        );

        if (mounted) {
          setState(() {
            _mentorRequestSent = true;
          });
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              backgroundColor: Colors.green,
              content:
                  Text("Request to connect with a mentor sent successfully!"),
            ),
          );
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              backgroundColor: Colors.red,
              content: Text("Failed to send request. Try again later."),
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            backgroundColor: Colors.red,
            content: Text("An error occurred. Try again later."),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isConnectingMentor = false;
        });
      }
    }
  }

  // ✅ ADDED: Helper to safely read mobile with fallback keys
  String _getMobileFromUser(Map<String, dynamic>? user) {
    if (user == null) return '';
    final dynamic mobile = user['mobile'] ??
        user['contact_number'] ??
        user['phone'] ??
        user['phone_number'] ??
        user['mobile_number'];
    return (mobile ?? '').toString().trim();
  }

  // ✅ ADDED: Helper row UI for mentor section (simple & safe)
  Widget _buildInfoRow(String label, dynamic value) {
    final txt = (value ?? '').toString().trim();
    if (txt.isEmpty) return const SizedBox.shrink();

    return Padding(
      padding: EdgeInsets.only(bottom: 0.7.h),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 32.w,
            child: Text(
              label,
              style: GoogleFonts.mavenPro(
                fontSize: isTab(context) ? 9.sp : 11.sp,
                fontWeight: FontWeight.w500,
                color: tGrey300,
              ),
            ),
          ),
          Expanded(
            child: Text(
              txt,
              style: GoogleFonts.mavenPro(
                fontSize: isTab(context) ? 9.sp : 11.sp,
                fontWeight: FontWeight.w600,
                color: tBlack,
              ),
            ),
          ),
        ],
      ),
    );
  }

// ✅ FULL FUNCTION: Mentor section with Navigation and Call/SMS logic
  Widget _buildMyMentorSection() {
    // Path 1: data.user_mentors.mentor (Primary backend structure)
    Map<String, dynamic>? mentor;
    final userMentors = profileData?['user_mentors'];
    if (userMentors is Map<String, dynamic>) {
      final mentorData = userMentors['mentor'];
      if (mentorData is Map<String, dynamic>) {
        mentor = mentorData;
      }
    }

    // Path 2: data.more_info.mentor (Fallback structure)
    if (mentor == null) {
      final moreInfo = profileData?['more_info'];
      if (moreInfo is Map<String, dynamic>) {
        final mentorData = moreInfo['mentor'];
        if (mentorData is Map<String, dynamic>) {
          mentor = mentorData;
        }
      }
    }

    // Data Extraction
    final String mentorName =
        mentor != null ? (mentor['name'] ?? '').toString().trim() : '';
    final String mentorImage = mentor != null
        ? (mentor['image'] ?? mentor['avatar'] ?? '').toString()
        : '';
    final String mentorMobile =
        mentor != null ? _getMobileFromUser(mentor) : '';

    // ID Extraction (Handles int, String, or null)
    final dynamic rawId =
        mentor != null ? (mentor['id'] ?? mentor['user_id']) : null;
    final int? mentorId = rawId != null ? int.tryParse(rawId.toString()) : null;

    if (mentor == null || (mentorName.isEmpty && mentorImage.isEmpty)) {
      // If mentor request was sent, clear the persisted state
      // (Admin might un-assign, so we keep it until page refresh shows real mentor)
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
              Text(
                'Mentor'.tr(),
                style: GoogleFonts.mavenPro(
                  fontSize: isTab(context) ? 16.sp : 14.sp,
                  fontWeight: FontWeight.w400,
                  color: tGrey300,
                ),
              ),
              SizedBox(height: 1.5.h),
              if (_mentorRequestSent)
                // ── Request Sent state ──────────────────────────────────
                Container(
                  width: double.infinity,
                  padding: EdgeInsets.symmetric(vertical: 1.5.h),
                  decoration: BoxDecoration(
                    color: Colors.green.shade50,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: Colors.green.shade300),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.check_circle_outline,
                          color: Colors.green.shade600, size: 20),
                      const SizedBox(width: 8),
                      Text(
                        "Request Sent",
                        style: GoogleFonts.mavenPro(
                          color: Colors.green.shade700,
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                )
              else
                // ── Connect button ──────────────────────────────────────
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: appBlueColour,
                      padding: EdgeInsets.symmetric(vertical: 1.5.h),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    onPressed: _isConnectingMentor ? null : _connectToMentor,
                    child: _isConnectingMentor
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                                color: Colors.white, strokeWidth: 2),
                          )
                        : Text(
                            "Connect to a mentor",
                            style: GoogleFonts.mavenPro(
                              color: Colors.white,
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                  ),
                ),
            ],
          ),
        ),
      );
    }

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
            Text(
              'Mentor'.tr(),
              style: GoogleFonts.mavenPro(
                fontSize: isTab(context) ? 16.sp : 14.sp,
                fontWeight: FontWeight.w400,
                color: tGrey300,
              ),
            ),
            SizedBox(height: 1.2.h),
            Row(
              children: [
                // --- Clickable Profile Area ---
                Expanded(
                  child: InkWell(
                    onTap: () {
                      final dynamic targetId =
                          mentor?['user_id'] ?? mentor?['id'];
                      if (mentorId != null) {
                        debugPrint(
                            'Navigating to Mentor Profile ID: $mentorId');
                        Estu.navigateTo(
                          context,
                          OtherProfileScreen(
                              userId: int.parse(targetId.toString())),
                        );
                      } else {
                        debugPrint('Navigation failed: Mentor ID is null');
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                              content: Text('Mentor profile unavailable'.tr())),
                        );
                      }
                    },
                    child: Row(
                      children: [
                        // Avatar
                        ClipRRect(
                          borderRadius: BorderRadius.circular(14),
                          child: mentorImage.isNotEmpty
                              ? CachedNetworkImage(
                                  imageUrl: mentorImage,
                                  height: 60,
                                  width: 60,
                                  fit: BoxFit.cover,
                                  placeholder: (context, url) =>
                                      Shimmer.fromColors(
                                    baseColor: Colors.grey[300]!,
                                    highlightColor: Colors.grey[100]!,
                                    child: Container(
                                        color: Colors.white,
                                        height: 60,
                                        width: 60),
                                  ),
                                  errorWidget: (context, url, error) =>
                                      Image.asset(Images.DummmyProfile,
                                          height: 60,
                                          width: 60,
                                          fit: BoxFit.cover),
                                )
                              : Image.asset(Images.DummmyProfile,
                                  height: 60, width: 60, fit: BoxFit.cover),
                        ),
                        SizedBox(width: 3.w),
                        // Name
                        Expanded(
                          child: Text(
                            mentorName.isNotEmpty ? mentorName : 'Mentor'.tr(),
                            style: GoogleFonts.mavenPro(
                              fontSize: isTab(context) ? 12.sp : 14.sp,
                              fontWeight: FontWeight.w600,
                              color: tBlack,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // --- Action Buttons ---
                if (mentorMobile.isNotEmpty) ...[
                  // Call Button
                  IconButton(
                    icon: const Icon(
                      Icons.phone_in_talk,
                      color: Colors.green,
                      size: 26,
                    ),
                    onPressed: () async {
                      final String number = mentorMobile.toString().trim();
                      final Uri launchUri = Uri(scheme: 'tel', path: number);
                      try {
                        await launchUrl(launchUri);
                      } catch (e) {
                        debugPrint('Error launching dialer: $e');
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text('Could not open dialer for $number')),
                          );
                        }
                      }
                    },
                  ),
                  // Message Button
                  IconButton(
                    icon: Image.asset(
                      'assets/icons/chat.png',
                      width: 24,
                      height: 24,
                      color: appBlueColour,
                      errorBuilder: (_, __, ___) =>
                          const Icon(Icons.message, color: appBlueColour),
                    ),
                    onPressed: () async {
                      final Uri smsUri = Uri(scheme: 'sms', path: mentorMobile);
                      if (await canLaunchUrl(smsUri)) {
                        await launchUrl(smsUri);
                      }
                    },
                  ),
                ] else
                  // Optional: debug text if mobile is missing
                  Padding(
                    padding: const EdgeInsets.only(right: 8.0),
                    child: Icon(Icons.contact_phone_outlined,
                        color: tGrey300.withOpacity(0.5), size: 20),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _loadLimitedPosts() async {
    final response = await UserAPI().FeedUserApi(
      context,
      type: 'limited',
      offset: 0,
    );

    if (response != null && response['success'] == true) {
      final List<dynamic> data = response['data'];

      setState(() {
        posts = data.map<Map<String, dynamic>>((item) {
          // Validate and filter image URLs
          final images = (item['files'] as List<dynamic>?)
                  ?.map((file) {
                    final uri = file['file_uri']?.toString() ?? '';
                    // Basic URL validation
                    return (uri.startsWith('http://') ||
                            uri.startsWith('https://'))
                        ? uri
                        : '';
                  })
                  .where((uri) => uri.isNotEmpty)
                  .toList() ??
              [];

          return {
            'title': item['title'] ?? '',
            'images': images,
          };
        }).toList();

        // Initialize or update carousel controllers and active indexes
        _carouselControllers =
            List.generate(posts.length, (_) => CarouselSliderController());
        activeIndexes = List.generate(posts.length, (_) => 0);
      });
    }
  }

// Modified function to fetch and cache skills/hobbies data
  Future<void> _fetchSkillsHobbies() async {
    final response = await UserAPI().GetSkillsHobbiesApi(context);
    if (response == null || response['data'] == null) {
      setState(() {
        skillsHobbiesData = [];
        isSkillsHobbiesLoading = false;
      });
      return;
    }

    final data = response['data'];
    List<Map<String, dynamic>> categories = [];

    // Skills
    List<String> skills = [];
    for (var item in data['skills']) {
      if (item['Skill'] != null) {
        skills.add(item['Skill']['name']);
      }
    }
    categories.add({'title': 'SKILLS', 'items': skills});

    // Hobbies
    List<String> hobbies = [];
    for (var item in data['hobbies']) {
      if (item['hobby'] != null) {
        hobbies.add(item['hobby']['name']);
      }
    }
    categories.add({'title': 'HOBBIES', 'items': hobbies});

    // Languages
    List<String> languages = [];
    for (var item in data['languages']) {
      if (item['Language'] != null) {
        languages.add(item['Language']['name']);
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
    }
  }

  List<int> activeIndexes = [];
  int _carouselRefreshKey = 0; // Added to trigger FutureBuilder refresh

  Future<void> _fetchProfile() async {
    final response = await UserAPI().ProfileGetApi(context);
    if (response != null && response['success'] == true) {
      final data = response['data'];

      // If admin has assigned a mentor, clear the "request sent" pref flag
      bool hasMentor = false;
      final userMentors = data?['user_mentors'];
      if (userMentors is Map<String, dynamic> &&
          userMentors['mentor'] is Map<String, dynamic>) {
        hasMentor = true;
      }
      if (!hasMentor) {
        final moreInfo = data?['more_info'];
        if (moreInfo is Map<String, dynamic> &&
            moreInfo['mentor'] is Map<String, dynamic>) {
          hasMentor = true;
        }
      }
      if (hasMentor && _mentorRequestSent) {
        final prefs = await SharedPreferences.getInstance();
        await prefs.remove(_kMentorRequestKey);
        await prefs.remove('mentor_request_feedback_json');
        await prefs.remove('mentor_request_feedback_entry');
        if (mounted) {
          setState(() {
            _mentorRequestSent = false;
          });
        }
      }

      setState(() {
        profileData = data;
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
    _loadMentorRequestStatus();
    _fetchProfile();
    _fetchSkillsHobbies();
    _loadLimitedPosts();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        backgroundColor: appScaffoldBg,
        appBar: AppBar(
          forceMaterialTransparency: true,
          scrolledUnderElevation: 0.0,
          backgroundColor: tWhite,
          leading: Padding(
            padding: const EdgeInsets.all(8.0),
            child: InkWell(
              onTap: () => Navigator.pop(context),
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
          elevation: 1,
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
                SizedBox(height: 1.h),
                _buildMyMentorSection(),
                // Sadhana Stats
                _buildSadhanaStats(),

                SizedBox(height: 1.h),
                ContactsWidget(),

                // ✅ ADDED: My Mentor Section (does nothing if mentor not present)

                // Posts Section
                _buildPostsSection(),

                SizedBox(height: 1.h),

                // Skills & Hobbies
                _buildSkillsHobbies(),
                SizedBox(height: 1.h),
                _buildDevoteesSection(),
                SizedBox(height: 1.h),
              ],
            ),
          ),
        ));
  }

  Widget _buildProfileHeader() {
    if (isLoading) {
      return _buildProfileSkeleton(); // 👈 show shimmer while loading
    }
    final user = profileData?['user'];
    final stats = profileData?['stats'];
    print(user);

    // ✅ ADDED: mobile value from fallback keys
    final mobile = _getMobileFromUser(user);

    // ✅ Mentor Data extraction
    Map<String, dynamic>? mentorData;
    final userMentors = profileData?['user_mentors'];
    if (userMentors is Map<String, dynamic> &&
        userMentors['mentor'] is Map<String, dynamic>) {
      mentorData = userMentors['mentor'];
    }
    if (mentorData == null) {
      final moreInfo = profileData?['more_info'];
      if (moreInfo is Map<String, dynamic> &&
          moreInfo['mentor'] is Map<String, dynamic>) {
        mentorData = moreInfo['mentor'];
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
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Profile Picture
                Container(
                  width: 23.w,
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
                      boxShadow: [
                        BoxShadow(
                          color: tdropShadow1.withOpacity(0.06),
                          blurRadius: 8,
                          offset: Offset(0, 4),
                        ),
                      ],
                    ),
                    child: FullScreenWidget(
                      disposeLevel: DisposeLevel.High,
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(20),
                        child: Image.network(
                          user?['avatar'] ?? '',
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) =>
                              Image.asset(Images.DummmyProfile,
                                  fit: BoxFit.cover),
                        ),
                      ),
                    ),
                  ),
                ),

                SizedBox(width: 1.5.w),

                // Profile Info
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        (user?['name']?.toString().isNotEmpty == true)
                            ? user!['name']
                            : '${user?['fname'] ?? ''} ${user?['lname'] ?? ''}'
                                .trim(),
                        style: GoogleFonts.mavenPro(
                          fontSize: isTab(context) ? 15.sp : 17.sp,
                          fontWeight: FontWeight.w600,
                          color: tBlack,
                        ),
                      ),
                      SizedBox(height: 0.3.h),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              user?['below_title'] ?? '',
                              style: GoogleFonts.mavenPro(
                                fontSize: isTab(context) ? 8.sp : 10.sp,
                                fontWeight: FontWeight.w400,
                                color: tGrey300,
                              ),
                            ),
                          ),
                          InkWell(
                            onTap: () async {
                              final result = await Estu.navigateTo(
                                context,
                                BasicDetailsScreen(isFromProfile: true),
                              );
                              if (result == null || result == true) {
                                _onRefresh(); // Refresh profile after editing
                              }
                            },
                            child: Icon(
                              Icons.edit,
                              size: 14.sp,
                              color: tGrey300,
                            ),
                          ),
                        ],
                      ),

                      // ✅ show mobile using fallback keys
                      if (mobile.isNotEmpty) ...[
                        SizedBox(height: 0.6.h),
                        Row(
                          children: [
                            Icon(
                              Icons.phone,
                              size: isTab(context) ? 12.sp : 14.sp,
                              color: tGrey300,
                            ),
                            SizedBox(width: 1.w),
                            Text(
                              mobile,
                              style: GoogleFonts.mavenPro(
                                fontSize: isTab(context) ? 9.sp : 11.sp,
                                fontWeight: FontWeight.w500,
                                color: tGrey300,
                              ),
                            ),
                          ],
                        ),
                      ],
                      // ✅ show email if present
                      if (user?['email']?.toString().isNotEmpty == true) ...[
                        SizedBox(height: 0.6.h),
                        Row(
                          children: [
                            Icon(
                              Icons.email_outlined,
                              size: isTab(context) ? 12.sp : 14.sp,
                              color: tGrey300,
                            ),
                            SizedBox(width: 1.w),
                            Text(
                              user!['email'],
                              style: GoogleFonts.mavenPro(
                                fontSize: isTab(context) ? 9.sp : 11.sp,
                                fontWeight: FontWeight.w500,
                                color: tGrey300,
                              ),
                            ),
                          ],
                        ),
                      ],

                      SizedBox(height: 1.5.h),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.start,
                        children: [
                          _buildStatColumn(
                              '${stats?['posts'] ?? 0}', 'Posts'.tr()),
                          SizedBox(width: 1.w),
                          InkWell(
                            onTap: () {
                              Estu.navigateTo(context, FollowersPage());
                            },
                            child: _buildStatColumn(
                                '${stats?['followers'] ?? 0}',
                                'Followers'.tr()),
                          ),
                          SizedBox(width: 1.w),
                          InkWell(
                            onTap: () {
                              Estu.navigateTo(context, FollowingPage());
                            },
                            child: _buildStatColumn(
                                '${stats?['following'] ?? 0}',
                                'Following'.tr()),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
            SizedBox(height: 16),
            _buildActionButtons(),
            SizedBox(height: 1.h),
          ],
        ),
      ),
    );
  }

  // ------------------- YOUR EXISTING CODE BELOW (UNCHANGED) -------------------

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

  Widget _buildActionButtons() {
    // ... keep exactly as your existing code
    return Row(
      children: [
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
        ),
        SizedBox(width: 2.w),
        Expanded(
          child: TextButton.icon(
            onPressed: () async {
              final user = profileData?['user'];
              print("User object for share: $user"); // Debugging line
              
              final name = user?['name'] ?? 'HKM Community User';
              
              // Handle potential different ID keys or types
              final dynamic rawId = user?['id'] ?? user?['user_id'];
              final String userIdStr = rawId?.toString() ?? '';
              
              // Base message for sharing
              final message = 'Check out the profile of $name on HKM Community App! \n\n'
                  'Join us and connect: https://hkmcommunity.app/profile/$userIdStr';
              
              if (userIdStr.isNotEmpty) {
                await Share.share(message);
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Profile information not ready for sharing'),
                    backgroundColor: Colors.orange,
                  ),
                );
              }
            },
            icon: Image.asset(
              Images.Share2,
              width: 5.w,
              height: 5.h,
              color: Colors.black87,
            ),
            label: Text(
              'Share_Profile'.tr(),
              style: GoogleFonts.mavenPro(
                fontSize: isTab(context) ? 10.sp : 12.sp,
                fontWeight: FontWeight.w600,
                color: Colors.black87,
              ),
            ),
            style: TextButton.styleFrom(
              padding: EdgeInsets.symmetric(vertical: 0.8.h),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18),
                side: BorderSide(color: Colors.grey.shade300, width: 0.5),
              ),
              backgroundColor: const Color(0xFFEFEFEF),
            ),
          ),
        ),
        SizedBox(width: 1.w),
      ],
    );
  }

  // ✅ Keep ALL your remaining methods as-is:
  // _buildSadhanaStats(), _buildPostsSection(), _buildPostCard(), _buildSkillsHobbies(),
  // _buildSkillsHobbiesContent(), buildCategoryList(), _buildGroupItem(), etc.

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

  Widget _buildSadhanaCard(String number, String label) {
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
        SizedBox(height: 4),
        Text(
          label,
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
        padding: EdgeInsets.symmetric(horizontal: 2.w, vertical: 3.h),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Posts'.tr(), // ✅ localized
                  style: GoogleFonts.mavenPro(
                    fontSize: isTab(context) ? 16.sp : 14.sp,
                    fontWeight: FontWeight.w400,
                    color: tGrey300,
                  ),
                ),
                InkWell(
                  onTap: () {
                    Estu.navigateTo(context, UserPosts());
                  },
                  child: Row(
                    children: [
                      TextWidget(
                        text: 'See_all'.tr(), // ✅ localized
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
            SizedBox(height: 1.h),
            if (posts.isNotEmpty)
              SizedBox(
                height: posts.isNotEmpty ? 26.h : 4.h,
                child: posts.isEmpty
                    ? Center(
                        child: Text(
                          'No_Posts_Found'.tr(), // ✅ localized
                        ),
                      )
                    : ListView.builder(
                        scrollDirection: Axis.horizontal,
                        itemCount: posts.length,
                        itemBuilder: (context, index) {
                          final post = posts[index];
                          final List<String> images =
                              List<String>.from(post['images']);

                          return _buildPostCard(
                            images,
                            post['title'] ?? '',
                            index,
                          );
                        },
                      ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildPostCard(List<String> imagePaths, String title, int cardIndex) {
    // Filter out empty or invalid URLs
    final validImagePaths =
        imagePaths.where((path) => path.isNotEmpty).toList();
    final bool hasImages = validImagePaths.isNotEmpty;
    final bool isMultiple = validImagePaths.length > 1;

    return Container(
      margin: EdgeInsets.only(right: 1.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Stack(
            alignment: Alignment.bottomCenter,
            children: [
              // ✅ IMPORTANT: GestureDetector catches tap even if CarouselSlider handles swipe
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () {
                  // Same as "See all"
                  Estu.navigateTo(context, UserPosts());

                  // If Estu.navigateTo still doesn’t work, use this instead:
                  // Navigator.push(context, MaterialPageRoute(builder: (_) => UserPosts()));
                },
                child: SizedBox(
                  width: 40.w,
                  height: 20.h,
                  child: hasImages
                      ? (isMultiple
                          ? CarouselSlider.builder(
                              itemCount: validImagePaths.length,
                              controller: _carouselControllers[cardIndex],
                              itemBuilder: (context, index, realIndex) {
                                return ClipRRect(
                                  borderRadius: BorderRadius.circular(0),
                                  child: Image.network(
                                    validImagePaths[index],
                                    width: 40.w,
                                    height: 20.h,
                                    fit: BoxFit.cover,
                                    errorBuilder: (context, error, stackTrace) {
                                      return const Center(
                                        child: Icon(Icons.broken_image),
                                      );
                                    },
                                  ),
                                );
                              },
                              options: CarouselOptions(
                                height: 20.h,
                                autoPlay: false,
                                viewportFraction: 1.0,
                                onPageChanged: (index, reason) {
                                  setState(() {
                                    activeIndexes[cardIndex] = index;
                                  });
                                },
                              ),
                            )
                          : ClipRRect(
                              borderRadius: BorderRadius.circular(0),
                              child: Image.network(
                                validImagePaths[0],
                                width: 40.w,
                                height: 20.h,
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stackTrace) {
                                  return const Center(
                                    child: Icon(Icons.broken_image),
                                  );
                                },
                              ),
                            ))
                      : Container(
                          width: 40.w,
                          height: 20.h,
                          color: Colors.grey[300],
                          child: Center(
                            child: Icon(
                              Icons.image_not_supported,
                              color: Colors.grey[600],
                              size: 40,
                            ),
                          ),
                        ),
                ),
              ),

              // ✅ dots indicator remains same
              if (hasImages && isMultiple && activeIndexes.length > cardIndex)
                Padding(
                  padding: EdgeInsets.only(bottom: 1.h),
                  child: AnimatedSmoothIndicator(
                    activeIndex: activeIndexes[cardIndex],
                    count: validImagePaths.length,
                    effect: ExpandingDotsEffect(
                      dotHeight: 1.h,
                      dotWidth: 1.w,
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

          SizedBox(height: 6),

          // ✅ Optional: make title also clickable
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () {
              Estu.navigateTo(context, UserPosts());
              // or Navigator.push(context, MaterialPageRoute(builder: (_) => UserPosts()));
            },
            child: Padding(
              padding: EdgeInsets.only(left: 8.0),
              child: SizedBox(
                width: 40.w,
                child: Text(
                  title,
                  style: GoogleFonts.mavenPro(
                    fontSize: isTab(context) ? 10.sp : 12.sp,
                    fontWeight: FontWeight.w500,
                    color: tGrey300,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  softWrap: false,
                ),
              ),
            ),
          ),
        ],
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
                  )
                else if (skillsHobbiesData != null &&
                    skillsHobbiesData!.isNotEmpty)
                  InkWell(
                    onTap: () {
                      _navigateToSkillsHobbies();
                    },
                    child: Row(
                      children: [
                        Image.asset(
                          Images.Edit2Icon,
                          width: 5.w,
                          height: 5.h,
                        ),
                        SizedBox(width: 2.w),
                      ],
                    ),
                  )
                else
                  const SizedBox()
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

// Build skills/hobbies content without FutureBuilder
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
      return Container(
        width: double.infinity,
        color: skite.withOpacity(0.06),
        child: Container(
          alignment: Alignment.center,
          padding: EdgeInsets.symmetric(vertical: 1.5.h),
          child: ElevatedButton(
            onPressed: () {
              Estu.navigateTo(context, SkillsHobbiesScreen());
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: skite,
              padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 24),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              elevation: 0,
            ),
            child: Text(
              'Add_Skills_&_Hobbies'.tr(), // ✅ localized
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

  Widget _buildDevoteesSection() {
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
      padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'MY DEVOTEES',
                style: GoogleFonts.nunito(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Colors.grey[600],
                  letterSpacing: 0.5,
                ),
              ),
              InkWell(
                onTap: () {
                  Estu.navigateTo(context, const DevoteeListScreen());
                },
                child: Text(
                  'See all devotees →',
                  style: GoogleFonts.nunito(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: skite,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          InkWell(
            onTap: () {
              Estu.navigateTo(context, const DevoteeListScreen());
            },
            child: Row(
              children: [
                Container(
                  width: 45,
                  height: 45,
                  decoration: BoxDecoration(
                    color: skite.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.person_add_alt,
                    color: skite,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Add or View Devotees',
                        style: GoogleFonts.nunito(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: Colors.black87,
                        ),
                      ),
                      Text(
                        'Keep track of people you meet',
                        style: GoogleFonts.nunito(
                          fontSize: 12,
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.arrow_forward_ios,
                    size: 14, color: Colors.grey),
              ],
            ),
          ),
        ],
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
