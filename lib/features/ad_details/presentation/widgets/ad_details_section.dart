import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/configs/styles/app_text_styles.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class AdDetailsSection extends StatefulWidget {
  const AdDetailsSection({super.key});

  @override
  State<AdDetailsSection> createState() => _AdDetailsSectionState();
}

class _AdDetailsSectionState extends State<AdDetailsSection> {
  bool _showAll = false;

  final List<Map<String, String>> _allFields = [
    {'Brand': 'Apple'},
    {'Model': 'MacBook Pro 16"'},
    {'Year': '2023'},
    {'Processor': 'M3 Pro (12-core)'},
    {'Memory': '18GB Unified'},
    {'Storage': '512GB SSD'},
    {'Retail Price': '\$3,499 new'},
    {'Condition': 'Excellent'},
    {'Battery Health': '100%'},
    {'Cycle Count': '24'},
    {'Warranty': 'AppleCare+ 2026'},
    {'Color': 'Space Black'},
  ];

  @override
  Widget build(BuildContext context) {
    final fieldsToShow = _showAll ? _allFields : _allFields.take(7).toList();

    return Container(
      decoration: BoxDecoration(
        color: AppColors.whiteColor,
        borderRadius: BorderRadius.circular(16.r),
      ),
      child: Column(
        children: [
          ListView.separated(
            padding: EdgeInsets.zero,
            physics: const NeverScrollableScrollPhysics(),
            shrinkWrap: true,
            itemCount: fieldsToShow.length,
            separatorBuilder: (context, index) => Divider(
              height: 1,
              thickness: 1,
              color: const Color(0xFFF1F5F9),
              indent: 16.w,
              endIndent: 16.w,
            ),
            itemBuilder: (context, index) {
              final field = fieldsToShow[index];
              final key = field.keys.first;
              final value = field.values.first;
              return Padding(
                padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      key,
                      style: AppTextStyles.title2.copyWith(fontSize: 13.sp),
                    ),
                    Text(
                      value,
                      style: TextStyle(
                        fontFamily: 'PlusJakartaSans',
                        fontSize: 13.sp,
                        fontWeight: FontWeight.w500,
                        color: const Color(0xFF6366F1),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
          if (!_showAll)
            GestureDetector(
              onTap: () {
                setState(() {
                  _showAll = true;
                });
              },
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: 16.h),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'Show all 12 fields',
                      style: TextStyle(
                        fontFamily: 'PlusJakartaSans',
                        fontSize: 13.sp,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFF6366F1),
                      ),
                    ),
                    SizedBox(width: 4.w),
                    Icon(
                      Icons.keyboard_arrow_down_rounded,
                      color: const Color(0xFF6366F1),
                      size: 16.sp,
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
