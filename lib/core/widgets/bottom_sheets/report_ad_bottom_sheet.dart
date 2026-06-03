import 'package:cell_it/configs/app_images/app_images.dart';
import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/configs/styles/app_text_styles.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class ReportAdBottomSheet extends StatefulWidget {
  const ReportAdBottomSheet({super.key});

  @override
  State<ReportAdBottomSheet> createState() => _ReportAdBottomSheetState();
}

class _ReportAdBottomSheetState extends State<ReportAdBottomSheet> {
  int _selectedOptionIndex = 0;

  final List<String> _reportOptions = [
    'Misleading or inaccurate photos',
    'Wrong price listed',
    'Item already sold',
    'Spam or duplicate listing',
    'Prohibited or illegal item',
    'Possible scam',
    'Other',
  ];

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Container(
      height: MediaQuery.of(context).size.height * 0.9,
      padding: EdgeInsets.only(bottom: bottomInset),
      decoration: BoxDecoration(
        color: AppColors.whiteColor,
        borderRadius: BorderRadius.vertical(top: Radius.circular(32.r)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeader(context),
          Expanded(
            child: ListView(
              padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 24.h),
              children: [
                Text(
                  'Message',
                  style: AppTextStyles.title2.copyWith(
                    fontWeight: FontWeight.w400,
                    color: AppColors.color1E1E1E,
                  ),
                ),
                SizedBox(height: 8.h),
                _buildTextField(
                  hint: 'Please describe your issue in detail...',
                  maxLines: 5,
                ),
                SizedBox(height: 10.h),
                ...List.generate(_reportOptions.length, (index) {
                  return _buildRadioOption(
                    title: _reportOptions[index],
                    index: index,
                  );
                }),
                SizedBox(height: 40.h),
              ],
            ),
          ),
          _buildBottomButton(),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(20.w, 16.h, 20.w, 16.h),
      child: Column(
        children: [
          Container(
            width: 40.w,
            height: 4.h,
            margin: EdgeInsets.only(bottom: 16.h),
            decoration: BoxDecoration(
              color: const Color(0xFFE2E8F0),
              borderRadius: BorderRadius.circular(2.r),
            ),
          ),
          Row(
            children: [
              GestureDetector(
                onTap: () => Navigator.pop(context),
                child: Image.asset(
                  AppImages.arrowleft,
                  height: 24.h,
                  width: 24.w,
                ),
              ),
              SizedBox(width: 16.w),
              Text(
                'Report this Ad',
                style: AppTextStyles.title2.copyWith(fontSize: 18.sp),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTextField({required String hint, int maxLines = 1}) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.whiteColor,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: TextFormField(
        maxLines: maxLines,
        decoration: InputDecoration(
          border: InputBorder.none,
          contentPadding: EdgeInsets.symmetric(
            horizontal: 16.w,
            vertical: 14.h,
          ),
          hintText: hint,
          hintStyle: AppTextStyles.title2.copyWith(
            color: const Color(0xFFD1D5DB),
            fontWeight: FontWeight.w400,
          ),
        ),
      ),
    );
  }

  Widget _buildRadioOption({required String title, required int index}) {
    final isSelected = _selectedOptionIndex == index;

    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedOptionIndex = index;
        });
      },
      child: Container(
        margin: EdgeInsets.only(bottom: 8.h),
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
        decoration: BoxDecoration(
          color: isSelected
              ? const Color(0xFF4C6FFF).withValues(alpha: 0.05)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(10.r),
        ),
        child: Row(
          children: [
            Container(
              width: 20.sp,
              height: 20.sp,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: isSelected
                      ? AppColors.stepperTextColor
                      : const Color(0xFF8B8E97).withValues(alpha: 0.60),
                  width: isSelected ? 6.sp : 2.sp,
                ),
              ),
            ),
            SizedBox(width: 12.w),
            Expanded(
              child: Text(
                title,
                style: TextStyle(
                  fontFamily: 'DMSans',
                  fontSize: 12.sp,
                  fontWeight: FontWeight.w400,
                  color: const Color(0xFF0B0B0F), // Dark text
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomButton() {
    return Container(
      padding: EdgeInsets.fromLTRB(20.w, 16.h, 20.w, 24.h),
      decoration: const BoxDecoration(
        color: AppColors.whiteColor,
        border: Border(top: BorderSide(color: Color(0xFFF1F5F9))),
      ),
      child: SizedBox(
        width: double.infinity,
        height: 52.h,
        child: ElevatedButton(
          onPressed: () {},
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(
              0xFFC24E39,
            ), // Custom red color from design
            foregroundColor: AppColors.whiteColor,
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12.r),
            ),
          ),
          child: Text(
            'Submit Report',
            style: AppTextStyles.buttonText.copyWith(
              color: AppColors.whiteColor,
              fontSize: 15.sp,
            ),
          ),
        ),
      ),
    );
  }
}
