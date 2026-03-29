import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hkmcommunity.app/api_service/user_api_service.dart';
import 'package:hkmcommunity.app/connectvity/connectvity_wrapper.dart';
import 'package:hkmcommunity.app/constants/constants.dart';
import 'package:hkmcommunity.app/groupspage/Componants/shemmerone.dart';
// import 'package:hkmcommunity.app/groupspage/Componants/shemmerone.dart';
import 'package:hkmcommunity.app/screens/responsive.dart';
// import 'package:hkmcommunity.app/screens/groupspage/Componants/shemmerone.dart';
// import 'package:hkmcommunity.app/screens/groupspage/chats_page.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sizer/sizer.dart';
import 'package:easy_localization/easy_localization.dart';

import '../../constants/imageConstant.dart';
import '../../globalwidget/global_text.dart';
import '../../globla_function/globalFunctions.dart';
import 'chats_page.dart';
import 'create_mentor_group_page.dart';
// import '../responsive.dart';

class GroupsPage extends StatefulWidget {
  const GroupsPage({super.key});

  @override
  State<GroupsPage> createState() => _GroupsPageState();
}

class _GroupsPageState extends State<GroupsPage> {
  List<Map<String, dynamic>> _suggestedGroups = [];
  Set<String> _requestedGroupIds = {};
  List<Map<String, dynamic>> topGroups = [];

  // Loading states
  bool _isLoadingUserGroups = true;
  bool _isLoadingSuggestions = true;
  bool _isLoadingProfile = false;
  bool _isRefreshing = false;

  String _formatTime(String dateTimeString) {
    if (dateTimeString.isEmpty) return '';
    try {
      DateTime dateTime = DateTime.parse(dateTimeString);
      DateTime now = DateTime.now();
      Duration difference = now.difference(dateTime);

      if (difference.inDays > 0) {
        return '${difference.inDays}d ago';
      } else if (difference.inHours > 0) {
        return '${difference.inHours}h ago';
      } else if (difference.inMinutes > 0) {
        return '${difference.inMinutes}m ago';
      } else {
        return 'Just now';
      }
    } catch (e) {
      return '';
    }
  }

  bool _isMentor = false;

  @override
  void initState() {
    super.initState();
    _checkMentorStatus();
    _loadRequestedGroups();
    _initialLoad();
  }

  Future<void> _checkMentorStatus() async {
    final response = await UserAPI().IsMenteeApi(context);
    if (response != null && response['isMentor'] == true) {
      if (mounted) {
        setState(() {
          _isMentor = true;
        });
      }
    }
  }

  Future<void> _initialLoad() async {
    await Future.wait([
      _fetchuserGroup(),
      _fetchGroupSuggestions(),
    ]);
  }

  Future<void> _fetchuserGroup() async {
    if (!_isRefreshing) {
      setState(() {
        _isLoadingUserGroups = true;
      });
    }
    try {
      final response = await UserAPI().userchatgroups(context);
      if (response != null &&
          response['success'] == true &&
          response['data'] != null) {
        if (mounted) {
          setState(() {
            topGroups = (response['data'] as List)
                .map((group) => {
                      'title': group['name']?.toString() ?? '',
                      'subtitle': group['description']?.toString() ?? '',
                      'time':
                          _formatTime(group['created_at']?.toString() ?? ''),
                      'id': group['id']?.toString() ?? '',
                      'image': group['image']?.toString() ?? '',
                      'max_members': group['max_members'],
                      'firebase_group_id':
                          group['firebase_group_id']?.toString() ?? '',
                      'is_pinned': group['is_pinned']?.toString() ?? '',
            'members_can_chat': group['members_can_chat'] ?? false,
              'is_admin': group['is_admin'] ?? false,

                    })
                .toList();
          });
        }
      } else {
        if (mounted) {
          setState(() {
            topGroups = [];
          });
        }
      }
    } catch (e) {
      print('Error fetching user groups: $e');
      if (mounted) {
        setState(() {
          topGroups = [];
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to load user groups'),
            backgroundColor: Colors.red,
            duration: Duration(seconds: 2),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoadingUserGroups = false;
        });
      }
    }
  }

  Future<void> _fetchGroupSuggestions() async {
    if (!_isRefreshing) {
      setState(() {
        _isLoadingSuggestions = true;
      });
    }

    try {
      final response = await UserAPI().GroupSuggetionsApi(context);
      if (response != null &&
          response['success'] == true &&
          response['data'] != null) {
        if (mounted) {
          setState(() {
            _suggestedGroups = (response['data'] as List)
                .map((item) => {
                      'id': item['id']?.toString() ?? '',
                      'name': item['name']?.toString() ?? '',
                      'image': item['image']?.toString() ?? '',
                      'members_count': item['members_count'] ?? 0,

                    })
                .toList();
          });
        }
      } else {
        if (mounted) {
          setState(() {
            _suggestedGroups = [];
          });
        }
      }
    } catch (e) {
      print('Error fetching group suggestions: $e');
      if (mounted) {
        setState(() {
          _suggestedGroups = [];
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to load suggested groups'),
            backgroundColor: Colors.red,
            duration: Duration(seconds: 2),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoadingSuggestions = false;
        });
      }
    }
  }

