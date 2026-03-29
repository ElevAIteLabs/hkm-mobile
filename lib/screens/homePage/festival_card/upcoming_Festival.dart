import 'package:cached_network_image/cached_network_image.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:figma_squircle/figma_squircle.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:sizer/sizer.dart';
import '../../../api_service/user_api_service.dart';
import '../../../constants/constants.dart';
import '../../../constants/imageConstant.dart';
import '../../../globalwidget/global_text.dart';
import '../../responsive.dart';
import '../upcomingFestivels/festival_details.dart';

import '../upcomingFestivels/statemanager.dart'; // Import FestivalStateManager

class UpcomingFestivalCard extends StatelessWidget {
  final Map<String, dynamic> festival;

  const UpcomingFestivalCard({
    Key? key,
    required this.festival,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final String image = festival['image'] ?? "";
    final String title = festival['title'] ?? '';
    final String dateTime = festival['date'] ?? '';
    final String duration = "${festival['duration']}";
    final String location = festival['location'] ?? '';
    final String festivalId = festival['id'].toString();
    final ValueNotifier<bool> isInterestedNotifier = FestivalStateManager()
        .getIsInterestedNotifier(
            festivalId, festival['is_interested'] ?? false);
    final ValueNotifier<bool> isLoadingNotifier =
        FestivalStateManager().getIsLoadingNotifier(festivalId);

    return Padding(
      padding: EdgeInsets.only(bottom: 8.0),
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => FestivalDetailPage(festivalData: festival),
            ),
          );
        },
        child: Container(
          width: 85.w,
          //height: 28.h,
          decoration: ShapeDecoration(
            shape: SmoothRectangleBorder(
              borderRadius: SmoothBorderRadius(
                cornerRadius: isTab(context) ? 10 : 20,
                cornerSmoothing: 1.0,
              ),
            ),
            shadows: [
              BoxShadow(
                color: Black12,
                blurRadius: 5,
                offset: Offset(0, 3),
              ),
            ],
          ),
          child: Padding(
            padding: EdgeInsets.only(right: 1.w),
            child: Stack(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: SizedBox.expand(
                    // ⬅️ Ensures image fills the available space
                    child: (image == null || image.isEmpty)
                        ? Container(
                            color: tGrey300.shade300,
                            child: Icon(
                              Icons.broken_image,
                              size: 38.sp,
                              color: Colors.grey,
                            ),
                          )
                        :  CachedNetworkImage(
            imageUrl: image,
            fit: BoxFit.cover,
            placeholder: (context, url) => Container(
              color: tGrey300.shade300,
              child: const Center(child: CircularProgressIndicator()),
            ),
            errorWidget: (context, url, error) => Container(
              color: tGrey300.shade300,
              child: Icon(
                Icons.broken_image,
                size: 38.sp,
                color: tGrey300,
              ),
            ),
          ),
                  ),
                ),
                Positioned(
                  bottom: 0,
                  left: 0,
                  right: 0,
                  height: 11.h,
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius:
                          BorderRadius.vertical(bottom: Radius.circular(16)),
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          appText.withOpacity(0.2),
                          appText.withOpacity(0.2),
                          appText.withOpacity(0.5),
                        ],
                      ),
                    ),
                  ),
                ),
                Positioned(
                  bottom: 1.5.h,
                  left: 1.5.w,
                  right: 1.5.w,
                  child: Column(

                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.  start,
                    children: [
                      TextWidget(
                        text: title,
                        fontSize: isTab(context) ? 10.sp : 12.sp,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        fontWeight: FontWeight.w700,
                        color: appWhiteColour,
                        fontFamily: AppFontFamily.mavenPro,
                      ),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                              
                                Row(
                                  children: [
                                    Image.asset(
                                      Images.calender,
                                      width: 10.sp,
                                      height: 10.sp,
                                      color: appWhiteColour,
                                    ),
                                    SizedBox(width: 0.5.w),
                                    TextWidget(
                                      text: dateTime,
                                      fontSize: isTab(context) ? 8.sp : 10.sp,
                                      fontWeight: FontWeight.w500,
                                      color: appWhiteColour,
                                    ),
                                    SizedBox(width: 2.w),
                                    Icon(Icons.access_time,
                                        size: 11.sp, color: appWhiteColour),
                                    SizedBox(width: 0.5.w),
                                    TextWidget(
                                      text: duration,
                                      fontSize: isTab(context) ? 8.sp : 10.sp,
                                      fontWeight: FontWeight.w500,
                                      color: appWhiteColour,
                                    ),
                                  ],
                                ),
                                SizedBox(height: 0.6.h),
                                Row(
                                  children: [
                                    Image.asset(
                                      Images.location1,
                                      width: 10.sp,
                                      height: 10.sp,
                                      color: appWhiteColour,
                                    ),
                                    SizedBox(width: 4),
                                    Flexible(
                                      child: TextWidget(
                                        text: location,
                                        fontSize: isTab(context) ? 8.sp : 10.sp,
                                        fontWeight: FontWeight.w500,
                                        color: appWhiteColour,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          ValueListenableBuilder<bool>(
                            valueListenable: isInterestedNotifier,
                            builder: (context, isInterested, child) {
                              return ValueListenableBuilder<bool>(
                                valueListenable: isLoadingNotifier,
                                builder: (context, isLoading, child) {
                                  return GestureDetector(
                                    onTap: isLoading
                                        ? null
                                        : () async {
                                            isLoadingNotifier.value = true;
                                            isInterestedNotifier.value =
                                                !isInterestedNotifier.value;
                                            final response = await UserAPI()
                                                .FestivelinterestedApi(
                                                    context, festivalId);
                                            if (response != null &&
                                                response['success'] == true) {
                                              ScaffoldMessenger.of(context)
                                                  .showSnackBar(
                                                SnackBar(
                                                    content: Text(
                                                        'Preference updated successfully')),
                                              );
                                            } else {
                                              isInterestedNotifier.value =
                                                  !isInterestedNotifier.value;
                                              ScaffoldMessenger.of(context)
                                                  .showSnackBar(
                                                SnackBar(
                                                    content: Text(
                                                        'Failed to update preference')),
                                              );
                                            }
                                            isLoadingNotifier.value = false;
                                          },
                                    child: Container(
                                      height: 4.h,
                                      padding:
                                          EdgeInsets.symmetric(horizontal: 3.w),
                                      decoration: BoxDecoration(
                                        gradient: LinearGradient(
                                          colors: isInterested
                                              ? appPgradient
                                              : appPgradient1,
                                          begin: Alignment.centerLeft,
                                          end: Alignment.centerRight,
                                        ),
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                      alignment: Alignment.center,
                                      child: isLoading
                                          ? Padding(
                                            padding: const EdgeInsets.all(8.0),
                                            child: CircularProgressIndicator(
                                                valueColor:
                                                    AlwaysStoppedAnimation<Color>(
                                                        appWhiteColour),
                                                strokeWidth: 2,
                                                
                                              ),
                                          )
                                          : isInterested
                                          ? Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Text(
                                            "Interested".tr(),
                                            style: GoogleFonts.mavenPro(
                                              fontSize: isTab(context) ? 8.sp : 10.sp,
                                              fontWeight: FontWeight.w500,
                                              color: appWhiteColour,
                                            ),
                                          ),
                                          SizedBox(width: 4),
                                          Icon(
                                            Icons.check_circle,
                                            color: appWhiteColour,
                                            size: isTab(context) ? 12.sp : 14.sp,
                                          ),
                                        ],
                                      )
                                          : Text(
                                        "Interested".tr(),
                                        style: GoogleFonts.mavenPro(
                                          fontSize: isTab(context) ? 8.sp : 10.sp,
                                          fontWeight: FontWeight.w500,
                                          color: appWhiteColour,
                                        ),
                                      )

                                    ),
                                  );
                                },
                              );
                            },
                          ),
                        ],
                      ),
                    ],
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
