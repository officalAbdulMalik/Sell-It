import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/configs/styles/app_text_styles.dart';
import 'package:cell_it/features/localization/presentation/bloc/locale_bloc.dart';
import 'package:cell_it/features/localization/presentation/bloc/locale_state.dart';
import 'package:cell_it/features/localization/presentation/widgets/language_bottom_sheet.dart';

/// Compact globe + current-language pill for the auth screens.
class LanguageSwitchButton extends StatelessWidget {
  const LanguageSwitchButton({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<LocaleBloc, LocaleState>(
      builder: (context, state) {
        return InkWell(
          key: const ValueKey('language_switch_button'),
          borderRadius: BorderRadius.circular(100.r),
          onTap: () => LanguageBottomSheet.show(context),
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: 12.sp, vertical: 6.sp),
            decoration: BoxDecoration(
              color: AppColors.whiteColor,
              borderRadius: BorderRadius.circular(100.r),
              border: Border.all(color: AppColors.borderOutlineColor),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.language,
                  size: 18.sp,
                  color: AppColors.titleTextColor,
                ),
                SizedBox(width: 6.sp),
                Text(
                  LanguageBottomSheet.nativeName(context, state.locale),
                  style: AppTextStyles.bodyMedium20.copyWith(
                    color: AppColors.titleTextColor,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
