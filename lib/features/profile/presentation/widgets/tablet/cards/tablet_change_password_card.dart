import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/configs/components/custom_text_field.dart';
import 'package:cell_it/features/profile/presentation/bloc/profile_bloc.dart';
import 'package:cell_it/features/profile/presentation/bloc/profile_event.dart';
import 'package:cell_it/features/profile/presentation/widgets/tablet/tablet_right_header.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class TabletChangePasswordCard extends StatefulWidget {
  final VoidCallback? onBack;

  const TabletChangePasswordCard({super.key, this.onBack});

  @override
  State<TabletChangePasswordCard> createState() =>
      _TabletChangePasswordCardState();
}

class _TabletChangePasswordCardState extends State<TabletChangePasswordCard> {
  final TextEditingController _oldPasswordController = TextEditingController();
  final TextEditingController _newPasswordController = TextEditingController();
  final TextEditingController _confirmPasswordController =
      TextEditingController();

  @override
  void dispose() {
    _oldPasswordController.dispose();
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  void _changePassword() {
    if (_oldPasswordController.text.trim().isEmpty ||
        _newPasswordController.text.trim().isEmpty ||
        _confirmPasswordController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please fill all password fields'),
          backgroundColor: Color(0xFFEF4444),
        ),
      );
      return;
    }
    if (_newPasswordController.text != _confirmPasswordController.text) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('New password and confirm password do not match'),
          backgroundColor: Color(0xFFEF4444),
        ),
      );
      return;
    }

    context.read<ProfileBloc>().add(
          ChangePasswordEvent(
            oldPassword: _oldPasswordController.text,
            newPassword: _newPasswordController.text,
          ),
        );
    _oldPasswordController.clear();
    _newPasswordController.clear();
    _confirmPasswordController.clear();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Password changed successfully'),
        backgroundColor: Color(0xFF10B981),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TabletRightHeader(
          title: 'Change Password',
          subtitle: 'Set a new secure password for your account',
          onBack: widget.onBack,
        ),
        SizedBox(height: 24.sp),
        const TabletFieldLabel('Old Password'),
        CustomTextField(
          controller: _oldPasswordController,
          hintText: 'Enter old password',
          obscureText: true,
        ),
        SizedBox(height: 16.sp),
        const TabletFieldLabel('New Password'),
        CustomTextField(
          controller: _newPasswordController,
          hintText: 'Enter new password',
          obscureText: true,
        ),
        SizedBox(height: 16.sp),
        const TabletFieldLabel('Confirm Password'),
        CustomTextField(
          controller: _confirmPasswordController,
          hintText: 'Enter new password again',
          obscureText: true,
        ),
        SizedBox(height: 28.sp),
        Center(
          child: SizedBox(
            width: 320.sp,
            height: 50.sp,
            child: ElevatedButton(
              onPressed: _changePassword,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryColor,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12.r),
                ),
                elevation: 0,
              ),
              child: Text(
                'Save Password',
                style: TextStyle(
                  fontFamily: 'PlusJakartaSans',
                  color: Colors.white,
                  fontSize: 16.sp,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
