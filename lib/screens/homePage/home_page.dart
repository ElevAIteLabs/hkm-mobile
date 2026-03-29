import 'package:cached_network_image/cached_network_image.dart';
import 'package:carousel_slider_plus/carousel_slider_plus.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hkmcommunity.app/connectvity/connectvity_wrapper.dart';
import 'package:hkmcommunity.app/constants/constants.dart';
import 'package:hkmcommunity.app/constants/imageConstant.dart';
import 'package:hkmcommunity.app/screens/homePage/upcomingEvents/upcoming_events.dart';
import 'package:hkmcommunity.app/screens/homePage/upcomingEvents/upcoming_events_details.dart';
import 'package:hkmcommunity.app/screens/homePage/upcomingFestivels/upcoming_festivels.dart';
import 'package:hkmcommunity.app/screens/profilepage/other_user/other_profile.dart';
import 'package:shimmer/shimmer.dart';
import 'package:sizer/sizer.dart';
import 'package:skeletonizer/skeletonizer.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:visibility_detector/visibility_detector.dart';
import 'package:youtube_player_iframe/youtube_player_iframe.dart';

import '../../api_service/user_api_service.dart';
import '../../globalwidget/global_text.dart';
import '../../globla_function/globalFunctions.dart';
import '../../youtube_video/youtube_video.dart';
import '../responsive.dart';
import 'community_stars_page/community_stars_screeen.dart';
import 'festival_card/booked_events_card.dart';
import 'festival_card/all_booked_events_page.dart';
import 'upcomingFestivels/festival_details.dart';
import 'festival_card/upcoming_events_card.dart';
import 'festival_card/upcoming_Festival.dart';
import 'named-components/leaderboard.dart';
import 'named-components/model_class.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  YoutubePlayerController? _youtubeController;
  bool isLoading = true;
  bool _isControllerInitialized = false;
  bool isLoadingupcomingevent = true;
  bool isLoadingCommunityStars = true;
  List<String> carouselImages = [];
  bool _isInitialized = false;
  bool isPlayerVisible = false;
  String youtubeUrl = '';
  String youtubeTitle = '';
  bool showPlayer = false;
  bool isBannerLoading = true;
  List<Map<String, dynamic>> upcomingFestivals = [];
  List<Map<String, dynamic>> bookedEvents = [];
  List<Map<String, dynamic>> communityStars = [];
  List<dynamic> leaderboardData = [];
  void initializeYoutubePlayer(String url) {
    String? videoId = YoutubePlayerController.convertUrlToId(url);

    // If the default method fails, try manual extraction
    if (videoId == null || videoId.isEmpty) {
      videoId = _extractVideoIdFromUrl(url);
    }

    if (videoId != null && videoId.isNotEmpty) {
      try {
        _youtubeController = YoutubePlayerController.fromVideoId(
          videoId: videoId,
          autoPlay: true,
          params: const YoutubePlayerParams(
            showControls: true,
            showFullscreenButton: true,
          ),
        );
        setState(() {
          _isControllerInitialized = true;
        });
      } catch (e) {
        print("Error initializing YouTube player: $e");
        setState(() {
          _isControllerInitialized = false;
          showPlayer = false;
        });
      }
    } else {
      print("Invalid video URL, could not extract videoId from: $url");
      setState(() {
        _isControllerInitialized = false;
        showPlayer = false;
      });
    }
  }

  /////////
  Future<void> fetchBookedEvents() async {
    final response = await UserAPI().BookedEventsApi(context);
    if (!mounted) return;

    if (response != null && response['success'] == true) {
      final List<dynamic> bookings = response['data']['bookings'];

      if (mounted) {
        setState(() {
          bookedEvents = bookings.map<Map<String, dynamic>>((booking) {
            final event = booking['event'];
            return {
              'image': event['image'] ?? '',
              'title': event['title'] ?? '',
              'dateTime': _formatDate(event['date']),
              'duration': event['duration'] ?? '',
              'location': event['location'] ?? '',
              'id': booking['booking_id'] ?? 0,
            };
          }).toList();
          isLoading = false;
        });
      }
    } else {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  Future<void> fetchUpcomingFestivals() async {
    final response = await UserAPI().UpcomingFestivelsApi(context);
    if (response != null && response['success'] == true) {
      final List<dynamic> data = response['data'];

      setState(() {
        upcomingFestivals = data.map<Map<String, dynamic>>((item) {
          return {
            ...item,
            'dateTime': _formatDate(item['date']),
          };
        }).toList();
        isLoading = false;
      });
    } else {
      setState(() {
        isLoading = false;
      });
    }
  }

  Future<void> fetchUpcomingEvents() async {
    final response = await UserAPI().UpcomingEventsApi(context);
    if (response != null && response['success'] == true) {
      final List<dynamic> data = response['data'];

      setState(() {
        upcomingEvents = data.map<Map<String, dynamic>>((item) {
          return {
            ...item,
            'dateTime': _formatDate(item['date']),
          };
        }).toList();
        isLoadingupcomingevent = false;
      });
    } else {
      setState(() {
        isLoadingupcomingevent = false;
      });
    }
  }

  Future<void> fetchBannerImages() async {
    final response = await UserAPI().BannersApi(context);

    if (response != null && response['success'] == true) {
      final List banners = response['data'];
      setState(() {
        carouselImages =
            banners.map<String>((item) => item['banner'] as String).toList();
        isBannerLoading = false;
      });
    } else {
      setState(() {
        isBannerLoading = false;
      });
    }
  }

  Future<void> fetchCommunityStars() async {
    try {
      final response = await UserAPI().GetCommunityStarsApi(context);
      print('fetchCommunityStars Response: $response');
      if (!mounted) return;

      if (response != null && response['success'] == true) {
        final List<dynamic>? data = response['data'];
        if (data == null) {
          print('Error: response["data"] is null');
          setState(() {
            isLoadingCommunityStars = false;
          });
          return;
        }

        setState(() {
          communityStars = data.map<Map<String, dynamic>>((item) {
            return {
              'name': item['name']?.toString() ?? '',
              'id': item['id'],
              'role': 'Community Star',
              'highlight': '${item['postCount']?.toString() ?? '0'} Posts',
              'image': item['profile_avatar']?.toString() ??
                  'assets/images/default_profile.png',
            };
          }).toList();
          isLoadingCommunityStars = false;
        });
      } else {
        print('Error: Response is null or success is false');
        setState(() {
          isLoadingCommunityStars = false;
        });
      }
    } catch (e) {
      print('Error in fetchCommunityStars: $e');
      setState(() {
        isLoadingCommunityStars = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to load community stars')),
      );
    }
  }

  String _formatDate(String? dateStr) {
    if (dateStr == null || dateStr.isEmpty) return '';
    final date = DateTime.tryParse(dateStr);
    if (date == null) return '';
    final formatted =
        "${_monthName(date.month)} ${date.day}, ${_formatTime(date)}";
    return formatted;
  }

  String _monthName(int month) {
    const months = [
      '',
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec'
    ];
    return months[month];
  }

  String _formatTime(DateTime dateTime) {
    final hour = dateTime.hour > 12 ? dateTime.hour - 12 : dateTime.hour;
    final suffix = dateTime.hour >= 12 ? "PM" : "AM";
    final minute = dateTime.minute.toString().padLeft(2, '0');
    return "$hour:$minute $suffix";
  }

  List<Map<String, dynamic>> upcomingEvents = [];
  int activeIndex = 0;
  final CarouselSliderController carouselController =
      CarouselSliderController();

  // Sample leaderboard entries from the first code block
  Future<void> fetchLeaderboardData() async {
    final response = await UserAPI().GetLeaderBoardApi(context);
    if (response != null && response['success'] == true) {
      setState(() {
        leaderboardData = response['data'];
        isLoading = false;
      });
    } else {
      setState(() {
        isLoading = false;
      });
    }
  }

  String? _extractVideoIdFromUrl(String url) {
    try {
      final uri = Uri.parse(url);

      // Handle different YouTube URL formats
      if (uri.host.contains('youtube.com')) {
        // Regular YouTube URLs: https://www.youtube.com/watch?v=VIDEO_ID
        if (uri.queryParameters.containsKey('v')) {
          return uri.queryParameters['v'];
        }

        // Live URLs: https://www.youtube.com/live/VIDEO_ID
        if (uri.pathSegments.isNotEmpty && uri.pathSegments[0] == 'live') {
          return uri.pathSegments.length > 1 ? uri.pathSegments[1] : null;
        }

        // Embed URLs: https://www.youtube.com/embed/VIDEO_ID
        if (uri.pathSegments.isNotEmpty && uri.pathSegments[0] == 'embed') {
          return uri.pathSegments.length > 1 ? uri.pathSegments[1] : null;
        }
      }

      // Short URLs: https://youtu.be/VIDEO_ID
      if (uri.host == 'youtu.be' && uri.pathSegments.isNotEmpty) {
        return uri.pathSegments[0];
      }

      return null;
    } catch (e) {
      print("Error extracting video ID: $e");
      return null;
    }
  }

  Future<void> loadYoutubeUrl() async {
    try {
      final response = await UserAPI().YoutubeUrl(context);

      if (response != null &&
          response['success'] == true &&
          response['data'] != null) {
        final ytLink = response['data']['yt_link'] ?? '';
        final title = response['data']['title'] ?? '';

        if (ytLink.isNotEmpty) {
          initializeYoutubePlayer(ytLink);

          setState(() {
            youtubeUrl = ytLink;
            youtubeTitle = title;
          });

          // Only show player if controller was successfully initialized
          if (_isControllerInitialized) {
            setState(() {
              showPlayer = true;
            });
          }
        } else {
          setState(() {
            showPlayer = false;
            _isControllerInitialized = false;
          });
        }
      } else {
        setState(() {
          showPlayer = false;
          _isControllerInitialized = false;
        });
      }
    } catch (e) {
      print('Error loading YouTube URL: $e');
      setState(() {
        showPlayer = false;
        _isControllerInitialized = false;
      });
    } finally {
      setState(() {
        isLoading = false;
      });
    }
  }

  void _handleVisibilityChanged(VisibilityInfo info) {
    // Add comprehensive null checks
    if (_youtubeController == null || !_isControllerInitialized) return;

    final bool isVisible = info.visibleFraction > 0.5;
    if (isVisible != isPlayerVisible) {
      setState(() {
        isPlayerVisible = isVisible;
      });

      try {
        if (isVisible) {
          _youtubeController?.playVideo();
        } else {
          _youtubeController?.pauseVideo();
        }
      } catch (e) {
        print("Error controlling video playback: $e");
      }
    }
  }

  Future<void> _launchYouTubeUrl() async {
    if (youtubeUrl.isEmpty) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('No YouTube URL available'.tr())),
        );
      }
      return;
    }

    try {
      final Uri url = Uri.parse(youtubeUrl);
      if (!await launchUrl(url, mode: LaunchMode.externalApplication)) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Could_not_launch_YouTube_URL'.tr())),
          );
        }
      }
    } catch (e) {
      print("Error launching YouTube URL: $e");
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error launching YouTube URL'.tr())),
        );
      }
    }
  }

  @override
  void initState() {
    super.initState();
    isLoading = true;
    fetchBannerImages();
    loadYoutubeUrl();
    fetchUpcomingFestivals();
    fetchUpcomingEvents();
    fetchBookedEvents();

    fetchCommunityStars();
    fetchLeaderboardData();
  }

  @override
  void dispose() {
    // Safely dispose of the controller
    try {
      _youtubeController?.close();
    } catch (e) {
      print("Error disposing YouTube controller: $e");
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: () async {
        await Future.wait([
          loadYoutubeUrl(),
          fetchUpcomingFestivals(),
          fetchUpcomingEvents(),
          fetchBookedEvents(),
          fetchBannerImages(),
          fetchCommunityStars(),
        ]);
      },
      child: ConnectivityWrapper(
        onConnectionRestored: () {
          loadYoutubeUrl();
          fetchUpcomingFestivals();
          fetchUpcomingEvents();
          fetchBookedEvents();
          fetchBannerImages();
          fetchCommunityStars();
        },
        child: Scaffold(
          backgroundColor: appBackgroundColour,
          body: SingleChildScrollView(
            child: Column(
              children: [
                Stack(
                  alignment: Alignment.bottomCenter,
                  children: [
                    if (isBannerLoading)
                      Container(
                        height: 25.h,
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: Colors.grey[300],
                          borderRadius: BorderRadius.circular(12),
                        ),
                        // shimmer effect with lighter grey box - avoid full white box
                        child: Shimmer.fromColors(
                          baseColor: Colors.grey[300]!,
                          highlightColor: Colors.grey[100]!,
                          child: Container(
                            height: 25.h,
                            width: double.infinity,
                            // Use grey to avoid white flash
                            color: Colors.grey[300],
                          ),
                        ),
                      )
                    else if (carouselImages.isNotEmpty)
                      CarouselSlider.builder(
                        controller: carouselController,
                        itemCount: carouselImages.length,
                        itemBuilder: (context, index, realIndex) {
                          final imageUrl = carouselImages[index];
                          return ClipRRect(
                            borderRadius: BorderRadius.circular(0),
                            child: CachedNetworkImage(
                              imageUrl: imageUrl,
                              width: double.infinity,
                              fit: BoxFit.cover,
                              placeholder: (context, url) => Container(
                                height: 25.h,
                                width: double.infinity,
                                color: Colors.grey[300],
                                child: Center(
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.grey[600],
                                  ),
                                ),
                              ),
                              errorWidget: (context, url, error) => Container(
                                height: 25.h,
                                width: double.infinity,
                                color: Colors.grey[300],
                                child: Center(
                                  child: Icon(Icons.broken_image,
                                      color: Colors.grey[600]),
                                ),
                              ),
                            ),
                          );
                        },
                        options: CarouselOptions(
                          height: 25.h,
                          autoPlay: true,
                          enlargeCenterPage: false,
                          viewportFraction: 1.0,
                          onPageChanged: (index, reason) {
                            setState(() {
                              activeIndex = index;
                            });
                          },
                        ),
                      )
                    else
                      Container(
                        height: 25.h,
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: Colors.grey[200],
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Center(
                          child: Text(
                            'No_image_found'.tr(),
                            style: TextStyle(
                              color: Colors.black54,
                              fontSize: 16,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ),
                    if (!isBannerLoading && carouselImages.isNotEmpty)
                      Padding(
                        padding: EdgeInsets.only(bottom: 1.h),
                        child: AnimatedSmoothIndicator(
                          activeIndex: activeIndex,
                          count: carouselImages.length,
                          effect: ExpandingDotsEffect(
                            dotHeight: 1.h,
                            dotWidth: 1.w,
                            activeDotColor: appBlueColour,
                            dotColor: appwhite54Colour,
                          ),
                          onDotClicked: (index) {
                            carouselController.animateToPage(index);
                          },
                        ),
                      ),
                  ],
                ),
                Column(
                  children: [
                    SizedBox(height: 1.h),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 3.5.w),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Flexible(
                            child: Text(
                              youtubeTitle,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: GoogleFonts.mavenPro(
                                fontSize: isTab(context) ? 12.sp : 14.sp,
                                fontWeight: FontWeight.w600,
                                color: appPrimaryTextColour,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: 1.h),
                    isLoading
                        ? Shimmer.fromColors(
                            baseColor: Colors.grey[300]!,
                            highlightColor: Colors.grey[100]!,
                            child: Container(
                              height: 200,
                              width: double.infinity,
                              color: Colors.grey[300],
                              child: Center(
                                child: SvgPicture.asset(
                                  'assets/icons/HKM-Icon.svg',
                                  height: 60,
                                  width: 60,
                                ),
                              ),
                            ),
                          )
                        : Container(),
                    VisibilityDetector(
                      key: Key('youtube-player'),
                      onVisibilityChanged: _handleVisibilityChanged,
                      child: Container(
                        child: Stack(
                          children: [
                            if (showPlayer &&
                                _isControllerInitialized &&
                                _youtubeController != null)
                              YoutubePlayer(
                                controller: _youtubeController!,
                                aspectRatio: 16 / 9,
                              )
                            else if (isLoading)
                              Container(child: CircularProgressIndicator())
                            else if (!showPlayer)
                              const Text("No video available")
                            else
                              const Text("Loading video..."),

                            // or some loading widget
                            Positioned(
                              bottom: 8,
                              right: 8,
                              child: InkWell(
                                onTap: _launchYouTubeUrl,
                                borderRadius: BorderRadius.circular(8),
                                child: Container(
                                  height: 4.h,
                                  width: 20.w,
                                  padding: EdgeInsets.symmetric(
                                      horizontal: 8, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: Colors.transparent,
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    SizedBox(height: 2.4.h),
                    if (upcomingFestivals.isNotEmpty)
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: 3.5.w),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: TextWidget(
                                text: "Upcoming_Temple_Festivals".tr(),
                                fontSize: isTab(context) ? 12.sp : 14.sp,
                                fontWeight: FontWeight.w600,
                                overflow: TextOverflow.ellipsis,
                                maxLines: 1,
                                fontFamily: AppFontFamily.mavenPro,
                                color: appPrimaryTextColour,
                              ),
                            ),
                            InkWell(
                              onTap: () {
                                Estu.navigateTo(
                                    context, UpcomingFestivalPage());
                              },
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  TextWidget(
                                    text: 'See_all'.tr(),
                                    overflow: TextOverflow.ellipsis,
                                    maxLines: 1,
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
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    if (upcomingFestivals.isNotEmpty)
                      SizedBox(
                        height: 1.h,
                      ),
                    if (upcomingFestivals.isNotEmpty)
                      SizedBox(
                        height: 25.h,
                        width: double.infinity,
                        child: Skeletonizer(
                          justifyMultiLineText: true,
                          enabled: isLoading,
                          child: upcomingFestivals.isEmpty
                              ? Center(
                                  child: Text(
                                      'No_upcoming_festivals_available.'.tr()))
                              : ListView.builder(
                                  padding: EdgeInsets.only(left: 3.w),
                                  itemCount: upcomingFestivals.length,
                                  scrollDirection: Axis.horizontal,
                                  shrinkWrap: true,
                                  itemBuilder: (context, index) {
                                    final fest = upcomingFestivals[index];
                                    return Padding(
                                      padding: const EdgeInsets.all(2.0),
                                      child:
                                          UpcomingFestivalCard(festival: fest),
                                    );
                                  },
                                ),
                        ),
                      ),
                    SizedBox(height: 2.2.h),
                    if (upcomingEvents.isNotEmpty)
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: 3.5.w),
                        child: Column(
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                TextWidget(
                                  text: "Upcoming_Events".tr(),
                                  fontSize: isTab(context) ? 13.sp : 15.sp,
                                  fontWeight: FontWeight.w600,
                                  fontFamily: AppFontFamily.mavenPro,
                                  color: appPrimaryTextColour,
                                ),
                                InkWell(
                                  onTap: () {
                                    Estu.navigateTo(
                                        context, UpcomingEventsPage());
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
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            Row(
                              children: [
                                TextWidget(
                                  text: "Discover_&_Join_Now".tr(),
                                  fontSize: isTab(context) ? 8.sp : 10.sp,
                                  fontWeight: FontWeight.w500,
                                  fontFamily: AppFontFamily.mavenPro,
                                  color: tGrey.withOpacity(0.8),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    if (upcomingEvents.isNotEmpty)
                      SizedBox(
                        height: 1.5.h,
                      ),
                    if (upcomingEvents.isNotEmpty)
                      SizedBox(
                        height: 36.2.h,
                        child: isLoadingupcomingevent
                            ? Skeletonizer(
                                justifyMultiLineText: true,
                                enabled: true,
                                child: ListView.builder(
                                  scrollDirection: Axis.horizontal,
                                  padding: EdgeInsets.only(left: 3.w),
                                  itemCount: 3,
                                  itemBuilder: (context, index) {
                                    return Padding(
                                      padding: EdgeInsets.only(
                                          left: 1.w, right: 0.7.w),
                                      child: UpcomingEventShimmerCard(),
                                    );
                                  },
                                ),
                              )
                            : upcomingEvents.isEmpty
                                ? Center(
                                    child: Text(
                                      'No_upcomingEvents_available.'.tr(),
                                      style: TextStyle(
                                        fontSize:
                                            isTab(context) ? 10.sp : 12.sp,
                                        color: tGrey300[600],
                                      ),
                                    ),
                                  )
                                : ScrollConfiguration(
                                    behavior: ScrollConfiguration.of(context)
                                        .copyWith(
                                      scrollbars: false,
                                      overscroll: false,
                                    ),
                                    child: ListView.builder(
                                      scrollDirection: Axis.horizontal,
                                      itemCount: upcomingEvents.length,
                                      padding: EdgeInsets.only(left: 3.w),
                                      itemBuilder: (context, index) {
                                        final event = upcomingEvents[index];
                                        return Padding(
                                          padding: EdgeInsets.only(
                                              left: 1.w, right: 0.5.w),
                                          child: UpcomingEventsCard(
                                            event: event,
                                            onTap: () {
                                              Estu.navigateTo(
                                                context,
                                                EventDetailPage(event: event),
                                              );
                                            },
                                          ),
                                        );
                                      },
                                    ),
                                  ),
                      ),
                    SizedBox(height: 1.0.h),
                    if (bookedEvents.isNotEmpty)
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: 3.5.w),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: TextWidget(
                                text: 'Booked_Events'.tr(),
                                fontSize: isTab(context) ? 16.sp : 15.sp,
                                fontWeight: FontWeight.w500,
                                color: appPrimaryTextColour,
                                fontFamily: AppFontFamily.signika,
                              ),
                            ),
                            InkWell(
                              onTap: () {
                                Estu.navigateTo(context, BookedEventsPage());
                              },
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  TextWidget(
                                    text: 'See_all'.tr(),
                                    overflow: TextOverflow.ellipsis,
                                    maxLines: 1,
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
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    if (bookedEvents.isNotEmpty) SizedBox(height: 1.0.h),
                    if (bookedEvents.isNotEmpty)
                      SizedBox(
                        height: 43.h,
                        width: 100.w,
                        child: isLoading
                            ? Skeletonizer(
                                justifyMultiLineText: true,
                                enabled: true,
                                child: ListView.builder(
                                  scrollDirection: Axis.horizontal,
                                  itemCount: 3,
                                  itemBuilder: (context, index) {
                                    return Padding(
                                      padding: EdgeInsets.only(
                                          left: 1.w, right: 0.7.w),
                                      child: BookedEventShimmerCard(),
                                    );
                                  },
                                ),
                              )
                            : bookedEvents.isEmpty
                                ? Center(
                                    child: Text(
                                      'No_bookedEvents_available.'.tr(),
                                      style: TextStyle(
                                        fontSize: 16,
                                        color: Colors.grey[600],
                                      ),
                                    ),
                                  )
                                : ListView.builder(
                                    scrollDirection: Axis.horizontal,
                                    itemCount: bookedEvents.length,
                                    padding: EdgeInsets.only(left: 3.5.w),
                                    itemBuilder: (context, index) {
                                      final fest = bookedEvents[index];
                                      return SizedBox(
                                        width: isTab(context) ? 80.w : 85.w,
                                        height: 45.h,
                                        child: BookedEventsCard(
                                          image: fest['image'],
                                          title: fest['title'],
                                          dateTime: fest['dateTime'],
                                          duration: fest['duration'],
                                          location: fest['location'],
                                          id: fest['id'],
                                        ),
                                      );
                                    },
                                  ),
                      ),
                    if (communityStars.isNotEmpty)
                      Padding(
                        padding: EdgeInsets.symmetric(
                            horizontal: 3.w, vertical: 4.h),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                ShaderMask(
                                  shaderCallback: (bounds) => LinearGradient(
                                    colors: appPgradient,
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                  ).createShader(Rect.fromLTWH(
                                      0, 0, bounds.width, bounds.height)),
                                  child: TextWidget(
                                    text: 'Community_Stars'.tr(),
                                    fontSize: isTab(context) ? 14.sp : 16.sp,
                                    fontWeight: FontWeight.w500,
                                    color: appWhiteColour,
                                    fontFamily: AppFontFamily.signika,
                                  ),
                                ),
                                InkWell(
                                  onTap: () {
                                    Estu.navigateTo(
                                        context, CommunityStarsPage());
                                  },
                                  child: Row(
                                    children: [
                                      TextWidget(
                                        text: 'See_all'.tr(),
                                        fontSize:
                                            isTab(context) ? 10.sp : 11.sp,
                                        fontWeight: FontWeight.w500,
                                        color: appBlue50Colour,
                                        fontFamily: AppFontFamily.mavenPro,
                                      ),
                                      SizedBox(width: 1.w),
                                      Image.asset(
                                        Images.forwardArrow,
                                        width: isTab(context) ? 10.sp : 11.sp,
                                        height: isTab(context) ? 10.sp : 11.sp,
                                        color: appBlue50Colour,
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(height: 2.4.h),
                            SizedBox(
                              height: 24.h,
                              child: isLoadingCommunityStars
                                  ? Skeletonizer(
                                      justifyMultiLineText: true,
                                      enabled: true,
                                      child: ListView.builder(
                                        scrollDirection: Axis.horizontal,
                                        itemCount: 3,
                                        itemBuilder: (context, index) {
                                          return Container(
                                            width: 42.w,
                                            child: Stack(
                                              alignment: Alignment.topCenter,
                                              children: [
                                                Positioned(
                                                  top: 40,
                                                  child: Container(
                                                    width: 42.w,
                                                    height: 17.h,
                                                    decoration: BoxDecoration(
                                                      color: appWhiteColour,
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                              20),
                                                      boxShadow: [
                                                        BoxShadow(
                                                          color:
                                                              BoxshadowColour,
                                                          blurRadius: 6,
                                                          offset: Offset(0, 2),
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                                ),
                                                Container(
                                                  width:
                                                      isTab(context) ? 78 : 80,
                                                  height:
                                                      isTab(context) ? 78 : 80,
                                                  padding: EdgeInsets.all(4),
                                                  decoration: BoxDecoration(
                                                    color: appWhiteColour,
                                                    borderRadius:
                                                        BorderRadius.all(
                                                            Radius.circular(
                                                                40)),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          );
                                        },
                                      ),
                                    )
                                  : communityStars.isEmpty
                                      ? Center(
                                          child: Text(
                                            'No_community_stars_available'.tr(),
                                            style: TextStyle(
                                              fontSize: isTab(context)
                                                  ? 10.sp
                                                  : 12.sp,
                                              color: tGrey300[600],
                                            ),
                                          ),
                                        )
                                      : ListView.builder(
                                          scrollDirection: Axis.horizontal,
                                          itemCount: communityStars.length,
                                          itemBuilder: (context, index) {
                                            final star = communityStars[index];
                                            return InkWell(
                                              onTap: () {
                                                print(
                                                    'Tapped on id: ${star['id']}');
                                                Estu.navigateTo(
                                                  context,
                                                  OtherProfileScreen(
                                                      userId: star['id']),
                                                );
                                              },
                                              child: Container(
                                                margin: EdgeInsets.only(
                                                    left: index == 0 ? 0 : 12),
                                                width: 42.w,
                                                child: Stack(
                                                  alignment:
                                                      Alignment.topCenter,
                                                  children: [
                                                    Positioned(
                                                      top: 40,
                                                      child: Container(
                                                        width: 42.w,
                                                        height: 17.h,
                                                        padding:
                                                            EdgeInsets.only(
                                                                top: 40,
                                                                bottom: 16),
                                                        decoration:
                                                            BoxDecoration(
                                                          color: appWhiteColour,
                                                          borderRadius:
                                                              BorderRadius
                                                                  .circular(20),
                                                          boxShadow: [
                                                            BoxShadow(
                                                              color:
                                                                  BoxshadowColour,
                                                              blurRadius: 6,
                                                              offset:
                                                                  Offset(0, 2),
                                                            ),
                                                          ],
                                                        ),
                                                        child: Column(
                                                          children: [
                                                            SizedBox(
                                                              height: 3.5.h,
                                                            ),
                                                            TextWidget(
                                                              text:
                                                                  star['name'],
                                                              textAlign:
                                                                  TextAlign
                                                                      .center,
                                                              fontSize:
                                                                  isTab(context)
                                                                      ? 12
                                                                      : 14,
                                                              fontWeight:
                                                                  FontWeight
                                                                      .w800,
                                                              color:
                                                                  Black1Colour,
                                                              fontFamily:
                                                                  AppFontFamily
                                                                      .signika,
                                                            ),
                                                            SizedBox(
                                                                height: 1.h),
                                                            TextWidget(
                                                              text: star[
                                                                  'highlight'],
                                                              textAlign:
                                                                  TextAlign
                                                                      .center,
                                                              fontSize:
                                                                  isTab(context)
                                                                      ? 10
                                                                      : 12,
                                                              fontWeight:
                                                                  FontWeight
                                                                      .bold,
                                                              color:
                                                                  Black1Colour,
                                                              fontFamily:
                                                                  AppFontFamily
                                                                      .mavenPro,
                                                            ),
                                                          ],
                                                        ),
                                                      ),
                                                    ),
                                                    CircleAvatar(
                                                      radius: (isTab(context)
                                                          ? 44
                                                          : 50),
                                                      backgroundColor:
                                                          Colors.transparent,
                                                      child: Container(
                                                        width: (isTab(context)
                                                                ? 44
                                                                : 50) *
                                                            2,
                                                        height: (isTab(context)
                                                                ? 44
                                                                : 50) *
                                                            2,
                                                        decoration:
                                                            BoxDecoration(
                                                          shape:
                                                              BoxShape.circle,
                                                          color: appWhiteColour,
                                                          border: Border.all(
                                                            color:
                                                                appWhiteColour,
                                                            width: 4,
                                                          ),
                                                          boxShadow: [
                                                            BoxShadow(
                                                              color: Colors.grey
                                                                  .withOpacity(
                                                                      0.2),
                                                              spreadRadius: 2,
                                                              blurRadius: 6,
                                                              offset:
                                                                  Offset(0, 2),
                                                            ),
                                                          ],
                                                        ),
                                                        child: ClipOval(
                                                          child: (star['image'] !=
                                                                      null &&
                                                                  star['image']
                                                                      .toString()
                                                                      .trim()
                                                                      .isNotEmpty)
                                                              ? CachedNetworkImage(
                                                                  imageUrl: star[
                                                                      'image'],
                                                                  width: (isTab(
                                                                              context)
                                                                          ? 44
                                                                          : 50) *
                                                                      2,
                                                                  height: (isTab(
                                                                              context)
                                                                          ? 44
                                                                          : 50) *
                                                                      2,
                                                                  fit: BoxFit
                                                                      .cover,
                                                                  placeholder: (context,
                                                                          url) =>
                                                                      _buildDefaultPersonIcon(isTab(
                                                                              context)
                                                                          ? 44
                                                                          : 50),
                                                                  errorWidget: (context,
                                                                          url,
                                                                          error) =>
                                                                      _buildDefaultPersonIcon(isTab(
                                                                              context)
                                                                          ? 44
                                                                          : 50),
                                                                )
                                                              : _buildDefaultPersonIcon(
                                                                  isTab(context)
                                                                      ? 44
                                                                      : 50),
                                                        ),
                                                      ),
                                                    )
                                                  ],
                                                ),
                                              ),
                                            );
                                          },
                                        ),
                            ),
                          ],
                        ),
                      ),
                    if (leaderboardData.isNotEmpty)
                      isLoading
                          ? Center(child: CircularProgressIndicator())
                          : Container(
                              margin: EdgeInsets.symmetric(horizontal: 10),
                              width: double.infinity,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(25),
                                color: appWhiteColour,
                                boxShadow: [
                                  BoxShadow(
                                    color: BoxshadowColour,
                                    blurRadius: 6,
                                    offset: Offset(0, 2),
                                  ),
                                ],
                              ),
                              child: Padding(
                                padding: EdgeInsets.all(8.0),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Padding(
                                      padding: EdgeInsets.all(8.0),
                                      child: ShaderMask(
                                        shaderCallback: (bounds) =>
                                            LinearGradient(
                                          colors: RedYellowColour,
                                          begin: Alignment.topLeft,
                                          end: Alignment.bottomRight,
                                        ).createShader(Rect.fromLTWH(0, 0,
                                                bounds.width, bounds.height)),
                                        child: Text(
                                          'Shadhana_leader_Board'.tr(),
                                          style: GoogleFonts.wixMadeforDisplay(
                                            fontSize: isTab(context) ? 15 : 17,
                                            fontWeight: FontWeight.w700,
                                            color: appWhiteColour,
                                          ),
                                        ),
                                      ),
                                    ),
                                    LeaderboardContainer(
                                        entries: leaderboardData),
                                  ],
                                ),
                              ),
                            ),
                    SizedBox(
                      height: isTab(context) ? 28 : 30,
                    ),
                    Padding(
                      padding: EdgeInsets.only(left: 3.w),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.start,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "chant_connect_grow".tr(),
                                style: GoogleFonts.mavenPro(
                                  fontSize: isTab(context) ? 25.sp : 27.sp,
                                  fontWeight: FontWeight.w900,
                                  color: BlackColour.withOpacity(0.1),
                                ),
                              ),
                              SizedBox(height: 4),
                              Text(
                                "on_the_path_of_devotion".tr(),
                                style: GoogleFonts.mavenPro(
                                  fontSize: isTab(context) ? 16.sp : 18.sp,
                                  fontWeight: FontWeight.w400,
                                  color: BlackColour.withOpacity(0.1),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    SizedBox(
                      height: isTab(context) ? 30 : 32,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

Widget _buildDefaultPersonIcon(double radius) {
  return Container(
    width: radius * 2,
    height: radius * 2,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [
          Color(0xFF4A90E2), // Beautiful blue
          Color(0xFF7B68EE), // Beautiful purple
        ],
      ),
    ),
    child: Icon(
      Icons.person,
      size: radius * 1.0,
      color: Colors.white,
    ),
  );
}
