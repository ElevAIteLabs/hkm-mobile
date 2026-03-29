import 'dart:io';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hkmcommunity.app/screens/signUp/signupDetails/skills&hobbies_page.dart';
import 'package:sizer/sizer.dart';

import '../../../api_service/user_api_service.dart';
import '../../../constants/constants.dart';
import '../../../constants/imageConstant.dart';
import '../../../globalwidget/button.dart';
import '../../../globalwidget/global_text.dart';
import '../../../globla_function/globalFunctions.dart';
import '../../profilepage/feedbackpage.dart';
import '../../responsive.dart';
import 'DevotionalSelfieScreen.dart';

class SpiritualFamilyScreen extends StatefulWidget {
  final bool isFromProfile;
  const SpiritualFamilyScreen({Key? key, this.isFromProfile = false})
      : super(key: key);

  @override
  _SpiritualFamilyScreenState createState() => _SpiritualFamilyScreenState();
}

class _SpiritualFamilyScreenState extends State<SpiritualFamilyScreen> {
  final _formKey = GlobalKey<FormState>();

  List<Map<String, dynamic>> centres = [];
  String? selectedCentreName;
  int? selectedCentreId;

  List<Map<String, dynamic>> departments = [];
  int? selectedDepartmentId;
  String? selectedDepartment;

  List<Map<String, dynamic>> mentors = [];
  Map<String, dynamic>? selectedMentor;
  int? selectedMentorId;

  bool? isPartOfProgram;
  bool isLoading = true;

