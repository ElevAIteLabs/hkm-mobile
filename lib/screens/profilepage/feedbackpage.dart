import 'dart:convert';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hkmcommunity.app/api_service/user_api_service.dart';
import 'package:hkmcommunity.app/globla_function/globalFunctions.dart';
import 'package:hkmcommunity.app/screens/responsive.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sizer/sizer.dart';
import 'dart:io';

import '../../constants/constants.dart';

class FeedbackPageStyled extends StatefulWidget {
  const FeedbackPageStyled({Key? key}) : super(key: key);

  @override
  _FeedbackPageStyledState createState() => _FeedbackPageStyledState();
}

class _FeedbackPageStyledState extends State<FeedbackPageStyled>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  // ─── Submit tab state ───────────────────────────────────────────────
  final TextEditingController _feedbackController = TextEditingController();
  File? _selectedImage;
  bool _loading = false;

  // ─── My Feedbacks tab state ─────────────────────────────────────────
  List<Map<String, dynamic>> _previousFeedbacks = [];
  bool _feedbacksLoading = true;
  String? _feedbacksError;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _loadPreviousFeedbacks();
  }

  @override
  void dispose() {
    _tabController.dispose();
    _feedbackController.dispose();
    super.dispose();
  }

  // ─── Load feedbacks (API + local mentor-request entry) ──────────────
  Future<void> _loadPreviousFeedbacks() async {
    setState(() {
      _feedbacksLoading = true;
      _feedbacksError = null;
    });

    try {
      // 1️⃣ Read local mentor-request entry from SharedPreferences
      List<Map<String, dynamic>> localEntries = [];
      final prefs = await SharedPreferences.getInstance();
      final mentorJson = prefs.getString('mentor_request_feedback_json');
      if (mentorJson != null && mentorJson.isNotEmpty) {
        try {
          final decoded = jsonDecode(mentorJson);
          if (decoded is Map<String, dynamic>) {
            localEntries.add(decoded);
          }
        } catch (_) {}
      }

      // 2️⃣ Fetch from API
      final response = await UserAPI().getUserFeedbacks(context);
      List<Map<String, dynamic>> apiList = [];
      if (response != null && response['success'] == true) {
        final data = response['data'];
        if (data is List) {
          apiList = data
              .map<Map<String, dynamic>>(
                  (e) => Map<String, dynamic>.from(e))
              .toList();
        } else if (data is Map) {
          final inner =
              data['feedbacks'] ?? data['items'] ?? data['results'];
          if (inner is List) {
            apiList = inner
                .map<Map<String, dynamic>>(
                    (e) => Map<String, dynamic>.from(e))
                .toList();
          }
        }
      }

      // 3️⃣ Merge: local entry first, then API results
      // Deduplicate: skip local if API already contains a mentor-request entry
      final bool apiAlreadyHasMentorRequest = apiList.any((item) {
        final fb = (item['feedback'] ?? item['text'] ?? item['message'] ?? '')
            .toString()
            .toLowerCase();
        return fb.contains('connect me to a mentor');
      });

      final List<Map<String, dynamic>> merged = [
        if (!apiAlreadyHasMentorRequest) ...localEntries,
        ...apiList,
      ];

      setState(() {
        _previousFeedbacks = merged;
        _feedbacksLoading = false;
      });
    } catch (e) {
      setState(() {
        _feedbacksError = 'Failed to load feedbacks.';
        _feedbacksLoading = false;
      });
    }
  }

  // ─── Pick image ─────────────────────────────────────────────────────
  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      setState(() {
        _selectedImage = File(pickedFile.path);
      });
    }
  }

  // ─── Submit feedback ─────────────────────────────────────────────────
  Future<void> _submitFeedback() async {
    final feedbackText = _feedbackController.text.trim();
    if (feedbackText.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Please enter your feedback')),
      );
      return;
    }
    setState(() => _loading = true);

    String imageUrl = _selectedImage?.path ?? "";

    var paymentResponse = await UserAPI().fetchfeedbackapi(
      context,
      feedbackText,
      imageUrl,
    );

    setState(() => _loading = false);

    if (paymentResponse != null && paymentResponse['success'] == true) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: Colors.green,
          content: Text('Feedback_Submitted_Success'.tr()),
        ),
      );
      _feedbackController.clear();
      setState(() {
        _selectedImage = null;
      });
      // Reload feedbacks and switch to My Feedbacks tab
      await _loadPreviousFeedbacks();
      _tabController.animateTo(0);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Feedback_Submit_Failed'.tr())),
      );
    }
  }

  // ─── BUILD ───────────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F8FA),
      appBar: AppBar(
        scrolledUnderElevation: 0.0,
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
        automaticallyImplyLeading: false,
        title: Text(
          "Feedback".tr(),
          style: GoogleFonts.poppins(
            color: Colors.black,
            fontWeight: FontWeight.w500,
            fontSize: isTab(context) ? 14.sp : 16.sp,
          ),
        ),
        backgroundColor: appBgColor,
        elevation: 0,
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: appBlueColour,
          labelColor: appBlueColour,
          unselectedLabelColor: Colors.grey,
          labelStyle: GoogleFonts.mavenPro(
            fontWeight: FontWeight.w600,
            fontSize: isTab(context) ? 10.sp : 12.sp,
          ),
          tabs: const [
            Tab(text: 'My Feedbacks'),
            Tab(text: 'Submit Feedback'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildMyFeedbacksTab(),
          _buildSubmitFeedbackTab(),
        ],
      ),
    );
  }

  // ─── My Feedbacks Tab ────────────────────────────────────────────────
  Widget _buildMyFeedbacksTab() {
    if (_feedbacksLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_feedbacksError != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, color: Colors.red, size: 48),
            const SizedBox(height: 12),
            Text(_feedbacksError!,
                style: GoogleFonts.mavenPro(color: Colors.grey)),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: _loadPreviousFeedbacks,
              child: const Text('Retry'),
            ),
          ],
        ),
      );
    }

    if (_previousFeedbacks.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.feedback_outlined,
                size: 64, color: Colors.grey.shade300),
            const SizedBox(height: 16),
            Text(
              'No feedbacks submitted yet.',
              style: GoogleFonts.mavenPro(
                  color: Colors.grey.shade500, fontSize: 14),
            ),
            const SizedBox(height: 8),
            Text(
              'Tap "Submit Feedback" to share your thoughts.',
              style: GoogleFonts.mavenPro(
                  color: Colors.grey.shade400, fontSize: 12),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadPreviousFeedbacks,
      child: ListView.separated(
        padding: const EdgeInsets.all(12),
        itemCount: _previousFeedbacks.length,
        separatorBuilder: (_, __) => const SizedBox(height: 10),
        itemBuilder: (context, index) {
          final feedback = _previousFeedbacks[index];
          return _buildFeedbackCard(feedback);
        },
      ),
    );
  }

  Widget _buildFeedbackCard(Map<String, dynamic> feedback) {
    final String text =
        (feedback['feedback'] ?? feedback['text'] ?? feedback['message'] ?? '')
            .toString();
    final String imageUrl =
        (feedback['image'] ?? feedback['image_url'] ?? '').toString();
    final String createdAt =
        (feedback['created_at'] ?? feedback['date'] ?? '').toString();

    // Format date if it's a valid ISO string
    String formattedDate = '';
    try {
      if (createdAt.isNotEmpty) {
        final dt = DateTime.parse(createdAt).toLocal();
        formattedDate =
            '${dt.day.toString().padLeft(2, '0')}/${dt.month.toString().padLeft(2, '0')}/${dt.year}  ${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
      }
    } catch (_) {
      formattedDate = createdAt;
    }

    // Status chip
    final String status =
        (feedback['status'] ?? '').toString().toLowerCase().trim();
    Color statusColor = Colors.orange;
    String statusLabel = 'Pending';
    
    if (status == '1' || status == 'pending') {
      statusColor = Colors.orange;
      statusLabel = 'Pending';
    } else if (status == '2' || status == 'in - process' || status == 'in-process' || status == 'in process') {
      statusColor = Colors.blue;
      statusLabel = 'In - Process';
    } else if (status == '3' || status == 'completed' || status == 'resolved' || status == 'done') {
      statusColor = Colors.green;
      statusLabel = 'Completed';
    } else if (status == 'rejected') {
      statusColor = Colors.red;
      statusLabel = 'Rejected';
    } else if (status.isNotEmpty) {
      statusLabel = status[0].toUpperCase() + status.substring(1);
    }

    final bool isMentorRequest =
        (feedback['_is_local_mentor_request'] == true) ||
            text.toLowerCase().contains('connect me to a mentor');

    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Mentor Request Header ──
            if (isMentorRequest) ...[
              Row(
                children: [
                  Icon(Icons.person_add_alt_1,
                      size: 18, color: appBlueColour),
                  const SizedBox(width: 8),
                  Text(
                    "Mentor Request",
                    style: GoogleFonts.mavenPro(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: appBlueColour,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              const Divider(height: 1),
              const SizedBox(height: 10),
            ],

            // Text feedback
            if (text.isNotEmpty)
              Text(
                isMentorRequest
                    ? "You requested to be connected with a mentor."
                    : text,
                style: GoogleFonts.mavenPro(
                  fontSize: isTab(context) ? 9.sp : 13,
                  color: Colors.black87,
                ),
              ),

            if (text.isNotEmpty && imageUrl.isNotEmpty)
              const SizedBox(height: 10),

            // Attached image
            if (imageUrl.isNotEmpty &&
                (imageUrl.startsWith('http://') ||
                    imageUrl.startsWith('https://')))
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: Image.network(
                  imageUrl,
                  height: 140,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => const SizedBox.shrink(),
                ),
              ),

            const SizedBox(height: 10),
            Row(
              children: [
                // Status pill
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: statusColor.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: statusColor.withOpacity(0.4)),
                  ),
                  child: Text(
                    statusLabel,
                    style: GoogleFonts.mavenPro(
                        fontSize: 11,
                        color: statusColor,
                        fontWeight: FontWeight.w600),
                  ),
                ),
                const Spacer(),
                if (formattedDate.isNotEmpty)
                  Text(
                    formattedDate,
                    style: GoogleFonts.mavenPro(
                        fontSize: 10, color: Colors.grey.shade500),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // ─── Submit Feedback Tab ─────────────────────────────────────────────
  Widget _buildSubmitFeedbackTab() {
    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.all(10.0),
        child: Card(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
          elevation: 3,
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              children: [
                Text(
                  'We_Value_Your_Feedback'.tr(),
                  style: const TextStyle(
                      fontWeight: FontWeight.bold, fontSize: 18),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: _feedbackController,
                  maxLines: 4,
                  decoration: InputDecoration(
                    labelText: 'Type_Your_Feedback'.tr(),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide:
                          const BorderSide(color: Colors.grey, width: 1.5),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide:
                          const BorderSide(color: Colors.blue, width: 2.5),
                    ),
                    errorBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide:
                          const BorderSide(color: Colors.red, width: 2.0),
                    ),
                    disabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide:
                          const BorderSide(color: Colors.black12, width: 1.0),
                    ),
                    focusedErrorBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(
                          color: Colors.deepOrange, width: 2.5),
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                Container(
                  width: double.infinity,
                  height: 15.h,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: tBlack, width: 2),
                  ),
                  child: _selectedImage == null
                      ? OutlinedButton.icon(
                          style: OutlinedButton.styleFrom(
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12)),
                          ),
                          onPressed: _pickImage,
                          icon: const Icon(Icons.add_photo_alternate,
                              color: Colors.deepPurple),
                          label: Text('Add_Image'.tr(),
                              style:
                                  const TextStyle(color: Colors.deepPurple)),
                        )
                      : Stack(
                          alignment: Alignment.topRight,
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(12),
                              child: Image.file(
                                _selectedImage!,
                                height: 140,
                                width: double.infinity,
                                fit: BoxFit.cover,
                              ),
                            ),
                            IconButton(
                              icon: const Icon(Icons.close, color: Colors.red),
                              onPressed: () =>
                                  setState(() => _selectedImage = null),
                            ),
                          ],
                        ),
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                      backgroundColor: skite,
                    ),
                    onPressed: _loading ? null : _submitFeedback,
                    child: _loading
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                                strokeWidth: 2, color: Colors.white),
                          )
                        : Text(
                            'Submit_Feedback'.tr(),
                            style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: tWhite),
                          ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
