import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:cell_it/configs/app_images/app_images.dart';
import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/configs/components/button_component.dart';
import 'package:cell_it/configs/components/social_button_component.dart';
import 'package:cell_it/configs/components/custom_text_field.dart';
import 'package:cell_it/configs/routes/routes_name.dart';
import 'package:cell_it/configs/styles/app_text_styles.dart';
import 'package:cell_it/features/auth/presentation/bloc/login_bloc.dart';
import 'package:cell_it/features/profile/presentation/bloc/profile_bloc.dart';
import 'package:cell_it/features/profile/presentation/bloc/profile_event.dart';
import 'package:cell_it/features/auth/presentation/widgets/auth_error_container.dart';
import 'package:cell_it/features/auth/presentation/widgets/auth_or_divider.dart';
import 'package:cell_it/features/auth/presentation/widgets/auth_footer_link.dart';
import 'package:cell_it/core/utils/validation_helper.dart';
import 'package:cell_it/core/widgets/bottom_sheets/auth_signup_bottom_sheet.dart';
import 'package:cell_it/core/di/injection_container.dart';
import 'package:cell_it/core/utils/app_bottom_sheet.dart';

class AuthLoginBottomSheet extends StatefulWidget {
  const AuthLoginBottomSheet({super.key});

  static Future<void> show(BuildContext context) {
    return AppBottomSheet.show(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => BlocProvider<LoginBloc>(
        create: (context) => sl<LoginBloc>(),
        child: const AuthLoginBottomSheet(),
      ),
    );
  }

  @override
  State<AuthLoginBottomSheet> createState() => _AuthLoginBottomSheetState();
}

class _AuthLoginBottomSheetState extends State<AuthLoginBottomSheet> {
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  String? _errorMessage;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    precacheImage(const AssetImage(AppImages.emailIcon), context);
    precacheImage(const AssetImage(AppImages.passwordIcon), context);
    precacheImage(const AssetImage(AppImages.googleIcon), context);
    precacheImage(const AssetImage(AppImages.appleIcon), context);
  }

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  bool _validateForm() {
    final emailError = ValidationHelper.validateEmail(emailController.text);
    if (emailError != null) {
      setState(() => _errorMessage = emailError);
      return false;
    }

    final passwordError = ValidationHelper.validatePassword(
      passwordController.text,
    );
    if (passwordError != null) {
      setState(() => _errorMessage = passwordError);
      return false;
    }

    setState(() => _errorMessage = null);
    return true;
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.whiteColor,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
        ),
        padding: EdgeInsets.only(
          left: 24.sp,
          right: 24.sp,
          top: 20.sp,
          bottom: MediaQuery.of(context).viewInsets.bottom + 20.sp,
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Top drag handle and header
              Center(
                child: Container(
                  width: 40.sp,
                  height: 4.sp,
                  decoration: BoxDecoration(
                    color: AppColors.borderOutlineColor,
                    borderRadius: BorderRadius.circular(4.r),
                  ),
                ),
              ),
              SizedBox(height: 16.sp),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Login',
                    style: AppTextStyles.title2.copyWith(
                      fontSize: 18.sp,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Container(
                      padding: EdgeInsets.all(8.sp),
                      decoration: BoxDecoration(
                        color: AppColors.bgColor,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.close,
                        size: 16.sp,
                        color: AppColors.titleTextColor,
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 24.sp),

              Text('Login', style: AppTextStyles.title),
              SizedBox(height: 8.sp),
              Text(
                'Login or sign up to access full app',
                style: AppTextStyles.bodyMedium16,
              ),
              SizedBox(height: 24.sp),

              AuthErrorContainer(errorMessage: _errorMessage),

              /// Email
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 4.sp),
                child: Text('Email', style: AppTextStyles.labelText),
              ),
              SizedBox(height: 10.sp),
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

              SizedBox(height: 16.sp),

              /// Password
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 4.sp),
                child: Text('Password', style: AppTextStyles.labelText),
              ),
              SizedBox(height: 10.sp),
              CustomTextField(
                controller: passwordController,
                hintText: '**********',
                prefixIcon: Image.asset(AppImages.passwordIcon, scale: 4.sp),
                obscureText: true,
                onChanged: (value) {
                  if (_errorMessage != null) {
                    setState(() => _errorMessage = null);
                  }
                },
              ),

              SizedBox(height: 8.sp),

              Align(
                alignment: Alignment.centerRight,
                child: GestureDetector(
                  onTap: () {
                    Navigator.pushNamed(context, RoutesName.resetPassword);
                  },
                  child: Text(
                    'Forgot password?',
                    style: AppTextStyles.buttonText1.copyWith(
                      color: AppColors.profileSubtitleColor,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ),

              SizedBox(height: 24.sp),

              BlocConsumer<LoginBloc, LoginState>(
                listener: (context, state) {
                  if (state is LoginLoaded) {
                    context.read<ProfileBloc>().add(FetchUserProfileEvent());
                    Navigator.pop(context); // Close the bottom sheet on success
                  }
                  if (state is LoginError) {
                    setState(() => _errorMessage = state.error);
                  }
                },
                builder: (context, state) {
                  final isLoading =
                      state is LoginLoading && state.provider == 'email';
                  return ButtonComponent(
                    text: 'Sign in',
                    width: double.infinity,
                    showIconLeft: false,
                    isLoading: isLoading,
                    onPressed: isLoading
                        ? null
                        : () {
                            if (_validateForm()) {
                              final email = emailController.text.trim();
                              final password = passwordController.text.trim();
                              context.read<LoginBloc>().add(
                                LoginRequestEvent(
                                  data: {'email': email, 'password': password},
                                ),
                              );
                            }
                          },
                    showIcon: false,
                  );
                },
              ),

              SizedBox(height: 24.sp),

              const AuthOrDivider(),

              SizedBox(height: 24.sp),

              BlocBuilder<LoginBloc, LoginState>(
                builder: (context, state) {
                  return SocialButtonComponent(
                    image: AppImages.googleIcon,
                    text: 'Continue with Google',
                    isLoading:
                        state is LoginLoading && state.provider == 'google',
                    onTap: () {
                      context.read<LoginBloc>().add(
                        const SocialLoginRequestEvent(authProvider: 'google'),
                      );
                    },
                  );
                },
              ),

              if (Platform.isIOS) ...[
                SizedBox(height: 12.sp),
                BlocBuilder<LoginBloc, LoginState>(
                  builder: (context, state) {
                    return SocialButtonComponent(
                      image: AppImages.appleIcon,
                      text: 'Continue with Apple',
                      isLoading:
                          state is LoginLoading && state.provider == 'apple',
                      onTap: () {
                        context.read<LoginBloc>().add(
                          const SocialLoginRequestEvent(authProvider: 'apple'),
                        );
                      },
                    );
                  },
                ),
              ],

              SizedBox(height: 24.sp),

              AuthFooterLink(
                leadingText: "Don't have an account? ",
                linkText: 'Sign Up',
                onTap: () {
                  Navigator.pop(context);
                  AuthSignupBottomSheet.show(context);
                },
              ),
              SizedBox(height: 8.sp),
            ],
          ),
        ),
      ),
    );
  }
}
