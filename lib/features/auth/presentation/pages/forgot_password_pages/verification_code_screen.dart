import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/configs/components/button_component.dart';
import 'package:cell_it/configs/routes/routes_name.dart';
import 'package:cell_it/configs/styles/app_text_styles.dart';
import 'package:cell_it/features/auth/presentation/bloc/login_bloc.dart';
import 'package:cell_it/features/auth/presentation/widgets/auth_back_app_bar.dart';
import 'package:cell_it/features/auth/presentation/widgets/auth_error_container.dart';
import 'package:cell_it/features/auth/presentation/widgets/otp_box.dart';
import 'package:cell_it/features/profile/presentation/bloc/profile_bloc.dart';
import 'package:cell_it/features/profile/presentation/bloc/profile_event.dart';

class VerificationCodeScreen extends StatefulWidget {
  final String email;
  final bool isForgotPassword;

  const VerificationCodeScreen({
    super.key,
    required this.email,
    this.isForgotPassword = false,
  });

  @override
  State<VerificationCodeScreen> createState() => _VerificationCodeScreenState();
}

class _VerificationCodeScreenState extends State<VerificationCodeScreen> {
  final List<TextEditingController> _otpControllers = List.generate(
    6,
    (_) => TextEditingController(),
  );
  String? _errorMessage;

  @override
  void dispose() {
    for (var c in _otpControllers) {
      c.dispose();
    }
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
                  Text('Check your Email', style: AppTextStyles.title),
                  SizedBox(height: 8.sp),
                  Text(
                    'We sent a code to ${widget.email.trim()}',
                    style: AppTextStyles.description,
                  ),
                  SizedBox(height: 32.sp),
                  AuthErrorContainer(errorMessage: _errorMessage),

                  /// OTP Boxes
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: List.generate(
                      6,
                      (index) => OtpBox(controller: _otpControllers[index]),
                    ),
                  ),

                  SizedBox(height: 16.sp),

                  BlocConsumer<LoginBloc, LoginState>(
                    listener: (context, state) {
                      if (state is VerifyEmailLoaded) {
                        context.read<ProfileBloc>().add(
                          FetchUserProfileEvent(),
                        );
                        Navigator.pushNamedAndRemoveUntil(
                          context,
                          RoutesName.home,
                          (route) => false,
                        );
                      } else if (state is VerifyResetOtpLoaded) {
                        Navigator.pushNamed(
                          context,
                          RoutesName.newPassword,
                          arguments: {
                            'email': widget.email.trim(),
                            'otp': _otpControllers.map((c) => c.text).join(),
                          },
                        );
                      } else if (state is LoginError) {
                        setState(() => _errorMessage = state.error);
                      }
                    },
                    builder: (context, state) {
                      return ButtonComponent(
                        text: 'Verify Code',
                        showIconLeft: false,
                        isLoading: state is LoginLoading,
                        onPressed: () {
                          final otp = _otpControllers.map((c) => c.text).join();
                          if (otp.length < 6) {
                            setState(
                              () => _errorMessage = 'Code must be 6 digits',
                            );
                            return;
                          }

                          setState(() => _errorMessage = null);
                          if (widget.isForgotPassword) {
                            context.read<LoginBloc>().add(
                              VerifyResetOtpRequestEvent(
                                data: {
                                  'email': widget.email.trim(),
                                  'code': otp,
                                },
                              ),
                            );
                            return;
                          }

                          context.read<LoginBloc>().add(
                            VerifyEmailRequestEvent(
                              data: {'email': widget.email.trim(), 'code': otp},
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
