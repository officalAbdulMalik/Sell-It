import 'package:cell_it/configs/app_images/app_images.dart';
import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/configs/styles/app_text_styles.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:cell_it/l10n/app_localizations.dart';
import 'package:cell_it/core/utils/category_l10n_helper.dart';

import 'package:cell_it/core/utils/responsive.dart';

class HomeCategoriesSection extends StatelessWidget {
  final Function(String) onCategoryTapped;

  const HomeCategoriesSection({super.key, required this.onCategoryTapped});

  @override
  Widget build(BuildContext context) {
    final isTablet = Responsive.isTablet(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (!isTablet) ...[
          Text(
            AppLocalizations.of(context)!.categories,
            style: AppTextStyles.title.copyWith(fontSize: 16.sp),
          ),
          SizedBox(height: 10.sp),
        ],
        Container(
          width: double.infinity,
          margin: const EdgeInsets.symmetric(horizontal: 0),
          padding: EdgeInsets.symmetric(
            horizontal: isTablet ? 16.sp : 16.sp,
            vertical: isTablet ? 20.sp : 26.sp,
          ),
          decoration: BoxDecoration(
            color: AppColors.whiteColor,
            borderRadius: BorderRadius.circular(isTablet ? 16.r : 20.r),
            boxShadow: [
              BoxShadow(
                color: AppColors.blackTextColor.withValues(alpha: 0.05),
                blurRadius: 24,
                spreadRadius: 0,
                offset: const Offset(0, 8),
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
                                right: index == 6 ? 0 : (isTablet ? 12.sp : 12.sp),
                              ),
                              child: _CategoryItem(
                                category: _categories[index],
                                onTap: onCategoryTapped,
                              ),
                            ),
                          ),
                        ),
                        SizedBox(height: isTablet ? 16.sp : 17.sp),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: List.generate(7, (index) {
                            final itemIndex = index + 7;
                            return Padding(
                              padding: EdgeInsets.only(
                                right: index == 6 ? 0 : (isTablet ? 12.sp : 12.sp),
                              ),
                              child: itemIndex < _categories.length
                                  ? _CategoryItem(
                                      category: _categories[itemIndex],
                                      onTap: onCategoryTapped,
                                    )
                                  : SizedBox(width: isTablet ? 90.sp : 50.sp),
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
        SizedBox(height: isTablet ? 16.sp : 22.sp),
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
    final isTablet = Responsive.isTablet(context);

    return GestureDetector(
      onTap: () {
        // Strip out \n to match feed section names like 'Buy Property'
        onTap(category.label.replaceAll('\n', ' '));
      },
      behavior: HitTestBehavior.opaque,
      child: SizedBox(
        width: isTablet ? 90.sp : 50.sp,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            Container(
              width: isTablet ? 60.sp : 40.sp,
              height: isTablet ? 60.sp : 40.sp,
              decoration: BoxDecoration(
                color: AppColors.colorWith10Opacity,
                borderRadius: BorderRadius.circular(isTablet ? 12.r : 10.r),
              ),
              alignment: Alignment.center,
              child: Image.asset(
                category.imagePath,
                height: isTablet ? 30.sp : 19.sp,
                width: isTablet ? 30.sp : 19.sp,
              ),
            ),
            SizedBox(height: isTablet ? 6.sp : 6.sp),
            Container(
              height: isTablet ? 32.sp : 28.sp,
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
                  fontSize: isTablet ? 12.sp : 8.5.sp,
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
