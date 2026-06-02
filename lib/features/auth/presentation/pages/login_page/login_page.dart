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
import 'package:cell_it/features/auth/presentation/widgets/auth_error_container.dart';
import 'package:cell_it/core/utils/validation_helper.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  String? _errorMessage;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Pre-cache login screen images to make transition instant
    precacheImage(const AssetImage(AppImages.emailIcon), context);
    precacheImage(const AssetImage(AppImages.passwordIcon), context);
    precacheImage(const AssetImage(AppImages.googleIcon), context);
    precacheImage(const AssetImage(AppImages.appleIcon), context);
    precacheImage(const AssetImage(AppImages.eyeIcon), context);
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
      child: Scaffold(
        backgroundColor: AppColors.bgColor,
        resizeToAvoidBottomInset: true,
        body: SafeArea(
          child: SingleChildScrollView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            child: Padding(
              padding: EdgeInsets.only(
                left: 16.w,
                right: 16.w,
                top: 30.h,
                bottom: MediaQuery.of(context).viewInsets.bottom,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Welcome Back', style: AppTextStyles.title),
                  SizedBox(height: 8.h),
                  Text(
                    'Please enter your details to sign in.',
                    style: AppTextStyles.bodyMedium16,
                  ),
                  SizedBox(height: 32.h),

                  AuthErrorContainer(errorMessage: _errorMessage),

                  /// Email
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 4.w),
                    child: Text('Email', style: AppTextStyles.labelText),
                  ),
                  SizedBox(height: 10.h),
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

                  /// Password
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 4.w),
                    child: Text('Password', style: AppTextStyles.labelText),
                  ),
                  SizedBox(height: 10.h),
                  CustomTextField(
                    controller: passwordController,
                    hintText: '**********',
                    prefixIcon: Image.asset(
                      AppImages.passwordIcon,
                      scale: 4.sp,
                    ),
                    obscureText: true,
                    onChanged: (value) {
                      if (_errorMessage != null) {
                        setState(() => _errorMessage = null);
                      }
                    },
                  ),

                  SizedBox(height: 8.h),

                  Align(
                    alignment: Alignment.centerRight,
                    child: GestureDetector(
                      onTap: () {
                        Navigator.pushNamed(context, RoutesName.resetPassword);
                      },
                      child: Text(
                        'Forgot password?',
                        style: AppTextStyles.buttonText1,
                      ),
                    ),
                  ),

                  SizedBox(height: 16.h),

                  BlocConsumer<LoginBloc, LoginState>(
                    listener: (context, state) {
                      if (state is LoginLoaded) {
                        Navigator.pushReplacementNamed(
                          context,
                          RoutesName.home,
                        );
                      }
                      if (state is LoginError) {
                        setState(() => _errorMessage = state.error);
                      }
                    },
                    builder: (context, state) {
                      final isLoading = state is LoginLoading;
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
                                  final password =
                                      passwordController.text.trim();
                                  context.read<LoginBloc>().add(
                                    LoginRequestEvent(
                                      data: {
                                        'email': email,
                                        'password': password,
                                      },
                                    ),
                                  );
                                }
                              },
                        showIcon: false,
                      );
                    },
                  ),

                  SizedBox(height: 40.h),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      SizedBox(
                        width: 117.w,
                        child: Divider(
                          color: AppColors.TextFieldHintColor,
                          thickness: 1,
                        ),
                      ),
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: 10.w),
                        child: Text('OR', style: AppTextStyles.buttonText3),
                      ),
                      SizedBox(
                        width: 117.w,
                        child: Divider(
                          color: AppColors.TextFieldHintColor,
                          thickness: 1,
                        ),
                      ),
                    ],
                  ),

                  SizedBox(height: 34.h),

                  SocialButtonComponent(
                    image: AppImages.googleIcon,
                    text: 'Continue with google',
                    onTap: () {
                      context.read<LoginBloc>().add(
                        const SocialLoginRequestEvent(authProvider: 'google'),
                      );
                    },
                  ),

                  if (Platform.isIOS) ...[
                    SizedBox(height: 12.h),
                    SocialButtonComponent(
                      image: AppImages.appleIcon,
                      text: 'Continue with Apple',
                      onTap: () {
                        context.read<LoginBloc>().add(
                          const SocialLoginRequestEvent(authProvider: 'apple'),
                        );
                      },
                    ),
                  ],
                  SizedBox(height: 24.h),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        "Don't have an account? ",
                        style: AppTextStyles.buttonText1,
                      ),
                      GestureDetector(
                        onTap: () {
                          Navigator.pushReplacementNamed(
                            context,
                            RoutesName.signUp,
                          );
                        },
                        child: Text(
                          'Sign Up',
                          style: AppTextStyles.buttonText2,
                        ),
                      ),
                    ],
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
