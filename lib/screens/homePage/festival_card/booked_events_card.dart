import 'package:easy_localization/easy_localization.dart';
import 'package:figma_squircle/figma_squircle.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';
import 'package:sizer/sizer.dart';

import '../../../constants/constants.dart';
import '../../../constants/imageConstant.dart';
import '../../../globalwidget/global_text.dart';
import '../../../globla_function/globalFunctions.dart';
import '../../Booking_details/Booking_confirmation.dart';
import '../../responsive.dart';

class BookedEventsCard extends StatelessWidget {
  final String image;
  final String title;
  final String dateTime;
  final String duration;
  final String location;
  final dynamic id;

  const BookedEventsCard({
    required this.image,
    required this.title,
    required this.dateTime,
    required this.duration,
    required this.location,
    required this.id,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: 0.5.h),
      child: Container(
          margin: EdgeInsets.only(right: 1.5.w),
          decoration: ShapeDecoration(
            shadows: [
              BoxShadow(color: Black12, blurRadius: 5, offset: Offset(0, 3)),
            ],
            color: appWhiteColour,
            shape: SmoothRectangleBorder(
              borderRadius: SmoothBorderRadius(
                cornerRadius: isTab(context) ? 10.sp : 17.sp,
                cornerSmoothing: 0.8,
              ),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Image
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 0.5.h, vertical: 1.h),
                child: ClipRRect(
                  borderRadius: BorderRadius.all(Radius.circular(16)),
                  child: image.isNotEmpty
                      ? Image.network(
                          image,
                          width: double.infinity,
                          height: 20.h,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) {
                            return _placeholderImage();
                          },
                        )
                      : _placeholderImage(),
                ),
              ),

              Padding(
                padding: EdgeInsets.symmetric(vertical: 0.5.h, horizontal: 2.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TextWidget(
                      text: title,
                      fontSize: isTab(context) ? 10.sp : 12.sp,
                      fontWeight: FontWeight.w600,
                      color: BlackColour,
                      fontFamily: AppFontFamily.mavenPro,
                    ),
                    SizedBox(height: 0.5.h),
                    Row(
                      children: [
                        Row(
                          children: [
                            Image.asset(
                              Images.calender,
                              width: 9.sp,
                              height: 9.sp,
                              color: Black1Colour,
                            ),
                            SizedBox(width: 1.w),
                            TextWidget(
                              text: dateTime,
                              fontSize: isTab(context) ? 8.sp : 9.sp,
                              fontWeight: FontWeight.w500,
                              color: Black1Colour,
                              fontFamily: AppFontFamily.mavenPro,
                            ),
                          ],
                        ),
                        SizedBox(width: 5.w),
                        Row(
                          children: [
                            Icon(Icons.access_time,
                                size: isTab(context) ? 7.sp : 9.sp,
                                color: Black1Colour),
                            SizedBox(width: 1.w),
                            TextWidget(
                              text: '${"Duration".tr()}: $duration',
                              fontSize: isTab(context) ? 7.sp : 9.sp,
                              fontWeight: FontWeight.w500,
                              color: Black1Colour,
                              fontFamily: AppFontFamily.mavenPro,
                            ),
                          ],
                        ),
                      ],
                    ),
                    SizedBox(height: 0.6.h),
                    Row(
                      children: [
                        Icon(Icons.location_on,
                            size: isTab(context) ? 7.sp : 9.sp,
                            color: Black1Colour),
                        SizedBox(width: 0.8.w),
                        Flexible(
                          child: TextWidget(
                            text: location,
                            fontSize: isTab(context) ? 7.sp : 9.sp,
                            fontWeight: FontWeight.w500,
                            color: Black1Colour,
                            fontFamily: AppFontFamily.mavenPro,
                            overflow: TextOverflow.ellipsis,
                            maxLines: 1,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 0.6.h),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Container(
                          padding: EdgeInsets.symmetric(
                              horizontal: 1.5.w, vertical: 0.7.h),
                          decoration: BoxDecoration(
                            color: Green.withOpacity(0.06),
                            borderRadius: BorderRadius.circular(13),
                          ),
                          child: Row(
                            children: [
                              Image.asset(
                                Images.Tick,
                                width: 9.sp,
                                height: 9.sp,
                                color: Green,
                                fit: BoxFit.contain,
                              ),
                              SizedBox(width: 1.3.w),
                              TextWidget(
                                text: "Booked".tr(),
                                fontSize: isTab(context) ? 7.sp : 9.sp,
                                fontWeight: FontWeight.w500,
                                color: Green,
                                fontFamily: AppFontFamily.mavenPro,
                              ),
                            ],
                          ),
                        ),
                  
                        ElevatedButton(
                          onPressed: () {
                            Estu.navigateTo(
                                context,
                                BookingConfirmationScreen(
                                  bookingId: id.toString(),
                                ));
                          },
                          child: Text(
                            "View_Details".tr(),
                            style: TextStyle(
                              color: appWhiteColour,
                              fontSize: isTab(context) ? 7.sp : 9.sp,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: LiteGrey,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          )),
    );
  }

  Widget _placeholderImage() {
    return Container(
      width: double.infinity,
      height: 20.h,
      color: Colors.grey.shade200,
      child: Center(
        child: Icon(
          Icons.image_outlined,
          color: Colors.grey,
          size: 27.sp,
        ),
      ),
    );
  }
}

class BookedEventShimmerCard extends StatelessWidget {
  const BookedEventShimmerCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(left: 1.w, right: 0.6.w),
      child: Shimmer.fromColors(
        baseColor: Colors.grey.shade300,
        highlightColor: Colors.grey.shade100,
        child: Container(
          width: 80.w,
          margin: EdgeInsets.symmetric(vertical: 1.5.h),
          decoration: BoxDecoration(
            color: tWhite,
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
    );
  }
}
