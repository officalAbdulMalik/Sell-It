import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/configs/styles/app_text_styles.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class ChatHeader extends StatelessWidget {
  const ChatHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.whiteColor,
      padding: EdgeInsets.only(
        top: MediaQuery.of(context).padding.top + 24.h,
        left: 16.w,
        right: 16.w,
        bottom: 20.h,
      ),
      width: double.infinity,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Chats', style: AppTextStyles.title.copyWith(fontSize: 20.sp)),
          SizedBox(height: 4.h),
          Text('Good afternoon 👋', style: AppTextStyles.descriptions),
        ],
      ),
    );
  }
}
