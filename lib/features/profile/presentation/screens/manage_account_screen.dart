import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/configs/components/custom_app_bar.dart';
import 'package:cell_it/configs/styles/app_text_styles.dart';
import 'package:cell_it/core/widgets/dialogs/action_confirmation_dialog.dart';
import 'package:cell_it/features/profile/presentation/screens/change_password_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:cell_it/features/profile/presentation/bloc/profile_bloc.dart';
import 'package:cell_it/features/profile/presentation/bloc/profile_event.dart';
import 'package:cell_it/features/profile/presentation/bloc/profile_state.dart';
import 'package:cell_it/core/constants/local/token_manager.dart';
import 'package:cell_it/core/constants/local/shared_pref.dart';
import 'package:cell_it/features/auth/presentation/pages/login_page/login_page.dart';
import 'package:persistent_bottom_nav_bar/persistent_bottom_nav_bar.dart';
import 'package:cell_it/core/localization/app_locale.dart';

class ManageAccountScreen extends StatefulWidget {
  const ManageAccountScreen({super.key});

  @override
  State<ManageAccountScreen> createState() => _ManageAccountScreenState();
}

class _ManageAccountScreenState extends State<ManageAccountScreen> {
  @override
  Widget build(BuildContext context) {
    return BlocConsumer<ProfileBloc, ProfileState>(
      listener: (context, state) async {
        if (state is ProfileDeleteAccountSuccess) {
          Navigator.pop(context); // close loader
          await TokenManager.instance.clearToken();
          await SharedPref.instance.clearAuth();
          if (mounted) {
            Navigator.pushAndRemoveUntil(
              context,
              MaterialPageRoute(builder: (context) => const LoginScreen()),
              (route) => false,
            );
          }
        } else if (state is ProfileDeleteAccountError) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(state.message)));
        }
      },
      builder: (context, state) {
        return Scaffold(
          backgroundColor: AppColors.bgColor,
          appBar: CustomAppBar(
            title: context.l10n.manageAccount,
            titleStyle: AppTextStyles.headerTextstyle,
          ),
          body: SingleChildScrollView(
            padding: EdgeInsets.symmetric(horizontal: 16.sp, vertical: 24.sp),
            child: Column(
              children: [
                Container(
                  decoration: BoxDecoration(
                    color: AppColors.whiteColor,
                    borderRadius: BorderRadius.circular(12.r),
                    border: Border.all(color: AppColors.borderOutlineColor),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      ListTile(
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: 16.sp,
                          vertical: 8.sp,
                        ),
                        title: Text(
                          context.l10n.showPhoneInAds,
                          style: AppTextStyles.buttonText1.copyWith(
                            color: AppColors.titleTextColor,
                          ),
                        ),
                        subtitle: Text(
                          context.l10n.showPhoneInAdsSubtitle,
                          style: AppTextStyles.bodyMedium20.copyWith(
                            color: AppColors.profileSubtitleColor,
                          ),
                        ),
                      ),
                      Divider(
                        height: 1,
                        color: AppColors.borderOutlineColor,
                        indent: 16.sp,
                        endIndent: 16.sp,
                      ),
                      ListTile(
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: 16.sp,
                          vertical: 8.sp,
                        ),
                        title: Text(
                          context.l10n.changePassword,
                          style: AppTextStyles.buttonText1.copyWith(
                            color: AppColors.titleTextColor,
                          ),
                        ),
                        subtitle: Text(
                          context.l10n.changePasswordSubtitle,
                          style: AppTextStyles.bodyMedium20.copyWith(
                            color: AppColors.profileSubtitleColor,
                          ),
                        ),
                        trailing: Icon(
                          Icons.chevron_right,
                          color: AppColors.titleTextColor,
                          size: 20.sp,
                        ),
                        onTap: () {
                          PersistentNavBarNavigator.pushNewScreen(
                            context,
                            screen: const ChangePasswordScreen(),
                            withNavBar: false,
                          );
                        },
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 10.sp),
                Container(
                  decoration: BoxDecoration(
                    color: AppColors.whiteColor,
                    borderRadius: BorderRadius.circular(12.r),
                    border: Border.all(color: AppColors.borderOutlineColor),
                  ),
                  child: ListTile(
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 16.sp,
                      vertical: 4.sp,
                    ),
                    leading: Icon(
                      Icons.delete_outline,
                      color: AppColors.redColor1,
                    ),
                    title: Text(
                      context.l10n.deleteAccount,
                      style: AppTextStyles.description1.copyWith(
                        color: AppColors.redColor1,
                      ),
                    ),
                    onTap: () {
                      showDialog(
                        context: context,
                        builder: (context) =>
                            BlocBuilder<ProfileBloc, ProfileState>(
                              builder: (context, state) {
                                return ActionConfirmationDialog(
                                  title: context.l10n.deleteAccount,
                                  subtitle: context.l10n.deleteAccountConfirm,
                                  isDestructive: true,
                                  isLoading:
                                      state is ProfileDeleteAccountLoading,
                                  popOnYes: false,
                                  onYes: () {
                                    context.read<ProfileBloc>().add(
                                      DeleteAccountEvent(),
                                    );
                                  },
                                );
                              },
                            ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
