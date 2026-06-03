import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/configs/components/button_component.dart';
import 'package:cell_it/configs/routes/routes_name.dart';
import 'package:cell_it/configs/styles/app_text_styles.dart';
import 'package:cell_it/core/constants/local/shared_pref.dart';
import 'package:cell_it/core/constants/local/token_manager.dart';
import 'package:cell_it/features/auth/presentation/services/social_auth_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class AccountScreen extends StatelessWidget {
  const AccountScreen({super.key});

  Future<void> _logout(BuildContext context) async {
    await TokenManager.instance.clearToken();
    await SharedPref.instance.clearAuth();
    if (context.mounted) {
      Navigator.pushNamedAndRemoveUntil(
        context,
        RoutesName.login,
        (route) => false,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(24.w, 24.h, 24.w, 140.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Account', style: AppTextStyles.bodyMedium10),
          SizedBox(height: 8.h),
          Text(
            'Profile and settings will appear here.',
            style: AppTextStyles.description,
          ),
          SizedBox(height: 28.h),
          Expanded(
            child: Container(
              width: double.infinity,
              decoration: BoxDecoration(
                color: AppColors.whiteColor.withValues(alpha: 0.72),
                borderRadius: BorderRadius.circular(28.r),
              ),
              padding: EdgeInsets.all(24.w),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  ButtonComponent(
                    text: 'Logout',
                    showIconLeft: false,
                    showIcon: false,
                    backgroundColor: AppColors.redColor,
                    onPressed: () => _logout(context),
                  ),
                  SizedBox(height: 12.h),
                  ElevatedButton(
                    onPressed: () async {
                      await SocialAuthService().signInWithGoogle();
                      print('login successfull!');
                    },
                    child: const Text('test'),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
