import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/configs/styles/app_text_styles.dart';
import 'package:cell_it/features/profile/presentation/widgets/profile_item_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:cell_it/configs/app_images/app_images.dart';
import 'package:cell_it/features/profile/presentation/screens/edit_profile_screen.dart';
import 'package:cell_it/features/profile/presentation/screens/public_profile_screen.dart';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:cell_it/core/di/injection_container.dart' as di;
import 'package:cell_it/features/profile/presentation/bloc/profile_bloc.dart';
import 'package:cell_it/features/profile/presentation/bloc/profile_state.dart';
import 'package:cell_it/features/profile/presentation/bloc/public_profile_bloc/public_profile_bloc.dart';
import 'package:cell_it/features/profile/presentation/bloc/public_profile_bloc/public_profile_event.dart';
import 'package:cell_it/core/localization/app_locale.dart';

class UserProfileScreen extends StatelessWidget {
  const UserProfileScreen({super.key});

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
            context.l10n.profile,
            style: AppTextStyles.labelText1.copyWith(
              color: AppColors.blackTextColor,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        centerTitle: false,
      ),
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.sp, vertical: 24.sp),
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
                  iconPath: AppImages.editprofile, // Placeholder
                  title: context.l10n.editProfile,
                  subtitle: context.l10n.editProfileSubtitle,
                  onTap: () async {
                    final result =
                        await Navigator.of(context, rootNavigator: true).push(
                          MaterialPageRoute(
                            builder: (context) => const EditProfileScreen(),
                          ),
                        );
                    if (result == true && context.mounted) {
                      Navigator.pop(context);
                    }
                  },
                ),
                ProfileItemWidget(
                  iconPath: AppImages.publicprofile, // Placeholder
                  title: context.l10n.publicProfile,
                  subtitle: context.l10n.publicProfileSubtitle,
                  showBottomBorder: false,
                  onTap: () {
                    final profileState = context.read<ProfileBloc>().state;
                    if (profileState is ProfileLoaded) {
                      final userId = profileState.profileData.id;
                      if (userId != null) {
                        Navigator.of(context, rootNavigator: true).push(
                          MaterialPageRoute(
                            builder: (context) => BlocProvider(
                              create: (context) =>
                                  di.sl<PublicProfileBloc>()
                                    ..add(FetchPublicProfileEvent(userId)),
                              child: const PublicProfileScreen(),
                            ),
                          ),
                        );
                      }
                    }
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
