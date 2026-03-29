import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hkmcommunity.app/api_service/user_api_service.dart';
import 'package:hkmcommunity.app/connectvity/connectvity_wrapper.dart';
import 'package:hkmcommunity.app/screens/sadhanapage/viewhistory_page.dart';
import 'package:intl/intl.dart';
import 'package:sizer/sizer.dart';

import '../../constants/constants.dart';
import '../../constants/imageConstant.dart';
import '../../globla_function/globalFunctions.dart';
import '../responsive.dart';

class SadhanaPage extends StatefulWidget {
  const SadhanaPage({super.key});

  @override
  State<SadhanaPage> createState() => _SadhanaPageState();
}

class _SadhanaPageState extends State<SadhanaPage> {
  DateTime selectedDate = DateTime.now();

  bool isSubmitted = false;
  int chantCount = 0;
  bool isChantSubmitted = false;

  final TextEditingController chantController = TextEditingController();
  final TextEditingController readingController = TextEditingController();
  final TextEditingController hearingController = TextEditingController();
  final TextEditingController sevaController = TextEditingController();

  bool isReadingSubmitted = false;
  bool isHearingSubmitted = false;
  bool isSevaSubmitted = false;
  List<Map<String, dynamic>> historyData = [];
  bool isLoading = false;
  Map<String, dynamic>? sadhanaData;

  // Helper function to reset state to mimic page re-entry
  void resetState() {
    setState(() {
      isSubmitted = false;
      isChantSubmitted = false;
      isReadingSubmitted = false;
      isHearingSubmitted = false;
      isSevaSubmitted = false;
      chantCount = 0;
      chantController.clear();
      readingController.clear();
      hearingController.clear();
      sevaController.clear();
    });
  }

  Future<void> fetchHistory() async {
    final int year = selectedDate.year;
    final int month = selectedDate.month;
    final response = await UserAPI().SadhanaHistroyApi(
      context,
      year: year,
      month: month,
      offset: 0,
      filter: 0,
    );

    if (response != null && response['success'] == true) {
      List<Map<String, dynamic>> tempData = [];

      for (var day in response['chanting_dates']) {
        String date = day['date'];
        List entries = day['entries'];

        List<Map<String, String>> formattedEntries = entries.map<Map<String, String>>((entry) {
          return {
            'title': entry['title'],
            'value': entry['value'],
          };
        }).toList();

        tempData.add({
          'date': date,
          'entries': formattedEntries,
        });
      }

      setState(() {
        historyData = tempData;
        sadhanaData = response;
        isLoading = false;
      });
    } else {
      setState(() {
        isLoading = false;
      });
    }
  }

  void changeDate(int offset) async {
    final newDate = selectedDate.add(Duration(days: offset));
    if (!isAfterToday(newDate)) {
      setState(() {
        selectedDate = newDate;
        isLoading = true;
      });

      resetState();

      final int year = newDate.year;
      final int month = newDate.month;
      final int day = newDate.day;

      print('Selected Date: $newDate');
      print('Year: $year');
      print('Month: $month');
      print('Day: $day');

      await fetchHistory();
    }
  }

  bool isAfterToday(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final d = DateTime(date.year, date.month, date.day);
    return d.isAfter(today);
  }

  bool isBeforeToday(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final d = DateTime(date.year, date.month, date.day);
    return d.isBefore(today);
  }

  bool isToday(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final d = DateTime(date.year, date.month, date.day);
    return d.isAtSameMomentAs(today);
  }

