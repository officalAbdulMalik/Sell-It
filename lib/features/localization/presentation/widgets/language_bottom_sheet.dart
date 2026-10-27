import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/configs/styles/app_text_styles.dart';
import 'package:cell_it/core/localization/app_locale.dart';
import 'package:cell_it/core/utils/app_bottom_sheet.dart';
import 'package:cell_it/features/localization/presentation/bloc/locale_bloc.dart';
import 'package:cell_it/features/localization/presentation/bloc/locale_event.dart';
import 'package:cell_it/features/localization/presentation/bloc/locale_state.dart';

/// "Select Language" sheet shared by Settings and the auth screens.
class LanguageBottomSheet {
  static Future<void> show(BuildContext context) {
    return AppBottomSheet.show(
      context: context,
      useRootNavigator: true,
      backgroundColor: AppColors.whiteColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
      ),
      builder: (sheetContext) => const _LanguageSheetBody(),
    );
  }

  /// Native name of each language, shown the same in every locale.
  static String nativeName(BuildContext context, Locale locale) =>
      locale.languageCode == 'ur' ? 'اردو' : 'English';
}

class _LanguageSheetBody extends StatelessWidget {
  const _LanguageSheetBody();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return SafeArea(
      child: BlocBuilder<LocaleBloc, LocaleState>(
        builder: (context, state) {
          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(height: 5.sp),
              Center(
                child: Container(
                  width: 36.sp,
                  height: 5.sp,
                  decoration: BoxDecoration(
                    color: AppColors.ScrollColor,
                    borderRadius: BorderRadius.circular(100.r),
                  ),
                ),
              ),
              SizedBox(height: 16.sp),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 20.sp),
                child: Text(
                  l10n.selectLanguage,
                  style: AppTextStyles.headerText,
                ),
              ),
              SizedBox(height: 12.sp),
              for (final locale in AppLocale.supported)
                _LanguageOption(
                  key: ValueKey('language_option_${locale.languageCode}'),
                  title: locale.languageCode == 'ur' ? l10n.urdu : l10n.english,
                  selected:
                      state.locale.languageCode == locale.languageCode,
                  onTap: () {
                    context.read<LocaleBloc>().add(ChangeLocale(locale));
                    Navigator.pop(context);
                  },
                ),
              SizedBox(height: 16.sp),
            ],
          );
        },
      ),
    );
  }
}

class _LanguageOption extends StatelessWidget {
  final String title;
  final bool selected;
  final VoidCallback onTap;

  const _LanguageOption({
    super.key,
    required this.title,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.symmetric(horizontal: 20.sp),
      title: Text(
        title,
        style: AppTextStyles.buttonText1.copyWith(
          color: AppColors.titleTextColor,
        ),
      ),
      trailing: Icon(
        selected ? Icons.radio_button_checked : Icons.radio_button_off,
        color: selected ? AppColors.primaryColor : AppColors.borderOutlineColor,
        size: 22.sp,
      ),
      onTap: onTap,
    );
  }
}
