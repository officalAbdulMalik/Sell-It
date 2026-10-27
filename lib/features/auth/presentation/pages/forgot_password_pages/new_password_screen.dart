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

class NewPasswordScreen extends StatefulWidget {
  final String email;
  final String otp;

  const NewPasswordScreen({super.key, required this.email, required this.otp});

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
                  Text(context.l10n.newPassword, style: AppTextStyles.title),
                  SizedBox(height: 8.sp),
                  Text(
                    context.l10n.newPasswordDescription,
                    style: AppTextStyles.description,
                  ),
                  SizedBox(height: 32.sp),

                  AuthErrorContainer(errorMessage: _errorMessage),

                  /// Password
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 4.sp),
                    child: Text(
                      context.l10n.newPassword,
                      style: AppTextStyles.labelText,
                    ),
                  ),
                  SizedBox(height: 8.sp),
                  CustomTextField(
                    controller: _passwordController,
                    hintText: '********',
                    prefixIcon: Image.asset(
                      AppImages.passwordIcon,
                      width: 24,
                      height: 24,
                    ),
                    suffixIcon: Image.asset(
                      AppImages.eyeIcon,
                      width: 24,
                      height: 24,
                    ),
                    obscureText: true,
                  ),

                  SizedBox(height: 16.sp),

                  /// Confirm Password
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 4.sp),
                    child: Text(
                      context.l10n.confirmNewPassword,
                      style: AppTextStyles.labelText,
                    ),
                  ),
                  SizedBox(height: 8.sp),
                  CustomTextField(
                    controller: _confirmPasswordController,
                    hintText: '********',
                    prefixIcon: Image.asset(
                      AppImages.passwordIcon,
                      width: 24,
                      height: 24,
                    ),
                    suffixIcon: Image.asset(
                      AppImages.eyeIcon,
                      width: 24,
                      height: 24,
                    ),
                    obscureText: true,
                  ),

                  SizedBox(height: 24.sp),

                  BlocConsumer<LoginBloc, LoginState>(
                    listener: (context, state) {
                      if (state is ResetPasswordLoaded) {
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
                        text: context.l10n.resetPassword,
                        width: double.infinity,
                        showIconLeft: false,
                        isLoading: state is LoginLoading,
                        onPressed: () {
                          final passwordError =
                              ValidationHelper.validatePassword(
                                _passwordController.text,
                              );
                          if (passwordError != null) {
                            setState(() => _errorMessage = passwordError);
                            return;
                          }
                          if (_confirmPasswordController.text.isEmpty) {
                            setState(
                              () => _errorMessage =
                                  context.l10n.confirmNewPasswordValidation,
                            );
                            return;
                          }
                          if (_passwordController.text !=
                              _confirmPasswordController.text) {
                            setState(
                              () => _errorMessage =
                                  context.l10n.passwordsDoNotMatch,
                            );
                            return;
                          }

                          setState(() => _errorMessage = null);
                          context.read<LoginBloc>().add(
                            ResetPasswordRequestEvent(
                              data: {
                                'email': widget.email.trim(),
                                'code': widget.otp,
                                'newPassword': _passwordController.text,
                                'confirmNewPassword':
                                    _confirmPasswordController.text,
                              },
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
