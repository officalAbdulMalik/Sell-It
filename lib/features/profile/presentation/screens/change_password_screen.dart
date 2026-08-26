import 'package:cell_it/configs/app_images/app_images.dart';
import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/configs/components/button_component.dart';
import 'package:cell_it/configs/components/custom_app_bar.dart';
import 'package:cell_it/configs/components/custom_text_field.dart';
import 'package:cell_it/configs/styles/app_text_styles.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:cell_it/features/profile/presentation/bloc/profile_bloc.dart';
import 'package:cell_it/features/profile/presentation/bloc/profile_event.dart';
import 'package:cell_it/features/profile/presentation/bloc/profile_state.dart';

class ChangePasswordScreen extends StatefulWidget {
  const ChangePasswordScreen({super.key});

  @override
  State<ChangePasswordScreen> createState() => _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends State<ChangePasswordScreen> {
  final _oldPasswordController = TextEditingController();
  final _newPasswordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<ProfileBloc, ProfileState>(
      listener: (context, state) {
        if (state is ProfileChangePasswordSuccess) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(state.message)));
          Navigator.popUntil(context, (route) => route.isFirst);
        } else if (state is ProfileChangePasswordError) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(state.message)));
        }
      },
      builder: (context, state) {
        return Scaffold(
          backgroundColor: AppColors.bgColor,
          appBar: CustomAppBar(
            title: "Change Password",
            titleStyle: AppTextStyles.headerTextstyle,
          ),
          body: SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(16.sp, 16.sp, 16.sp, 100.sp),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildTextField(
                  'Old Password',
                  'Enter old password',
                  _oldPasswordController,
                ),
                _buildTextField(
                  'New Password',
                  'Enter new password',
                  _newPasswordController,
                ),
                _buildTextField(
                  'Confirm Password',
                  'Enter new password again',
                  _confirmPasswordController,
                ),

                Container(
                  padding: EdgeInsets.all(16.sp),
                  decoration: BoxDecoration(
                    color: AppColors.whiteColor,
                    borderRadius: BorderRadius.circular(16.r),
                    border: Border.all(color: AppColors.borderOutlineColor),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildRequirementItem('Must have at least 8 characters'),
                      _buildRequirementItem('Must have at least 1 number'),
                      _buildRequirementItem('Must have at least 1 letter'),
                      _buildRequirementItem(
                        'Must have at least 1 special character (@,#,\$,%,etc)',
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          bottomNavigationBar: SafeArea(
            child: Padding(
              padding: EdgeInsets.only(
                left: 16.sp,
                right: 16.sp,
                top: 16.sp,
                bottom: 10.sp,
              ),
              child: ButtonComponent(
                text: 'Save',
                showIconLeft: false,
                showIcon: false,
                borderRadius: 12.r,
                height: 52.sp,
                isLoading: state is ProfileChangePasswordLoading,
                onPressed: () {
                  if (_newPasswordController.text.isEmpty ||
                      _oldPasswordController.text.isEmpty ||
                      _confirmPasswordController.text.isEmpty) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Please fill all fields')),
                    );
                    return;
                  }
                  if (_newPasswordController.text !=
                      _confirmPasswordController.text) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Passwords do not match')),
                    );
                    return;
                  }
                  context.read<ProfileBloc>().add(
                    ChangePasswordEvent(
                      oldPassword: _oldPasswordController.text,
                      newPassword: _newPasswordController.text,
                    ),
                  );
                },
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildTextField(
    String label,
    String hint,
    TextEditingController controller,
  ) {
    return Padding(
      padding: EdgeInsets.only(bottom: 16.sp),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: AppTextStyles.labelText),
          SizedBox(height: 8.sp),
          CustomTextField(
            controller: controller,
            hintText: hint,
            obscureText: true,
          ),
        ],
      ),
    );
  }

  Widget _buildRequirementItem(String text) {
    return Padding(
      padding: EdgeInsets.only(bottom: 8.sp),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.only(top: 6.sp, right: 8.sp),
            child: Icon(
              Icons.circle,
              size: 7.sp,
              color: AppColors.cardLightTextColor,
            ),
          ),
          Expanded(
            child: Text(
              text,
              style: AppTextStyles.bodyMedium19.copyWith(
                color: AppColors.blackColor,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
