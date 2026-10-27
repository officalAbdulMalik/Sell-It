import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/configs/components/custom_text_field.dart';
import 'package:cell_it/features/profile/presentation/bloc/profile_bloc.dart';
import 'package:cell_it/features/profile/presentation/bloc/profile_event.dart';
import 'package:cell_it/features/profile/presentation/widgets/tablet/tablet_right_header.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:cell_it/core/localization/app_locale.dart';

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
        SnackBar(
          content: Text(context.l10n.fillAllPasswordFields),
          backgroundColor: Color(0xFFEF4444),
        ),
      );
      return;
    }
    if (_newPasswordController.text != _confirmPasswordController.text) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(context.l10n.newPasswordMismatch),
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
      SnackBar(
        content: Text(context.l10n.passwordChangedSuccess),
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
          title: context.l10n.changePasswordTitle,
          subtitle: context.l10n.setNewSecurePassword,
          onBack: widget.onBack,
        ),
        SizedBox(height: 24.sp),
        TabletFieldLabel(context.l10n.oldPassword),
        CustomTextField(
          controller: _oldPasswordController,
          hintText: context.l10n.enterOldPassword,
          obscureText: true,
        ),
        SizedBox(height: 16.sp),
        TabletFieldLabel(context.l10n.newPassword),
        CustomTextField(
          controller: _newPasswordController,
          hintText: context.l10n.enterNewPassword,
          obscureText: true,
        ),
        SizedBox(height: 16.sp),
        TabletFieldLabel(context.l10n.confirmPassword),
        CustomTextField(
          controller: _confirmPasswordController,
          hintText: context.l10n.enterNewPasswordAgain,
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
                context.l10n.savePassword,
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
