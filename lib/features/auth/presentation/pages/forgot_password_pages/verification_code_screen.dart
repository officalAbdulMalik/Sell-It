import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:cell_it/configs/app_images/app_images.dart';
import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/configs/components/button_component.dart';
import 'package:cell_it/configs/routes/routes_name.dart';
import 'package:cell_it/configs/styles/app_text_styles.dart';
import 'package:cell_it/features/auth/presentation/bloc/login_bloc.dart';
import 'package:cell_it/features/auth/presentation/widgets/auth_error_container.dart';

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
      body: Padding(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Check your Email', style: AppTextStyles.title),
            SizedBox(height: 8.h),
            Text(
              'We sent a code to ${widget.email.trim()}',
              style: AppTextStyles.description,
            ),
            SizedBox(height: 32.h),
            AuthErrorContainer(errorMessage: _errorMessage),

            /// OTP Boxes
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: List.generate(
                6,
                (index) => OtpBox(controller: _otpControllers[index]),
              ),
            ),

            SizedBox(height: 16.h),

            BlocConsumer<LoginBloc, LoginState>(
              listener: (context, state) {
                if (state is VerifyEmailLoaded) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        state.verifyEmailResponseModel.message ??
                            'Account verified successfully',
                      ),
                      backgroundColor: Colors.green,
                    ),
                  );
                  Navigator.pushNamedAndRemoveUntil(
                    context,
                    RoutesName.home,
                    (route) => false,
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
                        () => _errorMessage = 'Please enter all 6 digits',
                      );
                      return;
                    }
                    if (widget.isForgotPassword) {
                      Navigator.pushNamed(
                        context,
                        RoutesName.newPassword,
                        arguments: {'email': widget.email.trim(), 'otp': otp},
                      );
                      return;
                    }

                    setState(() => _errorMessage = null);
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
    );
  }
}

class OtpBox extends StatelessWidget {
  final TextEditingController controller;
  const OtpBox({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 48.w,
      height: 63.h,
      child: TextField(
        textAlign: TextAlign.center,
        textAlignVertical: TextAlignVertical.center,
        keyboardType: TextInputType.number,
        controller: controller,
        maxLength: 1,
        style: TextStyle(
          fontFamily: 'PlusJakartaSans',
          fontSize: 16.sp,
          fontWeight: FontWeight.w600,
          color: AppColors.titleTextColor,
        ),
        decoration: InputDecoration(
          counterText: "",
          fillColor: AppColors.whiteColor,
          hintText: "○",
          errorStyle: const TextStyle(fontSize: 0, height: 0),
          hintStyle: TextStyle(
            fontSize: 10.sp,
            color: AppColors.TextFieldHintColor,
          ),
          filled: true,
          contentPadding: EdgeInsets.zero,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12.r),
            borderSide: const BorderSide(color: Color(0xFFE6E6E6)),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12.r),
            borderSide: const BorderSide(color: Color(0xFFE6E6E6)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12.r),
            borderSide: const BorderSide(
              color: AppColors.primaryColor,
              width: 1.5,
            ),
          ),
        ),
        onChanged: (value) {
          if (value.length == 1) {
            FocusScope.of(context).nextFocus();
          }
        },
      ),
    );
  }
}
