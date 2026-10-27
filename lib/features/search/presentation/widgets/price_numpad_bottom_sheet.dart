import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/configs/styles/app_text_styles.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:cell_it/core/utils/app_bottom_sheet.dart';
import 'package:cell_it/core/localization/app_locale.dart';

class PriceNumpadBottomSheet extends StatefulWidget {
  final String title;
  final int initialValue;

  const PriceNumpadBottomSheet({
    super.key,
    required this.title,
    required this.initialValue,
  });

  static Future<int?> show(
    BuildContext context, {
    required String title,
    required int initialValue,
  }) {
    return AppBottomSheet.show<int>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.whiteColor,
      useRootNavigator: true,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
      ),
      builder: (context) =>
          PriceNumpadBottomSheet(title: title, initialValue: initialValue),
    );
  }

  @override
  State<PriceNumpadBottomSheet> createState() => _PriceNumpadBottomSheetState();
}

class _PriceNumpadBottomSheetState extends State<PriceNumpadBottomSheet> {
  late String _currentValue;

  @override
  void initState() {
    super.initState();
    _currentValue = widget.initialValue > 0
        ? widget.initialValue.toString()
        : '';
  }

  void _onKeyTap(String key) {
    setState(() {
      if (key == 'BACKSPACE') {
        if (_currentValue.isNotEmpty) {
          _currentValue = _currentValue.substring(0, _currentValue.length - 1);
        }
      } else {
        if (_currentValue.length < 7) {
          if (_currentValue == '0' && key != '00') {
            _currentValue = key;
          } else if (_currentValue.isEmpty && (key == '0' || key == '00')) {
            _currentValue = '0';
          } else {
            _currentValue += key;
          }
        }
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final displayValue = _currentValue.isEmpty ? '0' : _currentValue;

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 20.sp, vertical: 16.sp),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Grabber
            Container(
              width: 40.sp,
              height: 4.sp,
              decoration: BoxDecoration(
                color: const Color(0xFFE2E8F0),
                borderRadius: BorderRadius.circular(2.r),
              ),
            ),
            SizedBox(height: 16.sp),
            // Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  widget.title,
                  style: AppTextStyles.labelText1.copyWith(
                    color: AppColors.blackTextColor,
                    fontWeight: FontWeight.w600,
                    fontSize: 18.sp,
                  ),
                ),
                IconButton(
                  icon: Icon(
                    Icons.close,
                    color: AppColors.titleTextColor,
                    size: 22.sp,
                  ),
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            ),
            SizedBox(height: 16.sp),
            // Price Display Box
            Container(
              width: double.infinity,
              padding: EdgeInsets.symmetric(vertical: 18.sp, horizontal: 20.sp),
              decoration: BoxDecoration(
                color: AppColors.colorF1F1F3,
                borderRadius: BorderRadius.circular(16.r),
                border: Border.all(
                  color: AppColors.stepperTextColor.withValues(alpha: 0.3),
                  width: 1.5,
                ),
              ),
              alignment: Alignment.center,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    context.l10n.currencyRsPrefix,
                    style: AppTextStyles.labelText1.copyWith(
                      color: AppColors.stepperTextColor,
                      fontSize: 26.sp,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    displayValue,
                    style: AppTextStyles.labelText1.copyWith(
                      color: AppColors.blackTextColor,
                      fontSize: 28.sp,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: 20.sp),
            // Num Pad Grid
            _buildNumpadRow(['1', '2', '3']),
            SizedBox(height: 12.sp),
            _buildNumpadRow(['4', '5', '6']),
            SizedBox(height: 12.sp),
            _buildNumpadRow(['7', '8', '9']),
            SizedBox(height: 12.sp),
            _buildNumpadRow(['00', '0', 'BACKSPACE']),
            SizedBox(height: 24.sp),
            // Apply Button
            SizedBox(
              width: double.infinity,
              height: 50.sp,
              child: ElevatedButton(
                onPressed: () {
                  final val = int.tryParse(_currentValue) ?? 0;
                  Navigator.of(context).pop(val);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.stepperTextColor,
                  foregroundColor: AppColors.whiteColor,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14.r),
                  ),
                  elevation: 0,
                ),
                child: Text(
                  context.l10n.setPrice,
                  style: AppTextStyles.bodyMedium18.copyWith(
                    color: AppColors.whiteColor,
                    fontSize: 16.sp,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNumpadRow(List<String> keys) {
    return Row(
      children: keys.map((key) {
        return Expanded(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 6.sp),
            child: Material(
              color: const Color(0xFFF8F9FB),
              borderRadius: BorderRadius.circular(14.r),
              child: InkWell(
                onTap: () => _onKeyTap(key),
                borderRadius: BorderRadius.circular(14.r),
                child: Container(
                  height: 52.sp,
                  alignment: Alignment.center,
                  child: key == 'BACKSPACE'
                      ? Icon(
                          Icons.backspace_outlined,
                          color: AppColors.blackTextColor,
                          size: 22.sp,
                        )
                      : Text(
                          key,
                          style: AppTextStyles.labelText1.copyWith(
                            color: AppColors.blackTextColor,
                            fontSize: 22.sp,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}
