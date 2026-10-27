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
import 'package:cell_it/core/localization/app_locale.dart';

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
                left: 16.sp,
                right: 16.sp,
                top: 30.sp,
                bottom: MediaQuery.of(context).viewInsets.bottom,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(context.l10n.welcomeBack, style: AppTextStyles.title),
                  SizedBox(height: 8.sp),
                  Text(
                    context.l10n.signInDescription,
                    style: AppTextStyles.bodyMedium16,
                  ),
                  SizedBox(height: 32.sp),

                  AuthErrorContainer(errorMessage: _errorMessage),

                  /// Email
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 4.sp),
                    child: Text(
                      context.l10n.email,
                      style: AppTextStyles.labelText,
                    ),
                  ),
                  SizedBox(height: 10.sp),
                  CustomTextField(
                    controller: emailController,
                    hintText: context.l10n.emailHint,
                    keyboardType: TextInputType.emailAddress,
                    prefixIcon: Image.asset(
                      AppImages.emailIcon,
                      width: 24.r,
                      height: 24.r,
                    ),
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
                    child: Text(
                      context.l10n.password,
                      style: AppTextStyles.labelText,
                    ),
                  ),
                  SizedBox(height: 10.sp),
                  CustomTextField(
                    controller: passwordController,
                    hintText: '**********',
                    prefixIcon: Image.asset(
                      AppImages.passwordIcon,
                      width: 24.r,
                      height: 24.r,
                    ),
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
                        context.l10n.forgotPasswordQuestion,
                        style: AppTextStyles.buttonText1,
                      ),
                    ),
                  ),

                  SizedBox(height: 16.sp),

                  BlocConsumer<LoginBloc, LoginState>(
                    listener: (context, state) {
                      if (state is LoginLoaded) {
                        context.read<ProfileBloc>().add(
                          FetchUserProfileEvent(),
                        );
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
                      final isLoading =
                          state is LoginLoading && state.provider == 'email';
                      return ButtonComponent(
                        text: context.l10n.signInButton,
                        width: double.infinity,
                        showIconLeft: false,
                        isLoading: isLoading,
                        onPressed: isLoading
                            ? null
                            : () {
                                if (_validateForm()) {
                                  final email = emailController.text.trim();
                                  final password = passwordController.text
                                      .trim();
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

                  SizedBox(height: 40.sp),

                  const AuthOrDivider(),

                  SizedBox(height: 34.sp),

                  BlocBuilder<LoginBloc, LoginState>(
                    builder: (context, state) {
                      return SocialButtonComponent(
                        image: AppImages.googleIcon,
                        text: context.l10n.continueWithGoogle,
                        isLoading:
                            state is LoginLoading && state.provider == 'google',
                        onTap: () {
                          context.read<LoginBloc>().add(
                            const SocialLoginRequestEvent(
                              authProvider: 'google',
                            ),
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
                          text: context.l10n.continueWithApple,
                          isLoading:
                              state is LoginLoading &&
                              state.provider == 'apple',
                          onTap: () {
                            context.read<LoginBloc>().add(
                              const SocialLoginRequestEvent(
                                authProvider: 'apple',
                              ),
                            );
                          },
                        );
                      },
                    ),
                  ],
                  SizedBox(height: 24.sp),

                  AuthFooterLink(
                    leadingText: context.l10n.dontHaveAnAccount,
                    linkText: context.l10n.signUp,
                    onTap: () => Navigator.pushReplacementNamed(
                      context,
                      RoutesName.signUp,
                    ),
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
