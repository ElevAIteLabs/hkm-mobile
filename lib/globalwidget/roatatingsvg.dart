import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

class RotatingSvgLoader extends StatefulWidget {
  final String assetPath;
  final double size;

  const RotatingSvgLoader({
    Key? key,
    required this.assetPath,
    this.size = 60,
  }) : super(key: key);

  @override
  _RotatingSvgLoaderState createState() => _RotatingSvgLoaderState();
}

class _RotatingSvgLoaderState extends State<RotatingSvgLoader>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(); // Infinite rotation
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return RotationTransition(
      turns: _controller,
      child: SvgPicture.asset(
        widget.assetPath,
        height: widget.size,
        width: widget.size,
      ),
    );
  }
}
