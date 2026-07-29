import 'package:cell_it/configs/app_images/app_images.dart';
import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/configs/styles/app_text_styles.dart';
import 'package:cell_it/features/chat/presentation/widgets/chat_message_widget.dart';
import 'package:cell_it/features/profile/presentation/screens/change_password_screen.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:cell_it/features/profile/presentation/bloc/profile_bloc.dart';
import 'package:cell_it/features/profile/presentation/bloc/profile_event.dart';
import 'package:cell_it/features/profile/presentation/bloc/profile_state.dart';
import 'package:cell_it/core/constants/local/token_manager.dart';
import 'package:cell_it/core/constants/local/shared_pref.dart';
import 'package:cell_it/features/auth/presentation/pages/login_page/login_page.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:persistent_bottom_nav_bar/persistent_bottom_nav_bar.dart';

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
          appBar: AppBar(
            backgroundColor: AppColors.whiteColor,
            elevation: 0,
            leading: IconButton(
              icon: Image.asset(AppImages.arrowleft, width: 24.w, height: 24.w),
              onPressed: () => Navigator.pop(context),
            ),
            title: Text(
              'Manage Account',
              style: AppTextStyles.labelText1.copyWith(
                color: AppColors.blackTextColor,
                fontWeight: FontWeight.w500,
              ),
            ),
            centerTitle: false,
          ),
          body: SingleChildScrollView(
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 24.h),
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
                          horizontal: 16.w,
                          vertical: 8.h,
                        ),
                        title: Text(
                          'Show phone number in ads',
                          style: AppTextStyles.buttonText1.copyWith(
                            color: AppColors.titleTextColor,
                          ),
                        ),
                        subtitle: Text(
                          'Hide or show your phone number in ads',
                          style: AppTextStyles.bodyMedium20.copyWith(
                            color: AppColors.profileSubtitleColor,
                          ),
                        ),
                      ),
                      Divider(
                        height: 1,
                        color: AppColors.borderOutlineColor,
                        indent: 16.w,
                        endIndent: 16.w,
                      ),
                      ListTile(
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: 16.w,
                          vertical: 8.h,
                        ),
                        title: Text(
                          'Change password',
                          style: AppTextStyles.buttonText1.copyWith(
                            color: AppColors.titleTextColor,
                          ),
                        ),
                        subtitle: Text(
                          'Set new unique password',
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
                SizedBox(height: 10.h),
                Container(
                  decoration: BoxDecoration(
                    color: AppColors.whiteColor,
                    borderRadius: BorderRadius.circular(12.r),
                    border: Border.all(color: AppColors.borderOutlineColor),
                  ),
                  child: ListTile(
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 16.w,
                      vertical: 4.h,
                    ),
                    leading: Icon(
                      Icons.delete_outline,
                      color: AppColors.redColor1,
                    ),
                    title: Text(
                      'Delete Account',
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
                                  title: 'Delete Account',
                                  subtitle:
                                      'Are you sure you want to delete your\naccount?',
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
