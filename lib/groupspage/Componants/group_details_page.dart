import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:hkmcommunity.app/groupspage/Componants/select_member_page.dart';
import 'package:hkmcommunity.app/screens/profilepage/other_user/other_profile.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sizer/sizer.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../api_service/user_api_service.dart';
import '../../constants/constants.dart';
import '../../globla_function/globalFunctions.dart';

class GroupDetailsPage extends StatefulWidget {
  final String firebaseGroupId;
  final String groupId;
  const GroupDetailsPage(
      {Key? key, required this.firebaseGroupId, required this.groupId})
      : super(key: key);
  @override
  State<GroupDetailsPage> createState() => _GroupDetailsPageState();
}

class _GroupDetailsPageState extends State<GroupDetailsPage> {
  late Future<DocumentSnapshot> _groupFuture;
  String _search = '';
  int selectedFilterIndex = 0;
  List<dynamic> _groupRequests = [];
  bool _isLoadingRequests = true;
  String? _userIdFromPrefs;
  bool _isLoadingGroupData = true;
  
  // Pagination variables
  List<dynamic> _allMembersFromFirebase = []; // Complete list from Firebase
  List<dynamic> _displayedMembers = []; // Currently displayed members
  List<dynamic> _filteredMembers = []; // Filtered members for search
  int _currentPage = 0;
  final int _membersPerPage = 10;
  bool _isLoadingMore = false;
  bool _hasMoreMembers = true;
  
  ScrollController _scrollController = ScrollController();
  
