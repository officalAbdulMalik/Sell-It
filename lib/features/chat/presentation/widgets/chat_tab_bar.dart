import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/features/chat/presentation/widgets/chat_tab_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:cell_it/core/utils/responsive.dart';
import 'package:cell_it/core/localization/app_locale.dart';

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
    final isTablet = Responsive.isTablet(context);
    return Container(
      height: isTablet ? 48.sp : 48.sp,
      decoration: BoxDecoration(
        color: AppColors.whiteColor,
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Row(
        children: [
          ChatTabWidget(
            title: context.l10n.all,
            isSelected: selectedIndex == 0,
            onTap: () => onTabChanged(0),
          ),
          ChatTabWidget(
            title: context.l10n.buying,
            isSelected: selectedIndex == 1,
            onTap: () => onTabChanged(1),
          ),
          ChatTabWidget(
            title: context.l10n.selling,
            isSelected: selectedIndex == 2,
            onTap: () => onTabChanged(2),
          ),
        ],
      ),
    );
  }
}
