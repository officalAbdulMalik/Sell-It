import 'package:cell_it/configs/app_images/app_images.dart';
import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/configs/styles/app_text_styles.dart';
import 'package:cell_it/core/utils/responsive.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:cell_it/l10n/app_localizations.dart';
import 'package:cell_it/core/utils/category_l10n_helper.dart';

class HomeCategoriesSection extends StatelessWidget {
  final Function(String) onCategoryTapped;

  const HomeCategoriesSection({super.key, required this.onCategoryTapped});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Responsive.isTablet(context)
            ? SizedBox()
            : Text(
                AppLocalizations.of(context)!.categories,
                style: AppTextStyles.title.copyWith(fontSize: 16.sp),
              ),
        SizedBox(height: 10.h),
        Container(
          width: double.infinity,
          margin: EdgeInsets.symmetric(
            horizontal: Responsive.isTablet(context) ? 68.w : 0,
          ),
          padding: EdgeInsets.symmetric(
            horizontal: Responsive.isTablet(context) ? 41.5 : 16.w,
            vertical: 26.h,
          ),
          decoration: BoxDecoration(
            color: AppColors.whiteColor,
            borderRadius: BorderRadius.circular(20.r),
            boxShadow: [
              BoxShadow(
                color: AppColors.blackTextColor.withValues(alpha: 0.05),
                blurRadius: 24,
                spreadRadius: 0,
                offset: Offset(0, 8),
              ),
            ],
          ),
          child: LayoutBuilder(
            builder: (context, constraints) {
              return SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                physics: const BouncingScrollPhysics(),
                child: ConstrainedBox(
                  constraints: BoxConstraints(minWidth: constraints.maxWidth),
                  child: IntrinsicWidth(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: List.generate(
                            7,
                            (index) => Padding(
                              padding: EdgeInsets.only(
                                right: index == 6 ? 0 : 12.w,
                              ),
                              child: _CategoryItem(
                                category: _categories[index],
                                onTap: onCategoryTapped,
                              ),
                            ),
                          ),
                        ),
                        SizedBox(height: 17.h),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: List.generate(7, (index) {
                            final itemIndex = index + 7;
                            return Padding(
                              padding: EdgeInsets.only(
                                right: index == 6 ? 0 : 12.w,
                              ),
                              child: itemIndex < _categories.length
                                  ? _CategoryItem(
                                      category: _categories[itemIndex],
                                      onTap: onCategoryTapped,
                                    )
                                  : SizedBox(width: 50.w),
                            );
                          }),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        SizedBox(height: 22.h),
      ],
    );
  }
}

class _CategoryItem extends StatelessWidget {
  final _CategoryData category;
  final Function(String) onTap;

  const _CategoryItem({required this.category, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        // Strip out \n to match feed section names like 'Buy Property'
        onTap(category.label.replaceAll('\n', ' '));
      },
      behavior: HitTestBehavior.opaque,
      child: SizedBox(
        width: 50.w,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            Container(
              width: Responsive.isTablet(context) ? 60.w : 40.w,
              height: Responsive.isTablet(context) ? 60.w : 40.w,
              decoration: BoxDecoration(
                color: AppColors.colorWith10Opacity,
                borderRadius: BorderRadius.circular(10.r),
              ),
              alignment: Alignment.center,
              child: Image.asset(
                category.imagePath,
                height: Responsive.isTablet(context) ? 30.h : 19.h,
                width: Responsive.isTablet(context) ? 30.w : 19.w,
              ),
            ),
            SizedBox(height: 6.h),
            Container(
              height: 28.h,
              alignment: Alignment.topCenter,
              child: Text(
                CategoryL10nHelper.getLocalizedCategory(
                  context,
                  category.label,
                ),
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontFamily: 'PlusJakartaSans',
                  fontSize: Responsive.isTablet(context) ? 12.sp : 8.5.sp,
                  fontWeight: FontWeight.w700,
                  height: 1.2,
                  color: const Color(0xFF8B8E97),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CategoryData {
  final String label;
  final String imagePath;

  const _CategoryData({required this.label, required this.imagePath});
}

List<_CategoryData> _categories = [
  _CategoryData(label: 'Phones', imagePath: AppImages.phoneicon),
  _CategoryData(label: 'Cars', imagePath: AppImages.carIcon),
  _CategoryData(label: 'Buy\nProperty', imagePath: AppImages.buyproperty),
  _CategoryData(label: 'For\nRent', imagePath: AppImages.forrent),
  _CategoryData(label: 'Electronics', imagePath: AppImages.electronics),
  _CategoryData(label: 'Bikes', imagePath: AppImages.bikes),
  _CategoryData(label: 'Business', imagePath: AppImages.business),
  _CategoryData(label: 'Services', imagePath: AppImages.services),
  _CategoryData(label: 'Pets', imagePath: AppImages.pets),
  _CategoryData(label: 'Furniture', imagePath: AppImages.furniture),
  _CategoryData(label: 'Fashion', imagePath: AppImages.fashion),
  _CategoryData(label: 'Sports', imagePath: AppImages.sports),
  _CategoryData(label: 'Kids', imagePath: AppImages.kids),
  _CategoryData(label: 'Other', imagePath: AppImages.others),
];
