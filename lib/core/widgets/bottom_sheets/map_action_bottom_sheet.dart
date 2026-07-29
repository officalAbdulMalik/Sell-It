import 'package:cell_it/configs/app_images/app_images.dart';
import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/configs/styles/app_text_styles.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:cell_it/configs/components/button_component.dart';
import 'package:url_launcher/url_launcher.dart';

class MapActionBottomSheet extends StatefulWidget {
  final String location;
  const MapActionBottomSheet({super.key, required this.location});

  @override
  State<MapActionBottomSheet> createState() => _MapActionBottomSheetState();
}

class _MapActionBottomSheetState extends State<MapActionBottomSheet> {
  int _selectedOptionIndex = 0;

  final List<String> _options = [
    'Open in Maps',
    'Open in Google Maps',
    'Cancel',
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.whiteColor,
        borderRadius: BorderRadius.vertical(top: Radius.circular(38.r)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildHeader(context),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 16.h),
            child: Column(
              children: List.generate(_options.length, (index) {
                return _buildRadioOption(
                  title: _options[index],
                  index: index,
                  isCancel: index == 2,
                );
              }),
            ),
          ),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 24.w),
            child: ButtonComponent(
              text: 'Continue',
              height: 47.h,
              showIconLeft: false,
              showIcon: false,
              backgroundColor: AppColors.stepperTextColor,
              onPressed: () async {
                Navigator.pop(context);
                final location = widget.location;
                if (location.isEmpty) return;

                if (_selectedOptionIndex == 0) {
                  // Open in Maps (Apple Maps)
                  final url = Uri.parse('https://maps.apple.com/?q=${Uri.encodeComponent(location)}');
                  if (await canLaunchUrl(url)) {
                    await launchUrl(url);
                  }
                } else if (_selectedOptionIndex == 1) {
                  // Open in Google Maps
                  final url = Uri.parse('https://www.google.com/maps/search/?api=1&query=${Uri.encodeComponent(location)}');
                  if (await canLaunchUrl(url)) {
                    await launchUrl(url);
                  }
                }
              },
            ),
          ),
          SizedBox(height: MediaQuery.of(context).padding.bottom + 20.h),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(16.w, 16.h, 20.w, 16.h),
      child: Column(
        children: [
          Container(
            width: 36.w,
            height: 5.h,
            margin: EdgeInsets.only(bottom: 12.h),
            decoration: BoxDecoration(
              color: const Color(0xFFE2E8F0),
              borderRadius: BorderRadius.circular(100.r),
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
              SizedBox(width: 25.w),
              Text('Location', style: AppTextStyles.labelText1),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildRadioOption({
    required String title,
    required int index,
    required bool isCancel,
  }) {
    final isSelected = _selectedOptionIndex == index;

    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedOptionIndex = index;
        });
        if (isCancel) {
          Navigator.pop(context);
        }
      },
      child: Container(
        margin: EdgeInsets.only(bottom: 12.h),
        padding: EdgeInsets.symmetric(horizontal: 18.w, vertical: 11.h),
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.stepperTextColor.withValues(alpha: 0.07)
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
            SizedBox(width: 11.w),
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
}
