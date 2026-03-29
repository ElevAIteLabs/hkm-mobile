 
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:hkmcommunity.app/api_service/user_api_service.dart';
// import 'package:hkmcommunity.app/screens/groupspage/chats_page.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sizer/sizer.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:shimmer/shimmer.dart';

  Widget buildSuggestedGroupsShimmer({int itemCount = 5}) {
  return Column(
    children: List.generate(itemCount, (index) => Column(
      children: [
        Container(
          color: Colors.white,
          child: ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 16),
            leading: _shimmerCircle(),
            title: _shimmerBar(height: 12),
            subtitle: Padding(
              padding: const EdgeInsets.only(top: 4),
              child: _shimmerBar(height: 10, width: 100),
            ),
            trailing: _shimmerBox(height: 32, width: 100),
          ),
        ),
        const Divider(height: 1),
      ],
    )),
  );
}

Widget _shimmerCircle() => Shimmer.fromColors(
  baseColor: Colors.grey[300]!,
  highlightColor: Colors.grey[100]!,
  child: const CircleAvatar(
    maxRadius: 25,
    backgroundColor: Colors.white,
  ),
);

Widget _shimmerBar({double height = 10, double? width}) => Shimmer.fromColors(
  baseColor: Colors.grey[300]!,
  highlightColor: Colors.grey[100]!,
  child: Container(
    height: height,
    width: width ?? double.infinity,
    color: Colors.white,
  ),
);

Widget _shimmerBox({required double height, required double width}) => Shimmer.fromColors(
  baseColor: Colors.grey[300]!,
  highlightColor: Colors.grey[100]!,
  child: Container(
    height: height,
    width: width,
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(10),
    ),
  ),
);
