
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:hkmcommunity.app/screens/profilepage/other_user/other_profile.dart';
import 'package:sizer/sizer.dart';

import '../../../constants/constants.dart';
import '../../../globla_function/globalFunctions.dart';
import '../../responsive.dart';

class LeaderboardContainer extends StatefulWidget {
  final List<dynamic> entries;

  const LeaderboardContainer({super.key, required this.entries});

  @override
  _LeaderboardContainerState createState() => _LeaderboardContainerState();
}

class _LeaderboardContainerState extends State<LeaderboardContainer> {
  bool showAll = false;

  @override
  Widget build(BuildContext context) {
    // Determine how many items to show
    final itemsToShow = showAll ? widget.entries : widget.entries.take(10).toList();
    final hasMoreItems = widget.entries.length > 10;

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: appWhiteColour,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: BoxshadowColour,
            blurRadius: 6,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: PurpleYellow,
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
          ),
          borderRadius: const BorderRadius.all(Radius.circular(24)),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
        child: Column(
          children: [
            ListView.separated(
              physics: const NeverScrollableScrollPhysics(),
              shrinkWrap: true,
              itemCount: itemsToShow.length,
              separatorBuilder: (_, __) => SizedBox(height: 2.h),
              itemBuilder: (context, index) {
                final entry = itemsToShow[index];
                return InkWell(
                  onTap: () {
                    Estu.navigateTo(context, OtherProfileScreen(userId: entry['userId']));
                  },
                  child: Row(
                    children: [
                      Container(
                        width: isTab(context) ? 10.w : 8.w,
                        child: Text(
                          "${entry['rank']}${entry['rank'] == 1 ? 'st' : entry['rank'] == 2 ? 'nd' : entry['rank'] == 3 ? 'rd' : 'th'}",
                          style: TextStyle(
                            color: appWhiteColour,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      SizedBox(width: 2.w),
                    //  import 'package:cached_n,etwork_image/cached_network_image.dart';

Container(
  width: isTab(context) ? 30 : 44,
  height: isTab(context) ? 30 : 44,
  decoration: BoxDecoration(
    color: appWhiteColour, // Your desired background color
    shape: BoxShape.circle,
  ),
  child: ClipOval(
    child: CachedNetworkImage(
      imageUrl: entry['profileAvatar'] ?? "",
      width: isTab(context) ? 30 : 44,
      height: isTab(context) ? 30 : 44,
      fit: BoxFit.cover,
      placeholder: (context, url) => Center(
        child: SizedBox(
          width: isTab(context) ? 20 : 24,
          height: isTab(context) ? 20 : 24,
          child: CircularProgressIndicator(
            strokeWidth: 2.5,
            valueColor: AlwaysStoppedAnimation<Color>(blue.withOpacity(0.5)),
          ),
        ),
      ),
      errorWidget: (context, url, error) => Center(
        child: Icon(
          Icons.person,
          size: isTab(context) ? 30 : 32,
          color: blue.withOpacity(0.5),
        ),
      ),
    ),
  ),
),

                      SizedBox(width: 2.5.w),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              entry['name'],
                              style: TextStyle(
                                color: appWhiteColour,
                                fontWeight: FontWeight.bold,
                                fontSize: isTab(context) ? 10.sp : 10.sp,
                              ),
                            ),
                            // Text(
                            //   'Chanting Seva',
                            //   style: TextStyle(
                            //     color: index == 2 ? Colors.white70 : appWhiteColour,
                            //     fontSize: isTab(context) ? 6.sp : 8.sp,
                            //   ),
                            // ),
                          ],
                        ),
                      ),
                      Text(
                        "${entry['totalChantings']}pts",
                        style: TextStyle(
                          color: appWhiteColour,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
            // Show "View All" or "View Less" button if there are more than 10 items
            if (hasMoreItems) ...[
              SizedBox(height: 2.h),
              InkWell(
                onTap: () {
                  setState(() {
                    showAll = !showAll;
                  });
                },
                child: Container(
                  padding: EdgeInsets.symmetric(vertical: 1.h, horizontal: 4.w),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: appWhiteColour.withOpacity(0.3),
                      width: 1,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        showAll ? 'View Less' : 'View All',
                        style: TextStyle(
                          color: appWhiteColour,
                          fontWeight: FontWeight.w600,
                          fontSize: isTab(context) ? 8.sp : 9.sp,
                        ),
                      ),
                      SizedBox(width: 1.w),
                      Icon(
                        showAll ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
                        color: appWhiteColour,
                        size: isTab(context) ? 16 : 18,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}