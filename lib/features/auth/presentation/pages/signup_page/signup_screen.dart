import 'dart:io';
import 'package:cell_it/configs/color/colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:cell_it/configs/app_images/app_images.dart';
import 'package:cell_it/configs/components/button_component.dart';
import 'package:cell_it/configs/components/social_button_component.dart';
import 'package:cell_it/configs/components/custom_text_field.dart';
import 'package:cell_it/configs/components/phone_field.dart';
import 'package:cell_it/configs/routes/routes_name.dart';
import 'package:cell_it/configs/styles/app_text_styles.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:cell_it/features/auth/presentation/bloc/signup_bloc.dart';
import 'package:cell_it/features/profile/presentation/bloc/profile_bloc.dart';
import 'package:cell_it/features/profile/presentation/bloc/profile_event.dart';
import 'package:cell_it/features/auth/presentation/widgets/auth_error_container.dart';
import 'package:cell_it/features/auth/presentation/widgets/auth_or_divider.dart';
import 'package:cell_it/features/auth/presentation/widgets/auth_footer_link.dart';
import 'package:cell_it/core/utils/validation_helper.dart';
import 'package:cell_it/features/localization/presentation/widgets/language_switch_button.dart';
import 'package:cell_it/core/localization/app_locale.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final TextEditingController nameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();

  String _selectedPhoneCode = '92';
  String? _errorMessage;

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    phoneController.dispose();
    super.dispose();
  }

  bool _validateForm() {
    final nameError = ValidationHelper.validateFullName(nameController.text);
    if (nameError != null) {
      setState(() => _errorMessage = nameError);
      return false;
    }

    final emailError = ValidationHelper.validateEmail(emailController.text);
    if (emailError != null) {
      setState(() => _errorMessage = emailError);
      return false;
    }

    final phoneError = ValidationHelper.validatePhone(phoneController.text);
    if (phoneError != null) {
      setState(() => _errorMessage = phoneError);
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
              padding: EdgeInsets.symmetric(horizontal: 16.sp, vertical: 10.sp),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.start,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Align(
                    alignment: AlignmentDirectional.centerEnd,
                    child: LanguageSwitchButton(),
                  ),
                  SizedBox(height: 8.sp),
                  Text(context.l10n.createAccount, style: AppTextStyles.title),
                  SizedBox(height: 8.sp),
                  Text(
                    context.l10n.joinUsToGetStarted,
                    style: AppTextStyles.description,
                  ),
                  SizedBox(height: 32.sp),

                  AuthErrorContainer(errorMessage: _errorMessage),

                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 4.sp),
                    child: Text(
                      context.l10n.fullName,
                      style: AppTextStyles.labelText,
                    ),
                  ),
                  SizedBox(height: 10.sp),
                  CustomTextField(
                    controller: nameController,
                    hintText: context.l10n.fullNameHint,
                    prefixIcon: Image.asset(
                      AppImages.personIcon,
                      width: 24.r,
                      height: 24.r,
                    ),
                    onChanged: (_) {
                      if (_errorMessage != null) {
                        setState(() => _errorMessage = null);
                      }
                    },
                  ),
                  SizedBox(height: 8.sp),

                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 4.sp),
                    child: Text(
                      context.l10n.email,
                      style: AppTextStyles.labelText,
                    ),
                  ),
                  SizedBox(height: 10.sp),
                  CustomTextField(
                    keyboardType: TextInputType.emailAddress,
                    controller: emailController,
                    hintText: context.l10n.emailHint,
                    prefixIcon: Image.asset(
                      AppImages.emailIcon,
                      width: 24.r,
                      height: 24.r,
                    ),
                    onChanged: (_) {
                      if (_errorMessage != null) {
                        setState(() => _errorMessage = null);
                      }
                    },
                  ),
                  SizedBox(height: 8.sp),

                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 4.sp),
                    child: Text(
                      context.l10n.phone,
                      style: AppTextStyles.labelText,
                    ),
                  ),
                  SizedBox(height: 10.sp),
                  PhoneField(
                    phoneController: phoneController,
                    onCountryChanged: (country) {
                      setState(() => _selectedPhoneCode = country.phoneCode);
                    },
                  ),
                  SizedBox(height: 16.sp),

                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 4.sp),
                    child: Text(
                      context.l10n.password,
                      style: AppTextStyles.labelText,
                    ),
                  ),
                  SizedBox(height: 8.sp),
                  CustomTextField(
                    controller: passwordController,
                    hintText: '**********',
                    prefixIcon: Image.asset(
                      AppImages.passwordIcon,
                      width: 24.r,
                      height: 24.r,
                    ),
                    obscureText: true,
                    onChanged: (_) {
                      if (_errorMessage != null) {
                        setState(() => _errorMessage = null);
                      }
                    },
                  ),
                  SizedBox(height: 12.sp),

                  BlocConsumer<SignupBloc, SignupState>(
                    listener: (context, state) {
                      if (state is SignupSuccess) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              context.l10n.otpWithMessage(
                                '${state.responseModel.otpCode}',
                                '${state.responseModel.message}',
                              ),
                            ),
                            backgroundColor: Colors.green,
                          ),
                        );
                        Navigator.pushNamed(
                          context,
                          RoutesName.verificationCode,
                          arguments: {
                            'email': emailController.text.trim(),
                            'isForgotPassword': false,
                          },
                        );
                      }
                      if (state is SignupLoaded) {
                        context.read<ProfileBloc>().add(
                          FetchUserProfileEvent(),
                        );
                        Navigator.pushReplacementNamed(
                          context,
                          RoutesName.home,
                        );
                      }
                      if (state is SignupError) {
                        setState(() => _errorMessage = state.error);
                      }
                    },
                    builder: (context, state) {
                      return ButtonComponent(
                        text: context.l10n.createAccount,
                        showIconLeft: false,
                        isLoading:
                            state is SignupLoading && state.provider == 'email',
                        onPressed: () {
                          if (_validateForm()) {
                            context.read<SignupBloc>().add(
                              SignupRequestEvent(
                                fullname: nameController.text.trim(),
                                email: emailController.text.trim(),
                                password: passwordController.text.trim(),
                                phoneNumber:
                                    '+$_selectedPhoneCode${phoneController.text.trim()}',
                              ),
                            );
                          }
                        },
                        showIcon: false,
                      );
                    },
                  ),
                  SizedBox(height: 30.sp),

                  const AuthOrDivider(),
                  SizedBox(height: 34.sp),

                  BlocBuilder<SignupBloc, SignupState>(
                    builder: (context, state) {
                      return SocialButtonComponent(
                        image: AppImages.googleIcon,
                        text: context.l10n.continueWithGoogle,
                        isLoading:
                            state is SignupLoading &&
                            state.provider == 'google',
                        onTap: () {
                          context.read<SignupBloc>().add(
                            const SocialSignupRequestEvent(
                              authProvider: 'google',
                            ),
                          );
                        },
                      );
                    },
                  ),

                  if (Platform.isIOS) ...[
                    SizedBox(height: 12.sp),
                    BlocBuilder<SignupBloc, SignupState>(
                      builder: (context, state) {
                        return SocialButtonComponent(
                          image: AppImages.appleIcon,
                          text: context.l10n.continueWithApple,
                          isLoading:
                              state is SignupLoading &&
                              state.provider == 'apple',
                          onTap: () {
                            context.read<SignupBloc>().add(
                              const SocialSignupRequestEvent(
                                authProvider: 'apple',
                              ),
                            );
                          },
                        );
                      },
                    ),
                  ],
                  SizedBox(height: 20.sp),

                  AuthFooterLink(
                    leadingText: context.l10n.alreadyHaveAnAccount,
                    linkText: context.l10n.signIn,
                    onTap: () => Navigator.pushReplacementNamed(
                      context,
                      RoutesName.login,
                    ),
                  ),
                  SizedBox(height: 20.sp),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