  void showBottomSheet1() {
    chantController.text = chantCount.toString();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => Padding(
        padding: EdgeInsets.only(
          left: 0,
          right: 0,
          bottom: MediaQuery.of(context).viewInsets.bottom + 16,
        ),
        child: Container(
          decoration: BoxDecoration(
            color: tWhite,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: tdropShadow1.withOpacity(0.06),
                blurRadius: 8,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          padding: EdgeInsets.symmetric(horizontal: 5.w, vertical: 3.h),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Image.asset(
                Images.ShadanaIcon,
                height: 200,
                width: 200,
                fit: BoxFit.cover,
              ),
              SizedBox(height: 2.h),
              Text(
                "Confirm_Your_Sadhana".tr(),
                style: GoogleFonts.mavenPro(
                  fontSize: isTab(context) ? 13.sp : 15.sp,
                  fontWeight: FontWeight.w600,
                  color: appPrimaryTextColour,
                ),
              ),
              SizedBox(height: 2.h),
              Container(
                decoration: BoxDecoration(
                  color: appBlue50Colour.withOpacity(0.05),
                  borderRadius: BorderRadius.circular(12),
                ),
                padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 0.6.h),
                child: SizedBox(
                  height: 6.h,
                  width: 27.w,
                  child: TextField(
                    controller: chantController,
                    textAlign: TextAlign.center,
                    style: GoogleFonts.mavenPro(
                        fontSize: isTab(context) ? 19.sp : 21.sp,
                        fontWeight: FontWeight.w500),
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      border: InputBorder.none,
                      isDense: true,
                      contentPadding: EdgeInsets.zero,
                    ),
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      MaxValueTextInputFormatter(108),
                    ],
                    onChanged: (value) {
                      final parsed = int.tryParse(value);
                      if (parsed != null) {
                        setState(() {
                          chantCount = parsed;
                        });
                      }
                    },
                  ),
                ),
              ),
              SizedBox(height: 1.5.h),
              Text(
                "Your_Chanting_for_Today".tr(),
                style: GoogleFonts.mavenPro(
                  fontWeight: FontWeight.w500,
                  color: Black1Colour,
                  fontSize: isTab(context) ? 8.sp : 10.sp,
                ),
              ),
              SizedBox(height: 1.5.h),
              Text(
                "Once_submitted,_you_can't_edit_this_later".tr(),
                style: GoogleFonts.mavenPro(
                  fontSize: isTab(context) ? 7.5.sp : 9.sp,
                  color: tGrey,
                ),
              ),
              SizedBox(height: 2.h),
              Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: () => Navigator.pop(context),
                      child: Container(
                        height: 5.5.h,
                        padding: EdgeInsets.symmetric(horizontal: 15.w),
                        decoration: BoxDecoration(
                          color: Black1Colour.withOpacity(0.06),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          "Cancel".tr(),
                          style: GoogleFonts.mavenPro(
                            fontSize: isTab(context) ? 8.sp : 10.sp,
                            fontWeight: FontWeight.w600,
                            color: Black1Colour,
                          ),
                        ),
                      ),
                    ),
                  ),
                  SizedBox(width: 4.w),
                  Expanded(
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: skite,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14)),
                        padding: EdgeInsets.symmetric(vertical: 1.5.h, horizontal: 2.w),
                      ),
                      onPressed: () async {
                        int chantingValue = int.tryParse(chantController.text) ?? 0;

                        if (chantingValue <= 0) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text('Please_enter_a_valid_chanting_count.'.tr())),
                          );
                          return;
                        }

                        final formattedDate = DateFormat('yyyy-MM-dd HH:mm:ss').format(selectedDate);

                        final response = await UserAPI().PostChantingApi(
                          context,
                          chantingValue,
                          formattedDate,
                        );

                        if (response != null && response['success'] == true) {
                          setState(() {
                            chantCount = chantingValue;
                            isSubmitted = true;
                            fetchHistory();
                          });
                          Navigator.pop(context);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text('Chanting_count_submitted_successfully!'.tr())),
                          );
                        } else if (response != null && response['message'] != null) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text('Chanting_already_recored_for_this_date'.tr())),
                          );
                          Navigator.pop(context);
                        } else {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text('Something_went_wrong._Please_try_again.'.tr())),
                          );
                          Navigator.pop(context);
                        }
                      },
                      child: Text(
                        "Confirm_&_Submit".tr(),
                        style: GoogleFonts.mavenPro(
                          fontSize: isTab(context) ? 9.sp : 11.sp,
                          fontWeight: FontWeight.w500,
                          color: tWhite,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void showBottomSheet({
    required String title,
    required TextEditingController controller,
    required VoidCallback onConfirm,
    required int maxValue,
  }) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom + 16,
        ),
        child: Container(
          decoration: BoxDecoration(
            color: tWhite,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: tdropShadow1.withOpacity(0.06),
                blurRadius: 8,
                offset: Offset(0, 4),
              ),
            ],
          ),
          padding: EdgeInsets.symmetric(horizontal: 5.w, vertical: 3.h),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Image.asset(
                Images.ShadanaIcon,
                height: 200,
                width: 200,
                fit: BoxFit.cover,
              ),
              SizedBox(height: 2.h),
              Text(
                "Confirm_Your_Sadhana".tr(),
                style: GoogleFonts.mavenPro(
                  fontSize: isTab(context) ? 13.sp : 15.sp,
                  fontWeight: FontWeight.w600,
                  color: appPrimaryTextColour,
                ),
              ),
              SizedBox(height: 2.h),
              Container(
                decoration: BoxDecoration(
                  color: appBlue50Colour.withOpacity(0.05),
                  borderRadius: BorderRadius.circular(12),
                ),
                padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 0.6.h),
                child: SizedBox(
                  height: 6.h,
                  width: 27.w,
                  child: TextField(
                    controller: controller,
                    textAlign: TextAlign.center,
                    style: GoogleFonts.mavenPro(
                        fontSize: isTab(context) ? 19.sp : 21.sp,
                        fontWeight: FontWeight.w500),
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      border: InputBorder.none,
                      isDense: true,
                      contentPadding: EdgeInsets.zero,
                    ),
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      MaxValueTextInputFormatter(maxValue),
                    ],
                  ),
                ),
              ),
              SizedBox(height: 1.5.h),
              Text(
                "$title" + "for_Today".tr(),
                style: GoogleFonts.mavenPro(
                  fontWeight: FontWeight.w500,
                  color: Black1Colour,
                  fontSize: isTab(context) ? 8.sp : 10.sp,
                ),
              ),
              SizedBox(height: 1.5.h),
              Text(
                "Once_submitted,_you_can't_edit_this_later".tr(),
                style: GoogleFonts.mavenPro(
                  fontSize: isTab(context) ? 7.5.sp : 9.sp,
                  color: tGrey,
                ),
              ),
              SizedBox(height: 2.h),
              Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: () => Navigator.pop(context),
                      child: Container(
                        height: 5.5.h,
                        padding: EdgeInsets.symmetric(horizontal: 15.w),
                        decoration: BoxDecoration(
                          color: Black1Colour.withOpacity(0.06),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          "Cancel".tr(),
                          style: GoogleFonts.mavenPro(
                            fontSize: isTab(context) ? 8.sp : 10.sp,
                            fontWeight: FontWeight.w600,
                            color: Black1Colour,
                          ),
                        ),
                      ),
                    ),
                  ),
                  SizedBox(width: 4.w),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        onConfirm();
                        Navigator.pop(context);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: skite,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14)),
                        padding: EdgeInsets.symmetric(vertical: 1.5.h, horizontal: 2.w),
                      ),
                      child: Text(
                        "Confirm_&_Submit".tr(),
                        style: GoogleFonts.mavenPro(
                          fontSize: isTab(context) ? 9.sp : 11.sp,
                          color: tWhite,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget durationCard({
    required String title,
    required String label1,
    required String label,
    required TextEditingController controller,
    required bool isSubmitted,
    required VoidCallback onSubmit,
    required int maxValue,
  }) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
      padding: EdgeInsets.symmetric(horizontal: isSubmitted ? 8.w : 18.w, vertical: 3.h),
      decoration: BoxDecoration(
        color: tWhite,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: tdropShadow1.withOpacity(0.06),
            blurRadius: 8,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Text(
            title,
            style: GoogleFonts.mavenPro(
              fontSize: isTab(context) ? 11.sp : 13.sp,
              fontWeight: FontWeight.w600,
              color: appPrimaryTextColour,
            ),
          ),
          SizedBox(height: 2.h),
          Container(
            decoration: BoxDecoration(
              color: appBlue50Colour.withOpacity(0.05),
              borderRadius: BorderRadius.circular(12),
            ),
            padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 0.6.h),
            child: SizedBox(
              height: 6.h,
              width: 32.w,
              child: isSubmitted
                  ? Center(
                child: Text(
                  "${controller.text}",
                  style: GoogleFonts.mavenPro(
                    fontSize: isTab(context) ? 19.sp : 21.sp,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              )
                  : TextField(
                controller: controller,
                textAlign: TextAlign.center,
                keyboardType: TextInputType.number,
                style: GoogleFonts.mavenPro(
                  fontSize: isTab(context) ? 19.sp : 21.sp,
                  fontWeight: FontWeight.w500,
                ),
                decoration: const InputDecoration(
                  border: InputBorder.none,
                  isDense: true,
                  contentPadding: EdgeInsets.zero,
                ),
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  MaxValueTextInputFormatter(maxValue),
                ],
              ),
            ),
          ),
          SizedBox(height: 1.5.h),
          isSubmitted
              ? Text(
              label1,
              style: GoogleFonts.mavenPro(
                fontWeight: FontWeight.w600,
                color: BlackColour,
                fontSize: isTab(context) ? 8.sp : 11.sp,
              ))
              : SizedBox(),
          SizedBox(height: 1.5.h),
          Text(
            label,
            style: GoogleFonts.mavenPro(
              fontWeight: FontWeight.w500,
              color: Black1Colour,
              fontSize: isTab(context) ? 8.sp : 10.sp,
            ),
          ),
          SizedBox(height: 2.h),
          if (!isSubmitted)
            ElevatedButton(
              onPressed: onSubmit,
              style: ElevatedButton.styleFrom(
                backgroundColor: skite,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                padding: EdgeInsets.symmetric(horizontal: 18.w, vertical: 1.3.h),
              ),
              child: Text(
                "Submit".tr(),
                style: GoogleFonts.mavenPro(
                  fontSize: isTab(context) ? 10.sp : 12.sp,
                  color: tWhite,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget gradientHeader() {
    final formattedDate = DateFormat('EEEE, d MMMM yyyy').format(selectedDate);
    return Column(
      children: [
        ShaderMask(
          shaderCallback: (bounds) => LinearGradient(colors: appPgradient)
              .createShader(Rect.fromLTWH(0, 0, bounds.width, bounds.height)),
          child: Text(
            "Daily_Sadhana:_Tracker".tr(),
            style: GoogleFonts.signika(
                fontSize: isTab(context) ? 11.sp : 13.sp,
                fontWeight: FontWeight.w500,
                color: Colors.white),
          ),
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            GestureDetector(
              onTap: () => changeDate(-1),
              child: Image.asset(Images.backIcon1, height: 6.h, width: 6.w),
            ),
            SizedBox(width: 2.w),
            Text(
                formattedDate,
                style: TextStyle(
                    color: BlackColour,
                    fontSize: isTab(context) ? 10.sp : 12.sp,
                    fontWeight: FontWeight.w700)),
            SizedBox(width: 4.w),
            GestureDetector(
              onTap: isBeforeToday(selectedDate) ? () => changeDate(1) : null,
              child: Image.asset(
                Images.ForwordIcon,
                height: 2.5.h,
                width: 2.5.w,
                color: isBeforeToday(selectedDate)
                    ? Black12.withOpacity(0.7)
                    : Black12,
              ),
            ),
          ],
        )
      ],
    );
  }

  @override
  void initState() {
    super.initState();
    setState(() {
      isLoading = true;
    });
    fetchHistory();
    chantController.text = chantCount.toString();
  }

  @override
  void dispose() {
    chantController.dispose();
    readingController.dispose();
    hearingController.dispose();
    sevaController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final List<dynamic> chantingDates = sadhanaData?['chanting_dates'] ?? [];
    return ConnectivityWrapper(
      onConnectionRestored: () {
        fetchHistory();
      },
      child: Scaffold(
        backgroundColor: appScaffoldBg,
        body: SingleChildScrollView(
          child: Column(
            children: [
              SizedBox(height: 2.h),
              gradientHeader(),
              SizedBox(height: 1.h),
              SizedBox(height: 1.h),
              Container(
                margin: EdgeInsets.symmetric(horizontal: 3.w, vertical: 3.h),
                padding: EdgeInsets.symmetric(
                  horizontal: isSubmitted ? 7.w : 8.w,
                  vertical: 3.h,
                ),
                decoration: BoxDecoration(
                  color: tWhite,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: tdropShadow1.withOpacity(0.06),
                      blurRadius: 8,
                      spreadRadius: 0,
                      offset: Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    Text(
                      "Your_Chanting_for_Today".tr(),
                      style: GoogleFonts.mavenPro(
                          fontSize: isTab(context) ? 11.sp : 13.sp,
                          fontWeight: FontWeight.w600,
                          color: appPrimaryTextColour),
                    ),
                    SizedBox(height: 2.h),
                    Container(
                      decoration: BoxDecoration(
                        color: appBlue50Colour.withOpacity(0.05),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      padding: EdgeInsets.symmetric(horizontal: 9.w, vertical: 0.6.h),
                      child: SizedBox(
                        height: 6.h,
                        width: 27.w,
                        child: isSubmitted
                            ? Center(
                          child: Text(
                            chantCount.toString(),
                            style: GoogleFonts.mavenPro(
                                fontSize: isTab(context) ? 19.sp : 21.sp,
                                fontWeight: FontWeight.w500),
                          ),
                        )
                            : TextField(
                          controller: chantController,
                          textAlign: TextAlign.center,
                          style: GoogleFonts.mavenPro(
                            fontSize: isTab(context) ? 19.sp : 21.sp,
                            fontWeight: FontWeight.w500,
                          ),
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                            border: InputBorder.none,
                            isDense: true,
                            contentPadding: EdgeInsets.zero,
                          ),
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                            MaxValueTextInputFormatter(108),
                          ],
                          onChanged: (value) {
                            final parsed = int.tryParse(value);
                            if (parsed != null) {
                              setState(() {
                                chantCount = parsed;
                              });
                            }
                          },
                        ),
                      ),
                    ),
                    SizedBox(height: 1.5.h),
                    isSubmitted
                        ? Text(
                      "Hare_Krishna,_your_devotion_has_been_counted!".tr(),
                      style: GoogleFonts.mavenPro(
                          fontWeight: FontWeight.w600,
                          color: BlackColour,
                          fontSize: isTab(context) ? 8.sp : 11.sp),
                    )
                        : SizedBox(),
                    Text(
                      isChantSubmitted
                          ? "Keep_going!_Every_mantra_brings_you_closer_to_Krishna.".tr()
                          : "Enter_chant_count_Manually".tr(),
                      style: GoogleFonts.mavenPro(
                          fontWeight: FontWeight.w500,
                          color: Black1Colour,
                          fontSize: isTab(context) ? 8.sp : 10.sp),
                    ),
                    SizedBox(height: 1.h),
                    if (!isSubmitted)
                      Wrap(
                        spacing: 10,
                        runSpacing: 10,
                        children: List.generate(16, (index) {
                          int value = index + 1;
                          bool isSelected = chantCount == value;
                          return GestureDetector(
                            onTap: () {
                              setState(() {
                                chantCount = value;
                                chantController.text = value.toString();
                              });
                            },
                            child: Padding(
                              padding: EdgeInsets.all(8.0),
                              child: Container(
                                width: 12.w,
                                height: 6.h,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: isSelected ? skite : tGrey300[200],
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Text(
                                  '$value',
                                  style: GoogleFonts.mavenPro(
                                    color: isSelected ? tWhite : tBlack,
                                    fontWeight: FontWeight.w500,
                                    fontSize: isTab(context) ? 10.sp : 12.sp,
                                  ),
                                ),
                              ),
                            ),
                          );
                        }),
                      ),
                    SizedBox(height: 3.h),
                    if (!isSubmitted)
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: skite,
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14)),
                          padding: EdgeInsets.symmetric(horizontal: 18.w, vertical: 1.3.h),
                        ),
                        onPressed: showBottomSheet1,
                        child: Text(
                          "Submit".tr(),
                          style: GoogleFonts.mavenPro(
                              fontSize: isTab(context) ? 10.sp : 12.sp,
                              color: tWhite,
                              fontWeight: FontWeight.w500),
                        ),
                      ),
                  ],
                ),
              ),

              durationCard(
                title: "Enlighten_-_Reading".tr(),
                label1: "Hare_Krishna,_your_spiritual_wisdom_is_growing!".tr(),
                label: isReadingSubmitted
                    ? "Every_page_brings_you_closer_to_understanding_Krishna’s_divine_teachings".tr()
                    : "Reading_Duration".tr()+ " " + "in_minutes".tr(),
                controller: readingController,
                isSubmitted: isReadingSubmitted,
                maxValue: 240,
                onSubmit: () {
                  showBottomSheet(
                    title: "Reading".tr(),
                    controller: readingController,
                    maxValue: 240,
                    onConfirm: () async {
                      final value = int.tryParse(readingController.text) ?? 0;
                      final formattedDate = DateFormat('yyyy-MM-dd HH:mm:ss').format(selectedDate);
                      if (value > 0) {
                        final res = await UserAPI().PostReadingApi(context, value, formattedDate);

                        if (res != null && res['success'] == true) {
                          setState(() {
                            isReadingSubmitted = true;
                            fetchHistory();
                          });
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text('Reading_submitted_successfully!'.tr())),
                          );
                        } else if (res != null && res['message'] != null) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text('Reading_already_recored_for_this_date'.tr())),
                          );
                        } else {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text('Something went wrong. Please try again.'.tr())),
                          );
                        }
                      } else {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              'Please_enter_a_valid_reading_duration_or_eachday_one_reading_only_allowed.'.tr(),
                            ),
                          ),
                        );
                      }
                    },
                  );
                },
              ),

              durationCard(
                title: "Motivation_-_Hearing".tr(),
                label1: "Hare_Krishna,_the_sound_of_devotion_fills_your_heart!".tr(),
                label: isHearingSubmitted
                    ? "Keep_listening_–_Krishna’s_words_guide_every_step".tr()
                    : "Hearing_Duration".tr()+ " "+ "in_minutes".tr(),
                controller: hearingController,
                isSubmitted: isHearingSubmitted,
                maxValue: 240,
                onSubmit: () {
                  showBottomSheet(
                    title: "Hearing".tr(),
                    controller: hearingController,
                    maxValue: 240,
                    onConfirm: () async {
                      final value = int.tryParse(hearingController.text) ?? 0;
                      final formattedDate = DateFormat('yyyy-MM-dd HH:mm:ss').format(selectedDate);
                      if (value > 0) {
                        final res = await UserAPI().PostMotivationApi(context, value, formattedDate);

                        if (res != null && res['success'] == true) {
                          setState(() {
                            isHearingSubmitted = true;
                            fetchHistory();
                          });
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text('Hearing_submitted_successfully!'.tr())),
                          );
                        } else if (res != null && res['message'] != null) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text('Hearing_already_recored_for_this_date'.tr())),
                          );
                        } else {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text('Something went wrong. Please try again.'.tr())),
                          );
                        }
                      } else {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              'Please_enter_a_valid_Hearing_duration_or_eachday_one_Hearing_only_allowed.'.tr(),
                            ),
                          ),
                        );
                      }
                    },
                  );
                },
              ),

              durationCard(
                title: "Contribution_-_Seva".tr(),
                label1: "Hare_Krishna,_every_act_of_service_pleases_the_Lord".tr(),
                label: isSevaSubmitted
                    ? "Your_selfless_seva_is_a_light_for_the_community.".tr()
                    : "Seva_Duration".tr() + " "+ "in_minutes".tr(),
                controller: sevaController,
                isSubmitted: isSevaSubmitted,
                maxValue: 600,
                onSubmit: () {
                  showBottomSheet(
                    title: "Seva".tr(),
                    controller: sevaController,
                    maxValue: 600,
                    onConfirm: () async {
                      final value = int.tryParse(sevaController.text) ?? 0;
                      final formattedDate = DateFormat('yyyy-MM-dd HH:mm:ss').format(selectedDate);
                      if (value > 0) {
                        final res = await UserAPI().PostSevaApi(context, value, formattedDate);

                        if (res != null && res['success'] == true) {
                          setState(() {
                            isSevaSubmitted = true;
                            fetchHistory();
                          });
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text('Seva_submitted_successfully!'.tr())),
                          );
                        } else if (res != null && res['message'] != null) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text('Seva_already_recored_for_this_date'.tr())),
                          );
                        } else {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text('Something went wrong. Please try again.'.tr())),
                          );
                        }
                      } else {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              'Please_enter_a_valid_Seva_duration_or_eachday_one_Seva_only_allowed.'.tr(),
                            ),
                          ),
                        );
                      }
                    },
                  );
                },
              ),

              Row(
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 4.w),
                    child: RichText(
                      text: TextSpan(
                        text: 'Recent_Chanting_History'.tr(),
                        style: GoogleFonts.mavenPro(
                          fontSize: isTab(context) ? 10.sp : 12.sp,
                          color: Colors.black,
                          fontWeight: FontWeight.w600,
                        ),
                        children: [
                          TextSpan(
                            text: '(Last_3_Days)'.tr(),
                            style: GoogleFonts.mavenPro(
                              fontSize: isTab(context) ? 9.sp : 10.sp,
                              color: Colors.grey,
                              fontWeight: FontWeight.w400,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 1.h),

              ListView.builder(
                shrinkWrap: true,
                physics: NeverScrollableScrollPhysics(),
                itemCount: chantingDates.length > 3 ? 3 : chantingDates.length,
                itemBuilder: (context, index) {
                  final day = chantingDates[index];
                  final date = day['date'] ?? '';
                  final entries = day['entries'] as List<dynamic>;

                  return Padding(
                    padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.h),
                    child: Container(
                      width: double.infinity,
                      padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
                      decoration: BoxDecoration(
                        color: Colors.grey[100],
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            date,
                            style: GoogleFonts.mavenPro(
                              fontSize: isTab(context) ? 10.sp : 12.sp,
                              fontWeight: FontWeight.w600,
                              color: hhh,
                            ),
                          ),
                          Divider(
                            color: skite.withOpacity(0.5),
                            thickness: 0.3,
                          ),
                          SizedBox(height: 1.h),
                          ...entries.map<Widget>((entry) {
                            String getStaticLabel(String title) {
                              switch (title.toLowerCase()) {
                                case 'chanting':
                                  return 'Chanting'.tr();
                                case 'enlighten - reading':
                                  return 'Enlighten_-_Reading'.tr();
                                case 'motivation - hearing':
                                  return 'Motivation_-_Hearing'.tr();
                                case 'contribution - seva':
                                  return 'contribution_-_seva'.tr();
                                default:
                                  return title;
                              }
                            }

                            return Padding(
                              padding: EdgeInsets.symmetric(vertical: 0.6.h),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    getStaticLabel(entry['title'] ?? ''),
                                    style: GoogleFonts.mavenPro(
                                      fontSize: isTab(context) ? 9.sp : 12.sp,
                                      color: Black1Colour,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                  Text(
                                    entry['value'] ?? '',
                                    style: GoogleFonts.mavenPro(
                                      fontSize: isTab(context) ? 9.sp : 12.sp,
                                      color: Black1Colour,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }).toList(),
                        ],
                      ),
                    ),
                  );
                },
              ),

              SizedBox(height: 2.h),
              InkWell(
                onTap: () {
                  Estu.navigateTo(context, ChantingHistoryPage());
                },
                child: Center(
                  child: Container(
                    padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 1.5.h),
                    decoration: BoxDecoration(
                      color: tBlue.withOpacity(0.06),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      "View_History".tr(),
                      style: GoogleFonts.mavenPro(
                        fontSize: isTab(context) ? 9.sp : 10.sp,
                        fontWeight: FontWeight.w500,
                        color: Colors.blue,
                      ),
                    ),
                  ),
                ),
              ),
              SizedBox(height: 2.h),
              Padding(
                padding: EdgeInsets.only(left: 3.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Chant_&_Be_Happy.".tr(),
                      style: GoogleFonts.mavenPro(
                        fontSize: isTab(context) ? 25.sp : 27.sp,
                        fontWeight: FontWeight.w900,
                        color: BlackColour.withOpacity(0.1),
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      "Krishna's_name_brings_peace_and_joy.".tr(),
                      style: GoogleFonts.mavenPro(
                        fontSize: isTab(context) ? 16.sp : 18.sp,
                        fontWeight: FontWeight.w400,
                        color: BlackColour.withOpacity(0.1),
                      ),
                    )
                  ],
                ),
              ),
              SizedBox(
                height: 2.h,
              )
            ],
          ),
        ),
      ),
    );
  }
}

class MaxValueTextInputFormatter extends TextInputFormatter {
  final int max;

  MaxValueTextInputFormatter(this.max);

  @override
  TextEditingValue formatEditUpdate(
      TextEditingValue oldValue,
      TextEditingValue newValue,
      ) {
    if (newValue.text.isEmpty) return newValue;

    final int? value = int.tryParse(newValue.text);
    if (value == null) return oldValue;

    if (value > max) {
      return oldValue;
    }
    return newValue;
  }
}