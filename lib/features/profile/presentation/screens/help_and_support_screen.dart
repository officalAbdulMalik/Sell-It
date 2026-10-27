import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/configs/styles/app_text_styles.dart';
import 'package:cell_it/configs/app_images/app_images.dart';
import 'package:cell_it/features/profile/presentation/widgets/profile_item_widget.dart';
import 'package:cell_it/core/widgets/bottom_sheets/help_center_bottom_sheet.dart';
import 'package:share_plus/share_plus.dart';
import 'package:cell_it/core/utils/app_bottom_sheet.dart';
import 'package:cell_it/core/localization/app_locale.dart';

class HelpAndSupportScreen extends StatelessWidget {
  const HelpAndSupportScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgColor,
      appBar: AppBar(
        titleSpacing: 0,
        backgroundColor: AppColors.bgColor,
        elevation: 0,
        leading: IconButton(
          padding: EdgeInsets.only(left: 32.sp),
          icon: Image.asset(
            AppImages.arrowleft,
            matchTextDirection: true,
            height: 24.sp,
            width: 24.sp,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: Padding(
          padding: EdgeInsets.only(left: 10.sp),
          child: Text(
            context.l10n.helpAndSupport,
            style: AppTextStyles.labelText1.copyWith(
              color: AppColors.blackTextColor,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        centerTitle: false,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: EdgeInsets.fromLTRB(16.sp, 16.sp, 16.sp, 100.sp),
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
                    iconPath: AppImages.help,
                    title: context.l10n.helpCenter,
                    subtitle: context.l10n.helpCenterSubtitle,
                    onTap: () {
                      AppBottomSheet.show(
                        context: context,
                        isScrollControlled: true,
                        backgroundColor: Colors.transparent,
                        builder: (context) => const HelpCenterBottomSheet(),
                      );
                    },
                  ),
                  ProfileItemWidget(
                    iconPath: AppImages.invitefriend,
                    title: context.l10n.inviteFriends,
                    subtitle: context.l10n.inviteFriendsSubtitle,
                    onTap: () {
                      Share.share(
                        context.l10n.inviteShareText(
                          'https://cell-it-7ba63.web.app/category/mobile',
                        ),
                      );
                    },
                  ),
                  ProfileItemWidget(
                    iconPath: AppImages.version,
                    title: context.l10n.versionLabel,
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
