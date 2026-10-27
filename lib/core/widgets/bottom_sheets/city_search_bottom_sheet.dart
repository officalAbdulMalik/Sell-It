import 'package:cell_it/configs/app_images/app_images.dart';
import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/configs/styles/app_text_styles.dart';
import 'package:cell_it/features/home/presentation/widgets/custom_search_text_field.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:cell_it/core/utils/app_bottom_sheet.dart';
import 'package:cell_it/core/localization/app_locale.dart';

class CitySearchBottomSheet extends StatefulWidget {
  final ValueChanged<String> onCitySelected;

  const CitySearchBottomSheet({super.key, required this.onCitySelected});

  static void show(
    BuildContext context, {
    required ValueChanged<String> onCitySelected,
  }) {
    AppBottomSheet.show(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.whiteColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
      ),
      builder: (context) {
        return CitySearchBottomSheet(onCitySelected: onCitySelected);
      },
    );
  }

  @override
  State<CitySearchBottomSheet> createState() => _CitySearchBottomSheetState();
}

class _CitySearchBottomSheetState extends State<CitySearchBottomSheet> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.9,
      // padding: EdgeInsets.all(20.sp),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: IconButton(
                  icon: Image.asset(
                    AppImages.arrowleft,
                    matchTextDirection: true,
                    width: 24.sp,
                    height: 24.sp,
                  ),
                  onPressed: () => Navigator.pop(context),
                ),
              ),
              Text(
                context.l10n.cityAreaLabel,
                style: AppTextStyles.labelText1.copyWith(
                  color: AppColors.blackTextColor,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          SizedBox(height: 16.sp),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: CustomSearchTextField(
              imagePath: AppImages.searchIcon,
              searchController: _searchController,
              hintText: 'United States',
              fillColor: AppColors.bgColor,
            ),
          ),
          SizedBox(height: 16.sp),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: ListTile(
              contentPadding: EdgeInsets.zero,
              leading: CircleAvatar(
                backgroundColor: AppColors.stepperTextColor.withValues(
                  alpha: 0.1,
                ),
                child: Image.asset(
                  AppImages.currentlocation,
                  width: 20.sp,
                  height: 20.sp,
                ),
              ),
              title: Text(
                context.l10n.useMyCurrentLocation,
                style: AppTextStyles.labelText,
              ),
              subtitle: Text(
                context.l10n.detectedBrooklyn,
                style: AppTextStyles.descriptions,
              ),
              trailing: Icon(
                Icons.chevron_right,
                color: AppColors.stepperTextColor,
              ),
              onTap: () {
                widget.onCitySelected('Brooklyn, New York');
                Navigator.pop(context);
              },
            ),
          ),
          SizedBox(height: 24.sp),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Text(
              context.l10n.resultsHeader,
              style: AppTextStyles.descriptions,
            ),
          ),
          SizedBox(height: 16.sp),
          Expanded(
            child: ListView.separated(
              itemCount: 4,
              separatorBuilder: (context, index) =>
                  Divider(color: AppColors.borderOutlineColor),
              itemBuilder: (context, index) {
                final locations = [
                  'Brooklyn, New York\nNew York, USA',
                  'Downtown Dubai\nDubai, UAE',
                  'Austin, Texas\nTexas, USA',
                  'Austin, Texas\nTexas, USA',
                ];
                final locText = locations[index].split('\n');
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  child: ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Image.asset(
                      AppImages.greylocation,
                      width: 20.sp,
                      height: 20.sp,
                    ),
                    title: Text(locText[0], style: AppTextStyles.labelText),
                    subtitle: Text(
                      locText[1],
                      style: AppTextStyles.descriptions,
                    ),
                    trailing: Icon(
                      Icons.chevron_right,
                      color: AppColors.stepperTextColor,
                    ),
                    onTap: () {
                      widget.onCitySelected(locText[0]);
                      Navigator.pop(context);
                    },
                  ),
                );
              },
            ),
          ),
          SizedBox(
            height: 80.sp,
          ), // Extra space for persistent bottom navigation bar
        ],
      ),
    );
  }
}
