import 'dart:io';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:sizer/sizer.dart';
import 'package:easy_localization/easy_localization.dart'; // ✅ Added for localization

import '../../../../api_service/user_api_service.dart';
import '../../../../constants/constants.dart';
import '../../../../constants/imageConstant.dart';
import '../../../responsive.dart';

ValueNotifier<String?> profileAvatarNotifier = ValueNotifier<String?>(null);

class EditProfilePhotoPage extends StatefulWidget {
  const EditProfilePhotoPage({super.key});

  @override
  State<EditProfilePhotoPage> createState() => _EditProfilePhotoPageState();
}

class _EditProfilePhotoPageState extends State<EditProfilePhotoPage> {
  File? _updatedImage;
  String? _profileAvatarUrl;

  @override
  void initState() {
    super.initState();
    _fetchProfile();
  }

  Future<void> _fetchProfile() async {
    final response = await UserAPI().UpdateProfileApi(context);
    if (response != null && response['success'] == true) {
      setState(() {
        _profileAvatarUrl = response['data']['profile_avatar'];
      });
    }
  }

  Future<void> _pickImage() async {
    final ImagePicker picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      setState(() {
        _updatedImage = File(pickedFile.path);
      });
    }
  }

  void _updateImage() async {
    final response = await UserAPI().updateImage(context, _updatedImage!);
    if (response['success'] == true) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Profile_Photo_Updated'.tr())), // ✅ localized
      );
      await _fetchProfile();

      // ✅ Notify globally
      profileAvatarNotifier.value = _profileAvatarUrl;

      Navigator.pop(context);
    }
  }

  ImageProvider _getProfileImage() {
    if (_updatedImage != null) {
      return FileImage(_updatedImage!);
    } else if (_profileAvatarUrl != null &&
        _profileAvatarUrl!.trim().isNotEmpty) {
      return NetworkImage(_profileAvatarUrl!);
    } else {
      return const AssetImage(Images.DummmyProfile);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: appScaffoldBg,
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
          'Edit_Profile_Photo'.tr(), // ✅ localized
          style: GoogleFonts.signika(
            fontSize: isTab(context) ? 12.sp : 14.sp,
            fontWeight: FontWeight.w600,
            color: BlackColour,
          ),
        ),
      ),
      body: SafeArea(
        child: Container(
          width: double.infinity,
          decoration: BoxDecoration(
            color: tWhite,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: appDropShadowColor.withOpacity(0.05),
                blurRadius: 6,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            children: [
              const SizedBox(height: 32),
              Stack(
                alignment: Alignment.bottomRight,
                children: [
                  CircleAvatar(
                    radius: 80,
                    backgroundImage: _getProfileImage(),
                  ),
                  Positioned(
                    right: 0,
                    bottom: 10,
                    child: InkWell(
                      onTap: _pickImage,
                      child: Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.1),
                              blurRadius: 4,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Image.asset(
                          Images.camera,
                          width: 24,
                          height: 24,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 32),
              Text(
                'Update_Your_Divine_Presence'.tr(),
                style: GoogleFonts.inter(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: Colors.black,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'Upload_a_spiritual_photo_that_reflects_your_journey.'.tr(),
                textAlign: TextAlign.center,
                style: GoogleFonts.inter(
                  fontSize: 15,
                  color: const Color(0xFF7D8A98),
                ),
              ),
              const SizedBox(height: 24),
              Text(
                'Ensure_your_image_is_respectful_and_clear.'.tr(),
                textAlign: TextAlign.center,
                style: GoogleFonts.inter(
                  fontSize: 13,
                  color: const Color(0xFF7D8A98),
                ),
              ),
              const SizedBox(height: 20),
              if (_updatedImage != null)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: ElevatedButton(
                    onPressed: _updateImage,
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
                      backgroundColor: skite,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: Text(
                      'Update'.tr(),
                      style: GoogleFonts.inter(
                        color: Colors.white,
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
