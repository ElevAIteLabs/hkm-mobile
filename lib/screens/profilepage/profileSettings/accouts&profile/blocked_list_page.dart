import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hkmcommunity.app/api_service/user_api_service.dart';
import 'package:sizer/sizer.dart';
import 'package:easy_localization/easy_localization.dart'; // ✅ Added

import '../../../../constants/constants.dart';
import '../../../../constants/imageConstant.dart';
import '../../../responsive.dart';

// Model class for blocked user
class BlockedUser {
  final int id;
  final String name;
  final String profileAvatar;
  final String email;

  BlockedUser({
    required this.id,
    required this.name,
    required this.profileAvatar,
    required this.email,
  });

  factory BlockedUser.fromJson(Map<String, dynamic> json) {
    return BlockedUser(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      profileAvatar: json['profile_avatar'] ?? '',
      email: json['email'] ?? '',
    );
  }
}

class BlockedUsersPage extends StatefulWidget {
  const BlockedUsersPage({super.key});

  @override
  _BlockedUsersPageState createState() => _BlockedUsersPageState();
}

class _BlockedUsersPageState extends State<BlockedUsersPage> {
  List<BlockedUser> blockedUsers = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    loadBlockedUsers();
  }

  Future<void> loadBlockedUsers() async {
    setState(() {
      isLoading = true;
    });

    try {
      final response = await UserAPI().BockedUsersListGetApi(context);

      if (response != null && response['status'] == true) {
        final List<dynamic> data = response['data'] ?? [];
        setState(() {
          blockedUsers =
              data.map((item) => BlockedUser.fromJson(item)).toList();
          isLoading = false;
        });
      } else {
        setState(() {
          blockedUsers = [];
          isLoading = false;
        });
      }
    } catch (e) {
      print('Error loading blocked users: $e');
      setState(() {
        isLoading = false;
      });
    }
  }

  Future<void> unblockUser(int userId, int index) async {
    try {
      final response = await UserAPI().UnblockUserApi(context, userId);

      if (response != null && response['status'] == true) {
        await loadBlockedUsers();

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('User_Unblocked_Success'.tr()), // ✅ localized
            backgroundColor: Colors.green,
            duration: const Duration(seconds: 2),
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(response?['message'] ?? 'Failed_to_Unblock'.tr()),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 3),
          ),
        );
      }
    } catch (e) {
      print('Error unblocking user: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Something_Went_Wrong'.tr()), // ✅ localized
          backgroundColor: Colors.red,
          duration: const Duration(seconds: 3),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: appScaffoldBg,
        scrolledUnderElevation: 0,
        leading: Padding(
          padding: const EdgeInsets.all(8.0),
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
          'Blocked_Users'.tr(), // ✅ localized
          style: GoogleFonts.signika(
            fontSize: isTab(context) ? 12.sp : 14.sp,
            fontWeight: FontWeight.w600,
            color: BlackColour,
          ),
        ),
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : blockedUsers.isEmpty
          ? Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.block,
              size: 64,
              color: Colors.grey[400],
            ),
            const SizedBox(height: 16),
            Text(
              'No_Blocked_Users'.tr(), // ✅ localized
              style: TextStyle(
                fontSize: 18,
                color: Colors.grey[600],
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      )
          : ListView.builder(
        padding: const EdgeInsets.symmetric(vertical: 8),
        itemCount: blockedUsers.length,
        itemBuilder: (context, index) {
          final user = blockedUsers[index];
          return Container(
            margin:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: [
                // Profile Avatar
                Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    image: user.profileAvatar.isNotEmpty
                        ? DecorationImage(
                      image: NetworkImage(user.profileAvatar),
                      fit: BoxFit.cover,
                    )
                        : null,
                    color: user.profileAvatar.isEmpty
                        ? Colors.grey[300]
                        : null,
                  ),
                  child: user.profileAvatar.isEmpty
                      ? Icon(Icons.person, color: Colors.grey[600])
                      : null,
                ),
                const SizedBox(width: 12),

                // Name
                Expanded(
                  child: Text(
                    user.name,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Colors.black,
                    ),
                  ),
                ),

                // Unblock Button
                TextButton(
                  onPressed: () => unblockUser(user.id, index),
                  child: Text(
                    'Unblock'.tr(), // ✅ localized
                    style: const TextStyle(
                      color: Colors.red,
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