  Future<void> _loadRequestedGroups() async {
    final prefs = await SharedPreferences.getInstance();
    final List<String>? savedIds = prefs.getStringList('requested_groups');
    if (mounted) {
      setState(() {
        _requestedGroupIds = savedIds?.toSet() ?? {};
      });
    }
  }

  Future<void> _saveRequestedGroups() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList('requested_groups', _requestedGroupIds.toList());
  }

  // Pull to refresh functionality
  Future<void> _onRefresh() async {
    if (_isRefreshing) return;
    setState(() {
      _isRefreshing = true;
      _isLoadingUserGroups = true;
      _isLoadingSuggestions = true;
    });

    try {
      await Future.delayed(Duration(milliseconds: 300));
      await Future.wait([
        _fetchuserGroup(),
        _fetchGroupSuggestions(),
      ]);
    } catch (e) {
      print('Error during refresh: $e');
    } finally {
      if (mounted) {
        setState(() {
          _isRefreshing = false;
        });
      }
    }
  }

  void _onJoinGroup(String groupId) async {
    if (!_requestedGroupIds.contains(groupId)) {
      setState(() {
        _isLoadingProfile = true;
      });
      final response = await UserAPI().Sendgrouprequest(context, groupId);

      if (response != null && response['success'] == true) {
        setState(() {
          _requestedGroupIds.add(groupId);
        });
        await _saveRequestedGroups();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Request sent successfully!'),
            backgroundColor: Colors.green,
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to send request.'),
            backgroundColor: Colors.red,
          ),
        );
      }

      if (mounted) {
        setState(() {
          _isLoadingProfile = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        ConnectivityWrapper(
          onConnectionRestored: () {
            _initialLoad();
          },

          child: Scaffold(
            backgroundColor: const Color(0xFFF9FAFF),
            floatingActionButton: _isMentor
                ? FloatingActionButton.extended(
                    onPressed: () async {
                      final result = await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const CreateMentorGroupPage(),
                        ),
                      );
                      if (result == true) {
                        _onRefresh();
                      }
                    },
                    backgroundColor: Color(0xFFA753A9),
                    icon: Icon(Icons.group_add, color: Colors.white),
                    label: Text(
                      "Create Group",
                      style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                    ),
                  )
                : null,
            body: RefreshIndicator(
              onRefresh: _onRefresh,
              color: Color(0xFFA753A9),
              backgroundColor: Colors.white,
              strokeWidth: 2.5,
              displacement: 50,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Center(
                        child: TextWidget(
                          text: "Connect._Serve._Grow_Together".tr(),
                          fontSize: isTab(context) ? 12 : 14,
                          fontWeight: FontWeight.w400,
                          color: Color(0xFF5B6F84),
                          fontFamily: AppFontFamily.mavenPro,
                        ),
                      ),
                      SizedBox(height: 20),
                      _isLoadingUserGroups
                          ? buildSuggestedGroupsShimmer(itemCount: 2)
                          : topGroups.isEmpty
                              ? SizedBox.shrink()
                              : Column(
                                  children: topGroups
                                      .map((group) => Column(
                                            children: [
                                              InkWell(
                                                onTap: () {
                                                  Navigator.push(
                                                    context,
                                                    MaterialPageRoute(
                                                      builder: (context) =>
                                                          ChatPage(

                                                        groupId:
                                                            group['id'] ?? '',
                                                        groupName:
                                                            group['title'] ?? '',
                                                        firebaseGroupId: group[
                                                                'firebase_group_id'] ??
                                                            '',
                                                            membersCanChat: group['members_can_chat'] ?? false, isAdmin: group['is_admin'] ?? false,
                                                      ),
                                                    ),
                                                  );
                                                },
                                                child: _groupItem(
                                                  groupIcon: group['image'] ??
                                                      Images.BackIcon1,
                                                  title: group['title'] ?? '',
                                                  subtitle:
                                                      group['subtitle'] ?? '',
                                                  time: group['time'] ?? '',
                                                  pin: group['is_pinned'] ?? '',
                                                ),
                                              ),
                                              const Divider(height: 0.2),
                                            ],
                                          ))
                                      .toList(),
                                ),
                      const SizedBox(height: 30),
                      if (_isLoadingSuggestions ||
                          _suggestedGroups.isNotEmpty) ...[
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          child: TextWidget(
                            text: "Suggested_Groups".tr(),
                            fontSize: isTab(context) ? 12 : 14,
                            color: const Color(0xFF9C93A1),
                            fontWeight: FontWeight.w600,
                            fontFamily: AppFontFamily.mavenPro,
                          ),
                        ),
                        SizedBox(height: 1.5.h),
                      ],
                      _isLoadingSuggestions
                          ? buildSuggestedGroupsShimmer(itemCount: 5)
                          : _suggestedGroups.isEmpty
                              ? SizedBox.shrink()
                              : Column(
                                  children: _suggestedGroups.map((group) {
                                    final isRequested =
                                        _requestedGroupIds.contains(group['id']);
                                    return Column(
                                      children: [
                                        _suggestedGroup(
                                            group, _onJoinGroup, isRequested),
                                        const Divider(height: 1),
                                      ],
                                    );
                                  }).toList(),
                                ),
                      Padding(
                        padding: const EdgeInsets.only(left: 15),
                        child: Container(
                          width: 350,
                          height: 250,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                "bhakti_quote".tr(),
                                style: GoogleFonts.mavenPro(
                                  fontSize: 32,
                                  fontWeight: FontWeight.w900,
                                  color: Colors.black.withOpacity(0.1),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
        if (_isLoadingProfile)
          Container(
            color: Colors.black.withOpacity(0.3),
            child: Center(
              child: Container(
                padding: EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CircularProgressIndicator(
                      valueColor:
                          AlwaysStoppedAnimation<Color>(Color(0xFFA753A9)),
                    ),
                    SizedBox(height: 16),
                    Text(
                      "Processing request...".tr(),
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                        color: Color(0xFF202831),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }

  static Widget _groupItem(
      {required String title,
      required String subtitle,
      required String time,
      required String groupIcon,
      required String pin}) {
    return Container(
      margin: EdgeInsets.only(bottom: 5),
      decoration: BoxDecoration(
        color: Colors.white,
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16),
        leading: CircleAvatar(
          maxRadius: 25,
          backgroundColor: Colors.grey[300],
          backgroundImage:
              (groupIcon != null && groupIcon.toString().isNotEmpty)
                  ? NetworkImage(groupIcon)
                  : null,
          child: (groupIcon == null || groupIcon.toString().isEmpty)
              ? Icon(Icons.person)
              : null,
        ),
        title: TextWidget(
          text: title,
          fontWeight: FontWeight.w600,
          fontSize: 12,
          color: const Color(0xFF0C0212),
          fontFamily: AppFontFamily.mavenPro,
        ),
        subtitle: TextWidget(
          text: subtitle,
          fontSize: 12,
          fontFamily: AppFontFamily.mavenPro,
        ),
        trailing: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextWidget(
              text: time,
              fontSize: 8,
              color: const Color(0xFF464954),
              fontWeight: FontWeight.w500,
              fontFamily: AppFontFamily.manrope,
            ),
            SizedBox(
              height: 1.h,
            ),
            if (pin == "true")
              Icon(
                Icons.push_pin,
                size: 16,
                color: Color(0xFF464954),
              ),
          ],
        ),
      ),
    );
  }

  static Widget _suggestedGroup(
    Map<String, dynamic> group,
    void Function(String id) onJoin,
    bool isRequested,
  ) {
    return Container(
      color: Colors.white,
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16),
        leading: CircleAvatar(
          maxRadius: 25,
          backgroundColor: Colors.grey[300],
          backgroundImage:
              (group['image'] != null && group['image'].toString().isNotEmpty)
                  ? NetworkImage(group['image'])
                  : null,
          child: (group['image'] == null || group['image'].toString().isEmpty)
              ? Icon(Icons.person)
              : null,
        ),
        title: TextWidget(
          text: group['name'] ?? '',
          fontWeight: FontWeight.w600,
          fontSize: 12,
          color: tBlack,
          fontFamily: AppFontFamily.mavenPro,
        ),
        subtitle: TextWidget(
          text: "${group['members_count'] ?? 0} Members",
          fontSize: 10,
          fontWeight: FontWeight.w500,
          color: const Color(0xFF5B6F84),
          fontFamily: AppFontFamily.mavenPro,
        ),
        trailing: SizedBox(
          height: 32,
          child: TextButton(
            onPressed: isRequested ? null : () => onJoin(group['id'] ?? ''),
            style: TextButton.styleFrom(
              backgroundColor:
                  isRequested ? Color(0xFF007BFF) : Color(0xFFA753A9),
              foregroundColor: Colors.white,
              padding: EdgeInsets.symmetric(horizontal: 14, vertical: 2),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            child: TextWidget(
              text: isRequested ? "Request_Sent".tr() : "Request_to_Join".tr(),
              fontWeight: FontWeight.w500,
              fontSize: 12,
              color: Colors.white,
              fontFamily: AppFontFamily.mavenPro,
            ),
          ),
        ),
      ),
    );
  }
}
