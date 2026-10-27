import 'package:cell_it/configs/app_images/app_images.dart';
import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/configs/styles/app_text_styles.dart';
import 'package:flutter/material.dart';
import 'package:cell_it/core/utils/gender_l10n.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:cell_it/configs/components/button_component.dart';
import 'package:cell_it/core/utils/app_bottom_sheet.dart';
import 'package:cell_it/core/localization/app_locale.dart';

class GenderBottomSheet {
  static void show({
    required BuildContext context,
    required String initialGender,
    required Function(String) onGenderSelected,
  }) {
    AppBottomSheet.show(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        String currentGender = initialGender;
        return StatefulBuilder(
          builder: (context, setModalState) {
            final List<String> genders = [
              'Male',
              'Female',
              'Prefer not to say',
            ];
            return Container(
              decoration: BoxDecoration(
                color: AppColors.whiteColor,
                borderRadius: BorderRadius.vertical(top: Radius.circular(38.r)),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Header
                  Container(
                    padding: EdgeInsets.fromLTRB(16.sp, 16.sp, 20.sp, 16.sp),
                    child: Column(
                      children: [
                        Container(
                          width: 36.sp,
                          height: 5.sp,
                          margin: EdgeInsets.only(bottom: 12.sp),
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
                                matchTextDirection: true,
                                height: 24.sp,
                                width: 24.sp,
                              ),
                            ),
                            SizedBox(width: 25.sp),
                            Text(
                              context.l10n.selectGender,
                              style: AppTextStyles.labelText1,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  // List of Genders
                  Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: 24.sp,
                      vertical: 16.sp,
                    ),
                    child: Column(
                      children: List.generate(genders.length, (index) {
                        final gender = genders[index];
                        final isSelected = currentGender == gender;

                        return GestureDetector(
                          onTap: () {
                            setModalState(() {
                              currentGender = gender;
                            });
                          },
                          child: Container(
                            margin: EdgeInsets.only(bottom: 12.sp),
                            padding: EdgeInsets.symmetric(
                              horizontal: 18.sp,
                              vertical: 11.sp,
                            ),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? AppColors.stepperTextColor.withValues(
                                      alpha: 0.07,
                                    )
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
                                          : const Color(
                                              0xFF8B8E97,
                                            ).withValues(alpha: 0.60),
                                      width: isSelected ? 6.sp : 2.sp,
                                    ),
                                  ),
                                ),
                                SizedBox(width: 11.sp),
                                Expanded(
                                  child: Text(
                                    GenderL10n.label(context.l10n, gender),
                                    style: TextStyle(
                                      fontFamily: 'DMSans',
                                      fontSize: 12.sp,
                                      fontWeight: FontWeight.w400,
                                      color: const Color(0xFF0B0B0F),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      }),
                    ),
                  ),
                  // Continue Button
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 24.sp),
                    child: ButtonComponent(
                      text: context.l10n.continueButton,
                      showIconLeft: false,
                      showIcon: false,
                      backgroundColor: AppColors.stepperTextColor,
                      onPressed: () {
                        onGenderSelected(currentGender);
                        Navigator.pop(context);
                      },
                    ),
                  ),
                  SizedBox(
                    height: MediaQuery.of(context).padding.bottom + 20.sp,
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}