  void _loadUserId() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    setState(() {
      _userIdFromPrefs = prefs.getString('userid');
    });
  }

  final int currentUserId = 23;

  @override
  void initState() {
    super.initState();
    _loadGroupData();
    _loadUserId();
    fetchGroupRequests();
    
    // Add scroll listener for pagination
    _scrollController.addListener(_scrollListener);
  }

  void _loadGroupData() async {
    setState(() {
      _isLoadingGroupData = true;
    });
    
    try {
      _groupFuture = FirebaseFirestore.instance
          .collection('groups')
          .doc(widget.firebaseGroupId)
          .get();
      
      await _groupFuture;
      setState(() {
        _isLoadingGroupData = false;
      });
    } catch (e) {
      setState(() {
        _isLoadingGroupData = false;
      });
      print('Error loading group data: $e');
    }
  }

  @override
  void dispose() {
    _scrollController.removeListener(_scrollListener);
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollListener() {
    if (_scrollController.position.pixels >= 
        _scrollController.position.maxScrollExtent - 200) {
      _loadMoreMembers();
    }
  }

  void _loadInitialMembers(List<dynamic> allMembers) {
    setState(() {
      _allMembersFromFirebase = allMembers;
      _currentPage = 0;
      _hasMoreMembers = allMembers.length > _membersPerPage;
      
      // Load first page
      _displayedMembers = allMembers.take(_membersPerPage).toList();
      _filteredMembers = List.from(_displayedMembers);
      
      print('Initial load: ${_displayedMembers.length} members displayed out of ${allMembers.length} total');
    });
  }

  void _loadMoreMembers() {
    if (_isLoadingMore || !_hasMoreMembers || _search.isNotEmpty) return;
    
    setState(() {
      _isLoadingMore = true;
    });

    // Simulate loading delay (remove if not needed)
    Future.delayed(Duration(milliseconds: 300), () {
      setState(() {
        int startIndex = (_currentPage + 1) * _membersPerPage;
        int endIndex = startIndex + _membersPerPage;
        
        if (startIndex < _allMembersFromFirebase.length) {
          List<dynamic> newMembers = _allMembersFromFirebase
              .skip(startIndex)
              .take(_membersPerPage)
              .toList();
          
          _displayedMembers.addAll(newMembers);
          _filteredMembers = List.from(_displayedMembers);
          _currentPage++;
          
          _hasMoreMembers = endIndex < _allMembersFromFirebase.length;
          
          print('Loaded more: ${newMembers.length} new members. Total displayed: ${_displayedMembers.length}');
        } else {
          _hasMoreMembers = false;
        }
        
        _isLoadingMore = false;
      });
    });
  }

  void _handleSearch(String searchTerm) {
    setState(() {
      _search = searchTerm;
      
      if (searchTerm.isEmpty) {
        // Reset to paginated display
        _filteredMembers = List.from(_displayedMembers);
      } else {
        // Search in all members from Firebase
        _filteredMembers = _allMembersFromFirebase.where((member) {
          final name = (member['name'] ?? "").toString().toLowerCase();
          return name.contains(searchTerm.toLowerCase());
        }).toList();
      }
    });
  }

  void fetchGroupRequests() async {
    final response = await UserAPI().GroupsRequestssApi(
      context,
      widget.groupId,
    );
    if (response != null && response['success'] == true) {
      setState(() {
        _groupRequests = response['data'] ?? [];
        _isLoadingRequests = false;
      });
    } else {
      setState(() {
        _isLoadingRequests = false;
      });
    }
  }

  void _showPopupMenu(BuildContext context) {
    showMenu(
      context: context,
      position: RelativeRect.fromLTRB(1000, 70, 16, 0),
      items: [
        _menuItem(Icons.group_add, "Add Members"),
        _menuItem(Icons.group_remove, "Remove Members"),
        _menuItem(Icons.report_gmailerrorred, "Report Group"),
        _menuItem(Icons.logout, "Leave Group", color: Colors.red),
        _menuItem(Icons.delete, "Delete Group", color: Colors.red),
      ],
    );
  }

  void _showMemberOptions(BuildContext context, Map<String, dynamic> member, bool isCurrentUserAdmin) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Handle bar
            Container(
              margin: EdgeInsets.only(top: 8),
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            SizedBox(height: 16),
            
            // Member info header
            ListTile(
              leading: CircleAvatar(
                radius: 25,
                backgroundColor: Color(0xFF700FE7).withOpacity(0.1),
                child: member['profile_avatar'] != null
                    ? ClipOval(
                        child: CachedNetworkImage(
                          imageUrl: member['profile_avatar'],
                          width: 50,
                          height: 50,
                          fit: BoxFit.cover,
                          placeholder: (context, url) => Container(
                            width: 50,
                            height: 50,
                            color: Color(0xFF700FE7).withOpacity(0.1),
                            child: Icon(Icons.person_outline, color: Color(0xFF700FE7), size: 25),
                          ),
                          errorWidget: (context, url, error) => Container(
                            width: 50,
                            height: 50,
                            color: Color(0xFF700FE7).withOpacity(0.1),
                            child: Icon(Icons.person_outline, color: Color(0xFF700FE7), size: 25),
                          ),
                        ),
                      )
                    : Icon(Icons.person_outline, color: Color(0xFF700FE7), size: 25),
              ),
              title: Text(
                member['name'] ?? "",
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              subtitle: Text(
                member['is_admin'] == true ? "Admin" : "Member",
                style: TextStyle(
                  color: member['is_admin'] == true ? Color(0xFF700FE7) : Colors.grey[600],
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            
            Divider(height: 1),
            
            // Action options
            ListTile(
              leading: Icon(Icons.person, color: Color(0xFF700FE7)),
              title: Text("View Profile"),
              onTap: () {
                Navigator.pop(context);
                Estu.navigateTo(
                  context,
                  OtherProfileScreen(userId: member['user_id']),
                );
              },
            ),
            
            if (isCurrentUserAdmin && member['is_admin'] != true)
              ListTile(
                leading: Icon(Icons.admin_panel_settings, color: Color(0xFF700FE7)),
                title: Text("Make Admin"),


             // ...existing code...
onTap: () async {
  Navigator.pop(context); // Close the popup first

  // Show loading indicator
  showDialog(
    context: context,
    barrierDismissible: false,
    builder: (BuildContext context) {
      return Center(
        child: CircularProgressIndicator(
          valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF700FE7)),
        ),
      );
    },
  );

  try {
    final response = await UserAPI().makeMemberAdmin(
      context, 
      int.parse(widget.groupId), 
      int.parse(member['user_id'].toString())
    );

    // Hide loading indicator 
    Navigator.pop(context);

    if (response != null && response['success'] == true) {
      // Update Firebase: set is_admin = true for this member
      final groupDocRef = FirebaseFirestore.instance
          .collection('groups')
          .doc(widget.firebaseGroupId);

      final groupSnapshot = await groupDocRef.get();
      if (groupSnapshot.exists) {
        final data = groupSnapshot.data() as Map<String, dynamic>;
        List membersList = data['members_list'] ?? [];
        // Update the member's is_admin field
        for (var m in membersList) {
          if (m['user_id'].toString() == member['user_id'].toString()) {
            m['is_admin'] = true;
          }
        }
        await groupDocRef.update({'members_list': membersList});
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${member['name']} is now an admin!'),
          backgroundColor: Colors.green,
          behavior: SnackBarBehavior.floating,
        ),
      );

      // Refresh the group data to update the UI
      setState(() {
        _groupFuture = FirebaseFirestore.instance
            .collection('groups')
            .doc(widget.firebaseGroupId)
            .get();

        // Reset pagination to refresh member list
        _allMembersFromFirebase.clear();
        _displayedMembers.clear();
        _filteredMembers.clear();
        _currentPage = 0;
        _hasMoreMembers = true;
      });

    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(response?['message'] ?? 'Failed to make member admin'),
          backgroundColor: Colors.red,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  } catch (e) {
    Navigator.pop(context);
    ScaffoldMessenger.of(context).showSnackBar( 
      SnackBar(
        content: Text('Error: ${e.toString()}'),
        backgroundColor: Colors.red,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
},
// ...existing code...
             
             
              ),
            
            if (isCurrentUserAdmin && member['is_admin'] != true)
              ListTile(
                leading: Icon(Icons.remove_circle_outline, color: Colors.red),
                title: Text("Remove Member", style: TextStyle(color: Colors.red)),
                onTap: () async {
                  Navigator.pop(context);
                  final confirm = await showDialog<bool>(
                    context: context,
                    builder: (context) => AlertDialog(
                      title: const Text('Confirm Remove'),
                      content: Text('Are you sure you want to remove ${member['name']} from the group?'),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.of(context).pop(false),
                          child: const Text('Cancel'),
                        ),
                        TextButton(
                          onPressed: () => Navigator.of(context).pop(true),
                          child: const Text('Remove', style: TextStyle(color: Colors.red)),
                        ),
                      ],
                    ),
                  );
                  if (confirm == true) {
                    final response = await UserAPI().delete_group_member(
                      context,
                      widget.groupId,
                      member['user_id'].toString(),
                    );
                    if (response != null &&
                        (response['success'] == true || response['status'] == true)) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('${member['name']} removed successfully')),
                      );
                      setState(() {
                        _groupFuture = FirebaseFirestore.instance
                            .collection('groups')
                            .doc(widget.firebaseGroupId)
                            .get();
                        // Reset pagination after member removal
                        _allMembersFromFirebase.clear();
                        _displayedMembers.clear();
                        _filteredMembers.clear();
                        _currentPage = 0;
                        _hasMoreMembers = true;
                      });
                    } else {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(response?['message'] ?? 'Failed to remove member')),
                      );
                    }
                  }
                },
              ),
            
            SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  PopupMenuItem _menuItem(IconData icon, String label, {Color color = Colors.black}) {
    return PopupMenuItem(
      child: Row(
        children: [
          Icon(icon, color: color),
          SizedBox(width: 12),
          Text(label, style: TextStyle(color: color)),
        ],
      ),
    );
  }

  Widget _buildLoadingIndicator() {
    return Container(
      padding: EdgeInsets.all(16),
      alignment: Alignment.center,
      child: CircularProgressIndicator(
        strokeWidth: 2,
        valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF700FE7)),
      ),
    );
  }

  Widget _buildLoadMoreButton() {
    if (!_hasMoreMembers || _search.isNotEmpty) return SizedBox.shrink();
    
    return Container(
      padding: EdgeInsets.all(16),
      child: ElevatedButton(
        onPressed: _isLoadingMore ? null : _loadMoreMembers,
        style: ElevatedButton.styleFrom(
          backgroundColor: Color(0xFF700FE7),
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
        ),
        child: _isLoadingMore
            ? SizedBox(
                height: 20,
                width: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                ),
              )
            : Text('Load More Members'),
      ),
    );
  }

  Widget _buildGroupLoadingWidget() {
    return Container(
      height: 200,
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(
              strokeWidth: 3,
              valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF700FE7)),
            ),
            SizedBox(height: 16),
            Text(
              'Loading group information...',
              style: TextStyle(
                fontSize: 16,
                color: Colors.grey[600],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMembersLoadingWidget() {
    return Container(
      height: 150,
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(
              strokeWidth: 2,
              valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF700FE7)),
            ),
            SizedBox(height: 12),
            Text(
              'Loading members...',
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey[600],
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final Color purple = const Color(0xFF700FE7);
    final Color bg = const Color(0xFFF7F7F7);
    
    return FutureBuilder<DocumentSnapshot>(
      future: _groupFuture,
      builder: (context, snapshot) {
        // Show loading state
        if (snapshot.connectionState == ConnectionState.waiting || _isLoadingGroupData) {
          return Scaffold(
            backgroundColor: const Color(0xFFF7F7F7),
            appBar: AppBar(
              automaticallyImplyLeading: false,
              forceMaterialTransparency: false,
              scrolledUnderElevation: 0.0,
              title: Text('Loading...'),
              backgroundColor: Colors.white,
              elevation: 0,
              leading: IconButton(
                icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.black),
                onPressed: () => Navigator.pop(context),
              ),
            ),
            body: _buildGroupLoadingWidget(),
          );
        }

        // Show error state
        if (snapshot.hasError) {
          return Scaffold(
            backgroundColor: const Color(0xFFF7F7F7),
            appBar: AppBar(
              automaticallyImplyLeading: false,
              forceMaterialTransparency: false,
              scrolledUnderElevation: 0.0,
              title: Text('Error'),
              backgroundColor: Colors.white,
              elevation: 0,
              leading: IconButton(
                icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.black),
                onPressed: () => Navigator.pop(context),
              ),
            ),
            body: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.error_outline, size: 64, color: Colors.red[300]),
                  SizedBox(height: 16),
                  Text(
                    'Failed to load group information',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: Colors.grey[700],
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Please check your connection and try again',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey[600],
                    ),
                  ),
                  SizedBox(height: 24),
                  ElevatedButton(
                    onPressed: _loadGroupData,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Color(0xFF700FE7),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                    ),
                    child: Text('Retry'),
                  ),
                ],
              ),
            ),
          );
        }

        String groupName = '';
        String groupImage = '';
        String description = '';
        String id = '';
        String userId = '';
        int memberCount = 0;
        List members = [];
        List members_list = [];

        if (snapshot.hasData && snapshot.data!.data() != null) {
          final data = snapshot.data!.data() as Map<String, dynamic>;
          groupName = data['name'] ?? '';
          groupImage = data['image'] ?? '';
          description = data['description'] ?? '';
          userId = data['user_id'] ?? '';
          id = data['id'] ?? '';
          members_list = data['members_list'] ?? [];

          // Parse members list safely
          try {
            final memberListRaw = data['members_list'];
            if (memberListRaw is List) {
              members = List<Map<String, dynamic>>.from(memberListRaw);
            } else if (memberListRaw is String) {
              members = List<Map<String, dynamic>>.from(jsonDecode(memberListRaw));
            }
            memberCount = members.length;
            
            // Initialize pagination only once
            if (members.isNotEmpty && _allMembersFromFirebase.isEmpty) {
              print('Firebase members loaded: ${members.length} members');
              _loadInitialMembers(members);
            }
          } catch (e) {
            print('Failed to parse members_list: $e');
          }
        }

        // Check if current user is admin in the group
        final bool isCurrentUserAdmin = members.any(
          (m) =>
              m['user_id'].toString() == _userIdFromPrefs &&
              m['is_admin'] == true,
        );

        return Scaffold(
          backgroundColor: bg,
          appBar: AppBar(
            automaticallyImplyLeading: false,
            forceMaterialTransparency: false,
            scrolledUnderElevation: 0.0,
            title: Text(groupName),
            backgroundColor: Colors.white,
            elevation: 0,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.black),
              onPressed: () => Navigator.pop(context),
            ),
          ),
          body: Stack(
            children: [
              // Main scrollable content
              Column(
                children: [
                  Expanded(
                    child: SingleChildScrollView(
                      controller: _scrollController,
                      child: Column(
                        children: [
                          SizedBox(height: 1.0.h),
                          
                          // Group Info Header
                          Container(
                            decoration: BoxDecoration(
                              color: Colors.white,
                              boxShadow: [tboxshadow],
                            ),
                            padding: const EdgeInsets.all(16),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                CircleAvatar(
                                  radius: 50,
                                  backgroundColor: purple.withOpacity(0.15),
                                  child: groupImage.isNotEmpty
                                      ? ClipOval(
                                          child: CachedNetworkImage(
                                            imageUrl: groupImage,
                                            width: 100,
                                            height: 100,
                                            fit: BoxFit.cover,
                                            placeholder: (context, url) => Container(
                                              width: 100,
                                              height: 100,
                                              color: purple.withOpacity(0.1),
                                              child: Icon(Icons.groups, color: purple, size: 30),
                                            ),
                                            errorWidget: (context, url, error) => Container(
                                              width: 100,
                                              height: 100,
                                              color: purple.withOpacity(0.1),
                                              child: Icon(Icons.groups, color: purple, size: 30),
                                            ),
                                          ),
                                        )
                                      : Icon(Icons.groups, color: purple, size: 30),
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        groupName,
                                        style: const TextStyle(
                                          fontSize: 17,
                                          fontWeight: FontWeight.bold,
                                          color: Colors.black87,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        '${_allMembersFromFirebase.length} members',
                                        style: TextStyle(color: purple, fontSize: 13),
                                      ),
                                      const SizedBox(height: 6),
                                      Text(
                                        description,
                                        style: const TextStyle(
                                          fontSize: 14,
                                          color: Colors.black87,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          
                          SizedBox(height: 1.0.h),
                          
                          // Search Bar
                          Container(
                            decoration: BoxDecoration(
                              color: Colors.white,
                              boxShadow: [tboxshadow],
                            ),
                            padding: EdgeInsets.symmetric(vertical: 20, horizontal: 0),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                                    child: Container(
                                      height: 42,
                                      padding: const EdgeInsets.symmetric(horizontal: 10),
                                      decoration: BoxDecoration(
                                        color: Colors.grey[200],
                                        borderRadius: BorderRadius.circular(25),
                                      ),
                                      child: Row(
                                        children: [
                                          const Icon(Icons.search, color: Colors.grey),
                                          const SizedBox(width: 8),
                                          Expanded(
                                            child: TextField(
                                              decoration: const InputDecoration(
                                                hintText: 'Search members',
                                                border: InputBorder.none,
                                              ),
                                              onChanged: _handleSearch,
                                              style: const TextStyle(fontSize: 15),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          
                          SizedBox(height: 1.h),
                          
                          // Member List
                          Container(
                            decoration: BoxDecoration(
                              color: Colors.white,
                              boxShadow: [tboxshadow],
                            ),
                            child: Column(
                              children: [
                                // Pull to refresh indicator
                                if (selectedFilterIndex == 0)
                                  RefreshIndicator(
                                    onRefresh: () async {
                                      setState(() {
                                        _groupFuture = FirebaseFirestore.instance
                                            .collection('groups')
                                            .doc(widget.firebaseGroupId)
                                            .get();
                                        
                                        // Reset pagination
                                        _allMembersFromFirebase.clear();
                                        _displayedMembers.clear();
                                        _filteredMembers.clear();
                                        _currentPage = 0;
                                        _hasMoreMembers = true;
                                      });
                                      await Future.delayed(Duration(milliseconds: 500));
                                    },
                                    child: Container(
                                      height: 0,
                                      child: ListView(),
                                    ),
                                  ),

                                // Show filter tabs only if user is admin
                                if (isCurrentUserAdmin)
                                  Padding(
                                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                                    child: Row(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        ChoiceChip(
                                          label: const Text("Members"),
                                          selected: selectedFilterIndex == 0,
                                          onSelected: (_) {
                                            setState(() => selectedFilterIndex = 0);
                                          },
                                          selectedColor: purple,
                                          labelStyle: TextStyle(
                                            color: selectedFilterIndex == 0 ? Colors.white : Colors.black,
                                          ),
                                          backgroundColor: Colors.grey[200],
                                        ),
                                        const SizedBox(width: 10),
                                        ChoiceChip(
                                          label: const Text("Requests"),
                                          selected: selectedFilterIndex == 1,
                                          onSelected: (_) {
                                            setState(() => selectedFilterIndex = 1);
                                          },
                                          selectedColor: purple,
                                          labelStyle: TextStyle(
                                            color: selectedFilterIndex == 1 ? Colors.white : Colors.black,
                                          ),
                                          backgroundColor: Colors.grey[200],
                                        ),
                                      ],
                                    ),
                                  ),

                                // Conditionally show Members or Requests tab
                                if (!isCurrentUserAdmin || selectedFilterIndex == 0)
                                  Column(
                                    children: [
                                      // Show loading state for initial members load
                                      if (_allMembersFromFirebase.isEmpty && !_isLoadingGroupData)
                                        _buildMembersLoadingWidget()
                                      else
                                        // Members list
                                        ListView.separated(
                                          shrinkWrap: true,
                                          physics: const NeverScrollableScrollPhysics(),
                                          padding: const EdgeInsets.symmetric(horizontal: 8),
                                          itemCount: _filteredMembers.length,
                                          separatorBuilder: (_, __) =>
                                              const Divider(height: 1, thickness: 0.3),
                                          itemBuilder: (_, index) {
                                            // Show no results message for search
                                            if (_filteredMembers.isEmpty && _search.isNotEmpty) {
                                              return Padding(
                                                padding: const EdgeInsets.all(32.0),
                                                child: Center(
                                                  child: Column(
                                                    children: [
                                                      Icon(Icons.search_off, size: 48, color: Colors.grey[400]),
                                                      SizedBox(height: 16),
                                                      Text(
                                                        'No members found for "$_search"',
                                                        style: TextStyle(
                                                          fontSize: 16,
                                                          color: Colors.grey[600],
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                              );
                                            }

                                            // Show no members message when group is empty
                                            if (_filteredMembers.isEmpty && _search.isEmpty && _allMembersFromFirebase.isEmpty) {
                                              return Padding(
                                                padding: const EdgeInsets.all(32.0),
                                                child: Center(
                                                  child: Column(
                                                    children: [
                                                      Icon(Icons.group_outlined, size: 48, color: Colors.grey[400]),
                                                      SizedBox(height: 16),
                                                      Text(
                                                        'No members in this group yet',
                                                        style: TextStyle(
                                                          fontSize: 16,
                                                          color: Colors.grey[600],
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                              );
                                            }

                                            final member = _filteredMembers[index];
                                            bool isMemberAdmin = member['is_admin'] == true;
                                            
                                            return GestureDetector(
                                              onLongPress: () => _showMemberOptions(context, member, isCurrentUserAdmin),
                                              child: ListTile(
                                              leading: InkWell(
                                                onTap: () {
                                                  Estu.navigateTo(
                                                    context,
                                                    OtherProfileScreen(userId: member['user_id']),
                                                  );
                                                },
                                                child: CircleAvatar(
                                                  radius: 22,
                                                  backgroundColor: purple.withOpacity(0.1),
                                                  child: member['profile_avatar'] != null
                                                      ? ClipOval(
                                                          child: CachedNetworkImage(
                                                            imageUrl: member['profile_avatar'],
                                                            width: 44,
                                                            height: 44,
                                                            fit: BoxFit.cover,
                                                            placeholder: (context, url) => Container(
                                                              width: 44,
                                                              height: 44,
                                                              color: purple.withOpacity(0.1),
                                                              child: Icon(Icons.person_outline, color: purple, size: 20),
                                                            ),
                                                            errorWidget: (context, url, error) => Container(
                                                              width: 44,
                                                              height: 44,
                                                              color: purple.withOpacity(0.1),
                                                              child: Icon(Icons.person_outline, color: purple, size: 20),
                                                            ),
                                                          ),
                                                        )
                                                      : Icon(Icons.person_outline, color: purple, size: 20),
                                                ),
                                              ),
                                              title: Row(
                                                children: [
                                                  Expanded(
                                                    child: InkWell(
                                                      onTap: () {
                                                        Estu.navigateTo(
                                                          context,
                                                          OtherProfileScreen(userId: member['user_id']),
                                                        );
                                                      },
                                                      child: Text(
                                                        member['name'] ?? "",
                                                        style: const TextStyle(
                                                          fontSize: 15.5,
                                                          fontWeight: FontWeight.w600,
                                                        ),
                                                      ),
                                                    ),
                                                  ),
                                                  if (isMemberAdmin)
                                                    Container(
                                                      margin: const EdgeInsets.only(left: 8),
                                                      padding: const EdgeInsets.symmetric(
                                                          horizontal: 6, vertical: 2),
                                                      decoration: BoxDecoration(
                                                        color: purple.withOpacity(0.2),
                                                        borderRadius: BorderRadius.circular(10),
                                                      ),
                                                      child: Text(
                                                        "Admin",
                                                        style: TextStyle(
                                                          color: purple,
                                                          fontWeight: FontWeight.bold,
                                                          fontSize: 10,
                                                        ),
                                                      ),
                                                    ),
                                                ],
                                              ),
                                              
                                             
                                           
                                            ),
                                          );
                                    
                                    
                                    
                                      },
                                        ),
                                        
                                    // Load more button or loading indicator
                                    if (_isLoadingMore && _search.isEmpty)
                                      _buildLoadingIndicator()
                                    else if (_search.isEmpty)
                                      _buildLoadMoreButton(),
                                  ],
                                )
                              else
                                // Requests tab content
                                if (_isLoadingRequests)
                                  const Center(child: CircularProgressIndicator())
                                else if (_groupRequests.isEmpty)
                                  Padding(
                                    padding: const EdgeInsets.symmetric(vertical: 50),
                                    child: Column(
                                      children: [
                                        Icon(Icons.inbox_outlined, size: 80, color: Colors.grey[400]),
                                        const SizedBox(height: 16),
                                        Text("No pending requests",
                                            style: TextStyle(
                                              fontSize: 18,
                                              fontWeight: FontWeight.w500,
                                              color: Colors.grey[600],
                                            )),
                                        const SizedBox(height: 8),
                                        Text("Join requests will appear here",
                                            style: TextStyle(
                                              fontSize: 14,
                                              color: Colors.grey[500],
                                            )),
                                      ],
                                    ),
                                  )
                                else
                                  ListView.separated(
                                    shrinkWrap: true,
                                    physics: const NeverScrollableScrollPhysics(),
                                    itemCount: _groupRequests.length,
                                    separatorBuilder: (_, __) => const Divider(height: 1, thickness: 0.3),
                                    itemBuilder: (_, index) {
                                      final request = _groupRequests[index];
                                      final user = request['user'];
                                      return ListTile(
                                        leading: CircleAvatar(
                                          radius: 22,
                                          backgroundColor: purple.withOpacity(0.1),
                                          child: user['profile_avatar'] != null
                                              ? ClipOval(
                                                  child: CachedNetworkImage(
                                                    imageUrl: user['profile_avatar'],
                                                    width: 44,
                                                    height: 44,
                                                    fit: BoxFit.cover,
                                                    placeholder: (context, url) => Container(
                                                      width: 44,
                                                      height: 44,
                                                      color: purple.withOpacity(0.1),
                                                      child: Icon(Icons.person_outline, color: purple, size: 20),
                                                    ),
                                                    errorWidget: (context, url, error) => Container(
                                                      width: 44,
                                                      height: 44,
                                                      color: purple.withOpacity(0.1),
                                                      child: Icon(Icons.person_outline, color: purple, size: 20),
                                                    ),
                                                  ),
                                                )
                                              : Icon(Icons.person_outline, color: purple, size: 20),
                                        ),
                                        title: Text(user['name'] ?? "", style: const TextStyle(fontWeight: FontWeight.w600)),
                                        subtitle: Text(user['email'] ?? ""),
                                        trailing: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            IconButton(
                                              icon: const Icon(Icons.check_circle_outline, color: Colors.green),
                                              onPressed: () {
                                                // Accept logic here
                                              },
                                            ),
                                            IconButton(
                                              icon: const Icon(Icons.cancel_outlined, color: Colors.red),
                                              onPressed: () {
                                                // Reject logic here
                                              },
                                            ),
                                          ],
                                        ),
                                      );
                                    },
                                  ),
                              ],
                            ),
                          ),
                          
                          // Add bottom padding to ensure content doesn't get hidden behind admin actions
                          if (isCurrentUserAdmin)
                            SizedBox(height: 200), // Adjust this height based on your admin actions section height
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              
              // Admin actions section - now truly sticks to bottom
              if (isCurrentUserAdmin)
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.1),
                          blurRadius: 10,
                          offset: Offset(0, -2),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        Padding(
                          padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
                          child: ElevatedButton.icon(
                            icon: const Icon(Icons.group_add),
                            label: const Text("Add Members"),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: purple,
                              foregroundColor: Colors.white,
                              minimumSize: const Size(double.infinity, 40),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(22),
                              ),
                            ),
                            onPressed: () async {
                           Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) =>
                                      SelectMembersScreen( ),
                                ),
                              );
                              
                            },
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          child: Column(
                            children: [
                              const Divider(),
                              ListTile(
                                dense: true,
                                leading: const Icon(Icons.logout, color: Colors.red),
                                title: const Text("Leave Group",
                                    style: TextStyle(color: Colors.red)),
                                onTap: () {

                                  // implement onLeave
                                },
                              ),
                              if (isCurrentUserAdmin)
                                ListTile(
                                  dense: true,
                                  leading: const Icon(Icons.delete, color: Colors.red),
                                  title: const Text(
                                    "Delete Group",
                                    style: TextStyle(color: Colors.red),
                                  ),
                                  onTap: () async {
                                    final confirm = await showDialog<bool>(
                                      context: context,
                                      builder: (context) => AlertDialog(
                                        title: const Text('Confirm Delete'),
                                        content: const Text(
                                            'Are you sure you want to delete this group? This action cannot be undone.'),
                                        actions: [
                                          TextButton(
                                            onPressed: () =>
                                                Navigator.of(context).pop(false),
                                            child: const Text('Cancel'),
                                          ),
                                          TextButton(
                                            onPressed: () =>
                                                Navigator.of(context).pop(true),
                                            child: Text('Delete',
                                                style: TextStyle(color: Colors.red)),
                                          ),
                                        ],
                                      ),
                                    );
                                    if (confirm == true) {
                                      final response = await UserAPI(). DeleteChatGroup(
                                        context,
                                        widget.firebaseGroupId,
                                        
                                      );
                                      if (response != null &&
                                          (response['success'] == true ||
                                              response['status'] == true)) {
                                        ScaffoldMessenger.of(context).showSnackBar(
                                          const SnackBar(
                                              content: Text('Group deleted successfully')),
                                        );
                                        Navigator.of(context).pop();
                                      } else {
                                        ScaffoldMessenger.of(context).showSnackBar(
                                          SnackBar(
                                            content: Text(
                                                response?['message'] ??
                                                    'Failed to delete group'),
                                          ),
                                        );
                                      }
                                    }
                                  },
                                ),
                          
                          
                          
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
        
      },
    );
  }
}
