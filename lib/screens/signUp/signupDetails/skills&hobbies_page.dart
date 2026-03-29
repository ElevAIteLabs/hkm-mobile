import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hkmcommunity.app/api_service/user_api_service.dart';
import 'package:sizer/sizer.dart';

import '../../../constants/constants.dart';
import '../../../constants/imageConstant.dart';
import '../../../globalwidget/button.dart';
import '../../../globalwidget/global_text.dart';
import '../../../globla_function/globalFunctions.dart';
import '../../responsive.dart';
import 'DevotionalSelfieScreen.dart';

class SkillsHobbiesScreen extends StatefulWidget {
  // Add optional parameters for pre-populated data
  final List<String>? preSelectedSkills;
  final List<String>? preSelectedHobbies;
  final List<String>? preSelectedLanguages;
  final bool isFromProfile; // To distinguish between new registration and profile editing

  const SkillsHobbiesScreen({
    super.key,
    this.preSelectedSkills,
    this.preSelectedHobbies,
    this.preSelectedLanguages,
    this.isFromProfile = false,
  });

  @override
  State<SkillsHobbiesScreen> createState() => _SkillsHobbiesScreenState();
}

class _SkillsHobbiesScreenState extends State<SkillsHobbiesScreen> {
  bool get isFormComplete =>
      skills.isNotEmpty || hobbies.isNotEmpty || languages.isNotEmpty;

  List<String> skillSuggestions = [];
  List<String> hobbySuggestions = [];
  List<String> languageSuggestions = [];

  final List<String> skills = [];
  final List<String> hobbies = [];
  final List<String> languages = [];

  List<Map<String, dynamic>> allSkills = [];
  List<Map<String, dynamic>> allHobbies = [];
  List<Map<String, dynamic>> allLanguages = [];

  @override
  void initState() {
    super.initState();
    initializeData();
    fetchSuggestions();
  }

  void initializeData() {
    // If coming from profile with pre-selected data, populate the lists
    if (widget.preSelectedSkills != null) {
      skills.addAll(widget.preSelectedSkills!);
    }
    if (widget.preSelectedHobbies != null) {
      hobbies.addAll(widget.preSelectedHobbies!);
    }
    if (widget.preSelectedLanguages != null) {
      languages.addAll(widget.preSelectedLanguages!);
    }
  }

  void fetchSuggestions() async {
    try {
      final skillsRes = await UserAPI().SkillsApi(context);
      if (skillsRes != null && skillsRes['success']) {
        setState(() {
          allSkills = List<Map<String, dynamic>>.from(skillsRes['data']);
          skillSuggestions =
              allSkills.map((item) => item['name'].toString()).toList();
        });
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed_to_load_skills'.tr())),
        );
      }

      final hobbiesRes = await UserAPI().HobbiesApi(context);
      if (hobbiesRes != null && hobbiesRes['success']) {
        setState(() {
          allHobbies = List<Map<String, dynamic>>.from(hobbiesRes['data']);
          hobbySuggestions =
              allHobbies.map((item) => item['name'].toString()).toList();
        });
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed_to_load_hobbies'.tr())),
        );
      }

