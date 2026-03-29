import 'dart:async';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:carousel_slider_plus/carousel_slider_plus.dart';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/svg.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hkmcommunity.app/screens/feedpage/create_post_page.dart';
import 'package:share_plus/share_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sizer/sizer.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';
import 'package:timeago/timeago.dart';
import 'package:timeago/timeago.dart';
import 'package:timeago/timeago.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../api_service/user_api_service.dart';
import '../../../constants/constants.dart';
import '../../../constants/imageConstant.dart';
import '../../../globalwidget/global_text.dart';
import '../../../globla_function/globalFunctions.dart';
import '../../../vediosPage/vedios_page.dart';
import '../../feedpage/componants/emojilist.dart';
import '../../feedpage/componants/share_url.dart';
import '../../responsive.dart';

import 'package:timeago/timeago.dart' as timeago;

import '../other_user/other_profile.dart';
import '../profileSettings/accouts&profile/edit_profile_Page.dart';
import '../profilepage.dart';

String formatTimestamp(String? timestamp,
    {required Map<String, dynamic> debugContext}) {
  if (timestamp == null || timestamp.isEmpty) {
    print(
        'Timestamp is null or empty for object: $debugContext. Check _fetchCommentsForPost or _fetchReplayCommentsForPost for missing created_at.');
    return 'Unknown time';
  }

  try {
    final dateTime = DateTime.parse(timestamp).toLocal();
    return timeago.format(dateTime);
  } catch (e) {
    print(
        'Invalid timestamp format: $timestamp for object: $debugContext. Check _fetchCommentsForPost or _fetchReplayCommentsForPost for incorrect created_at mapping.');
    return 'Unknown time';
  }
}

class ShortTimeMessages implements timeago.LookupMessages {
  @override
  String prefixAgo() => '';
  @override
  String prefixFromNow() => '';
  @override
  String suffixAgo() => '';
  @override
  String suffixFromNow() => '';
  @override
  String lessThanOneMinute(int seconds) => '${seconds}s';
  @override
  String aboutAMinute(int minutes) => '1m';
  @override
  String minutes(int minutes) => '${minutes}m';
  @override
  String aboutAnHour(int minutes) => '1h';
  @override
  String hours(int hours) => '${hours}h';
  @override
  String aDay(int hours) => '1d';
  @override
  String days(int days) => '${days}d';
  @override
  String aboutAMonth(int days) => '4w';
  @override
  String months(int months) => '${months}mo';
  @override
  String aboutAYear(int year) => '1y';
  @override
  String years(int years) => '${years}y';
  @override
  String wordSeparator() => ' ';
}

class Feed {
  final int id;
  final String title;
  final List<FeedFile> files;
  final int fileType;
  final FeedUser user;
  final DateTime createdAt;

  final ValueNotifier<int> likeCount;
  final ValueNotifier<int> commentCount;
  final ValueNotifier<int> shareCount;

  final ValueNotifier<bool> liked;
  final ValueNotifier<bool> saved;

  final ValueNotifier<bool> isFollowing;
  final bool isOp;

  Feed({
    required this.id,
    required this.title,
    required this.files,
    required this.fileType,
    required this.user,
    required this.createdAt,
    required int likesCount,
    required int commentsCount,
    required int shares,
    required bool liked,
    required bool saved,
    required bool isFollowing,
    required this.isOp,
  })  : liked = ValueNotifier<bool>(liked),
        saved = ValueNotifier<bool>(saved),
        likeCount = ValueNotifier<int>(likesCount),
        commentCount = ValueNotifier<int>(commentsCount),
        shareCount = ValueNotifier<int>(shares),
        isFollowing = ValueNotifier<bool>(isFollowing);

  factory Feed.fromJson(Map<String, dynamic> json) {
    return Feed(
      id: json['id'],
      title: json['title'] ?? '',
      files: (json['files'] as List<dynamic>? ?? [])
          .map((fileJson) => FeedFile.fromJson(fileJson))
          .toList(),
      fileType: json['file_type'] ?? 0,
      user: FeedUser.fromJson(json['user'] ?? {}),
      createdAt: DateTime.tryParse(json['created_at'] ?? '') ?? DateTime.now(),
      likesCount: json['likesCount'] ?? 0,
      commentsCount: json['commentsCount'] ?? 0,
      shares: json['shares'] ?? 0,
      liked: json['is_liked'] ?? false,
      saved: json['is_added'] ?? false,
      isFollowing: json['is_following'] ?? false,
      isOp: json['is_op'] ?? false,
    );
  }
}

class _Emoji {
  final String emoji;
  _Emoji(this.emoji);
  @override
  String toString() => emoji;
}

class FeedFile {
  final String fileUri;

  FeedFile({required this.fileUri});

  factory FeedFile.fromJson(Map<String, dynamic> json) {
    return FeedFile(
      fileUri: json['file_uri'] ?? '',
    );
  }
}

class FeedUser {
  final String name;
  final String profileAvatar;
  final int id;

  FeedUser({required this.name, required this.profileAvatar, required this.id});

  factory FeedUser.fromJson(Map<String, dynamic> json) {
    return FeedUser(
      name: json['name'] ?? '',
      profileAvatar: json['profile_avatar'] ?? '',
      id: json['id'] ?? 0,
    );
  }
}

class OtherUserPosts extends StatefulWidget {
  final int userId; // Add this line
  final int? initialPostId; // ✅ add

  const OtherUserPosts({
    Key? key,
    required this.userId,
    this.initialPostId,
  }) : super(key: key);

  @override
  State<OtherUserPosts> createState() => _FeedPageState();
}

class _FeedPageState extends State<OtherUserPosts> {
  final TextEditingController _commentController = TextEditingController();
  Map<int, List<Map<String, dynamic>>> _commentsMap = {};
  Map<int, List<Map<String, dynamic>>> _replayCommentsMap = {};
  final expandedReplies = ValueNotifier<Set<int>>({});
  final expandedNestedReplies = ValueNotifier<Set<int>>({});
  bool _didJump = false;
  bool _isFollowLoading = false;
  String selectedTab = 'All'.tr();

  List<Feed> feeds = [];
  bool isLoading = true;
  bool isPaginating = false;
  bool hasMore = true;
  String? errorMessage;

  int page = 0;
  final int limit = 10;
  final ScrollController _scrollController = ScrollController();
  int _activeCarouselIndex = 0;
  final CarouselSliderController _carouselController =
      CarouselSliderController();

  final PageController _pageController = PageController();

  String? _profileAvatarUrl = profileAvatarNotifier.value;

  Future<void> _fetchProfile() async {
    final response = await UserAPI().UpdateProfileApi(context);

    if (response != null && response['success'] == true) {
      setState(() {
        _profileAvatarUrl = response['data']['profile_avatar'];
      });
    }
  }

  @override
  void initState() {
    super.initState();
    _fetchFeedData();

    _fetchProfile();

    profileAvatarNotifier.addListener(() {
      setState(() {
        _profileAvatarUrl = profileAvatarNotifier.value;
      });
    });
    _scrollController.addListener(_handleScroll);
  }

