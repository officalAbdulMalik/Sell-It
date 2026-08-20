import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class ThreeDotLoading extends StatefulWidget {
  final Color color;
  final double size;

  const ThreeDotLoading({
    super.key,
    this.color = Colors.white,
    this.size = 10.0,
  });

  @override
  State<ThreeDotLoading> createState() => _ThreeDotLoadingState();
}

class _ThreeDotLoadingState extends State<ThreeDotLoading>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(3, (index) {
        return AnimatedBuilder(
          animation: _controller,
          builder: (context, child) {
            // Simplified wave effect
            final offset = (index * 0.4);
            final progress = (_controller.value + offset) % 1.0;
            final opacity = 0.4 + (0.6 * (1.0 - (progress - 0.5).abs() * 2));
            final translateY = -5.sp * (1.0 - (progress - 0.5).abs() * 2);

            return Transform.translate(
              offset: Offset(0, translateY),
              child: Opacity(
                opacity: opacity,
                child: Container(
                  margin: EdgeInsets.symmetric(horizontal: 2.sp),
                  width: widget.size.r,
                  height: widget.size.r,
                  decoration: BoxDecoration(
                    color: widget.color,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            );
          },
        );
      }),
    );
  }
}