      final languagesRes = await UserAPI().LanguagesApi(context);
      if (languagesRes != null && languagesRes['success']) {
        setState(() {
          allLanguages =
          List<Map<String, dynamic>>.from(languagesRes['data']);
          languageSuggestions =
              allLanguages.map((item) => item['name'].toString()).toList();
        });
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed_to_load_languages'.tr())),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Something_went_wrong'.tr())),
      );
    }
  }

  void showBottomSheetSelector(
      String title, List<String> suggestions, List<String> selectedList) {
    final TextEditingController searchController = TextEditingController();
    List<String> filteredSuggestions = suggestions
        .where((element) => !selectedList.contains(element))
        .toList();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Padding(
          padding: MediaQuery.of(context).viewInsets,
          child: StatefulBuilder(
            builder: (context, setModalState) {
              return Padding(
                padding: EdgeInsets.all(16.0),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            "Add".tr() + " $title",
                            style: GoogleFonts.mavenPro(
                              fontSize: isTab(context) ? 15.sp : 17.sp,
                              fontWeight: FontWeight.w700,
                              color: skite,
                            ),
                          ),
                        ),
                        GestureDetector(
                          onTap: () => Navigator.pop(context),
                          child: Icon(Icons.close, color: skite),
                        )
                      ],
                    ),
                    SizedBox(height: 16),

                    // Search Field
                    TextField(
                      controller: searchController,
                      decoration: InputDecoration(
                        hintText: "Search_for".tr() + " $title",
                        hintStyle: GoogleFonts.mavenPro(
                          fontSize: isTab(context) ? 9.sp : 11.sp,
                          color: tGrey,
                          fontWeight: FontWeight.w400,
                        ),
                        filled: true,
                        fillColor: skite.withOpacity(0.06),
                        contentPadding: EdgeInsets.symmetric(
                            vertical: 1.h, horizontal: 1.w),
                        suffixIcon: Padding(
                          padding: EdgeInsets.all(14.0),
                          child: Image.asset(
                            Images.search,
                            height: isTab(context) ? 9.sp : 11.sp,
                            width: isTab(context) ? 9.sp : 11.sp,
                          ),
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide.none,
                        ),
                      ),
                      onChanged: (value) {
                        setModalState(() {
                          if (value.trim().isEmpty) {
                            filteredSuggestions = suggestions
                                .where((element) => !selectedList.contains(element))
                                .toList();
                          } else {
                            filteredSuggestions = suggestions
                                .where((element) =>
                            element
                                .toLowerCase()
                                .contains(value.toLowerCase()) &&
                                !selectedList.contains(element))
                                .toList();
                          }
                        });
                      },
                    ),

                    SizedBox(height: 1.h),

                    // Selected Chips with enhanced styling
                    if (selectedList.isNotEmpty) ...[
                      Text(
                        'Selected'.tr() + ' ${title.toLowerCase()}:',
                        style: GoogleFonts.mavenPro(
                          fontSize: isTab(context) ? 9.sp : 11.sp,
                          fontWeight: FontWeight.w500,
                          color: appPrimaryTextColour,
                        ),
                      ),
                      SizedBox(height: 8),
                      Container(
                        constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.2),
                        child: SingleChildScrollView(
                          child: Container(
                            width: double.infinity,
                            padding: EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: Color(0xFFF8EDF9),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: Color(0xFF91268E).withOpacity(0.2),
                              ),
                            ),
                            child: Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: selectedList.map((item) {
                                return Container(
                                  padding: EdgeInsets.symmetric(
                                      horizontal: 12, vertical: 6),
                                  decoration: BoxDecoration(
                                    color: Color(0xFF91268E).withOpacity(0.1),
                                    borderRadius: BorderRadius.circular(16),
                                    border: Border.all(
                                      color: Color(0xFF91268E).withOpacity(0.3),
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        item,
                                        style: TextStyle(
                                          color: Color(0xFF91268E),
                                          fontSize: isTab(context) ? 8.sp : 10.sp,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                      SizedBox(width: 4),
                                      GestureDetector(
                                        onTap: () {
                                          setModalState(() {
                                            selectedList.remove(item);
                                            filteredSuggestions = suggestions
                                                .where((element) => !selectedList.contains(element))
                                                .toList();
                                          });
                                        },
                                        child: Icon(
                                          Icons.close,
                                          size: 14,
                                          color: Color(0xFF91268E),
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              }).toList(),
                            ),
                          ),
                        ),
                      ),
                    ],

                    SizedBox(height: 1.5.h),

                    // Suggestions
                    if (filteredSuggestions.isNotEmpty) ...[
                      Text(
                        'Available ${title.toLowerCase()}:',
                        style: GoogleFonts.mavenPro(
                          fontSize: isTab(context) ? 9.sp : 11.sp,
                          fontWeight: FontWeight.w500,
                          color: appPrimaryTextColour,
                        ),
                      ),
                      SizedBox(height: 8),
                      Container(
                        constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.1),
                        child: SingleChildScrollView(
                          child: Wrap(
                            spacing: 8.0,
                            runSpacing: 8.0,
                            children: filteredSuggestions.map((item) {
                              return InkWell(
                                onTap: () {
                                  setModalState(() {
                                    selectedList.add(item);
                                    filteredSuggestions = suggestions
                                        .where((element) => !selectedList.contains(element))
                                        .toList();
                                    searchController.clear();
                                  });
                                },
                                child: Container(
                                  padding: EdgeInsets.symmetric(
                                      horizontal: 16, vertical: 8),
                                  decoration: BoxDecoration(
                                    color: skite.withOpacity(0.08),
                                    borderRadius: BorderRadius.circular(20),
                                    border: Border.all(
                                      color: skite.withOpacity(0.2),
                                    ),
                                  ),
                                  child: Text(
                                    item,
                                    style: TextStyle(
                                      color: skite,
                                      fontSize: isTab(context) ? 8.sp : 10.sp,
                                    ),
                                  ),
                                ),
                              );
                            }).toList(),
                          ),
                        ),
                      ),
                    ] else if (searchController.text.trim().isNotEmpty)
                      Padding(
                        padding: EdgeInsets.only(top: 1.h),
                        child: TextWidget(
                          text: "No" + " $title" + "with_that_name.".tr(),
                          color: tGrey,
                          fontSize: isTab(context) ? 10.sp : 12.sp,
                        ),
                      ),

                    SizedBox(height: 3.h),

                    // Submit Button
                    Center(
                      child: Button(
                        height: 5.5.h,
                        width: 55.w,
                        textcolor: appWhiteColour,
                        bottonText: 'Submit'.tr(),
                        onTap: (startLoading, stopLoading, btnState) async {
                          startLoading();
                          try {
                            await Future.delayed(Duration(milliseconds: 300));
                            setState(() {});
                            Navigator.pop(context);
                          } catch (e) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text('Something_went_wrong'.tr())),
                            );
                          } finally {
                            stopLoading();
                          }
                        },
                      ),
                    ),
                    SizedBox(height: 3.h),
                  ],
                ),
              );
            },
          ),
        );
      },
    );
  }

  Widget buildCategorySection(String title, List<String> items, VoidCallback onAddPressed) {
    String labelText = title == "Skills"
        ? "Add_Skills".tr()
        : title == "Share_Your_Hobbies".tr()
        ? "Add_Hobbies".tr()
        : "Add_Languages".tr();

    String descriptionText = title == "Skills"
        ? "Your_unique_talents_help_us_assign_you_to_meaningful_seva_opportunities.".tr()
        : title == "Share_Your_Hobbies".tr()
        ?  "Your_interests_help_us_connect_you_with_like_minded_devotees.".tr()
        : "Your_experience_will_be_tailored_to_the_languages_you_understand_best.".tr();

    return Container(
      margin: EdgeInsets.only(bottom: 2.h),
      padding: EdgeInsets.all(16),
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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header with icon and count
          Container(
            width: double.infinity,
            padding: EdgeInsets.symmetric(vertical: 12, horizontal: 16),
            decoration: BoxDecoration(
              color: skite.withOpacity(0.06),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                Image.asset(
                  Images.SkillsHobbies, // Make sure you have this image asset
                  width: 20,
                  height: 20,
                ),
                SizedBox(width: 8),
                Text(
                  '$title (${items.length})',
                  style: GoogleFonts.mavenPro(
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF91268E),
                    fontSize: isTab(context) ? 12.sp : 14.sp,
                  ),
                ),
              ],
            ),
          ),

          SizedBox(height: 12),

          // Description
          TextWidget(
            text: descriptionText,
            fontSize: isTab(context) ? 7.sp : 9.sp,
            fontWeight: FontWeight.w400,
            fontFamily: AppFontFamily.mavenPro,
            color: tGrey,
          ),

          SizedBox(height: 12),

          // Items display
          if (items.isNotEmpty) ...[
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: items.map((item) {
                return Container(
                  padding: EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(
                    color: Color(0xFFF8EDF9),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: Color(0xFF91268E).withOpacity(0.2),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        item,
                        style: TextStyle(
                          fontSize: isTab(context) ? 8.sp : 10.sp,
                          color: Colors.black87,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      SizedBox(width: 6),
                      GestureDetector(
                        onTap: () {
                          setState(() {
                            items.remove(item);
                          });
                        },
                        child: Icon(
                          Icons.close,
                          size: 16,
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
            SizedBox(height: 12),
          ] else ...[
            Container(
              width: double.infinity,
              padding: EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.grey[50],
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.grey[200]!),
              ),
              child: Text(
                'No..'.tr() +  ' ${title.toLowerCase()} '+ 'selected yet. Tap the button below to add some.'.tr(),
                style: TextStyle(
                  color: Colors.grey[600],
                  fontSize: isTab(context) ? 8.sp : 10.sp,
                  fontStyle: FontStyle.italic,
                ),
                textAlign: TextAlign.center,
              ),
            ),
            SizedBox(height: 12),
          ],

          // Add button
          ElevatedButton.icon(
            icon: Image.asset(Images.plus1, width: 5.w, height: 5.h),
            label: TextWidget(
              text: labelText,
              fontSize: isTab(context) ? 9.sp : 11.sp,
              fontWeight: FontWeight.w400,
              fontFamily: AppFontFamily.mavenPro,
              color: appBlue50Colour.withOpacity(0.6),
            ),
            onPressed: onAddPressed,
            style: ElevatedButton.styleFrom(
              backgroundColor: appBlue50Colour.withOpacity(0.06),
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void submitPreferences() async {
    List<int> selectedSkillIds = allSkills
        .where((skill) => skills.contains(skill['name']))
        .map<int>((skill) => skill['id'] as int)
        .toList();

    List<int> selectedHobbyIds = allHobbies
        .where((hobby) => hobbies.contains(hobby['name']))
        .map<int>((hobby) => hobby['id'] as int)
        .toList();

    List<int> selectedLanguageIds = allLanguages
        .where((lang) => languages.contains(lang['name']))
        .map<int>((lang) => lang['id'] as int)
        .toList();

    print("Sending:");
    print("skill_ids: $selectedSkillIds");
    print("hobby_ids: $selectedHobbyIds");
    print("language_ids: $selectedLanguageIds");

    final response = await UserAPI().skillsHobbiesSubmitApi(
      context,
      widget.isFromProfile ? 'update' : 'create',
      selectedHobbyIds,
      selectedLanguageIds,
      selectedSkillIds,
    );

    if (response != null && response['success'] == true) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Preferences_saved_successfully'.tr())),
      );

      // 🔁 Fetch updated data
      await UserAPI().GetSkillsHobbiesApi(context);

      // Return the updated data when coming from profile
      if (widget.isFromProfile) {
        Navigator.pop(context, {
          'skills': skills,
          'hobbies': hobbies,
          'languages': languages,
        });
      } else {
        Navigator.pop(context);
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed_to_save_preferences'.tr())),
      );
    }
  }


  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        backgroundColor: appBackgroundColour,
        appBar: AppBar(
          backgroundColor: appBackgroundColour,
          scrolledUnderElevation: 0,
          leading: Padding(
            padding: const EdgeInsets.all(8.0),
            child: InkWell(
              onTap: () => Navigator.pop(context),
              child: Image.asset(
                Images.appBar,
                height: 5.h,
                width: 5.w,
              ),
            ),
          ),
          title: Text(
            "Skills_&_Hobbies".tr(),
            style: GoogleFonts.mavenPro(
              fontSize: isTab(context) ? 13.sp : 15.sp,
              fontWeight: FontWeight.w600,
              color: skite,
            ),
          ),
          centerTitle: true,
        ),
        body: SingleChildScrollView(
          // padding: EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextWidget(
                text: "Share_Your_Skills_Hobbies".tr(),
                fontSize: isTab(context) ? 15.sp : 17.sp,
                fontWeight: FontWeight.w700,
                fontFamily: AppFontFamily.mavenPro,
                color: skite,
              ),
              SizedBox(height: 1.h),
              TextWidget(
                text: "We_value_your_unique_talents_in_seva_and_beyond.".tr(),
                fontSize: isTab(context) ? 9.sp : 11.sp,
                fontWeight: FontWeight.w500,
                fontFamily: AppFontFamily.mavenPro,
                color: tGrey,
              ),
              SizedBox(height: 3.h),

              // Skills Section
              buildCategorySection(
                "Skills".tr(),
                skills,
                    () => showBottomSheetSelector("Skills", skillSuggestions, skills),
              ),

              // Hobbies Section
              buildCategorySection(
                "Share_Your_Hobbies".tr(),
                hobbies,
                    () => showBottomSheetSelector("Hobbies", hobbySuggestions, hobbies),
              ),

              // Languages Section
              buildCategorySection(
                "Languages".tr(),
                languages,
                    () => showBottomSheetSelector("Languages", languageSuggestions, languages),
              ),

              SizedBox(height: 3.h),
            ],
          ),
        ),
        bottomNavigationBar: Padding(
          padding: EdgeInsets.only(left: 18.w, right: 18.w, bottom: 2.h),
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: isFormComplete ? skite : Colors.grey,
              padding: EdgeInsets.symmetric(vertical: 1.5.h),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            onPressed: isFormComplete ? submitPreferences : null,
            child: TextWidget(
              text: widget.isFromProfile
                  ? "Update_&_Save".tr()
                  : "Save_&_Continue".tr(),
              fontSize: isTab(context) ? 10.sp : 12.sp,
              color: appWhiteColour,
            ),
          ),
        ),
      ),
    );
  }
}