  @override
  void dispose() {
    _scrollController.removeListener(_handleScroll);
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _fetchCommentsForPost({
    required BuildContext context,
    required int postId,
    required int postIndex,
    void Function(void Function())? setModal, // ✅ Make optional
  }) async {
    final response = await UserAPI().FeedGetCommentApi(context, id: postId);
    if (response != null && response['success'] == true) {
      final List<dynamic> data = response['data'];
      final comments = data
          .map((c) => {
                'name': c['user']['name'] ?? 'Anonymous',
                'profile': c['user']['profile_avatar'] ?? '',
                'comment': c['body'] ?? '',
                'id': c['id'] ?? '',
                'created_at': c['created_at'] ?? '',
                'user_id': c['user']['id'] ?? 0, // Add user_id for replies
              })
          .toList();

      if (setModal != null) {
        setModal(() => _commentsMap[postIndex] = comments);
      } else {
        setState(() => _commentsMap[postIndex] = comments);
      }
    }
  }

  Future<void> _fetchReplayCommentsForPost({
    required BuildContext context,
    required int commentId,
    void Function(void Function())? setModal,
  }) async {
    final response =
        await UserAPI().FeedGetReplyCommentApi(context, id: commentId);
    if (response != null && response['success'] == true) {
      final List<dynamic> data = response['data'];
      final comments = data
          .map((c) => {
                'name': c['user']['name'] ?? 'Anonymous',
                'profile': c['user']['profile_avatar'] ?? '',
                'comment': c['body'] ?? '',
                'id': c['id'] ?? '',
                'created_at': c['created_at'] ?? '',
                'user_id': c['user']['id'] ?? 0, // Add user_id for replies
              })
          .toList();

      if (setModal != null) {
        setModal(() =>
            _replayCommentsMap[commentId] = comments); // Use commentId as key
      } else {
        setState(() =>
            _replayCommentsMap[commentId] = comments); // Use commentId as key
      }
    }
  }

  Future<void> _updateFeedCounts(BuildContext context, Feed item) async {
    final response = await UserAPI().FeedGetlIKECommentShareCountApi(
      context,
      id: item.id,
    );

    if (response != null && response['success'] == true) {
      final data = response['data'];
      item.likeCount.value = data['like_count'] ?? 0;
      item.commentCount.value = data['comment_count'] ?? 0;
      item.shareCount.value = data['share_count'] ?? 0;
    }
  }

  void _handleScroll() {
    if (_scrollController.position.pixels >=
            _scrollController.position.maxScrollExtent - 200 &&
        hasMore &&
        !isPaginating &&
        !isLoading) {
      _fetchFeedData(paginate: true);
    }
  }

  // Add this method to your widget class

  Future<Size> _getImageSize(String imageUrl) async {
    final Completer<Size> completer = Completer();

    final Image image = Image.network(imageUrl);

    image.image.resolve(const ImageConfiguration()).addListener(
      ImageStreamListener((ImageInfo info, bool _) {
        completer.complete(Size(
          info.image.width.toDouble(),
          info.image.height.toDouble(),
        ));
      }),
    );

    return completer.future;
  }

  void _jumpToPostId(int postId) {
    // 1. Force the tab to 'All' so the post is actually in the list
    if (selectedTab != 'All'.tr()) {
      setState(() => selectedTab = 'All'.tr());
    }

    // 2. Find where the post exists in your data list
    final feedIndex = filteredFeed.indexWhere((f) => f.id == postId);

    if (feedIndex != -1) {
      // 3. Calculate the actual ListView index
      // Your ListView builder logic inserts widgets at index 2 and 6
      int listIndex = feedIndex;

      // If the post is after the first injection (index 2)
      if (feedIndex >= 2) listIndex += 1;

      // If the post is after the second injection (index 5 in feed -> index 6 in list)
      if (feedIndex >= 5) listIndex += 1;

      // 4. Calculate Offset
      // We assume an approximate height for a post card (Card + Padding + Header).
      // 550.0 is a safe average for image posts.
      double estimatedItemHeight = 550.0;
      double targetOffset = listIndex * estimatedItemHeight;

      // 5. Execute Scroll
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (_scrollController.hasClients) {
          // Use jumpTo so it appears instantly, rather than scrolling visibly
          _scrollController.jumpTo(targetOffset);
        }
      });
    } else {
      print("Debug: Post ID $postId not found in fetched feeds.");
    }
  }

  Future<void> _fetchFeedData({bool paginate = false}) async {
    if (paginate) {
      setState(() => isPaginating = true);
      page++;
    } else {
      setState(() {
        isLoading = true;
        errorMessage = null;
        page = 0;
        feeds.clear();
      });
    }

    try {
      final resp = await UserAPI().FeedGetOtherFeedsApi(
        id: widget.userId,
        context,
        type: "infinite",
        offset: page,
      );

      if (resp != null && resp['success'] == true) {
        final feedData = resp['feeds'] as List<dynamic>? ?? [];
        final pagination = resp['pagination'] as Map<String, dynamic>? ?? {};

        setState(() {
          feeds.addAll(feedData.map((j) => Feed.fromJson(j)).toList());
          hasMore = pagination['hasMore'] ?? false;
          isLoading = false;
          isPaginating = false;
        });

        // ✅ FIX: Trigger jump only after the first load is successful
        if (!_didJump && widget.initialPostId != null && !paginate) {
          _didJump = true;
          // Add a slight delay to allow the ListView to build the initial frame
          Future.delayed(const Duration(milliseconds: 100), () {
            _jumpToPostId(widget.initialPostId!);
          });
        }
      } else {
        throw Exception('API returned failure');
      }
    } catch (e) {
      setState(() {
        errorMessage = e.toString();
        isLoading = false;
        isPaginating = false;
      });
    }
  }

  List<Feed> get filteredFeed {
    if (selectedTab == 'All'.tr()) return feeds;

    return feeds.where((f) {
      final type = f.fileType == 0
          ? 'image'.tr()
          : f.fileType == 1
              ? 'video'.tr()
              : 'text'.tr();
      return type == selectedTab.toLowerCase();
    }).toList();
  }

  void _launchURL(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else {
      throw 'Could not launch $url';
    }
  }

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: () async {
        await Future.wait([_fetchFeedData()]);
      },
      child: Scaffold(
          backgroundColor: appBackgroundColour,
          appBar: AppBar(
            backgroundColor: appScaffoldBg,
            scrolledUnderElevation: 0,
            leading: Padding(
              padding: EdgeInsets.all(8.0),
              child: InkWell(
                onTap: () => Navigator.pop(context),
                child: Image.asset(
                  Images.backArrowIcon,
                  height: 5.h,
                  width: 5.w,
                ),
              ),
            ),
            title: Text(
              'My_Posts'.tr(), // ✅ localized
              style: GoogleFonts.signika(
                fontSize: isTab(context) ? 12.sp : 14.sp,
                fontWeight: FontWeight.w600,
                color: BlackColour,
              ),
            ),
          ),
          // floatingActionButton: SizedBox(
          //
          //   child: FloatingActionButton(
          //     backgroundColor:appScaffoldBg,
          //     onPressed: () async{
          //       await Navigator.push(
          //         context,
          //         MaterialPageRoute(builder: (context) => CreatePostPage()),
          //       ).then((shouldRefresh) {
          //         if (shouldRefresh == true) {
          //           _fetchFeedData();
          //         }
          //       });
          //
          //     },
          //     shape:  CircleBorder(),
          //     child: Image.asset(
          //       Images.floatingActionButton,
          //       height: 75,
          //       width: 75,
          //       fit: BoxFit.cover,
          //     ),
          //   ),
          // ),
          body: Column(
            children: [
              Padding(
                padding: EdgeInsets.symmetric(vertical: 8.0),
                child: Row(
                  children: ['All', 'Image', 'Video', 'Text'].map((tab) {
                    final selected = selectedTab == tab;
                    return GestureDetector(
                      onTap: () => setState(() => selectedTab = tab),
                      child: Container(
                        margin: EdgeInsets.symmetric(horizontal: 6),
                        padding:
                            EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: selected ? Orange : appWhiteColour,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: selected
                                ? appTransparentColour
                                : appbodarColour.withOpacity(.1),
                          ),
                        ),
                        child: TextWidget(
                          text: tab,
                          fontSize: isTab(context) ? 12 : 14,
                          fontWeight: FontWeight.w600,
                          color: selected ? tWhite : tGrey,
                          fontFamily: AppFontFamily.mavenPro,
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
              Expanded(
                child: isLoading && feeds.isEmpty
                    ? Center(child: CircularProgressIndicator())
                    : errorMessage != null && feeds.isEmpty
                        ? Center(child: Text('Error: $errorMessage'))
                        : filteredFeed.isEmpty
                            ? Center(
                                child: TextWidget(
                                  text: feeds.isEmpty
                                      ? 'No User posts found'
                                      : 'No ${selectedTab.toLowerCase()}s found',
                                  fontSize: isTab(context) ? 14 : 16,
                                  fontWeight: FontWeight.w500,
                                  color: tGrey,
                                  fontFamily: AppFontFamily.mavenPro,
                                ),
                              )
                            : ListView.builder(
                                controller: _scrollController,
                                padding: EdgeInsets.zero,
                                itemCount: filteredFeed.length +
                                        3 +
                                        (isPaginating ? 1 : 0) ??
                                    0,
                                itemBuilder: (ctx, index) {
                                  if (index == 2)
                                    return buildSuggestedDevoteesSection();
                                  if (index == 6)
                                    return buildSuggestedDevoteesSection1();
                                  if (index == filteredFeed.length + 2) {
                                    return Padding(
                                      padding: const EdgeInsets.symmetric(
                                          vertical: 20),
                                      child: Row(
                                        children: [
                                          Padding(
                                            padding: EdgeInsets.only(left: 8.0),
                                            child: Image.asset(
                                              Images.feedpagebg,
                                              fit: BoxFit.fill,
                                              width: 62.w,
                                              height: 20.h,
                                            ),
                                          ),
                                        ],
                                      ),
                                    );
                                  }

                                  int ai = index;
                                  if (index > 6) {
                                    ai -= 2;
                                  } else if (index > 2) {
                                    ai -= 1;
                                  }

                                  if (ai < filteredFeed.length) {
                                    return _buildFeedCard(filteredFeed[ai], ai);
                                  }

                                  if (isPaginating) {
                                    return const Padding(
                                      padding: EdgeInsets.all(8.0),
                                      child: Center(
                                          child: CircularProgressIndicator()),
                                    );
                                  }

                                  return const SizedBox.shrink();
                                },
                              ),
              ),
            ],
          )),
    );
  }

  Widget _buildFeedCard(Feed item, int idx) {
    final created = DateFormat('MMM d, yyyy').format(item.createdAt);
    final images = item.files
        .where((f) => item.fileType == 0)
        .map((f) => f.fileUri)
        .toList();
    final videoUrl = item.fileType == 1 && item.files.isNotEmpty
        ? item.files.first.fileUri
        : null;

    return Card(
      elevation: 0,
      margin: EdgeInsets.only(bottom: 8),
      color: tWhite,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: EdgeInsets.only(top: 14.0, bottom: 8),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            SizedBox(width: 10),
            InkWell(
              onTap: () {
                if (item.isOp)
                  Estu.navigateTo(
                    context,
                    ProfileScreen(),
                  );
                else
                  // Navigate to other profile screen
                  Estu.navigateTo(
                      context,
                      OtherProfileScreen(
                        userId: item.user.id,
                      ));
              },
              child: CircleAvatar(
                radius: 20, // optional: set radius as needed
                backgroundColor: Colors.grey.shade300,
                backgroundImage: item.user.profileAvatar?.isNotEmpty == true
                    ? NetworkImage(item.user.profileAvatar!)
                    : AssetImage(Images.DummmyProfile),
              ),
            ),
            SizedBox(width: 10),
            Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(
                        width: 30.w,
                        child: TextWidget(
                          text: item.user.name,
                          fontSize: isTab(context) ? 12 : 14,
                          fontWeight: FontWeight.w700,
                          fontFamily: AppFontFamily.manrope,
                          overflow:
                              TextOverflow.ellipsis, // ✅ handle long names
                        ),
                      ),
                      TextWidget(
                        text: created,
                        fontSize: isTab(context) ? 10 : 12,
                        color: tLiteGrey,
                        fontWeight: FontWeight.w400,
                        fontFamily: AppFontFamily.mavenPro,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                  SizedBox(width: 4),
                  if (!item.isOp)
                    ValueListenableBuilder<bool>(
                      valueListenable: item.isFollowing,
                      builder: (context, isFollowing, _) {
                        return TextButton(
                          onPressed: _isFollowLoading
                              ? null
                              : () async {
                                  setState(() => _isFollowLoading = true);
                                  final previousFollowingState =
                                      item.isFollowing.value;
                                  item.isFollowing.value =
                                      !item.isFollowing.value;

                                  try {
                                    final response = await UserAPI()
                                        .FollowUserApi(context, item.user.id);
                                    print('API Response: $response');

                                    if (response != null &&
                                        (response['status'] == true ||
                                            response['status'] == 'true' ||
                                            response['success'] == true ||
                                            response['success'] == 'true')) {
                                      print('Follow/Unfollow successful');
                                    } else {
                                      item.isFollowing.value =
                                          previousFollowingState;
                                      ScaffoldMessenger.of(context)
                                          .showSnackBar(
                                        SnackBar(
                                            content: Text(
                                                'Failed to update follow status')),
                                      );
                                    }
                                  } catch (e) {
                                    item.isFollowing.value =
                                        previousFollowingState;
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(content: Text('Error: $e')),
                                    );
                                    print('Error during FollowUserApi: $e');
                                  } finally {
                                    setState(() => _isFollowLoading = false);
                                  }
                                },
                          child: Container(
                            padding: EdgeInsets.symmetric(
                                horizontal: 12, vertical: 6),
                            decoration: BoxDecoration(
                              color: tBlue.withOpacity(0.8),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: TextWidget(
                              text: isFollowing
                                  ? 'Following'.tr()
                                  : 'Follow'.tr(),
                              fontSize: isTab(context) ? 10 : 12,
                              color: tWhite,
                              fontWeight: FontWeight.w600,
                              fontFamily: AppFontFamily.mavenPro,
                            ),
                          ),
                        );
                      },
                    ),
                ],
              )
            ]),
            Spacer(),
            PopupMenuButton<String>(
              color: tWhite,
              elevation: 12,
              icon: Icon(Icons.more_vert, size: isTab(context) ? 18 : 20),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              offset: const Offset(-30, 60),
              onSelected: (value) async {
                if (value == 'Delete'.tr()) {
                  final response =
                      await UserAPI().deleteFeedApi(context, item.id);
                  if (response['success'] == true) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                          content: Text('Feed deleted successfully')),
                    );
                    _fetchFeedData(); // or remove the item from list if managing locally
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                          content: Text('Failed to delete the feed')),
                    );
                  }
                } else if (value == 'Download'.tr()) {
                  // download logic
                } else if (value == 'Block') {
                  final response =
                      await UserAPI().blockUserApi(context, item.user.id);
                  if (response != null && response['status'] == true) {
                    _fetchFeedData(); // Refresh feed list after blocking
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                          content: Text('User blocked successfully')),
                    );
                  }
                }
              },
              itemBuilder: (_) {
                List<String> options = [];

                if (item.isOp) {
                  options = ['Delete'.tr()];
                } else {
                  options = ['Download'.tr(), 'Block'.tr()];
                }

                return options
                    .map(
                      (text) => PopupMenuItem(
                        value: text,
                        child: SizedBox(
                          width: 65.w,
                          child: TextWidget(
                            text: text,
                            fontSize: isTab(context) ? 18 : 20,
                          ),
                        ),
                      ),
                    )
                    .toList();
              },
            ),
          ]),
          SizedBox(height: 0.5.h),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 12),
            child: LinkText(
              text: item.title,
              fontSize: isTab(context) ? 12 : 14,
              textColor: tBlack,
            ),
          ),
          SizedBox(height: 1.h),

          // Natural height image handling
          if (images.isNotEmpty) ...[
            if (images.length == 1)
              // Single image with natural height
              FutureBuilder<Size>(
                future: _getImageSize(images[0]),
                builder: (context, snapshot) {
                  if (snapshot.hasData) {
                    final imageSize = snapshot.data!;
                    final screenWidth = MediaQuery.of(context).size.width;
                    final aspectRatio = imageSize.width / imageSize.height;
                    final naturalHeight = screenWidth / aspectRatio;

                    return Container(
                      width: double.infinity,
                      height: naturalHeight,
                      child: ClipRRect(
                        // borderRadius: BorderRadius.circular(8),
                        child: Image.network(
                          images[0],
                          fit: BoxFit.cover,
                          width: double.infinity,
                          height: naturalHeight,
                        ),
                      ),
                    );
                  } else {
                    return Container(
                      height: 200,
                      child: Center(
                        child: SvgPicture.asset(
                          'assets/icons/HKM-Icon.svg',
                          height: 60,
                          width: 60,
                        ),
                      ),
                    );
                  }
                },
              )
            else
              // Multiple images carousel with natural heights
              FutureBuilder<List<Size>>(
                future: Future.wait(images.map((url) => _getImageSize(url))),
                builder: (context, snapshot) {
                  if (!snapshot.hasData) {
                    return Container(
                      height: 200,
                      child: Center(
                        child: SvgPicture.asset(
                          'assets/icons/HKM-Icon.svg',
                          height: 60,
                          width: 60,
                        ),
                      ),
                    );
                  }

                  final imageSizes = snapshot.data!;
                  final screenWidth = MediaQuery.of(context).size.width;

                  return StatefulBuilder(
                    builder: (context, setState) {
                      // Calculate height for current image
                      // Modified carousel code with 1:1 aspect ratio for multiple images

                      double getDisplayHeight() {
                        if (images.length > 1) {
                          // For multiple images, force 1:1 aspect ratio (square)
                          return screenWidth;
                        } else {
                          // For single image, use natural aspect ratio
                          final currentImageSize =
                              imageSizes[_activeCarouselIndex];
                          final aspectRatio =
                              currentImageSize.width / currentImageSize.height;
                          return screenWidth / aspectRatio;
                        }
                      }

                      final displayHeight = getDisplayHeight();

                      return Column(
                        children: [
                          Container(
                            height: displayHeight,
                            child: CarouselSlider.builder(
                              itemCount: images.length,
                              controller: _carouselController,
                              itemBuilder: (ctx, i, r) {
                                return Container(
                                  width: double.infinity,
                                  child: ClipRRect(
                                    // borderRadius: BorderRadius.circular(8),
                                    child: Image.network(
                                      images[i],
                                      fit: images.length > 1
                                          ? BoxFit.cover
                                          : BoxFit
                                              .cover, // Always cover for consistent display
                                      width: double.infinity,
                                      height: double.infinity,
                                    ),
                                  ),
                                );
                              },
                              options: CarouselOptions(
                                autoPlay: false,
                                enlargeCenterPage: false,
                                viewportFraction: 1.0,
                                height: displayHeight,
                                padEnds: false,
                                enableInfiniteScroll: images.length > 1,
                                scrollPhysics: images.length > 1
                                    ? const PageScrollPhysics()
                                    : const NeverScrollableScrollPhysics(),
                                onPageChanged: (i, _) {
                                  setState(() => _activeCarouselIndex = i);
                                },
                              ),
                            ),
                          ),
                          if (images.length > 1) ...[
                            const SizedBox(height: 8),
                            AnimatedSmoothIndicator(
                              activeIndex: _activeCarouselIndex,
                              count: images.length,
                              effect: const ExpandingDotsEffect(
                                dotHeight: 6,
                                dotWidth: 6,
                                activeDotColor: Colors.deepOrange,
                                dotColor: Colors.grey,
                              ),
                              onDotClicked: (i) =>
                                  _carouselController.animateToPage(i),
                            ),
                          ],
                        ],
                      );
                    },
                  );
                },
              ),
          ] else if (videoUrl != null) ...[
            SizedBox(height: 1.h),
            ClipRRect(
              // borderRadius: BorderRadius.circular(8),/
              child: VideoPost(videoUrl: videoUrl),
            )
          ],

          SizedBox(height: 1.h),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              // ❤️ Like Button + Count
              Row(children: [
                ValueListenableBuilder<bool>(
                  valueListenable: item.liked,
                  builder: (context, liked, _) {
                    return Material(
                      color: Colors.transparent,
                      child: InkWell(
                        borderRadius: BorderRadius.circular(20),
                        onTap: () async {
                          // Haptic feedback
                          HapticFeedback.lightImpact();

                          final response =
                              await UserAPI().FeedLikeApi(context, id: item.id);
                          if (response != null && response['success'] == true) {
                            item.liked.value = !liked;
                            await _updateFeedCounts(context, item);
                          } else {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                  content:
                                      Text('Failed to update like status')),
                            );
                          }
                        },
                        child: Container(
                          padding: EdgeInsets.all(8),
                          child: Image.asset(
                            liked
                                ? 'assets/icons/heart-fill.png'
                                : 'assets/icons/heart.png',
                            width: 5.w,
                          ),
                        ),
                      ),
                    );
                  },
                ),
                SizedBox(width: 1.w),
                ValueListenableBuilder<int>(
                  valueListenable: item.likeCount,
                  builder: (context, count, _) {
                    return TextWidget(
                      text: count.toString(),
                      fontSize: isTab(context) ? 12.sp : 14.sp,
                      fontWeight: FontWeight.w400,
                      color: tLiteGrey,
                      fontFamily: AppFontFamily.mavenPro,
                    );
                  },
                ),
              ]),

              // 💬 Comment Button + Count
              Row(children: [
                Material(
                  color: Colors.transparent,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(20),
                    onTap: () async {
                      HapticFeedback.lightImpact();
                      _showCommentBottomSheet(context, item, idx);
                      await _updateFeedCounts(context, item);
                    },
                    child: Container(
                      padding: EdgeInsets.all(8),
                      child: Image.asset('assets/icons/comment.png', width: 20),
                    ),
                  ),
                ),
                const SizedBox(width: 4),
                ValueListenableBuilder<int>(
                  valueListenable: item.commentCount,
                  builder: (context, count, _) {
                    return TextWidget(
                      text: count.toString(),
                      fontSize: isTab(context) ? 12.sp : 14.sp,
                      fontWeight: FontWeight.w400,
                      color: tLiteGrey,
                      fontFamily: AppFontFamily.mavenPro,
                    );
                  },
                ),
              ]),

              // 📤 Share Button
              Row(children: [
                Material(
                  color: Colors.transparent,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(20),
                    onTap: () async {
                      HapticFeedback.lightImpact();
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
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      child: Image.asset(
                        'assets/icons/share.png',
                        width: 24,
                        height: 24,
                      ),
                    ),
                  ),
                ),
                SizedBox(width: 1.w),
              ]),

              // 💾 Save Button
              ValueListenableBuilder<bool>(
                valueListenable: item.saved,
                builder: (context, saved, _) {
                  return Material(
                    color: Colors.transparent,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(20),
                      onTap: () async {
                        HapticFeedback.lightImpact();

                        final response =
                            await UserAPI().FeedSaveApi(context, id: item.id);
                        if (response != null && response['success'] == true) {
                          item.saved.value = !saved;
                          await _updateFeedCounts(context, item);
                        } else {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                                content: Text('Failed to update save status')),
                          );
                        }
                      },
                      child: Container(
                        padding: EdgeInsets.all(8),
                        child: Image.asset(
                          saved
                              ? 'assets/icons/save-fill.png'
                              : 'assets/icons/save.png',
                          width: 5.w,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ],
          )
        ]),
      ),
    );
  }

  Future<void> _showCommentBottomSheet(
      BuildContext context, Feed item, int postIndex) async {
    final scrollController = ScrollController();
    final textCtrl = TextEditingController(); // Single text controller
    final activeReply = ValueNotifier<int?>(null);
    final replyingToName =
        ValueNotifier<String?>(null); // Store the name we're replying to
    final isReplyingToReply =
        ValueNotifier<bool>(false); // Track if replying to a reply
    final parentCommentId =
        ValueNotifier<int?>(null); // Track parent comment ID for UI refresh
    final expandedReplies =
        ValueNotifier<Set<int>>({}); // Track which comment replies are expanded
    final expandedNestedReplies =
        ValueNotifier<Set<int>>({}); // Track which nested replies are expanded

    // Helper function to format timestamp
    String formatTimestamp(String? timestamp,
        {required Map<String, dynamic> debugContext}) {
      if (timestamp == null || timestamp.isEmpty) {
        print('Timestamp is null or empty for object: $debugContext');
        return 'Unknown';
      }
      try {
        final dateTime = DateTime.parse(timestamp).toLocal();
        // Register and use the custom locale
        timeago.setLocaleMessages('short', ShortTimeMessages());
        return timeago.format(dateTime, locale: 'short');
      } catch (e) {
        print('Invalid timestamp: $timestamp for $debugContext');
        return 'Unknown';
      }
    }

    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? userid = prefs.getString('userid');
    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (modalContext) {
        return DraggableScrollableSheet(
          expand: false,
          minChildSize: 0.5,
          initialChildSize: 0.85,
          maxChildSize: 1.0,
          builder: (_, scrollCtrl) {
            return StatefulBuilder(builder: (sheetCtx, setSheetState) {
              // Load comments initially
              if (!_commentsMap.containsKey(postIndex)) {
                _fetchCommentsForPost(
                  context: context,
                  postId: item.id,
                  postIndex: postIndex,
                  setModal: setSheetState,
                );
              }
              final comments = _commentsMap[postIndex] ?? [];
              final keyboardHeight =
                  MediaQuery.of(modalContext).viewInsets.bottom;

              return Padding(
                padding: EdgeInsets.only(bottom: keyboardHeight),
                child: Column(
                  children: [
                    Container(
                      width: 40,
                      height: 4,
                      margin: EdgeInsets.only(top: 12, bottom: 8),
                      decoration: BoxDecoration(
                        color: tPrimaryColor,
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    Expanded(
                      child: ListView.builder(
                        controller: scrollController,
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        itemCount: comments.length,
                        itemBuilder: (_, i) {
                          final c = comments[i];
                          final commentId = c['id'] as int;

                          // Load replies for main comment
                          if (!_replayCommentsMap.containsKey(commentId)) {
                            _fetchReplayCommentsForPost(
                              context: context,
                              commentId: commentId,
                              setModal: setSheetState,
                            );
                          }
                          final replies = _replayCommentsMap[commentId] ?? [];

                          return ValueListenableBuilder<Set<int>>(
                            valueListenable: expandedReplies,
                            builder: (_, expanded, __) {
                              return ValueListenableBuilder<Set<int>>(
                                valueListenable: expandedNestedReplies,
                                builder: (_, expandedNested, __) {
                                  final isExpanded =
                                      expanded.contains(commentId);
                                  final showReplies = replies.isNotEmpty;
                                  final hasMoreThanTwo = replies.length > 1;
                                  final displayedReplies =
                                      hasMoreThanTwo && !isExpanded
                                          ? replies.take(1).toList()
                                          : replies;

                                  return Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      // Main comment
                                      Row(
                                        children: [
                                          InkWell(
                                            onTap: () {
                                              if (userid == c['user_id'])
                                                Estu.navigateTo(
                                                  context,
                                                  ProfileScreen(),
                                                );
                                              else
                                                // Navigate to other profile screen
                                                Estu.navigateTo(
                                                    context,
                                                    OtherProfileScreen(
                                                      userId: c['user_id'],
                                                    ));
                                            },
                                            child: CircleAvatar(
                                              radius: 20,
                                              backgroundImage: (c['profile']
                                                          as String)
                                                      .isNotEmpty
                                                  ? NetworkImage(c['profile'])
                                                  : AssetImage(
                                                          Images.DummmyProfile)
                                                      as ImageProvider,
                                            ),
                                          ),
                                          const SizedBox(width: 8),
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Row(
                                                  children: [
                                                    TextWidget(
                                                      text: c['name'] ?? '',
                                                      fontSize: isTab(context)
                                                          ? 12
                                                          : 14,
                                                      fontWeight:
                                                          FontWeight.w600,
                                                    ),
                                                    const SizedBox(width: 8),
                                                    TextWidget(
                                                      text: formatTimestamp(
                                                          c['created_at']
                                                              ?.toString(),
                                                          debugContext: c),
                                                      fontSize: isTab(context)
                                                          ? 10
                                                          : 12,
                                                      fontWeight:
                                                          FontWeight.w400,
                                                      color: tGrey1,
                                                    ),
                                                  ],
                                                ),
                                                TextWidget(
                                                  text: c['comment'] ?? '',
                                                  fontSize:
                                                      isTab(context) ? 10 : 12,
                                                  fontWeight: FontWeight.w500,
                                                  color: tGrey1,
                                                ),
                                                GestureDetector(
                                                  onTap: () {
                                                    setSheetState(() {
                                                      activeReply.value =
                                                          commentId;
                                                      replyingToName.value =
                                                          c['name'] ?? '';
                                                      isReplyingToReply.value =
                                                          false;
                                                      parentCommentId.value =
                                                          commentId; // Main comment is its own parent
                                                    });
                                                    // Focus the text field
                                                    FocusScope.of(sheetCtx)
                                                        .requestFocus(
                                                            FocusNode());
                                                    // Auto-scroll to bottom to show input field
                                                    Future.delayed(
                                                        Duration(
                                                            milliseconds: 350),
                                                        () {
                                                      if (scrollController
                                                          .hasClients) {
                                                        scrollController
                                                            .animateTo(
                                                          scrollController
                                                              .position
                                                              .maxScrollExtent,
                                                          duration: Duration(
                                                              milliseconds:
                                                                  300),
                                                          curve:
                                                              Curves.easeInOut,
                                                        );
                                                      }
                                                    });
                                                  },
                                                  child: TextWidget(
                                                    text: 'Reply',
                                                    fontSize: isTab(context)
                                                        ? 10
                                                        : 12,
                                                    fontWeight: FontWeight.w500,
                                                    color: tBlue,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ],
                                      ),

                                      // Replies section
                                      if (showReplies)
                                        Padding(
                                          padding: const EdgeInsets.only(
                                              left: 48, top: 8),
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              ...displayedReplies.map((r) {
                                                final replyId = r['id'] as int;

                                                // Load nested replies for this reply
                                                if (!_replayCommentsMap
                                                    .containsKey(replyId)) {
                                                  _fetchReplayCommentsForPost(
                                                    context: context,
                                                    commentId: replyId,
                                                    setModal: setSheetState,
                                                  );
                                                }
                                                final nestedReplies =
                                                    _replayCommentsMap[
                                                            replyId] ??
                                                        [];

                                                // Check if nested replies should be expanded
                                                final isNestedExpanded =
                                                    expandedNested
                                                        .contains(replyId);
                                                final hasNestedMoreThanTwo =
                                                    nestedReplies.length > 2;
                                                final displayedNestedReplies =
                                                    hasNestedMoreThanTwo &&
                                                            !isNestedExpanded
                                                        ? nestedReplies
                                                            .take(2)
                                                            .toList()
                                                        : nestedReplies;

                                                return Column(
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.start,
                                                  children: [
                                                    // Reply comment
                                                    Padding(
                                                      padding: const EdgeInsets
                                                          .symmetric(
                                                          vertical: 4),
                                                      child: Row(
                                                        children: [
                                                          InkWell(
                                                            onTap: () {
                                                              if (userid ==
                                                                  r['user_id'])
                                                                Estu.navigateTo(
                                                                  context,
                                                                  ProfileScreen(),
                                                                );
                                                              else
                                                                // Navigate to other profile screen
                                                                Estu.navigateTo(
                                                                    context,
                                                                    OtherProfileScreen(
                                                                      userId: r[
                                                                          'user_id'],
                                                                    ));
                                                            },
                                                            child: CircleAvatar(
                                                              radius: 16,
                                                              backgroundImage: (r[
                                                                              'profile']
                                                                          as String)
                                                                      .isNotEmpty
                                                                  ? NetworkImage(r[
                                                                      'profile'])
                                                                  : AssetImage(
                                                                          Images
                                                                              .DummmyProfile)
                                                                      as ImageProvider,
                                                            ),
                                                          ),
                                                          const SizedBox(
                                                              width: 8),
                                                          Expanded(
                                                            child: Column(
                                                              crossAxisAlignment:
                                                                  CrossAxisAlignment
                                                                      .start,
                                                              children: [
                                                                Row(
                                                                  children: [
                                                                    TextWidget(
                                                                      text:
                                                                          r['name'] ??
                                                                              '',
                                                                      fontSize: isTab(
                                                                              context)
                                                                          ? 12
                                                                          : 14,
                                                                      fontWeight:
                                                                          FontWeight
                                                                              .w600,
                                                                    ),
                                                                    const SizedBox(
                                                                        width:
                                                                            8),
                                                                    TextWidget(
                                                                      text: formatTimestamp(
                                                                          r['created_at']
                                                                              ?.toString(),
                                                                          debugContext:
                                                                              r),
                                                                      fontSize: isTab(
                                                                              context)
                                                                          ? 10
                                                                          : 12,
                                                                      fontWeight:
                                                                          FontWeight
                                                                              .w400,
                                                                      color:
                                                                          tGrey1,
                                                                    ),
                                                                  ],
                                                                ),
                                                                TextWidget(
                                                                  text:
                                                                      r['comment'] ??
                                                                          '',
                                                                  fontSize:
                                                                      isTab(context)
                                                                          ? 10
                                                                          : 12,
                                                                  fontWeight:
                                                                      FontWeight
                                                                          .w500,
                                                                  color: tGrey1,
                                                                ),
                                                                // Reply to reply option
                                                                GestureDetector(
                                                                  onTap: () {
                                                                    setSheetState(
                                                                        () {
                                                                      activeReply
                                                                              .value =
                                                                          replyId; // Reply to this specific reply
                                                                      replyingToName
                                                                              .value =
                                                                          r['name'] ??
                                                                              '';
                                                                      isReplyingToReply
                                                                              .value =
                                                                          true;
                                                                      parentCommentId
                                                                              .value =
                                                                          commentId; // Keep main comment ID for UI organization
                                                                    });
                                                                    // Focus the text field
                                                                    FocusScope.of(
                                                                            sheetCtx)
                                                                        .requestFocus(
                                                                            FocusNode());
                                                                    // Auto-scroll to bottom
                                                                    Future.delayed(
                                                                        Duration(
                                                                            milliseconds:
                                                                                350),
                                                                        () {
                                                                      if (scrollController
                                                                          .hasClients) {
                                                                        scrollController
                                                                            .animateTo(
                                                                          scrollController
                                                                              .position
                                                                              .maxScrollExtent,
                                                                          duration:
                                                                              Duration(milliseconds: 300),
                                                                          curve:
                                                                              Curves.easeInOut,
                                                                        );
                                                                      }
                                                                    });
                                                                  },
                                                                  child:
                                                                      TextWidget(
                                                                    text:
                                                                        'Reply',
                                                                    fontSize:
                                                                        isTab(context)
                                                                            ? 9
                                                                            : 11,
                                                                    fontWeight:
                                                                        FontWeight
                                                                            .w500,
                                                                    color:
                                                                        tBlue,
                                                                  ),
                                                                ),
                                                              ],
                                                            ),
                                                          ),
                                                        ],
                                                      ),
                                                    ),

                                                    // Nested replies (replies to replies)
                                                    if (nestedReplies
                                                        .isNotEmpty)
                                                      Padding(
                                                        padding:
                                                            const EdgeInsets
                                                                .only(
                                                                left: 32,
                                                                top: 4),
                                                        child: Column(
                                                          children: [
                                                            // Display nested replies
                                                            ...displayedNestedReplies
                                                                .map((nr) {
                                                              return Padding(
                                                                padding:
                                                                    const EdgeInsets
                                                                        .symmetric(
                                                                        vertical:
                                                                            4),
                                                                child: Row(
                                                                  children: [
                                                                    InkWell(
                                                                      onTap:
                                                                          () {
                                                                        if (userid ==
                                                                            nr['user_id'])
                                                                          Estu.navigateTo(
                                                                            context,
                                                                            ProfileScreen(),
                                                                          );
                                                                        else
                                                                          // Navigate to other profile screen
                                                                          Estu.navigateTo(
                                                                              context,
                                                                              OtherProfileScreen(
                                                                                userId: nr['user_id'] as int,
                                                                              ));
                                                                        print(
                                                                            'Tapped on nested reply profile: ${nr['name']}');
                                                                        print(
                                                                            'Profile URL: ${nr['user_id']}');
                                                                      },
                                                                      child:
                                                                          CircleAvatar(
                                                                        radius:
                                                                            14,
                                                                        backgroundImage: (nr['profile'] as String).isNotEmpty
                                                                            ? NetworkImage(nr[
                                                                                'profile'])
                                                                            : AssetImage(Images.DummmyProfile)
                                                                                as ImageProvider,
                                                                      ),
                                                                    ),
                                                                    SizedBox(
                                                                        width:
                                                                            8),
                                                                    Expanded(
                                                                      child:
                                                                          Column(
                                                                        crossAxisAlignment:
                                                                            CrossAxisAlignment.start,
                                                                        children: [
                                                                          Row(
                                                                            children: [
                                                                              TextWidget(
                                                                                text: nr['name'] ?? '',
                                                                                fontSize: isTab(context) ? 11 : 13,
                                                                                fontWeight: FontWeight.w600,
                                                                              ),
                                                                              const SizedBox(width: 8),
                                                                              TextWidget(
                                                                                text: formatTimestamp(nr['created_at']?.toString(), debugContext: nr),
                                                                                fontSize: isTab(context) ? 9 : 11,
                                                                                fontWeight: FontWeight.w400,
                                                                                color: tGrey1,
                                                                              ),
                                                                            ],
                                                                          ),
                                                                          TextWidget(
                                                                            text:
                                                                                nr['comment'] ?? '',
                                                                            fontSize: isTab(context)
                                                                                ? 9
                                                                                : 11,
                                                                            fontWeight:
                                                                                FontWeight.w500,
                                                                            color:
                                                                                tGrey1,
                                                                          ),
                                                                          // Reply to nested reply
                                                                          GestureDetector(
                                                                            onTap:
                                                                                () {
                                                                              setSheetState(() {
                                                                                activeReply.value = nr['id'] as int;
                                                                                replyingToName.value = nr['name'] ?? '';
                                                                                isReplyingToReply.value = true;
                                                                                parentCommentId.value = commentId;
                                                                              });
                                                                              FocusScope.of(sheetCtx).requestFocus(FocusNode());
                                                                              Future.delayed(Duration(milliseconds: 350), () {
                                                                                if (scrollController.hasClients) {
                                                                                  scrollController.animateTo(
                                                                                    scrollController.position.maxScrollExtent,
                                                                                    duration: Duration(milliseconds: 300),
                                                                                    curve: Curves.easeInOut,
                                                                                  );
                                                                                }
                                                                              });
                                                                            },
                                                                            child:
                                                                                TextWidget(
                                                                              text: 'Reply',
                                                                              fontSize: isTab(context) ? 8 : 10,
                                                                              fontWeight: FontWeight.w500,
                                                                              color: tBlue,
                                                                            ),
                                                                          ),
                                                                        ],
                                                                      ),
                                                                    ),
                                                                  ],
                                                                ),
                                                              );
                                                            }).toList(),

                                                            // View all nested replies button
                                                            if (hasNestedMoreThanTwo &&
                                                                !isNestedExpanded)
                                                              GestureDetector(
                                                                onTap: () {
                                                                  setSheetState(
                                                                      () {
                                                                    final newExpandedNested = Set<
                                                                            int>.from(
                                                                        expandedNestedReplies
                                                                            .value);
                                                                    newExpandedNested
                                                                        .add(
                                                                            replyId);
                                                                    expandedNestedReplies
                                                                            .value =
                                                                        newExpandedNested;
                                                                  });
                                                                },
                                                                child: Padding(
                                                                  padding:
                                                                      const EdgeInsets
                                                                          .only(
                                                                          top:
                                                                              8,
                                                                          left:
                                                                              16),
                                                                  child: Row(
                                                                    children: [
                                                                      Container(
                                                                        width:
                                                                            20,
                                                                        height:
                                                                            1,
                                                                        color: tGrey1
                                                                            .withOpacity(0.5),
                                                                      ),
                                                                      const SizedBox(
                                                                          width:
                                                                              8),
                                                                      TextWidget(
                                                                        text:
                                                                            'View ${nestedReplies.length - 1} more ${nestedReplies.length - 2 == 1 ? 'reply' : 'replies'}',
                                                                        fontSize: isTab(context)
                                                                            ? 9
                                                                            : 11,
                                                                        fontWeight:
                                                                            FontWeight.w500,
                                                                        color:
                                                                            tGrey1,
                                                                      ),
                                                                    ],
                                                                  ),
                                                                ),
                                                              ),

                                                            // Hide nested replies button
                                                            if (hasNestedMoreThanTwo &&
                                                                isNestedExpanded)
                                                              GestureDetector(
                                                                onTap: () {
                                                                  setSheetState(
                                                                      () {
                                                                    final newExpandedNested = Set<
                                                                            int>.from(
                                                                        expandedNestedReplies
                                                                            .value);
                                                                    newExpandedNested
                                                                        .remove(
                                                                            replyId);
                                                                    expandedNestedReplies
                                                                            .value =
                                                                        newExpandedNested;
                                                                  });
                                                                },
                                                                child: Padding(
                                                                  padding:
                                                                      const EdgeInsets
                                                                          .only(
                                                                          top:
                                                                              8,
                                                                          left:
                                                                              16),
                                                                  child: Row(
                                                                    children: [
                                                                      Container(
                                                                        width:
                                                                            20,
                                                                        height:
                                                                            1,
                                                                        color: tGrey1
                                                                            .withOpacity(0.5),
                                                                      ),
                                                                      const SizedBox(
                                                                          width:
                                                                              8),
                                                                      TextWidget(
                                                                        text:
                                                                            'Hide replies',
                                                                        fontSize: isTab(context)
                                                                            ? 9
                                                                            : 11,
                                                                        fontWeight:
                                                                            FontWeight.w500,
                                                                        color:
                                                                            tGrey1,
                                                                      ),
                                                                    ],
                                                                  ),
                                                                ),
                                                              ),
                                                          ],
                                                        ),
                                                      ),
                                                  ],
                                                );
                                              }).toList(),

                                              // View all replies button (for main comment replies)
                                              if (hasMoreThanTwo && !isExpanded)
                                                GestureDetector(
                                                  onTap: () {
                                                    setSheetState(() {
                                                      final newExpanded =
                                                          Set<int>.from(
                                                              expandedReplies
                                                                  .value);
                                                      newExpanded
                                                          .add(commentId);
                                                      expandedReplies.value =
                                                          newExpanded;
                                                    });
                                                  },
                                                  child: Padding(
                                                    padding:
                                                        const EdgeInsets.only(
                                                            top: 8, left: 24),
                                                    child: Row(
                                                      children: [
                                                        Container(
                                                          width: 24,
                                                          height: 1,
                                                          color: tGrey1
                                                              .withOpacity(0.5),
                                                        ),
                                                        const SizedBox(
                                                            width: 8),
                                                        TextWidget(
                                                          text:
                                                              'View ${replies.length - 1} more ${replies.length - 2 == 1 ? 'reply' : 'replies'}',
                                                          fontSize:
                                                              isTab(context)
                                                                  ? 10
                                                                  : 12,
                                                          fontWeight:
                                                              FontWeight.w500,
                                                          color: tGrey1,
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                                ),

                                              // Hide replies button (for main comment replies)
                                              if (hasMoreThanTwo && isExpanded)
                                                GestureDetector(
                                                  onTap: () {
                                                    setSheetState(() {
                                                      final newExpanded =
                                                          Set<int>.from(
                                                              expandedReplies
                                                                  .value);
                                                      newExpanded
                                                          .remove(commentId);
                                                      expandedReplies.value =
                                                          newExpanded;
                                                    });
                                                  },
                                                  child: Padding(
                                                    padding:
                                                        const EdgeInsets.only(
                                                            top: 8, left: 24),
                                                    child: Row(
                                                      children: [
                                                        Container(
                                                          width: 24,
                                                          height: 1,
                                                          color: tGrey1
                                                              .withOpacity(0.5),
                                                        ),
                                                        const SizedBox(
                                                            width: 8),
                                                        TextWidget(
                                                          text: 'Hide replies',
                                                          fontSize:
                                                              isTab(context)
                                                                  ? 10
                                                                  : 12,
                                                          fontWeight:
                                                              FontWeight.w500,
                                                          color: tGrey1,
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                                ),
                                            ],
                                          ),
                                        ),
                                      const SizedBox(height: 16),
                                    ],
                                  );
                                },
                              );
                            },
                          );
                        },
                      ),
                    ),

                    // Single input section that changes based on reply state
                    ValueListenableBuilder<int?>(
                      valueListenable: activeReply,
                      builder: (_, replyId, __) {
                        return ValueListenableBuilder<String?>(
                          valueListenable: replyingToName,
                          builder: (_, replyName, __) {
                            return ValueListenableBuilder<bool>(
                              valueListenable: isReplyingToReply,
                              builder: (_, isReplyToReply, __) {
                                return ValueListenableBuilder<int?>(
                                  valueListenable: parentCommentId,
                                  builder: (_, parentId, __) {
                                    final isReplying = replyId != null;
                                    final hintText = isReplying
                                        ? 'Reply to $replyName...'
                                        : 'Add comment';

                                    return Container(
                                      padding: const EdgeInsets.only(
                                        left: 16,
                                        right: 16,
                                        top: 12,
                                        bottom: 16,
                                      ),
                                      decoration: BoxDecoration(
                                        color: Theme.of(context)
                                            .scaffoldBackgroundColor,
                                        border: Border(
                                          top: BorderSide(
                                            color: Colors.grey.withOpacity(0.2),
                                            width: 0.5,
                                          ),
                                        ),
                                      ),
                                      child: SafeArea(
                                        top: false,
                                        child: Column(
                                          children: [
                                            // Show reply indicator if replying
                                            if (isReplying)
                                              Container(
                                                width: double.infinity,
                                                padding: EdgeInsets.symmetric(
                                                    horizontal: 12,
                                                    vertical: 8),
                                                margin:
                                                    EdgeInsets.only(bottom: 8),
                                                decoration: BoxDecoration(
                                                  color: tBlue.withOpacity(0.1),
                                                  borderRadius:
                                                      BorderRadius.circular(8),
                                                ),
                                                child: Row(
                                                  children: [
                                                    Icon(
                                                        isReplyToReply
                                                            ? Icons
                                                                .subdirectory_arrow_right
                                                            : Icons.reply,
                                                        size: 16,
                                                        color: tBlue),
                                                    SizedBox(width: 8),
                                                    // Expanded(
                                                    //   child: TextWidget(
                                                    //     text: isReplyingToReply
                                                    //         ? 'Replying to $replyName\'s reply'
                                                    //         : 'Replying to $replyName',
                                                    //     fontSize: 12,
                                                    //     fontWeight: FontWeight.w500,
                                                    //     color: tBlue,
                                                    //   ),
                                                    // ),
                                                    GestureDetector(
                                                      onTap: () {
                                                        setSheetState(() {
                                                          activeReply.value =
                                                              null;
                                                          replyingToName.value =
                                                              null;
                                                          isReplyingToReply
                                                              .value = false;
                                                          parentCommentId
                                                              .value = null;
                                                        });
                                                        textCtrl.clear();
                                                      },
                                                      child: Icon(Icons.close,
                                                          size: 16,
                                                          color: tBlue),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            // Input field
                                            Row(
                                              children: [
                                                ClipRRect(
                                                  borderRadius:
                                                      BorderRadius.circular(10),
                                                  child: _profileAvatarUrl !=
                                                              null &&
                                                          _profileAvatarUrl!
                                                              .isNotEmpty
                                                      ? Image.network(
                                                          _profileAvatarUrl!,
                                                          width: 30,
                                                          height: 30,
                                                          fit: BoxFit.cover,
                                                          errorBuilder:
                                                              (context, error,
                                                                  stackTrace) {
                                                            return Image.asset(
                                                              Images
                                                                  .DummmyProfile,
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
                                                SizedBox(width: 12),
                                                Expanded(
                                                  child: TextField(
                                                    controller: textCtrl,
                                                    decoration: InputDecoration(
                                                      hintText: hintText,
                                                      fillColor: isReplying
                                                          ? tBlue
                                                              .withOpacity(.05)
                                                          : tPurple
                                                              .withOpacity(.03),
                                                      filled: true,
                                                      contentPadding:
                                                          EdgeInsets.symmetric(
                                                              horizontal: 16,
                                                              vertical: 12),
                                                      border:
                                                          OutlineInputBorder(
                                                        borderRadius:
                                                            BorderRadius
                                                                .circular(20),
                                                        borderSide:
                                                            BorderSide.none,
                                                      ),
                                                      enabledBorder:
                                                          OutlineInputBorder(
                                                        borderRadius:
                                                            BorderRadius
                                                                .circular(20),
                                                        borderSide: isReplying
                                                            ? BorderSide(
                                                                color: tBlue
                                                                    .withOpacity(
                                                                        0.2),
                                                                width: 1)
                                                            : BorderSide.none,
                                                      ),
                                                      focusedBorder:
                                                          OutlineInputBorder(
                                                        borderRadius:
                                                            BorderRadius
                                                                .circular(20),
                                                        borderSide: BorderSide(
                                                            color: tBlue,
                                                            width: 1.5),
                                                      ),
                                                    ),
                                                    textInputAction:
                                                        TextInputAction.send,
                                                    maxLines: null,
                                                    onSubmitted: (txt) async {
                                                      if (txt
                                                          .trim()
                                                          .isNotEmpty) {
                                                        if (isReplying) {
                                                          await _sendReplyWithSmartRefresh(
                                                            txt,
                                                            replyId!,
                                                            postIndex,
                                                            sheetCtx,
                                                            setSheetState,
                                                          );
                                                        } else {
                                                          await _sendMainComment(
                                                            txt,
                                                            item,
                                                            postIndex,
                                                            sheetCtx,
                                                          );
                                                        }

                                                        textCtrl.clear();

                                                        setSheetState(() {
                                                          activeReply.value =
                                                              null;
                                                          replyingToName.value =
                                                              null;
                                                          isReplyingToReply
                                                              .value = false;
                                                          parentCommentId
                                                              .value = null;
                                                        });

                                                        await _updateFeedCounts(
                                                            sheetCtx, item);
                                                      }
                                                    },
                                                  ),
                                                ),
                                                SizedBox(width: 8),
                                                emojiPickerButton(
                                                  context: sheetCtx,
                                                  onEmojiSelected: (emoji) {
                                                    textCtrl.text +=
                                                        emoji.emoji;
                                                    textCtrl.selection =
                                                        TextSelection
                                                            .fromPosition(
                                                      TextPosition(
                                                          offset: textCtrl
                                                              .text.length),
                                                    );
                                                  },
                                                ),
                                                GestureDetector(
                                                  onTap: () async {
                                                    if (textCtrl.text
                                                        .trim()
                                                        .isNotEmpty) {
                                                      if (isReplying) {
                                                        await _sendReplyWithSmartRefresh(
                                                          textCtrl.text,
                                                          replyId!,
                                                          postIndex,
                                                          sheetCtx,
                                                          setSheetState,
                                                        );
                                                      } else {
                                                        await _sendMainComment(
                                                          textCtrl.text,
                                                          item,
                                                          postIndex,
                                                          sheetCtx,
                                                        );
                                                      }

                                                      textCtrl.clear();

                                                      setSheetState(() {
                                                        activeReply.value =
                                                            null;
                                                        replyingToName.value =
                                                            null;
                                                        isReplyingToReply
                                                            .value = false;
                                                        parentCommentId.value =
                                                            null;
                                                      });

                                                      /// ✅ Now update comment/share/like counts after sending
                                                      await _updateFeedCounts(
                                                          sheetCtx, item);
                                                    }
                                                  },
                                                  child: Container(
                                                    padding: EdgeInsets.all(10),
                                                    decoration: BoxDecoration(
                                                      color: tBlue,
                                                      shape: BoxShape.circle,
                                                    ),
                                                    child: isReplying
                                                        ? Icon(
                                                            isReplyToReply
                                                                ? Icons
                                                                    .subdirectory_arrow_right
                                                                : Icons.reply,
                                                            color: Colors.white,
                                                            size: 20)
                                                        : Image.asset(
                                                            Images
                                                                .feedCmtSendIcon,
                                                            width: 20,
                                                            height: 20,
                                                            color: tWhite,
                                                          ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ],
                                        ),
                                      ),
                                    );
                                  },
                                );
                              },
                            );
                          },
                        );
                      },
                    ),
                  ],
                ),
              );
            });
          },
        );
      },
    );

    // After sheet closes, refresh fresh comments
    _refreshComments(item, postIndex);
  }

  Future<void> _sendReplyWithSmartRefresh(String replyText, int replyToId,
      int postIndex, BuildContext context, StateSetter setSheetState) async {
    try {
      // Send the reply using your existing API
      await _sendReply(replyText, replyToId, postIndex, context);

      // After successful reply, refresh the replies for the comment we replied to
      _fetchReplayCommentsForPost(
        context: context,
        commentId: replyToId, // Use the exact ID we replied to
        setModal: setSheetState,
      );
    } catch (e) {
      // Handle error
      print('Error sending reply: $e');
    }
  }

  void _refreshComments(Feed item, int postIndex) {
    setState(() {
      _commentsMap.remove(postIndex);
      _replayCommentsMap.clear();
    });
    _fetchCommentsForPost(
      context: context,
      postId: item.id,
      postIndex: postIndex,
      setModal: (fn) => setState(fn),
    );
  }

  Future<void> _sendMainComment(
      String txt, Feed item, int postIndex, BuildContext sheetCtx) async {
    if (txt.trim().isEmpty) return;
    final resp = await UserAPI().FeedPostCommentApi(context, item.id, txt);
    if (resp?['success'] == true) {
      // Navigator.pop(sheetCtx);
      _refreshComments(item, postIndex);
    }
  }

  Future<void> _sendReply(
      String txt, int parentId, int postIndex, BuildContext sheetCtx) async {
    if (txt.trim().isEmpty) return;
    final resp =
        await UserAPI().FeedPostCommentReplyApi(context, parentId, txt);
    if (resp?['success'] == true) {
      //  Navigator.pop(sheetCtx);
      _refreshComments(feeds[postIndex], postIndex);
    }
  }

// Helper widget for emoji picker dialog
  Widget EmojiPickerDialog({Key? key}) {
    return AlertDialog(
      backgroundColor: tWhite,
      content: SizedBox(
        height: 490,
        width: 300,
        child: GridView.count(
          crossAxisCount: 6,
          children: [
            for (final fullEmoji in fullEmojiList)
              GestureDetector(
                onTap: () =>
                    Navigator.of(context).pop(_Emoji(fullEmoji['emoji']!)),
                child: Center(
                    child: Text(fullEmoji['emoji']!,
                        style: TextStyle(fontSize: 24))),
              ),
          ],
        ),
      ),
    );
  }

  Widget emojiPickerButton({
    required BuildContext context,
    required void Function(_Emoji) onEmojiSelected,
  }) {
    return IconButton(
      icon: Icon(Icons.emoji_emotions),
      onPressed: () async {
        final emoji = await showDialog(
          context: context,
          builder: (context) {
            return EmojiPickerDialog();
          },
        );
        if (emoji != null) {
          onEmojiSelected(emoji);
        }
      },
    );
  }
}

Widget buildSuggestedDevoteesSection() {
  return SizedBox();
  // return Padding(
  //   padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 20),
  //   child: Column(
  //     crossAxisAlignment: CrossAxisAlignment.start,
  //     children: [
  //       // Title Row
  //       Row(
  //         mainAxisAlignment: MainAxisAlignment.spaceBetween,
  //         children: [
  //           ShaderMask(
  //             shaderCallback: (bounds) => const LinearGradient(
  //               colors: [Color(0xFFA855F7), Color(0xFFEC4899)],
  //               begin: Alignment.topLeft,
  //               end: Alignment.bottomRight,
  //             ).createShader(
  //                 Rect.fromLTWH(0, 0, bounds.width, bounds.height)),
  //             child: Text(
  //               'Suggested Devotees',
  //               style: GoogleFonts.signika(
  //                 fontSize: 20,
  //                 fontWeight: FontWeight.w500,
  //                 color: Colors.white,
  //               ),
  //             ),
  //           ),
  //           Row(
  //             children: [
  //               Text(
  //                 'See all',
  //                 style: GoogleFonts.mavenPro(
  //                   fontSize: 14,
  //                   fontWeight: FontWeight.w500,
  //                   color: Color(0xFF1C80C6),
  //                 ),
  //               ),
  //               const SizedBox(width: 4),
  //               Image.asset(
  //                 'assets/icons/arrow-forward.png',
  //                 width: 14,
  //                 height: 14,
  //                 color: const Color(0xFF1C80C6),
  //               )
  //             ],
  //           ),
  //         ],
  //       ),
  //       const SizedBox(height: 2),
  //       Text(
  //         'Follow devotees who inspire your journey.',
  //         style: GoogleFonts.mavenPro(
  //           fontSize: 12,
  //           fontWeight: FontWeight.w400,
  //           color: Color(0xFF5B6F84),
  //         ),
  //       ),
  //       const SizedBox(height: 12),
  //       SizedBox(
  //         height: 230,
  //         child: ListView.builder(
  //           scrollDirection: Axis.horizontal,
  //           itemCount: suggestedDevotees.length,
  //           padding: const EdgeInsets.only(right: 8),
  //           itemBuilder: (context, index) {
  //             final star = suggestedDevotees[index];
  //             return Container(
  //               margin: EdgeInsets.only(left: index == 0 ? 0 : 12),
  //               width: 160,
  //               child: Stack(
  //                 alignment: Alignment.topCenter,
  //                 children: [
  //                   // Card
  //                   Positioned(
  //                     top: 40,
  //                     child: Container(
  //                       width: 160,
  //                       height: 170,
  //                       padding: const EdgeInsets.only(
  //                           top: 40, left: 12, right: 12, bottom: 16),
  //                       decoration: BoxDecoration(
  //                         color: Colors.white,
  //                         borderRadius: BorderRadius.circular(20),
  //                         boxShadow: const [
  //                           BoxShadow(
  //                             color: Color(0x14000000),
  //                             blurRadius: 6,
  //                             offset: Offset(0, 2),
  //                           ),
  //                         ],
  //                       ),
  //                       child: Column(
  //                         children: [
  //                           Text(star['name'] ?? '',
  //                               textAlign: TextAlign.center,
  //                               style: GoogleFonts.mavenPro(
  //                                   fontSize: 14,
  //                                   fontWeight: FontWeight.w600,
  //                                   color: const Color(0xFF202831))),
  //                           const SizedBox(height: 4),
  //                           Text(star['followers'] ?? '',
  //                               textAlign: TextAlign.center,
  //                               style: GoogleFonts.mavenPro(
  //                                   fontSize: 12,
  //                                   fontWeight: FontWeight.w500,
  //                                   color: const Color(0xFF5B6F84))),
  //                           const SizedBox(height: 10),
  //                           Container(
  //                             decoration: BoxDecoration(
  //                               gradient: const LinearGradient(
  //                                 colors: [
  //                                   Color(0xFF3A86FF),
  //                                   Color(0xFF06D6A0)
  //                                 ], // Blue to Teal gradient
  //                                 begin: Alignment.centerLeft,
  //                                 end: Alignment.centerRight,
  //                               ),
  //                               borderRadius: BorderRadius.circular(12),
  //                               boxShadow: [
  //                                 BoxShadow(
  //                                   color: Colors.black.withOpacity(0.1),
  //                                   blurRadius: 4,
  //                                   offset: const Offset(0, 2),
  //                                 ),
  //                               ],
  //                             ),
  //                             child: ElevatedButton(
  //                               style: ElevatedButton.styleFrom(
  //                                 backgroundColor: Colors.transparent,
  //                                 shadowColor: Colors.transparent,
  //                                 shape: RoundedRectangleBorder(
  //                                   borderRadius: BorderRadius.circular(12),
  //                                 ),
  //                                 padding: const EdgeInsets.symmetric(
  //                                     horizontal: 24, vertical: 12),
  //                               ),
  //                               onPressed: () {
  //                                 // Handle follow action
  //                               },
  //                               child: const Text(
  //                                 "Follow",
  //                                 style: TextStyle(
  //                                   fontSize: 16,
  //                                   color: Colors.white,
  //                                   fontWeight: FontWeight.w600,
  //                                 ),
  //                               ),
  //                             ),
  //                           ),
  //                         ],
  //                       ),
  //                     ),
  //                   ),
  //
  //                   // Avatar Image with white border
  //                   Container(
  //                     width: 80, // consistent width and height
  //                     height: 80,
  //                     padding: const EdgeInsets.all(4),
  //                     decoration: const BoxDecoration(
  //                       color: Colors.white,
  //                       borderRadius: BorderRadius.all(Radius.circular(40)),
  //                     ),
  //                     child: ClipOval(
  //                       child: Image.asset(
  //                         star['image'],
  //                         fit: BoxFit
  //                             .contain, // 🔥 Fills the circle without padding space
  //                       ),
  //                     ),
  //                   ),
  //                 ],
  //               ),
  //             );
  //           },
  //         ),
  //       ),
  //     ],
  //   ),
  // );
}

Widget buildSuggestedDevoteesSection1() {
  return SizedBox();
  // return Padding(
  //   padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 20),
  //   child: Column(
  //     crossAxisAlignment: CrossAxisAlignment.start,
  //     children: [
  //       // Title Row
  //       Row(
  //         mainAxisAlignment: MainAxisAlignment.spaceBetween,
  //         children: [
  //           ShaderMask(
  //             shaderCallback: (bounds) => const LinearGradient(
  //               colors: [Color(0xFFA855F7), Color(0xFFEC4899)],
  //               begin: Alignment.topLeft,
  //               end: Alignment.bottomRight,
  //             ).createShader(
  //                 Rect.fromLTWH(0, 0, bounds.width, bounds.height)),
  //             child: Text(
  //               'Groups You May Like',
  //               style: GoogleFonts.signika(
  //                 fontSize: 20,
  //                 fontWeight: FontWeight.w500,
  //                 color: Colors.white,
  //               ),
  //             ),
  //           ),
  //           Row(
  //             children: [
  //               Text(
  //                 'See all',
  //                 style: GoogleFonts.mavenPro(
  //                   fontSize: 14,
  //                   fontWeight: FontWeight.w500,
  //                   color: Color(0xFF1C80C6),
  //                 ),
  //               ),
  //               const SizedBox(width: 4),
  //               Image.asset(
  //                 'assets/icons/arrow-forward.png',
  //                 width: 14,
  //                 height: 14,
  //                 color: const Color(0xFF1C80C6),
  //               )
  //             ],
  //           ),
  //         ],
  //       ),
  //       const SizedBox(height: 2),
  //       Text(
  //         'Discover & join devotional communities',
  //         style: GoogleFonts.mavenPro(
  //           fontSize: 12,
  //           fontWeight: FontWeight.w400,
  //           color: Color(0xFF5B6F84),
  //         ),
  //       ),
  //       const SizedBox(height: 12),
  //       SizedBox(
  //         height: 230,
  //         child: ListView.builder(
  //           scrollDirection: Axis.horizontal,
  //           itemCount: groupsYouMayLike.length,
  //           padding: const EdgeInsets.only(right: 8),
  //           itemBuilder: (context, index) {
  //             final star = groupsYouMayLike[index];
  //             return Container(
  //               margin: EdgeInsets.only(left: index == 0 ? 0 : 12),
  //               width: 160,
  //               child: Stack(
  //                 alignment: Alignment.topCenter,
  //                 children: [
  //                   // Card
  //                   Positioned(
  //                     top: 40,
  //                     child: Container(
  //                       width: 160,
  //                       height: 170,
  //                       padding: const EdgeInsets.only(
  //                           top: 40, left: 12, right: 12, bottom: 16),
  //                       decoration: BoxDecoration(
  //                         color: Colors.white,
  //                         borderRadius: BorderRadius.circular(20),
  //                         boxShadow: const [
  //                           BoxShadow(
  //                             color: Color(0x14000000),
  //                             blurRadius: 6,
  //                             offset: Offset(0, 2),
  //                           ),
  //                         ],
  //                       ),
  //                       child: Column(
  //                         children: [
  //                           Text(star['name'] ?? '',
  //                               textAlign: TextAlign.center,
  //                               style: GoogleFonts.mavenPro(
  //                                   fontSize: 14,
  //                                   fontWeight: FontWeight.w600,
  //                                   color: const Color(0xFF202831))),
  //                           const SizedBox(height: 4),
  //                           Text(star['followers'] ?? '',
  //                               textAlign: TextAlign.center,
  //                               style: GoogleFonts.mavenPro(
  //                                   fontSize: 12,
  //                                   fontWeight: FontWeight.w500,
  //                                   color: const Color(0xFF5B6F84))),
  //                           const SizedBox(height: 10),
  //                           Container(
  //                             decoration: BoxDecoration(
  //                               gradient: const LinearGradient(
  //                                 colors: [
  //                                   Color(0xFF3A86FF),
  //                                   Color(0xFF06D6A0)
  //                                 ], // Blue to Teal gradient
  //                                 begin: Alignment.centerLeft,
  //                                 end: Alignment.centerRight,
  //                               ),
  //                               borderRadius: BorderRadius.circular(12),
  //                               boxShadow: [
  //                                 BoxShadow(
  //                                   color: Colors.black.withOpacity(0.1),
  //                                   blurRadius: 4,
  //                                   offset: const Offset(0, 2),
  //                                 ),
  //                               ],
  //                             ),
  //                             child: ElevatedButton(
  //                               style: ElevatedButton.styleFrom(
  //                                 backgroundColor: Colors.transparent,
  //                                 shadowColor: Colors.transparent,
  //                                 shape: RoundedRectangleBorder(
  //                                   borderRadius: BorderRadius.circular(12),
  //                                 ),
  //                                 padding: const EdgeInsets.symmetric(
  //                                     horizontal: 24, vertical: 12),
  //                               ),
  //                               onPressed: () {
  //                                 // Handle follow action
  //                               },
  //                               child: const Text(
  //                                 "Join",
  //                                 style: TextStyle(
  //                                   fontSize: 16,
  //                                   color: Colors.white,
  //                                   fontWeight: FontWeight.w600,
  //                                 ),
  //                               ),
  //                             ),
  //                           ),
  //                         ],
  //                       ),
  //                     ),
  //                   ),
  //
  //                   // Avatar Image with white border
  //                   Container(
  //                     width: 80, // consistent width and height
  //                     height: 80,
  //                     padding: const EdgeInsets.all(4),
  //                     decoration: const BoxDecoration(
  //                       color: Colors.white,
  //                       borderRadius: BorderRadius.all(Radius.circular(40)),
  //                     ),
  //                     child: ClipOval(
  //                       child: Image.asset(
  //                         star['image'],
  //                         fit: BoxFit
  //                             .contain, // 🔥 Fills the circle without padding space
  //                       ),
  //                     ),
  //                   ),
  //                 ],
  //               ),
  //             );
  //           },
  //         ),
  //       ),
  //     ],
  //   ),
  // );
}
