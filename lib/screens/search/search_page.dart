import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hkmcommunity.app/screens/responsive.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:hkmcommunity.app/screens/profilepage/other_user/other_profile.dart';
import '../../globla_function/globalFunctions.dart';
import '../../api_service/user_api_service.dart';
import '../feedpage/feed_page.dart';
import '../feed_details_screen/feed_details_page.dart' hide Feed;


class SearchPage extends StatefulWidget {
  const SearchPage({Key? key}) : super(key: key);

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  List<dynamic> _allUsersFromFirebase = [];
  List<dynamic> _filteredUsers = [];
  List<dynamic> _displayedUsers = [];
  
  // Post search state
  List<Feed> _allFeeds = [];
  List<Feed> _filteredFeeds = [];
  List<Feed> _displayedFeeds = [];

  String _search = '';
  bool _isLoading = false;
  bool _hasMoreData = true;
  int _currentPage = 0;
  final int _pageSize = 10;
  
  // Search mode: 0 for Users, 1 for Posts
  int _searchMode = 0;

  @override
  void initState() {
    super.initState();
    _loadInitialData();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _loadInitialData() async {
    await Future.wait([
      _loadInitialUsers(),
      _loadInitialPosts(),
    ]);
  }

  Future<void> _loadInitialPosts() async {
    try {
      final resp = await UserAPI().FeedApiDetails(
        context,
        offset: 0,
        limit: 1000, // Load a larger set for searching initially
        type: 0, // All feeds
      );

      if (resp != null && resp['success'] == true) {
        final feedData = resp['feeds'] as List<dynamic>? ?? [];
        _allFeeds = feedData.map((j) => Feed.fromJson(j)).toList();
      }
    } catch (e) {
      print('Error loading posts for search: $e');
    }
  }

  Future<void> _loadInitialUsers() async {
    setState(() {
      _isLoading = true;
    });

    try {
      // Fetch all users from Firebase groups
      QuerySnapshot groupsSnapshot = await FirebaseFirestore.instance
          .collection('groups')
          .get();

      Set<Map<String, dynamic>> uniqueUsers = {};

      for (var groupDoc in groupsSnapshot.docs) {
        final data = groupDoc.data() as Map<String, dynamic>;
        List membersList = data['members_list'] ?? [];

        for (var member in membersList) {
          if (member is Map<String, dynamic>) {
            // Create a unique key based on user_id to avoid duplicates
            uniqueUsers.add({
              'user_id': member['user_id'],
              'name': member['name'] ?? 'Unknown User',
              'profile_avatar': member['profile_avatar'],
              'email': member['email'] ?? '',
              'phone': member['phone'] ?? '',
              'is_admin': member['is_admin'] ?? false,
            });
          }
        }
      }

      _allUsersFromFirebase = uniqueUsers.toList();
      _filteredUsers = List.from(_allUsersFromFirebase);
      _loadNextPage();

    } catch (e) {
      print('Error loading users: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error loading users: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }

    setState(() {
      _isLoading = false;
    });
  }

  void _loadNextPage() {
    if (!_hasMoreData || _isLoading) return;

    setState(() {
      _isLoading = true;
    });

    int startIndex = _currentPage * _pageSize;
    int endIndex = startIndex + _pageSize;

    if (_searchMode == 0) {
      // User pagination
      if (startIndex >= _filteredUsers.length) {
        setState(() {
          _hasMoreData = false;
          _isLoading = false;
        });
        return;
      }

      List<dynamic> nextPageUsers = _filteredUsers.sublist(
        startIndex,
        endIndex > _filteredUsers.length ? _filteredUsers.length : endIndex,
      );

      setState(() {
        _displayedUsers.addAll(nextPageUsers);
        _currentPage++;
        _hasMoreData = endIndex < _filteredUsers.length;
        _isLoading = false;
      });
    } else {
      // Post pagination
      if (startIndex >= _filteredFeeds.length) {
        setState(() {
          _hasMoreData = false;
          _isLoading = false;
        });
        return;
      }

      List<Feed> nextPageFeeds = _filteredFeeds.sublist(
        startIndex,
        endIndex > _filteredFeeds.length ? _filteredFeeds.length : endIndex,
      );

      setState(() {
        _displayedFeeds.addAll(nextPageFeeds);
        _currentPage++;
        _hasMoreData = endIndex < _filteredFeeds.length;
        _isLoading = false;
      });
    }
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      _loadNextPage();
    }
  }

  void _handleSearch(String searchTerm) {
    setState(() {
      _search = searchTerm;
      _currentPage = 0;
      _displayedUsers.clear();
      _displayedFeeds.clear();
      _hasMoreData = true;

      if (searchTerm.isEmpty) {
        _filteredUsers = []; // Clear results when search is empty
        _filteredFeeds = [];
        _hasMoreData = false;
      } else {
        final searchLower = searchTerm.toLowerCase();
        
        if (_searchMode == 0) {
          // User search
          _filteredUsers = _allUsersFromFirebase.where((user) {
            final name = (user['name'] ?? "").toString().toLowerCase();
            final email = (user['email'] ?? "").toString().toLowerCase();
            return name.contains(searchLower) || email.contains(searchLower);
          }).toList();
        } else {
          // Post search
          _filteredFeeds = _allFeeds.where((feed) {
            final title = feed.title.toLowerCase();
            final userName = feed.user.name.toLowerCase();
            return title.contains(searchLower) || userName.contains(searchLower);
          }).toList();
        }
        
        _loadNextPage(); // Only load if we have a search term
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF9FAFF),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF9FAFF),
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
        title: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            boxShadow: [
              BoxShadow(
                color: Colors.black12,
                blurRadius: 6,
                offset: Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: Image.asset(
                  'assets/icons/search.png',
                  width: 24,
                  height: 24,
                  color: Colors.grey.shade600,
                ),
              ),
              Expanded(
                child: TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    hintText: "Search here...".tr(),
                    border: InputBorder.none,
                    hintStyle: GoogleFonts.mavenPro(
                      color: const Color(0xFF5B6F84),
                      fontSize: isTab(context) ? 12 : 14,
                      fontWeight: FontWeight.w400,
                    ),
                    suffixIcon: _searchController.text.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.close, color: Colors.grey, size: 20),
                            onPressed: () {
                              _searchController.clear();
                              _handleSearch('');
                            },
                          )
                        : null,
                  ),
                  onChanged: _handleSearch,
                ),
              ),
            ],
          ),
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(60),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            child: Row(
              children: [
                _buildSearchTypeButton("Users", 0),
                const SizedBox(width: 12),
                _buildSearchTypeButton("Posts", 1),
              ],
            ),
          ),
        ),
      ),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 20),
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(24),
                    topRight: Radius.circular(24),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black12,
                      blurRadius: 10,
                      offset: const Offset(0, -2),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (_search.isNotEmpty) ...[
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20.0),
                        child: Row(
                          children: [
                            Text(
                              "Search Results".tr(),
                              style: GoogleFonts.mavenPro(
                                fontSize: isTab(context) ? 14 : 16,
                                fontWeight: FontWeight.w500,
                                color: const Color(0xFFA753A9),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                              decoration: BoxDecoration(
                                color: const Color(0xFFA753A9).withOpacity(0.1),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Text(
                                "${_searchMode == 0 ? _filteredUsers.length : _filteredFeeds.length}",
                                style: GoogleFonts.mavenPro(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: const Color(0xFFA753A9),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 10),
                    ],
                    Expanded(
                      child: _isLoading && (_searchMode == 0 ? _displayedUsers.isEmpty : _displayedFeeds.isEmpty)
                          ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            CircularProgressIndicator(
                              valueColor: AlwaysStoppedAnimation<Color>(
                                const Color(0xFFA753A9),
                              ),
                            ),
                            const SizedBox(height: 16),
                            Text(
                              "Searching...".tr(),
                              style: GoogleFonts.mavenPro(
                                fontSize: 16,
                                color: Colors.grey.shade600,
                              ),
                            ),
                          ],
                        ),
                      )
                          : (_searchMode == 0 ? _displayedUsers.isEmpty : _displayedFeeds.isEmpty)
                          ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              _search.isEmpty ? Icons.search : Icons.search_off,
                              size: 64,
                              color: Colors.grey.shade400,
                            ),
                            const SizedBox(height: 16),
                            Text(
                              _search.isEmpty
                                  ? "Start typing to search ${_searchMode == 0 ? 'users' : 'posts'}".tr()
                                  : "No ${_searchMode == 0 ? 'users' : 'posts'} found for \"$_search\"".tr(),
                              style: GoogleFonts.mavenPro(
                                fontSize: 16,
                                color: Colors.grey.shade600,
                              ),
                              textAlign: TextAlign.center,
                            ),
                            if (_search.isNotEmpty)...[
                              const SizedBox(height: 8),
                              Text(
                                "Try searching with different keywords".tr(),
                                style: GoogleFonts.mavenPro(
                                  fontSize: 14,
                                  color: Colors.grey.shade500,
                                ),
                                textAlign: TextAlign.center,
                              ),
                            ],
                          ],
                        ),
                      )
                          : RefreshIndicator(
                        onRefresh: _loadInitialData,
                        child: ListView.builder(
                          controller: _scrollController,
                          itemCount: (_searchMode == 0 ? _displayedUsers.length : _displayedFeeds.length) + (_hasMoreData ? 1 : 0),
                          itemBuilder: (context, index) {
                            if (index == (_searchMode == 0 ? _displayedUsers.length : _displayedFeeds.length)) {
                              return _isLoading
                                  ? Padding(
                                padding: const EdgeInsets.all(16.0),
                                child: Center(
                                  child: CircularProgressIndicator(
                                    valueColor: AlwaysStoppedAnimation<Color>(
                                      const Color(0xFFA753A9),
                                    ),
                                  ),
                                ),
                              )
                                  : const SizedBox.shrink();
                            }

                            if (_searchMode == 0) {
                              final user = _displayedUsers[index];
                              return _buildUserItem(user);
                            } else {
                              final feed = _displayedFeeds[index];
                              return _buildPostItem(feed);
                            }
                          },
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSearchTypeButton(String label, int mode) {
    final isSelected = _searchMode == mode;
    return GestureDetector(
      onTap: () {
        setState(() {
          _searchMode = mode;
          _handleSearch(_searchController.text);
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFFA753A9) : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? const Color(0xFFA753A9) : Colors.grey.shade300,
          ),
          boxShadow: isSelected ? [
            BoxShadow(
              color: const Color(0xFFA753A9).withOpacity(0.3),
              blurRadius: 8,
              offset: const Offset(0, 4),
            )
          ] : [],
        ),
        child: Text(
          label.tr(),
          style: GoogleFonts.mavenPro(
            color: isSelected ? Colors.white : Colors.grey.shade600,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
            fontSize: 14,
          ),
        ),
      ),
    );
  }

  Widget _buildUserItem(dynamic user) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: CircleAvatar(
          radius: 28,
          backgroundColor: const Color(0xFFA753A9).withOpacity(0.1),
          child: user['profile_avatar'] != null && user['profile_avatar'].toString().isNotEmpty
              ? ClipOval(
            child: CachedNetworkImage(
              imageUrl: user['profile_avatar'],
              width: 56,
              height: 56,
              fit: BoxFit.cover,
              placeholder: (context, url) => const Icon(Icons.person_outline, color: Color(0xFFA753A9), size: 28),
              errorWidget: (context, url, error) => Text(
                user['name']?.isNotEmpty == true ? user['name'][0].toUpperCase() : 'U',
                style: GoogleFonts.mavenPro(color: const Color(0xFFA753A9), fontWeight: FontWeight.bold, fontSize: 20),
              ),
            ),
          )
              : Text(
            user['name']?.isNotEmpty == true ? user['name'][0].toUpperCase() : 'U',
            style: GoogleFonts.mavenPro(color: const Color(0xFFA753A9), fontWeight: FontWeight.bold, fontSize: 20),
          ),
        ),
        title: Text(
          user['name'] ?? 'Unknown User',
          style: GoogleFonts.mavenPro(fontSize: 16, fontWeight: FontWeight.w600, color: const Color(0xFF2C3E50)),
        ),
        subtitle: Text(
          user['email'] ?? user['phone'] ?? '',
          style: GoogleFonts.mavenPro(fontSize: 13, color: const Color(0xFF5B6F84)),
        ),
        trailing: const Icon(Icons.chevron_right, color: Color(0xFFA753A9)),
        onTap: () {
          Estu.navigateTo(
            context,
            OtherProfileScreen(userId: user['user_id']),
          );
        },
      ),
    );
  }

  Widget _buildPostItem(Feed feed) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.all(12),
        leading: ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: feed.files.isNotEmpty
              ? CachedNetworkImage(
            imageUrl: feed.files.first.fileUri,
            width: 60,
            height: 60,
            fit: BoxFit.cover,
            errorWidget: (context, url, error) => Container(
              width: 60,
              height: 60,
              color: Colors.grey.shade200,
              child: Icon(feed.fileType == 0 ? Icons.image : Icons.videocam, color: Colors.grey),
            ),
          )
              : Container(
            width: 60,
            height: 60,
            color: Colors.grey.shade200,
            child: const Icon(Icons.text_snippet, color: Colors.grey),
          ),
        ),
        title: Text(
          feed.title,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: GoogleFonts.mavenPro(fontSize: 15, fontWeight: FontWeight.w600, color: const Color(0xFF2C3E50)),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 4.0),
          child: Row(
            children: [
              const Icon(Icons.person, size: 14, color: Color(0xFFA753A9)),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  feed.user.name,
                  style: GoogleFonts.mavenPro(fontSize: 12, color: const Color(0xFF5B6F84), fontWeight: FontWeight.w500),
                ),
              ),
            ],
          ),
        ),
        onTap: () {
          Estu.navigateTo(context, FeedDetailsScreen(feedId: feed.id));
        },
      ),
    );
  }
}