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

class ResetPasswordScreen extends StatefulWidget {
  const ResetPasswordScreen({super.key});

  @override
  State<ResetPasswordScreen> createState() => _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends State<ResetPasswordScreen> {
  TextEditingController emailController = TextEditingController();
  String? _errorMessage;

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
                Text('Reset Password', style: AppTextStyles.title),
                SizedBox(height: 8.h),
                Text(
                  'Enter your email to receive a code.',
                  style: AppTextStyles.description,
                ),
                SizedBox(height: 32.h),
                AuthErrorContainer(errorMessage: _errorMessage),

                /// Email
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 4.w),
                  child: Text('Email', style: AppTextStyles.labelText),
                ),
                SizedBox(height: 8.h),
                CustomTextField(
                  controller: emailController,
                  hintText: 'alex@example.com',
                  keyboardType: TextInputType.emailAddress,
                  prefixIcon: Image.asset(AppImages.emailIcon, scale: 4.sp),
                  onChanged: (value) {
                    if (_errorMessage != null) {
                      setState(() => _errorMessage = null);
                    }
                  },
                ),

                SizedBox(height: 16.h),

                BlocConsumer<LoginBloc, LoginState>(
                  listener: (context, state) {
                    if (state is ForgotPasswordLoaded) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            '${state.forgotPasswordResponseModel.msg}. OTP: ${state.forgotPasswordResponseModel.otp}',
                          ),
                          backgroundColor: Colors.green,
                        ),
                      );
                      Navigator.pushNamed(
                        context,
                        RoutesName.verificationCode,
                        arguments: emailController.text.trim(),
                      );
                    } else if (state is LoginError) {
                      setState(() => _errorMessage = state.error);
                    }
                  },
                  builder: (context, state) {
                    return ButtonComponent(
                      showIconLeft: false,
                      text: 'Send Reset Link',
                      width: double.infinity,
                      // isLoading: state is LoginLoading,
                      onPressed: () {
                        // Front-end flow testing
                        Navigator.pushNamed(
                          context,
                          RoutesName.verificationCode,
                          arguments: emailController.text.trim().isEmpty
                              ? 'alex@example.com'
                              : emailController.text.trim(),
                        );
                        // if (emailController.text.trim().isEmpty) {
                        //   setState(
                        //     () => _errorMessage = 'Please enter your email',
                        //   );
                        //   return;
                        // }
                        // setState(() => _errorMessage = null);
                        // context.read<LoginBloc>().add(
                        //   ForgotPasswordRequestEvent(
                        //     data: {'email': emailController.text.trim()},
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
