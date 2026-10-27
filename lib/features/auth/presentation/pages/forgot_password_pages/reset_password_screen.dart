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
import 'package:cell_it/features/auth/presentation/widgets/auth_back_app_bar.dart';
import 'package:cell_it/features/auth/presentation/widgets/auth_error_container.dart';
import 'package:cell_it/core/utils/validation_helper.dart';
import 'package:cell_it/core/localization/app_locale.dart';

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
    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: Scaffold(
        backgroundColor: AppColors.bgColor,
        appBar: const AuthBackAppBar(),
        body: SafeArea(
          child: SingleChildScrollView(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.sp, vertical: 10.sp),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(context.l10n.resetPassword, style: AppTextStyles.title),
                  SizedBox(height: 8.sp),
                  Text(
                    context.l10n.resetPasswordDescription,
                    style: AppTextStyles.description,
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

                  BlocConsumer<LoginBloc, LoginState>(
                    listener: (context, state) {
                      if (state is ForgotPasswordLoaded) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              context.l10n.messageWithOtp(
                                '${state.forgotPasswordResponseModel.msg}',
                                '${state.forgotPasswordResponseModel.otp}',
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
                            'isForgotPassword': true,
                          },
                        );
                      } else if (state is LoginError) {
                        setState(() => _errorMessage = state.error);
                      }
                    },
                    builder: (context, state) {
                      final isLoading = state is LoginLoading;
                      return ButtonComponent(
                        showIconLeft: false,
                        text: context.l10n.sendResetLink,
                        width: double.infinity,
                        isLoading: isLoading,
                        onPressed: isLoading
                            ? null
                            : () {
                                final email = emailController.text.trim();
                                final emailError =
                                    ValidationHelper.validateEmail(email);
                                if (emailError != null) {
                                  setState(() => _errorMessage = emailError);
                                  return;
                                }
                                setState(() => _errorMessage = null);
                                context.read<LoginBloc>().add(
                                  ForgotPasswordRequestEvent(
                                    data: {'email': email},
                                  ),
                                );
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
      ),
    );
  }
}
