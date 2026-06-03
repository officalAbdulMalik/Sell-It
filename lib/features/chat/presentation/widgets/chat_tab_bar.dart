import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/features/chat/presentation/widgets/chat_tab_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class ChatTabBar extends StatelessWidget {
  final int selectedIndex;
  final ValueChanged<int> onTabChanged;

  const ChatTabBar({
    super.key,
    required this.selectedIndex,
    required this.onTabChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 48.h,
      decoration: BoxDecoration(
        color: AppColors.whiteColor,
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Row(
        children: [
          ChatTabWidget(
            title: 'All',
            isSelected: selectedIndex == 0,
            onTap: () => onTabChanged(0),
          ),
          ChatTabWidget(
            title: 'Buying',
            isSelected: selectedIndex == 1,
            onTap: () => onTabChanged(1),
          ),
          ChatTabWidget(
            title: 'Selling',
            isSelected: selectedIndex == 2,
            onTap: () => onTabChanged(2),
          ),
        ],
      ),
    );
  }
}