  Future<void> fetchCentres() async {
    final response = await UserAPI().SpiritualFamilyCentreApi(context);

    if (response != null && response['success'] == true) {
      final List<dynamic> data = response['data'];
      setState(() {
        centres = data
            .map((item) => {
                  'id': item['id'],
                  'name': item['name'],
                })
            .toList();
      });
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed_to_load_centres'.tr())),
      );
    }
  }

  Future<void> fetchDepartment() async {
    final response = await UserAPI().SpiritualFamilyDepartmentApi(context);

    if (response != null && response['success'] == true) {
      final List<dynamic> data = response['data'];
      setState(() {
        departments = data
            .map((item) => {
                  'id': item['id'],
                  'name': item['name'],
                })
            .toList();
      });
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed_to_load_departments'.tr())),
      );
    }
  }

  Future<void> fetchMentors() async {
    final response = await UserAPI().SpiritualFamilyMentorsApi(context);
    if (response != null && response['success'] == true) {
      final List<dynamic> data = response['data'];
      setState(() {
        mentors = data
            .map((item) => {
                  'id': item['id'],
                  'name': item['name'] ?? '',
                  'image': item['image'] ?? '',
                })
            .toList();
      });
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed_to_load_mentors'.tr())),
      );
    }
  }

  Future<void> fetchSpiritualFamily() async {
    await fetchMentors();
    final response = await UserAPI().FetchSpirutualFamily(context);

    if (response != null && response['success'] == true) {
      final Map<String, dynamic>? spiritualFamily = response['spiritualFamily'];

      if (spiritualFamily != null && spiritualFamily.isNotEmpty) {
        final mentorId = spiritualFamily['mentor_id'] as int;
        final mentor = mentors.firstWhere(
              (mentor) => mentor['id'] == mentorId,
          orElse: () => {},
        );

        setState(() {
          isPartOfProgram = true;
          selectedCentreId = spiritualFamily['center_id'] as int;
          selectedCentreName = spiritualFamily['center']?['name'] ?? '';
          selectedDepartmentId = spiritualFamily['department_id'] as int;
          selectedDepartment = spiritualFamily['department']?['name'] ?? '';
          selectedMentorId = mentorId;
          selectedMentor = mentor.isNotEmpty ? mentor : null;
        });
      } else {
        setState(() {
          isPartOfProgram = false;
        });
      }
    } else {
      setState(() {
        isPartOfProgram = false;
      });
    }

    setState(() {
      isLoading = false;
    });
  }


  @override
  void initState() {
    super.initState();
    Future.wait([
      fetchCentres(),
      fetchDepartment(),
      fetchSpiritualFamily(),
    ]);
  }

  void _submitForm() async {
    if (_formKey.currentState!.validate()) {
      print("Centre: $selectedCentreId");
      print("Department: $selectedDepartmentId");
      print("Mentor: $selectedMentorId");

      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (_) => Center(child: CircularProgressIndicator()),
      );

      final response = await UserAPI().spiritualFamilySubmitApi(
        context,
        selectedCentreId?.toString() ?? '0',
        selectedDepartmentId?.toString() ?? '0',
        selectedMentorId?.toString() ?? '0',
      );

      Navigator.pop(context);

      if (response != null && response['success'] == true) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text(widget.isFromProfile
                  ? 'Form_Updated_Successfully'.tr()
                  : 'Form_Submitted_Successfully'.tr())),
        );
        if (widget.isFromProfile) {
          Navigator.pop(context);
        } else {
          // Navigate to the next screen only if not from profile
          Estu.navigateTo(context, DevotionalSelfieScreen());
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text(response?['message'] ?? 'Submission_failed'.tr())),
        );
      }
    }
  }

  InputDecoration _dropdownDecoration(String hint) {
    return InputDecoration(
      hintText: hint,
      hintStyle: GoogleFonts.mavenPro(
        fontSize: isTab(context) ? 9.sp : 11.sp,
        color: tLiteGrey,
      ),
      contentPadding: EdgeInsets.symmetric(vertical: 16, horizontal: 16),
      filled: true,
      fillColor: tWhite,
      enabledBorder: OutlineInputBorder(
        borderSide: BorderSide.none,
        borderRadius: BorderRadius.circular(12),
      ),
      focusedBorder: OutlineInputBorder(
        borderSide: BorderSide.none,
        borderRadius: BorderRadius.circular(12),
      ),
      errorBorder: OutlineInputBorder(
        borderSide: BorderSide(color: red),
        borderRadius: BorderRadius.circular(12),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderSide: BorderSide(color: red),
        borderRadius: BorderRadius.circular(12),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        if (widget.isFromProfile) {
          return true;
        }

        final shouldExit = await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            backgroundColor: appWhiteColour,
            title: Text("Exit_App".tr()),
            content: Text("Exit_App_Confirmation".tr()),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(false),
                child: Text("Cancel".tr()),
              ),
              TextButton(
                onPressed: () => Navigator.of(context).pop(true),
                child: Text("Exit".tr(),
              ),
              ) ],
          ),
        );

        if (shouldExit == true) {
          if (Platform.isAndroid) {
            SystemNavigator.pop();
          } else if (Platform.isIOS) {
            exit(0);
          }
        }

        return false;
      },
      child: SafeArea(
        child: Scaffold(
          backgroundColor: appBackgroundColour,
          appBar: AppBar(
            scrolledUnderElevation: 0,
            backgroundColor: appBackgroundColour,
            elevation: 0,
            leading: Padding(
              padding: EdgeInsets.all(8.0),
              child: InkWell(
                onTap: () async {
                  if (widget.isFromProfile) {
                    Navigator.pop(context);
                  } else {
                    final shouldExit = await showDialog<bool>(
                      context: context,
                      builder: (context) => AlertDialog(
                        backgroundColor: appWhiteColour,
                        title: Text("Exit App"),
                        content: Text("Are you sure you want to exit the app?"),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.of(context).pop(false),
                            child: Text("Cancel"),
                          ),
                          TextButton(
                            onPressed: () => Navigator.of(context).pop(true),
                            child: Text("Exit"),
                          ),
                        ],
                      ),
                    );

                    if (shouldExit == true) {
                      if (Platform.isAndroid) {
                        SystemNavigator.pop();
                      } else if (Platform.isIOS) {
                        exit(0);
                      }
                    }
                  }
                },
                child: Image.asset(
                  Images.backArrowIcon,
                  height: 4.h,
                  width: 4.w,
                ),
              ),
            ),
          ),
          body: isLoading
              ? Center(child: CircularProgressIndicator())
              : Padding(
                  padding: EdgeInsets.symmetric(horizontal: 2.w),
                  child: Form(
                    key: _formKey,
                    child: SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SizedBox(height: 3.h),
                          TextWidget(
                            text: "Connect_with_Your_Spiritual_Family".tr(),
                            fontSize: isTab(context) ? 15.sp : 18.sp,
                            fontWeight: FontWeight.w700,
                            fontFamily: AppFontFamily.mavenPro,
                            color: skite,
                          ),
                          SizedBox(height: 1.h),
                          TextWidget(
                            text:
                                "Help_us_place_you_in_the_right_center_and_service_area"
                                    .tr(),
                            fontSize: isTab(context) ? 9.sp : 11.sp,
                            fontWeight: FontWeight.w500,
                            fontFamily: AppFontFamily.mavenPro,
                            color: tGrey,
                          ),
                          if (widget.isFromProfile == false)
                            SizedBox(height: 5.h),
                          if (widget.isFromProfile == false)
                            TextWidget(
                              text: "Are_you_part_of_any_of_our_program".tr(),
                              fontSize: isTab(context) ? 11.sp : 13.sp,
                              fontWeight: FontWeight.w500,
                              fontFamily: AppFontFamily.mavenPro,
                              color: appPrimaryTextColour,
                            ),
                          if (widget.isFromProfile == false)
                            SizedBox(height: 2.h),
                          if (widget.isFromProfile == false)
                            Row(
                              children: [
                                Expanded(
                                  child: Container(
                                    decoration: BoxDecoration(
                                      color: isPartOfProgram == true
                                          ? appBlue50Colour
                                          : tWhite,
                                      borderRadius: BorderRadius.circular(12),
                                      boxShadow: [
                                        BoxShadow(
                                          color: tdropShadow1.withOpacity(0.03),
                                          spreadRadius: 0,
                                          blurRadius: 20,
                                          offset: Offset(0, 4),
                                        ),
                                      ],
                                    ),
                                    child: ElevatedButton(
                                      onPressed: () {
                                        setState(() {
                                          isPartOfProgram = true;
                                        });
                                      },
                                      style: ElevatedButton.styleFrom(
                                        elevation: 0,
                                        backgroundColor: Colors.transparent,
                                        foregroundColor: isPartOfProgram == true
                                            ? tWhite
                                            : tBlack,
                                        padding:
                                            EdgeInsets.symmetric(vertical: 2.h),
                                      ),
                                      child: Text("YES".tr()),
                                    ),
                                  ),
                                ),
                                SizedBox(width: 2.w),
                                Expanded(
                                  child: Container(
                                    decoration: BoxDecoration(
                                      color: isPartOfProgram == false
                                          ? tPrimaryColor
                                          : tWhite,
                                      borderRadius: BorderRadius.circular(12),
                                      boxShadow: [
                                        BoxShadow(
                                          color: tdropShadow1.withOpacity(0.03),
                                          spreadRadius: 0,
                                          blurRadius: 20,
                                          offset: Offset(0, 4),
                                        ),
                                      ],
                                    ),
                                    child: ElevatedButton(
                                      onPressed: () async {
                                        showDialog(
                                          context: context,
                                          barrierDismissible: false,
                                          builder: (_) => Center(
                                              child:
                                                  CircularProgressIndicator()),
                                        );
                                        final response = await UserAPI()
                                            .spiritualFamilySubmitApi(
                                          context,
                                          '0',
                                          '0',
                                          '0',
                                        );
                                        Navigator.pop(context);
                                        if (response != null &&
                                            response['success'] == true) {
                                          ScaffoldMessenger.of(context)
                                              .showSnackBar(
                                            SnackBar(
                                                content: Text(
                                                    'Skipped_Spiritual_Family'
                                                        .tr())),
                                          );
                                          Estu.navigateTo(context,
                                              DevotionalSelfieScreen());
                                        } else {
                                          ScaffoldMessenger.of(context)
                                              .showSnackBar(
                                            SnackBar(
                                                content: Text(
                                                    response?['message'] ??
                                                        'failed'.tr())),
                                          );
                                        }
                                      },
                                      style: ElevatedButton.styleFrom(
                                        elevation: 0,
                                        backgroundColor: Colors.transparent,
                                        foregroundColor:
                                            isPartOfProgram == false
                                                ? tWhite
                                                : tBlack,
                                        padding:
                                            EdgeInsets.symmetric(vertical: 2.h),
                                      ),
                                      child: Text("No".tr()),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          SizedBox(height: 3.h),
                          if (isPartOfProgram == true) ...[
                            TextWidget(
                              text: "Temple".tr(),
                              fontSize: isTab(context) ? 11.sp : 13.sp,
                              fontWeight: FontWeight.w500,
                              fontFamily: AppFontFamily.mavenPro,
                              color: tBlack,
                            ),
                            SizedBox(height: 1.h),
                            DropdownButtonFormField<String>(
                              dropdownColor: appWhiteColour,
                              decoration: _dropdownDecoration(
                                (selectedCentreName == null ||
                                        selectedCentreName!.isEmpty)
                                    ? "Select_temple".tr() // show hint if empty
                                    : selectedCentreName!, // show selected value as label
                              ),
                              value: (selectedCentreName == null ||
                                      selectedCentreName!.isEmpty)
                                  ? null
                                  : selectedCentreName,
                              icon: Padding(
                                padding: const EdgeInsets.only(right: 8.0),
                                child: Image.asset(
                                  Images.dropDown,
                                  height: isTab(context) ? 9.sp : 11.sp,
                                  width: isTab(context) ? 9.sp : 11.sp,
                                ),
                              ),
                              // ✅ Only provide items if no selection yet
                              items: (selectedCentreName == null ||
                                      selectedCentreName!.isEmpty)
                                  ? centres
                                      .map<DropdownMenuItem<String>>((centre) {
                                      return DropdownMenuItem<String>(
                                        value: centre['name'],
                                        child: Text(
                                          centre['name'] ?? '',
                                          style: GoogleFonts.mavenPro(
                                            fontSize:
                                                isTab(context) ? 9.sp : 11.sp,
                                            color: tBlack,
                                          ),
                                        ),
                                      );
                                    }).toList()
                                  : [],
                              onChanged: (selectedCentreName == null ||
                                      selectedCentreName!.isEmpty)
                                  ? (val) {
                                      if (val != null) {
                                        final selected = centres.firstWhere(
                                          (c) => c['name'] == val,
                                          orElse: () =>
                                              {'id': null, 'name': null},
                                        );
                                        setState(() {
                                          selectedCentreName = val;
                                          selectedCentreId = selected['id'];
                                        });
                                      }
                                    }
                                  : null, // ✅ Disable dropdown when already selected
                              validator: (value) =>
                                  (selectedCentreName == null ||
                                          selectedCentreName!.isEmpty)
                                      ? 'Please_select_a_centre'.tr()
                                      : null,
                            ),

                            SizedBox(height: 3.h),
                            TextWidget(
                              text: "Select_Department".tr(),
                              fontSize: isTab(context) ? 11.sp : 13.sp,
                              fontWeight: FontWeight.w500,
                              fontFamily: AppFontFamily.mavenPro,
                              color: tBlack,
                            ),
                            SizedBox(height: 1.h),
                            DropdownButtonFormField<String>(
                              dropdownColor: appWhiteColour,
                              decoration: _dropdownDecoration(
                                (selectedDepartment == null ||
                                        selectedDepartment!.isEmpty)
                                    ? "Select_Department".tr()
                                    : selectedDepartment!,
                              ),
                              value: (selectedDepartment == null ||
                                      selectedDepartment!.isEmpty)
                                  ? null
                                  : selectedDepartment,
                              icon: Padding(
                                padding: EdgeInsets.only(right: 1.w),
                                child: Image.asset(
                                  Images.dropDown,
                                  height: isTab(context) ? 9.sp : 11.sp,
                                  width: isTab(context) ? 9.sp : 11.sp,
                                ),
                              ),
                              items: (selectedDepartment == null ||
                                      selectedDepartment!.isEmpty)
                                  ? departments
                                      .map<DropdownMenuItem<String>>((dept) {
                                      return DropdownMenuItem<String>(
                                        value: dept['name'],
                                        child: Text(
                                          dept['name'] ?? '',
                                          style: GoogleFonts.mavenPro(
                                            fontSize:
                                                isTab(context) ? 9.sp : 11.sp,
                                            color: tBlack,
                                          ),
                                        ),
                                      );
                                    }).toList()
                                  : [],
                              onChanged: (selectedDepartment == null ||
                                      selectedDepartment!.isEmpty)
                                  ? (val) {
                                      if (val != null) {
                                        final selected = departments.firstWhere(
                                          (d) => d['name'] == val,
                                          orElse: () =>
                                              {'id': null, 'name': null},
                                        );
                                        setState(() {
                                          selectedDepartment = val;
                                          selectedDepartmentId = selected['id'];
                                        });
                                      }
                                    }
                                  : null, // disable when selected
                              validator: (value) =>
                                  (selectedDepartment == null ||
                                          selectedDepartment!.isEmpty)
                                      ? 'Please_select_a_department'.tr()
                                      : null,
                            ),
                            SizedBox(height: 3.h),
                            TextWidget(
                              text: "Mentor".tr(),
                              fontSize: isTab(context) ? 10.sp : 12.sp,
                              fontWeight: FontWeight.w500,
                              fontFamily: AppFontFamily.mavenPro,
                              color: tBlack,
                            ),
                            TextWidget(
                              text:
                                  "Are_you_in_touch_with_any_of_the_devotee_mentioned_below"
                                      .tr(),
                              fontSize: isTab(context) ? 7.sp : 9.sp,
                              fontWeight: FontWeight.w400,
                              fontFamily: AppFontFamily.mavenPro,
                              color: tGrey,
                            ),
                            SizedBox(height: 1.h),
                            // Replace this entire DropdownButtonFormField<Map<String, dynamic>> block:
                            SearchableMentorDropdown(
                              mentors: mentors,
                              selectedMentor: selectedMentor,
                              hintText: (selectedMentor == null ||
                                      selectedMentor!.isEmpty)
                                  ? "Select_mentor".tr()
                                  : selectedMentor?['name'] ?? '',
                              searchHintText: "Search_mentors...".tr(),
                              //enabled: (selectedMentor == null || selectedMentor!.isEmpty), // ✅ disable after selection
                              onChanged: (Map<String, dynamic>? mentor) {
                                if (mentor != null) {
                                  setState(() {
                                    selectedMentor = mentor;
                                    selectedMentorId = mentor['id'];
                                  });
                                }
                              },
                              validator: (value) => (selectedMentor == null ||
                                      selectedMentor!.isEmpty)
                                  ? 'Please_select_a_mentor'.tr()
                                  : null,
                            ),
                            SizedBox(height: 5.h),
                            Center(
                              child: Button(
                                height: 5.5.h,
                                width: 55.w,
                                textcolor: tWhite,
                                bottonText: widget.isFromProfile
                                    ? 'Update'.tr()
                                    : 'Next'.tr(),
                                onTap: (startLoading, stopLoading, btnState) {
                                  startLoading();
                                  Future.delayed(Duration(milliseconds: 300),
                                      () {
                                    try {
                                      _submitForm();
                                    } catch (e) {
                                      ScaffoldMessenger.of(context)
                                          .showSnackBar(
                                        SnackBar(
                                            content: Text(
                                                "Something_went_wrong".tr())),
                                      );
                                    } finally {
                                      stopLoading();
                                    }
                                  });
                                },
                              ),
                            ),
                            SizedBox(height: 5.h),
                            if ((selectedCentreName != null && selectedCentreName!.isNotEmpty) &&
                                (selectedDepartment != null && selectedDepartment!.isNotEmpty) &&
                                (selectedMentor != null))
                            RichText(
                              text: TextSpan(
                                style: GoogleFonts.mavenPro(
                                  fontSize: isTab(context) ? 9.sp : 11.sp,
                                  color: tGrey,
                                  fontWeight: FontWeight.w400,
                                ),
                                children: [
                                  TextSpan(
                                    text:
                                        "Note: If you wish to change your temple, department, or mentor, please ",
                                  ),
                                  WidgetSpan(
                                    child: InkWell(
                                      onTap: () {
                                        Estu.navigateTo(
                                            context, FeedbackPageStyled());
                                      },
                                      child: Text(
                                        "send us feedback",
                                        style: GoogleFonts.mavenPro(
                                          fontSize:
                                              isTab(context) ? 9.sp : 11.sp,
                                          color: Colors.blue,
                                          fontWeight: FontWeight.w500,
                                          decoration: TextDecoration
                                              .underline, // optional
                                        ),
                                      ),
                                    ),
                                  ),
                                  TextSpan(
                                    text: ".",
                                  ),
                                ],
                              ),
                            )
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
        ),
      ),
    );
  }
}

class SearchableMentorDropdown extends StatefulWidget {
  final List<Map<String, dynamic>> mentors;
  final Map<String, dynamic>? selectedMentor;
  final String hintText;
  final String searchHintText;
  final Function(Map<String, dynamic>?) onChanged;
  final String? Function(Map<String, dynamic>?)? validator;
  final InputDecoration? decoration;

  const SearchableMentorDropdown({
    Key? key,
    required this.mentors,
    this.selectedMentor,
    required this.hintText,
    required this.searchHintText,
    required this.onChanged,
    this.validator,
    this.decoration,
  }) : super(key: key);

  @override
  State<SearchableMentorDropdown> createState() =>
      _SearchableMentorDropdownState();
}

class _SearchableMentorDropdownState extends State<SearchableMentorDropdown> {
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _focusNode = FocusNode();
  List<Map<String, dynamic>> _filteredMentors = [];
  bool _isDropdownOpen = false;
  OverlayEntry? _overlayEntry;
  final LayerLink _layerLink = LayerLink();

  @override
  void initState() {
    super.initState();
    _filteredMentors = widget.mentors;

    // Set initial text if mentor is already selected
    if (widget.selectedMentor != null) {
      _searchController.text = widget.selectedMentor!['name'] ?? '';
    }

    _focusNode.addListener(() {
      if (!_focusNode.hasFocus && _isDropdownOpen) {
        _closeDropdown();
      }
    });
  }

  @override
  void didUpdateWidget(SearchableMentorDropdown oldWidget) {
    super.didUpdateWidget(oldWidget);

    // Update text when parent updates selectedMentor
    if (widget.selectedMentor != oldWidget.selectedMentor) {
      if (widget.selectedMentor != null) {
        _searchController.text = widget.selectedMentor!['name'] ?? '';
      } else {
        _searchController.clear();
      }
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    _focusNode.dispose();
    _closeDropdown();
    super.dispose();
  }

  void _filterMentors(String query) {
    setState(() {
      if (query.isEmpty) {
        _filteredMentors = widget.mentors;
      } else {
        _filteredMentors = widget.mentors
            .where((mentor) =>
                mentor['name']?.toLowerCase()?.contains(query.toLowerCase()) ??
                false)
            .toList();
      }
    });
    _updateOverlay();
  }

  void _openDropdown() {
    if (_isDropdownOpen) return;
    _isDropdownOpen = true;
    _overlayEntry = _createOverlayEntry();
    Overlay.of(context).insert(_overlayEntry!);
  }

  void _closeDropdown() {
    if (!_isDropdownOpen) return;
    _isDropdownOpen = false;
    _overlayEntry?.remove();
    _overlayEntry = null;
  }

  void _updateOverlay() {
    if (_isDropdownOpen) {
      _overlayEntry?.markNeedsBuild();
    }
  }

  OverlayEntry _createOverlayEntry() {
    RenderBox renderBox = context.findRenderObject() as RenderBox;
    Size size = renderBox.size;

    return OverlayEntry(
      builder: (context) => Positioned(
        width: size.width,
        child: CompositedTransformFollower(
          link: _layerLink,
          showWhenUnlinked: false,
          offset: Offset(0.0, size.height + 4.0),
          child: Material(
            elevation: 8,
            borderRadius: BorderRadius.circular(12),
            child: Container(
              constraints: BoxConstraints(maxHeight: 250),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black12,
                    blurRadius: 8,
                    offset: Offset(0, 4),
                  ),
                ],
              ),
              child: _filteredMentors.isEmpty
                  ? Padding(
                      padding: EdgeInsets.all(16),
                      child: Text(
                        'No mentors found',
                        style: GoogleFonts.mavenPro(
                          color: Colors.grey.shade600,
                          fontSize: isTab(context) ? 9.sp : 11.sp,
                        ),
                      ),
                    )
                  : ListView.builder(
                      shrinkWrap: true,
                      padding: EdgeInsets.zero,
                      itemCount: _filteredMentors.length,
                      itemBuilder: (context, index) {
                        final mentor = _filteredMentors[index];
                        final isSelected = widget.selectedMentor != null &&
                            widget.selectedMentor!['id'] == mentor['id'];

                        return InkWell(
                          onTap: () {
                            widget.onChanged(mentor);
                            _searchController.text = mentor['name'] ?? '';
                            _closeDropdown();
                            _focusNode.unfocus();
                          },
                          child: Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 12,
                            ),
                            decoration: BoxDecoration(
                              border: index < _filteredMentors.length - 1
                                  ? Border(
                                      bottom: BorderSide(
                                        color: Colors.grey.shade200,
                                        width: 1,
                                      ),
                                    )
                                  : null,
                            ),
                            child: Row(
                              children: [
                                CircleAvatar(
                                  backgroundImage: mentor['image']
                                              ?.isNotEmpty ==
                                          true
                                      ? NetworkImage(mentor['image'])
                                      : AssetImage('assets/icons/avatar.png')
                                          as ImageProvider,
                                  radius: 16,
                                ),
                                SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    mentor['name'] ?? '',
                                    style: GoogleFonts.mavenPro(
                                      fontSize: isTab(context) ? 9.sp : 11.sp,
                                      color: Colors.black87,
                                      fontWeight: FontWeight.w400,
                                    ),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                if (isSelected)
                                  Icon(
                                    Icons.check,
                                    color: Theme.of(context).primaryColor,
                                    size: 18,
                                  ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool isReadOnly = widget.selectedMentor != null;

    return CompositedTransformTarget(
      link: _layerLink,
      child: FormField<Map<String, dynamic>>(
        validator: widget.validator,
        builder: (FormFieldState<Map<String, dynamic>> field) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              GestureDetector(
                onTap: () {
                  if (isReadOnly) return; // disable tap when already selected
                  if (_isDropdownOpen) {
                    _closeDropdown();
                  } else {
                    _openDropdown();
                  }
                  _focusNode.requestFocus();
                },
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: field.hasError
                        ? Border.all(color: Colors.red, width: 1)
                        : null,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.03),
                        spreadRadius: 0,
                        blurRadius: 20,
                        offset: Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16.0),
                        child: Icon(
                          Icons.search,
                          size: 24,
                          color: Colors.grey.shade600,
                        ),
                      ),
                      Expanded(
                        child: TextField(
                          controller: _searchController,
                          focusNode: _focusNode,
                          readOnly: isReadOnly, // prevent typing if selected
                          decoration: InputDecoration(
                            hintText: widget.selectedMentor == null
                                ? widget.hintText
                                : widget.selectedMentor!['name'] ?? '',
                            border: InputBorder.none,
                            contentPadding: EdgeInsets.symmetric(vertical: 16),
                            hintStyle: GoogleFonts.mavenPro(
                              fontSize: isTab(context) ? 9.sp : 11.sp,
                              color: const Color(0xFF5B6F84),
                              fontWeight: FontWeight.w400,
                            ),
                          ),
                          onChanged: (value) {
                            if (isReadOnly) return;
                            _filterMentors(value);
                            if (!_isDropdownOpen) {
                              _openDropdown();
                            }
                          },
                          onTap: () {
                            if (isReadOnly) return;
                            if (!_isDropdownOpen) {
                              _openDropdown();
                            }
                          },
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.only(right: 16.0),
                        child: isReadOnly
                            ? SizedBox()
                            : Icon(
                                // lock icon if already selected
                                _isDropdownOpen
                                    ? Icons.keyboard_arrow_up
                                    : Icons.keyboard_arrow_down,
                                color: Colors.grey.shade600,
                                size: 24,
                              ),
                      ),
                    ],
                  ),
                ),
              ),
              if (field.hasError)
                Padding(
                  padding: const EdgeInsets.only(top: 8.0, left: 16.0),
                  child: Text(
                    field.errorText!,
                    style: GoogleFonts.mavenPro(
                      color: Colors.red,
                      fontSize: isTab(context) ? 8.sp : 10.sp,
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}
