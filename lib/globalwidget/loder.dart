import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:sizer/sizer.dart';

class HKMIconWidget extends StatelessWidget {
  final double size;

  const HKMIconWidget({super.key, this.size = 60});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Center(
          child: SvgPicture.asset(
            'assets/icons/HKM-Icon.svg',
            height: size,
            width: size,
          ),
        ),
        Center(
          child: Text(
            'Loading...',
            style:  GoogleFonts.signika(
              fontSize: 10.sp,
              color: Colors.black54,
              fontWeight: FontWeight.w500,
             
            ),
          ),
        ),
      ],
    );
  }
}
