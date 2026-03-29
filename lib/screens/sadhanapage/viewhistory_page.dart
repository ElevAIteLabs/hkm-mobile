import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:sizer/sizer.dart';
import 'package:table_calendar/table_calendar.dart';

import '../../api_service/user_api_service.dart';
import '../../constants/constants.dart';
import '../../constants/imageConstant.dart';
import '../responsive.dart';

class ChantingHistoryPage extends StatefulWidget {
  const ChantingHistoryPage({Key? key}) : super(key: key);

  @override
  _ChantingHistoryPageState createState() => _ChantingHistoryPageState();
}

class _ChantingHistoryPageState extends State<ChantingHistoryPage> {
  DateTime currentMonth = DateTime.now();
  List<Map<String, dynamic>> historyData = [];
  List<Map<String, dynamic>> allMonthData = []; // Store all data for calendar view
  bool isLoading = false;
  bool hasMoreData = true;
  int currentOffset = 0;
  final ScrollController _scrollController = ScrollController();

  String filter = 'Filled';

  @override
  void initState() {
    super.initState();
    fetchHistory(reset: true);
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels == _scrollController.position.maxScrollExtent) {
      if (!isLoading && hasMoreData) {
        fetchHistory();
      }
    }
  }

  DateTime? parseDateString(String dateStr) {
    try {
      // Try parsing ISO format first (2025-07-02)
      return DateTime.parse(dateStr);
    } catch (e) {
      try {
        // Try parsing format like "July 02, 2025"
        return DateFormat('MMMM dd, yyyy').parse(dateStr);
      } catch (e2) {
        try {
          // Try parsing format like "2 July 2025"
          return DateFormat('d MMMM yyyy').parse(dateStr);
        } catch (e3) {
          try {
            // Try parsing format like "July 2, 2025" (without leading zero)
            return DateFormat('MMMM d, yyyy').parse(dateStr);
          } catch (e4) {
            print('Could not parse date: $dateStr');
            return null;
          }
        }
      }
    }
  }

  int getFilterValue() {
    switch (filter) {
      case 'Filled':
        return 1;
      case 'Missed':
        return 2;
      default:
        return 0; // All
    }
  }

  Future<void> fetchAllMonthData() async {
    try {
      // Fetch filled data first
      final filledResponse = await UserAPI().SadhanaHistroyApi(
        context,
        year: currentMonth.year,
        month: currentMonth.month,
        offset: 0,
        filter: 1, // Get filled data
      );

      // Fetch missed data
      final missedResponse = await UserAPI().SadhanaHistroyApi(
        context,
        year: currentMonth.year,
        month: currentMonth.month,
        offset: 0,
        filter: 2, // Get missed data
      );

      List<Map<String, dynamic>> newData = [];

      // Process filled data
      if (filledResponse != null && filledResponse['success'] == true) {
        for (var day in filledResponse['chanting_dates']) {
          String date = day['date'];
          List entries = day['entries'];

          List<Map<String, String>> formattedEntries = entries.map<Map<String, String>>((entry) {
            return {
              'title': entry['title'].toString(),
              'value': entry['value'].toString(),
            };
          }).toList();

          newData.add({
            'date': date,
            'entries': formattedEntries,
          });
        }
      }

      // Process missed data (add dates with empty entries)
      if (missedResponse != null && missedResponse['success'] == true) {
        for (var day in missedResponse['chanting_dates']) {
          String date = day['date'];

          // Check if this date already exists in newData (from filled response)
          bool dateExists = newData.any((data) => data['date'] == date);

          if (!dateExists) {
            // Add missed date with empty entries
            newData.add({
              'date': date,
              'entries': <Map<String, String>>[],
            });
          }
        }
      }

      setState(() {
        allMonthData = newData;
      });
    } catch (e) {
      print('Error fetching all month data: $e');
    }
  }

  Future<void> fetchHistory({bool reset = false}) async {
    if (isLoading) return;

    setState(() {
      isLoading = true;
      if (reset) {
        currentOffset = 0;
        historyData.clear();
        hasMoreData = true;
      }
    });

    // Always fetch all month data for calendar view when resetting
    if (reset) {
      await fetchAllMonthData();
    }

    try {
      final response = await UserAPI().SadhanaHistroyApi(
        context,
        year: currentMonth.year,
        month: currentMonth.month,
        offset: currentOffset,
        filter: getFilterValue(),
      );

      if (response != null && response['success'] == true) {
        List<Map<String, dynamic>> newData = [];

        for (var day in response['chanting_dates']) {
          String date = day['date'];
          List entries = day['entries'];

          List<Map<String, String>> formattedEntries = entries.map<Map<String, String>>((entry) {
            return {
              'title': entry['title'].toString(),
              'value': entry['value'].toString(),
            };
          }).toList();

          newData.add({
            'date': date,
            'entries': formattedEntries,
          });
        }

        setState(() {
          if (reset) {
            historyData = newData;
          } else {
            historyData.addAll(newData);
          }
          currentOffset += 1;
          hasMoreData = newData.length == 10; // Assuming 10 items per page
          isLoading = false;
        });
      } else {
        setState(() {
          isLoading = false;
          hasMoreData = false;
        });
      }
    } catch (e) {
      print('Error fetching history: $e');
      setState(() {
        isLoading = false;
      });
    }
  }

  bool isFilled(List<Map<String, String>> entries) {
    List<String> requiredKeys = [
      'Chanting',
      'Enlighten - Reading',
      'Motivation - Hearing',
      'Contribution - Seva'
    ];

    List<String> entryTitles = entries.map((e) => e['title']!).toList();
    return requiredKeys.every((key) => entryTitles.contains(key));
  }

  // Get the completion count for a specific date
  int getCompletionCount(DateTime date) {
    String dateStr = DateFormat('yyyy-MM-dd').format(date);
    List<String> requiredKeys = [
      'Chanting',
      'Enlighten - Reading',
      'Motivation - Hearing',
      'Contribution - Seva'
    ];

    // Find the data for this date
    var dayData = allMonthData.firstWhere(
          (data) {
        DateTime? parsedDate = parseDateString(data['date']);
        if (parsedDate != null) {
          return DateFormat('yyyy-MM-dd').format(parsedDate) == dateStr;
        }
        return false;
      },
      orElse: () => {'entries': <Map<String, String>>[]},
    );

    List<Map<String, String>> entries = List<Map<String, String>>.from(dayData['entries'] ?? []);
    List<String> entryTitles = entries.map((e) => e['title']!).toList();

    // Count how many required activities are completed
    int completedCount = 0;
    for (String key in requiredKeys) {
      if (entryTitles.contains(key)) {
        completedCount++;
      }
    }

    return completedCount;
  }

  // Get the status of a specific date for calendar display
  String getDateStatus(DateTime date) {
    int completedCount = getCompletionCount(date);

    if (completedCount == 4) {
      return 'filled'; // Green - all activities completed
    } else if (completedCount > 0) {
      return 'partial'; // Yellow - partially completed
    } else {
      return 'missed'; // Red - no activities completed
    }
  }

  Widget _buildFilterTabRow() {
    List<String> filterOptions = [ 'Filled', 'Missed'];

    return Padding(
      padding: EdgeInsets.symmetric(vertical: 1.h, horizontal: 0.5.w),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: filterOptions.map((f) {
          final isSelected = filter == f;
          return GestureDetector(
            onTap: () {
              setState(() {
                filter = f;
              });
              fetchHistory(reset: true);
            },
            child: Container(
              margin: EdgeInsets.symmetric(horizontal: 1.w),
              padding: EdgeInsets.symmetric(horizontal: 3.w, vertical: 0.5.h),
              decoration: BoxDecoration(
                color: isSelected ? skite : Colors.transparent,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: isSelected ? Colors.transparent : appBordarColor,
                ),
              ),
              child: Text(
                f,
                style: GoogleFonts.mavenPro(
                  fontWeight: isSelected ? FontWeight.w500 : FontWeight.w400,
                  fontSize: isTab(context) ? 8.sp : 10.sp,
                  color: isSelected ? tWhite : Black1Colour,
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildCalendarView() {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.h),
      padding: EdgeInsets.all(3.w),
      decoration: BoxDecoration(
        color: tWhite,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [BoxShadow(blurRadius: 4, color: tGrey300.withOpacity(0.1))],
      ),
      child: TableCalendar(
        firstDay: DateTime(currentMonth.year, currentMonth.month, 1),
        lastDay: DateTime(currentMonth.year, currentMonth.month + 1, 0),
        focusedDay: currentMonth,
        currentDay: null,
        headerVisible: false,
        calendarFormat: CalendarFormat.month,
        startingDayOfWeek: StartingDayOfWeek.monday,
        calendarStyle: CalendarStyle(
          outsideDaysVisible: false,
          weekendTextStyle: GoogleFonts.mavenPro(
            fontSize: 10.sp,
            color: BlackColour,
          ),
          defaultTextStyle: GoogleFonts.mavenPro(
            fontSize: 10.sp,
            color: BlackColour,
          ),
          todayTextStyle: GoogleFonts.mavenPro(
            fontSize: 10.sp,
            color: tWhite,
            fontWeight: FontWeight.bold,
          ),
          todayDecoration: BoxDecoration(
            color: Colors.blue,
            shape: BoxShape.circle,
          ),
        ),
        daysOfWeekStyle: DaysOfWeekStyle(
          weekdayStyle: GoogleFonts.mavenPro(
            fontSize: 9.sp,
            fontWeight: FontWeight.w500,
            color: tGrey300,
          ),
          weekendStyle: GoogleFonts.mavenPro(
            fontSize: 9.sp,
            fontWeight: FontWeight.w500,
            color: tGrey300,
          ),
        ),
        calendarBuilders: CalendarBuilders(
          defaultBuilder: (context, day, focusedDay) {
            String status = getDateStatus(day);
            Color backgroundColor;
            Color textColor;

            if (status == 'filled') {
              backgroundColor = Colors.green;
              textColor = tWhite;
            } else if (status == 'partial') {
              backgroundColor = Colors.yellow[700]!; // Yellow for partial completion
              textColor = tWhite;
            } else {
              // Missed - all red
              backgroundColor = Colors.red.withOpacity(0.8);
              textColor = tWhite;
            }

            return Container(
              margin: EdgeInsets.all(2),
              decoration: BoxDecoration(
                color: backgroundColor,
                shape: BoxShape.circle,
              ),
              child: Center(
                child: Text(
                  '${day.day}',
                  style: GoogleFonts.mavenPro(
                    fontSize: 10.sp,
                    color: textColor,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            );
          },
          todayBuilder: (context, day, focusedDay) {
            String status = getDateStatus(day);
            Color backgroundColor;

            if (status == 'filled') {
              backgroundColor = Colors.green;
            } else if (status == 'partial') {
              backgroundColor = Colors.yellow[700]!; // Yellow for partial completion
            } else {
              backgroundColor = Colors.red;
            }

            return Container(
              margin: EdgeInsets.all(2),
              decoration: BoxDecoration(
                color: backgroundColor,
                shape: BoxShape.circle,
                border: Border.all(color: Colors.blue.withOpacity(0.5), width: 2),
              ),
              child: Center(
                child: Text(
                  '${day.day}',
                  style: GoogleFonts.mavenPro(
                    fontSize: 10.sp,
                    color: tWhite,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildLegend() {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.h),
      padding: EdgeInsets.all(3.w),
      decoration: BoxDecoration(
        color: tWhite,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [BoxShadow(blurRadius: 4, color: tGrey300.withOpacity(0.1))],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          Row(
            children: [
              Container(
                width: 4.w,
                height: 4.w,
                decoration: BoxDecoration(
                  color: Colors.green,
                  shape: BoxShape.circle,
                ),
              ),
              SizedBox(width: 2.w),
              Text(
                'Completed',
                style: GoogleFonts.mavenPro(
                  fontSize: 10.sp,
                  color: BlackColour,
                ),
              ),
            ],
          ),
          Row(
            children: [
              Container(
                width: 4.w,
                height: 4.w,
                decoration: BoxDecoration(
                  color: Colors.yellow[700],
                  shape: BoxShape.circle,
                ),
              ),
              SizedBox(width: 2.w),
              Text(
                'Partial',
                style: GoogleFonts.mavenPro(
                  fontSize: 10.sp,
                  color: BlackColour,
                ),
              ),
            ],
          ),
          Row(
            children: [
              Container(
                width: 4.w,
                height: 4.w,
                decoration: BoxDecoration(
                  color: Colors.red,
                  shape: BoxShape.circle,
                ),
              ),
              SizedBox(width: 2.w),
              Text(
                'Missed',
                style: GoogleFonts.mavenPro(
                  fontSize: 10.sp,
                  color: BlackColour,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void changeMonth(int offset) {
    final newMonth = DateTime(currentMonth.year, currentMonth.month + offset);
    final now = DateTime.now();

    if (newMonth.isBefore(DateTime(now.year, now.month + 1))) {
      setState(() {
        currentMonth = newMonth;
      });
      fetchHistory(reset: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final monthLabel = DateFormat('MMMM yyyy').format(currentMonth);

    // Determine whether to show forward icon
    final isBeforeCurrentMonth = DateTime(currentMonth.year, currentMonth.month)
        .isBefore(DateTime(DateTime.now().year, DateTime.now().month));

    return Scaffold(
      backgroundColor: appBackgroundColour,
      appBar: AppBar(
        backgroundColor: appBackgroundColour,
        scrolledUnderElevation: 0,
        leading: Padding(
          padding: EdgeInsets.all(8.0),
          child: InkWell(
            onTap: () => Navigator.pop(context),
            child: Image.asset(
              Images.appBar,
              height: 3.h,
              width: 3.w,
            ),
          ),
        ),
        title: Text(
          'Chanting_History'.tr(),
          style: GoogleFonts.signika(
            fontSize: isTab(context) ? 16 : 18,
            fontWeight: FontWeight.w600,
            color: tBlack1,
          ),
        ),
        actions: [],
      ),
      body: SizedBox.expand(
        child: Column(
          children: [
            Container(
              padding: EdgeInsets.symmetric(horizontal: 3.w),
              decoration: BoxDecoration(
                color: tWhite,
                boxShadow: [
                  BoxShadow(
                    color: BlackColour.withOpacity(0.04),
                    blurRadius: 4,
                    offset: Offset(0, 2),
                  ),
                ],
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  SizedBox(width: 3.w),
                  GestureDetector(
                    onTap: () => changeMonth(-1),
                    child: Image.asset(
                      Images.backIcon1,
                      height: 6.h,
                      width: 6.w,
                    ),
                  ),
                  SizedBox(width: 3.w),
                  Text(
                    monthLabel,
                    style: GoogleFonts.mavenPro(
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  SizedBox(width: 4.w),
                  GestureDetector(
                    onTap: isBeforeCurrentMonth ? () => changeMonth(1) : null,
                    child: Opacity(
                      opacity: isBeforeCurrentMonth ? 1.0 : 0.0,
                      child: Image.asset(
                        Images.ForwordIcon,
                        height: 2.5.h,
                        width: 2.5.w,
                        color: Black12.withOpacity(isBeforeCurrentMonth ? 0.7 : 1.0),
                      ),
                    ),
                  ),
                  SizedBox(width: 3.w),
                ],
              ),
            ),
            Expanded(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 0.w, vertical: 2.h),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.start,
                      children: [
                        _buildFilterTabRow(),
                      ],
                    ),
                    SizedBox(height: 2.h),
                    Expanded(
                      child: filter == 'Missed'
                          ? Column(
                        children: [
                          _buildCalendarView(),
                          _buildLegend(),
                          Expanded(
                            child: isLoading && historyData.isEmpty
                                ? Center(
                              child: CircularProgressIndicator(),
                            )
                                : historyData.isEmpty
                                ? Center(
                              child: Text(
                                'No_records'.tr(),
                                style: GoogleFonts.mavenPro(color: tGrey300),
                              ),
                            )
                                : ListView.builder(
                              controller: _scrollController,
                              itemCount: historyData.length + (hasMoreData ? 1 : 0),
                              itemBuilder: (_, i) {
                                if (i == historyData.length) {
                                  return Center(
                                    child: Padding(
                                      padding: EdgeInsets.all(2.h),
                                      child: CircularProgressIndicator(),
                                    ),
                                  );
                                }

                                final dayData = historyData[i];
                                final dateStr = dayData['date'] as String;
                                final entries = dayData['entries'] as List<Map<String, String>>;
                                return _buildDayCard(dateStr, entries);
                              },
                            ),
                          ),
                        ],
                      )
                          : isLoading && historyData.isEmpty
                          ? Center(
                        child: CircularProgressIndicator(),
                      )
                          : historyData.isEmpty
                          ? Center(
                        child: Text(
                          'No_records'.tr(),
                          style: GoogleFonts.mavenPro(color: tGrey300),
                        ),
                      )
                          : ListView.builder(
                        controller: _scrollController,
                        itemCount: historyData.length + (hasMoreData ? 1 : 0),
                        itemBuilder: (_, i) {
                          if (i == historyData.length) {
                            return Center(
                              child: Padding(
                                padding: EdgeInsets.all(2.h),
                                child: CircularProgressIndicator(),
                              ),
                            );
                          }

                          final dayData = historyData[i];
                          final dateStr = dayData['date'] as String;
                          final entries = dayData['entries'] as List<Map<String, String>>;
                          return _buildDayCard(dateStr, entries);
                        },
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

  Widget _buildDayCard(String dateStr, List<Map<String, String>> entries) {
    // Parse the date string or use it directly for display
    DateTime? parsedDate = parseDateString(dateStr);
    String dateLabel;

    if (parsedDate != null) {
      dateLabel = DateFormat('d MMMM yyyy').format(parsedDate);
    } else {
      // If parsing fails, use the original string
      dateLabel = dateStr;
    }

    return Container(
      margin: EdgeInsets.only(bottom: 0.4.h, left: 4.w, right: 4.w),
      padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
      decoration: BoxDecoration(
        color: tWhite,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [BoxShadow(blurRadius: 4, color: tGrey300.withOpacity(0.1))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            dateLabel,
            style: GoogleFonts.mavenPro(
              fontSize: isTab(context) ? 10.sp : 12.sp,
              fontWeight: FontWeight.w600,
              color: hhh,
            ),
          ),
          SizedBox(height: 1.h),
          Divider(height: 0.1, thickness: 0.3, color: hhh.withOpacity(0.5)),
          SizedBox(height: 1.h),
          ...entries.map((entry) {
            return Padding(
              padding: EdgeInsets.symmetric(vertical: 0.1.h),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    entry['title']!,
                    style: GoogleFonts.mavenPro(
                      fontSize: isTab(context) ? 9.sp : 11.sp,
                      fontWeight: FontWeight.w500,
                      color: BlackColour,
                    ),
                  ),
                  Text(
                    entry['value']!,
                    style: GoogleFonts.mavenPro(
                      fontSize: isTab(context) ? 9.sp : 11.sp,
                      fontWeight: FontWeight.w500,
                      color: BlackColour,
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }
}