import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:cell_it/configs/app_images/app_images.dart';
import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/configs/components/button_component.dart';
import 'package:cell_it/configs/components/custom_text_field.dart';
import 'package:cell_it/configs/routes/routes_name.dart';
import 'package:cell_it/configs/styles/app_text_styles.dart';
import 'package:cell_it/features/auth/presentation/bloc/login_bloc.dart';
import 'package:cell_it/features/auth/presentation/widgets/auth_error_container.dart';

class NewPasswordScreen extends StatefulWidget {
  final String email;
  const NewPasswordScreen({super.key, required this.email});

  @override
  State<NewPasswordScreen> createState() => _NewPasswordScreenState();
}

class _NewPasswordScreenState extends State<NewPasswordScreen> {
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController =
      TextEditingController();
  String? _errorMessage;

  @override
  void dispose() {
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        leadingWidth: 0,
        automaticallyImplyLeading: false,
        titleSpacing: 16.w,
        title: GestureDetector(
          onTap: () => Navigator.pop(context),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.arrow_back,
                size: 16.sp,
                color: AppColors.subtitleTextColor,
              ),
              SizedBox(width: 8.w),
              Text(
                'BACK TO LOGIN',
                style: AppTextStyles.buttonText1.copyWith(
                  fontWeight: FontWeight.w700,
                  fontSize: 12.sp,
                ),
              ),
            ],
          ),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'New Password',
                  style: AppTextStyles.title,
                ),
                SizedBox(height: 8.h),
                Text(
                  'Create a new secure password',
                  style: AppTextStyles.description,
                ),
                SizedBox(height: 32.h),

                AuthErrorContainer(errorMessage: _errorMessage),

                /// Password
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 4.w),
                  child: Text('New Password', style: AppTextStyles.labelText),
                ),
                SizedBox(height: 8.h),
                CustomTextField(
                  controller: _passwordController,
                  hintText: '********',
                  prefixIcon: Image.asset(AppImages.passwordIcon, scale: 4.sp),
                  suffixIcon: Image.asset(AppImages.eyeIcon, scale: 4.sp),
                  obscureText: true,
                ),

                SizedBox(height: 16.h),

                /// Confirm Password
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 4.w),
                  child: Text('Confirm New Password', style: AppTextStyles.labelText),
                ),
                SizedBox(height: 8.h),
                CustomTextField(
                  controller: _confirmPasswordController,
                  hintText: '********',
                  prefixIcon: Image.asset(AppImages.passwordIcon, scale: 4.sp),
                  suffixIcon: Image.asset(AppImages.eyeIcon, scale: 4.sp),
                  obscureText: true,
                ),

                SizedBox(height: 24.h),

                BlocConsumer<LoginBloc, LoginState>(
                  listener: (context, state) {
                    if (state is ResetPasswordLoaded) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Password updated successfully'),
                          backgroundColor: Colors.green,
                        ),
                      );
                      Navigator.pushNamedAndRemoveUntil(
                        context,
                        RoutesName.login,
                        (route) => false,
                      );
                    } else if (state is LoginError) {
                      setState(() => _errorMessage = state.error);
                    }
                  },
                  builder: (context, state) {
                    return ButtonComponent(
                      text: 'Reset Password',
                      width: double.infinity,
                      showIconLeft: false,
                      // isLoading: state is LoginLoading,
                      onPressed: () {
                        // Front-end flow testing
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Password updated successfully'),
                            backgroundColor: Colors.green,
                          ),
                        );
                        Navigator.pushNamedAndRemoveUntil(
                          context,
                          RoutesName.login,
                          (route) => false,
                        );
                        // if (_passwordController.text.isEmpty) {
                        //   setState(
                        //     () => _errorMessage = 'Please enter password',
                        //   );
                        //   return;
                        // }
                        // if (_passwordController.text.length < 8) {
                        //   setState(
                        //     () => _errorMessage =
                        //         'Password must be at least 8 characters',
                        //   );
                        //   return;
                        // }
                        // // Optional match check if confirm password is provided
                        // if (_confirmPasswordController.text.isNotEmpty &&
                        //     _passwordController.text !=
                        //         _confirmPasswordController.text) {
                        //   setState(
                        //     () => _errorMessage = 'Passwords do not match',
                        //   );
                        //   return;
                        // }

                        // setState(() => _errorMessage = null);
                        // context.read<LoginBloc>().add(
                        //   ResetPasswordRequestEvent(
                        //     data: {
                        //       'email': widget.email.trim(),
                        //       'password': _passwordController.text,
                        //       'confirmPassword':
                        //           _confirmPasswordController.text.isEmpty
                        //           ? _passwordController.text
                        //           : _confirmPasswordController.text,
                        //     },
                        //   ),
                        // );
                      },
                      showIcon: false,
                    );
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
