import 'package:easy_localization/easy_localization.dart';
import 'package:figma_squircle/figma_squircle.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';
import 'package:shimmer/shimmer.dart';
import '../../../constants/constants.dart';
import '../../../constants/imageConstant.dart';
import '../../../globalwidget/global_text.dart';
import '../../responsive.dart';

class UpcomingEventsCard extends StatelessWidget {
  final Map<String, dynamic> event;
  final VoidCallback onTap;

  const UpcomingEventsCard({
    required this.event,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final String image = event['image'] ?? '';
    final String title = event['title'] ?? '';
    final String dateTime = event['dateTime'] ?? '';
    final String duration = "${event['duration']}";
    final String location = event['location'] ?? '';
    final bool isPaid = event['is_paid'] == true;
    final int eventType = event['event_type'] ?? 0;
    final String price = event['amount']?.toString() ?? '0';
    final String type = eventType == 1 ? "Online" : "Offline";

    return Padding(
      padding: EdgeInsets.only(bottom: 1.h),
      child: InkWell(
        onTap: onTap,
        child: Container(
          width: 65.w,
          margin: EdgeInsets.only(),
          decoration: ShapeDecoration(
            shadows: [
              BoxShadow(color: Black12, blurRadius: 5, offset: Offset(0, 3)),
            ],
            color: appWhiteColour,
            shape: SmoothRectangleBorder(
              borderRadius: SmoothBorderRadius(
                cornerRadius: isTab(context) ? 15.sp : 17.sp,
                cornerSmoothing: 0.8,
              ),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Image
              // Image
              Expanded(
                child: Padding(
                  padding: EdgeInsets.all(4.0),
                  child: ClipRRect(
                    borderRadius: BorderRadius.all(Radius.circular(18)),
                    child: (image == null || image.isEmpty)
                        ? Container(
                            width: double.infinity,
                            height: 20.h,
                            color: Colors.grey[300],
                            child:  Icon(
                              Icons.broken_image,
                              size: 35.sp,
                              color: Colors.grey,
                            ),
                          )
                        : Image.network(
                            image,
                            width: double.infinity,
                             height: 20.h,
                            fit: BoxFit. cover,
                            loadingBuilder: (context, child, loadingProgress) {
                              if (loadingProgress == null) return child;
                              return Container(
                                width: double.infinity,
                                height: 20.h,
                                color: tGrey.withOpacity(0.3),
                                child:Container(
                                  width: double.infinity,
                                  height: double.infinity,
                                  color:  tGrey300.shade300,
                                  child: Center(
                                    child:
                                    Container(
                                        width: double.infinity,
                                        height: double.infinity,
                                        color:  tGrey300.shade300,
                                        child: SizedBox()
                                    ),
                                  ),
                                ),
                              );
                            },
                            errorBuilder: (context, error, stackTrace) {
                              return Container(
                                width: double.infinity,
                                color: tGrey.withOpacity(0.3),
                                child:  Icon(
                                  Icons.broken_image,
                                  size: 35.sp,
                                  color: tGrey,
                                ),
                              );
                            },
                          ),
                  ),
                ),
              ),
              Padding(
                padding: EdgeInsets.symmetric( horizontal: 1.5.h),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TextWidget(
                      text: title,
                      overflow: TextOverflow.ellipsis,
                      maxLines: 2,
                      fontSize: isTab(context)?10.sp:11.sp,
                      fontWeight: FontWeight.w600,
                      color: BlackColour,
                    ),
                    SizedBox(height: 0.2.h),
                    Row(
                      children: [
                        Icon(Icons.calendar_month_outlined,
                            size: isTab(context) ? 8.sp : 10.sp, color: Black1Colour),
                        SizedBox(width: 0.9.w),
                        TextWidget(
                          text: dateTime,
                          fontSize: isTab(context) ? 7.sp : 9.sp,
                          fontWeight: FontWeight.w500,
                          color: Black1Colour,
                        ),
                      ],
                    ),
                    SizedBox(height: 0.2.h),
                    Row(
                      children: [
                        Icon(Icons.access_time,
                            size: isTab(context) ? 8.sp : 10.sp, color: Black1Colour),
                        SizedBox(width: 0.7.w),
                        TextWidget(
                          text: "Duration: $duration".tr(), // ✅ Localized
                          fontSize: isTab(context) ? 7.sp : 9.sp,
                          fontWeight: FontWeight.w500,
                          color: Black2,
                          fontFamily: AppFontFamily.mavenPro,
                        ),
                      ],
                    ),
                    SizedBox(height: 0.2.h),
                    Row(
                      children: [
                        Icon(Icons.location_on,
                            size: isTab(context) ? 8.sp : 10.sp, color: Black1Colour),
                        SizedBox(width: 0.7.w),
                        Container(
                          width: 50.w,
                          child: TextWidget(
                            text: location,
                            fontSize: isTab(context) ? 8.sp : 9.sp,
                            fontWeight: FontWeight.w500,
                            color: Black2,
                            maxLines: 1,
                            fontFamily: AppFontFamily.mavenPro,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 0.5.h),
                    Row(
                      children: [
                        Container(
                          padding:
                              EdgeInsets.symmetric(horizontal: 1.5.w, vertical: 0.7.h),
                          decoration: BoxDecoration(
                            color: eventType == 1
                                ? appBlue50Colour.withOpacity(0.1)
                                : Orange.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(13),
                          ),
                          child: Row(
                            children: [
                              Image.asset(
                                eventType == 1
                                    ? Images.blueglobe
                                    : Images.orangeglobe,
                                width: 3.2.w,
                                height: 1.8.h,
                                fit: BoxFit.contain,
                              ),
                              SizedBox(width: 1.w),
                              TextWidget(
                                text: type.tr(),
                                fontSize: isTab(context)?7.sp:9.sp,
                                fontWeight: FontWeight.w500,
                                color: eventType == 1
                                    ? appBlue50Colour
                                    : tOrange,
                              ),
                            ],
                          ),
                        ),
                        SizedBox(width: 2.w),
                        Container(
                          padding: EdgeInsets.symmetric(
                              horizontal: 2.w, vertical: 0.2.h),
                          decoration: BoxDecoration(
                            color: isPaid
                                ? tBlack1.withOpacity(0.06)
                                : Green.withOpacity(0.05),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Row(
                            children: [
                              Image.asset(
                                Images
                                    .ticketicon, // Same icon for both, different tint
                                width: 3.w,
                                height: 3.h,
                                color: isPaid ? tBlack1 : Green,
                              ),
                              SizedBox(width: 0.8.w),
                              Text(
                                isPaid ? '₹$price${"".tr()}' : 'Free_Entry'.tr(), // ✅ Localized
                                style: TextStyle(
                                  color: isPaid ? tBlack1 : Green,
                                  fontSize: isTab(context) ? 7.sp : 9.sp,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        )
                      ],
                    ),
                    SizedBox(height: 0.5.h),
                    GestureDetector(
                      onTap: onTap,
                      child: Container(
                        width: double.infinity,
                        height: 4.2.h,
                        decoration: ShapeDecoration(
                          shadows: [
                            BoxShadow(
                              color: appShadowColor,
                              blurRadius: 3,
                              offset: Offset(0, 1),
                            ),
                          ],
                          color: tPrimaryColor,
                          shape: SmoothRectangleBorder(
                            borderRadius: SmoothBorderRadius(
                              cornerRadius: isTab(context) ? 8.sp : 9.sp,
                              cornerSmoothing: 1.0,
                            ),
                          ),
                        ),
                        alignment: Alignment.center,
                        child: TextWidget(
                          text: "Book_Now".tr(), // ✅ Localized
                          fontSize: isTab(context) ? 8.sp : 10.sp,
                          fontWeight: FontWeight.w500,
                          color: appWhiteColour,
                        ),
                      ),
                    ),
                    SizedBox(height: 1.h),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class UpcomingEventShimmerCard extends StatelessWidget {
  const UpcomingEventShimmerCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding:  EdgeInsets.only(left: 1.w, right: 0.7.w),
      child: Shimmer.fromColors(
        baseColor: tGrey.withOpacity(0.3),
        highlightColor: Colors.grey.shade100,
        child: Container(
          width: 65.w,
          margin:  EdgeInsets.symmetric(vertical: 1.5.h),
          decoration: BoxDecoration(
            color: tWhite,
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
    );
  }
}
