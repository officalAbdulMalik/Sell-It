import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:cell_it/configs/app_images/app_images.dart';
import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/configs/components/button_component.dart';
import 'package:cell_it/configs/components/social_button_component.dart';
import 'package:cell_it/configs/components/custom_text_field.dart';
import 'package:cell_it/configs/components/phone_field.dart';
import 'package:cell_it/configs/routes/routes_name.dart';
import 'package:cell_it/configs/styles/app_text_styles.dart';
import 'package:cell_it/features/auth/presentation/bloc/signup_bloc.dart';
import 'package:cell_it/features/profile/presentation/bloc/profile_bloc.dart';
import 'package:cell_it/features/profile/presentation/bloc/profile_event.dart';
import 'package:cell_it/features/auth/presentation/widgets/auth_error_container.dart';
import 'package:cell_it/features/auth/presentation/widgets/auth_or_divider.dart';
import 'package:cell_it/features/auth/presentation/widgets/auth_footer_link.dart';
import 'package:cell_it/core/utils/validation_helper.dart';
import 'package:cell_it/core/widgets/bottom_sheets/auth_login_bottom_sheet.dart';
import 'package:cell_it/core/di/injection_container.dart';
import 'package:cell_it/core/utils/app_bottom_sheet.dart';
import 'package:cell_it/core/localization/app_locale.dart';

class AuthSignupBottomSheet extends StatefulWidget {
  const AuthSignupBottomSheet({super.key});

  static Future<void> show(BuildContext context) {
    return AppBottomSheet.show(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => BlocProvider<SignupBloc>(
        create: (context) => sl<SignupBloc>(),
        child: const AuthSignupBottomSheet(),
      ),
    );
  }

  @override
  State<AuthSignupBottomSheet> createState() => _AuthSignupBottomSheetState();
}

class _AuthSignupBottomSheetState extends State<AuthSignupBottomSheet> {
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
                    context.l10n.signUpTitle,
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

              Text(context.l10n.createAccount, style: AppTextStyles.title),
              SizedBox(height: 8.sp),
              Text(
                context.l10n.loginOrSignUp,
                style: AppTextStyles.bodyMedium16,
              ),
              SizedBox(height: 24.sp),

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
                prefixIcon: Image.asset(AppImages.personIcon, scale: 4.sp),
                onChanged: (_) {
                  if (_errorMessage != null) {
                    setState(() => _errorMessage = null);
                  }
                },
              ),
              SizedBox(height: 16.sp),

              Padding(
                padding: EdgeInsets.symmetric(horizontal: 4.sp),
                child: Text(context.l10n.email, style: AppTextStyles.labelText),
              ),
              SizedBox(height: 10.sp),
              CustomTextField(
                keyboardType: TextInputType.emailAddress,
                controller: emailController,
                hintText: context.l10n.emailHint,
                prefixIcon: Image.asset(AppImages.emailIcon, scale: 4.sp),
                onChanged: (_) {
                  if (_errorMessage != null) {
                    setState(() => _errorMessage = null);
                  }
                },
              ),
              SizedBox(height: 16.sp),

              Padding(
                padding: EdgeInsets.symmetric(horizontal: 4.sp),
                child: Text(context.l10n.phone, style: AppTextStyles.labelText),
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
              SizedBox(height: 10.sp),
              CustomTextField(
                controller: passwordController,
                hintText: '**********',
                prefixIcon: Image.asset(AppImages.passwordIcon, scale: 4.sp),
                obscureText: true,
                onChanged: (_) {
                  if (_errorMessage != null) {
                    setState(() => _errorMessage = null);
                  }
                },
              ),
              SizedBox(height: 24.sp),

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
                    // Dismiss the bottom sheet and push the verification code screen
                    Navigator.pop(context);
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
                    context.read<ProfileBloc>().add(FetchUserProfileEvent());
                    Navigator.pop(context);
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

              SizedBox(height: 24.sp),

              const AuthOrDivider(),
              SizedBox(height: 24.sp),

              BlocBuilder<SignupBloc, SignupState>(
                builder: (context, state) {
                  return SocialButtonComponent(
                    image: AppImages.googleIcon,
                    text: context.l10n.continueWithGoogleCap,
                    isLoading:
                        state is SignupLoading && state.provider == 'google',
                    onTap: () {
                      context.read<SignupBloc>().add(
                        const SocialSignupRequestEvent(authProvider: 'google'),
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
                          state is SignupLoading && state.provider == 'apple',
                      onTap: () {
                        context.read<SignupBloc>().add(
                          const SocialSignupRequestEvent(authProvider: 'apple'),
                        );
                      },
                    );
                  },
                ),
              ],

              SizedBox(height: 24.sp),

              AuthFooterLink(
                leadingText: context.l10n.alreadyHaveAnAccount,
                linkText: context.l10n.signIn,
                onTap: () {
                  Navigator.pop(context);
                  AuthLoginBottomSheet.show(context);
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
