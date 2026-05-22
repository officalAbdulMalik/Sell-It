import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class SocialButtonComponent extends StatelessWidget {
  final String image;
  final String text;
  final VoidCallback? onTap;
  const SocialButtonComponent({
    super.key,
    required this.image,
    required this.text,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colorscheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 47.h,
        decoration: BoxDecoration(
          color: colorscheme.onPrimary,
          borderRadius: BorderRadius.circular(8.r),
          border: Border.all(color: colorscheme.onSecondary),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image.asset(image, scale: 4.sp),
            SizedBox(width: 8.w),
            Text(
              text,
              style: textTheme.titleMedium!.copyWith(
                fontSize: 15.sp,
                fontWeight: FontWeight.w600,
                color: colorscheme.primary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
