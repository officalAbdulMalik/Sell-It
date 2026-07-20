import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/configs/styles/app_text_styles.dart';
import 'package:cell_it/configs/app_images/app_images.dart';
import 'package:cell_it/features/profile/presentation/widgets/profile_item_widget.dart';
import 'package:cell_it/core/widgets/bottom_sheets/help_center_bottom_sheet.dart';
import 'package:share_plus/share_plus.dart';

class HelpAndSupportScreen extends StatelessWidget {
  const HelpAndSupportScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgColor,
      appBar: AppBar(
        backgroundColor: AppColors.whiteColor,
        elevation: 0,
        leading: IconButton(
          icon: Image.asset(AppImages.arrowleft, width: 24.w, height: 24.w),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Help & Support',
          style: AppTextStyles.labelText1.copyWith(
            color: AppColors.blackTextColor,
            fontWeight: FontWeight.w500,
          ),
        ),
        centerTitle: false,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
          child: Container(
            decoration: BoxDecoration(
              color: AppColors.whiteColor,
              borderRadius: BorderRadius.circular(12.r),
              border: Border.all(color: AppColors.borderOutlineColor),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ProfileItemWidget(
                  iconPath: AppImages.helpsupport, 
                  title: 'Help Center',
                  subtitle: 'See FAQ and Contact Support',
                  onTap: () {
                    showModalBottomSheet(
                      context: context,
                      isScrollControlled: true,
                      backgroundColor: Colors.transparent,
                      builder: (context) => const HelpCenterBottomSheet(),
                    );
                  },
                ),
                ProfileItemWidget(
                  iconPath: AppImages.accountIcon, 
                  title: 'Invite friends',
                  subtitle: 'Invite your friends to buy and sell',
                  onTap: () {
                    Share.share('Check out Cell IT app! Invite your friends to buy and sell.');
                  },
                ),
                ProfileItemWidget(
                  iconPath: AppImages.info,
                  title: 'Version',
                  subtitle: '1.0.0+3',
                  trailing: const SizedBox.shrink(), // Hides the arrow
                  showBottomBorder: false,
                  onTap: () {},
                ),
              ],
            ),
          ),
        ),
        ),
      ),
    );
  }
}
