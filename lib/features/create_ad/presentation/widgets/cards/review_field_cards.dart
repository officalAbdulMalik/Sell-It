import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:cell_it/configs/app_images/app_images.dart';
import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/configs/styles/app_text_styles.dart';
import 'package:cell_it/features/create_ad/presentation/widgets/review_card.dart';
import 'package:cell_it/features/create_ad/presentation/widgets/review_section_label.dart';

class ReviewTitleCard extends StatelessWidget {
  final String title;
  final VoidCallback onTap;

  const ReviewTitleCard({super.key, required this.title, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: ReviewCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const ReviewSectionLabel('TITLE'),
            SizedBox(height: 4.sp),
            Text(
              title.isNotEmpty ? title : 'No Title',
              style: AppTextStyles.headerTextstyle.copyWith(fontSize: 13.sp),
            ),
          ],
        ),
      ),
    );
  }
}

class ReviewPriceCard extends StatelessWidget {
  final String price;
  final VoidCallback onTap;

  const ReviewPriceCard({super.key, required this.price, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: ReviewCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const ReviewSectionLabel('PRICE'),
            SizedBox(height: 4.sp),
            Text(
              'Rs $price',
              style: AppTextStyles.headerTextstyle.copyWith(fontSize: 22.sp),
            ),
          ],
        ),
      ),
    );
  }
}

class ReviewConditionCard extends StatelessWidget {
  final String condition;
  final VoidCallback onTap;

  const ReviewConditionCard({
    super.key,
    required this.condition,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: ReviewCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const ReviewSectionLabel('CONDITION'),
            SizedBox(height: 8.sp),
            Container(
              padding: EdgeInsets.symmetric(horizontal: 12.sp, vertical: 4.sp),
              decoration: BoxDecoration(
                color: AppColors.stepperTextColor.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(20.r),
              ),
              child: Text(
                condition.isNotEmpty ? condition : 'Unknown',
                style: AppTextStyles.buttonText2.copyWith(
                  color: AppColors.stepperTextColor,
                  fontSize: 11.sp,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class ReviewCategoryCard extends StatelessWidget {
  final String category;
  final VoidCallback onTap;

  const ReviewCategoryCard({
    super.key,
    required this.category,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: ReviewCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const ReviewSectionLabel('CATEGORY'),
            SizedBox(height: 4.sp),
            Text(
              category.isNotEmpty ? category : 'Unknown',
              style: AppTextStyles.headerTextstyle.copyWith(fontSize: 13.sp),
            ),
          ],
        ),
      ),
    );
  }
}

class ReviewDescriptionCard extends StatelessWidget {
  final String description;
  final VoidCallback onTap;

  const ReviewDescriptionCard({
    super.key,
    required this.description,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: ReviewCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const ReviewSectionLabel('DESCRIPTION'),
            SizedBox(height: 4.sp),
            Text(
              description.isNotEmpty ? description : 'No Description',
              style: AppTextStyles.bodyMedium20.copyWith(
                color: AppColors.color1E1E1E,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class ReviewLocationCard extends StatelessWidget {
  final String location;
  final VoidCallback onTap;

  const ReviewLocationCard({
    super.key,
    required this.location,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: ReviewCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const ReviewSectionLabel('LOCATION'),
            SizedBox(height: 8.sp),
            Row(
              children: [
                Image.asset(
                  AppImages.locationIcon,
                  width: 11.sp,
                  height: 13.sp,
                ),
                SizedBox(width: 4.sp),
                Expanded(
                  child: Text(
                    location.isNotEmpty ? location : 'Unknown',
                    style: AppTextStyles.headerTextstyle.copyWith(
                      fontSize: 13.sp,
                    ),
                  ),
                ),
                Text(
                  'Edit',
                  style: AppTextStyles.buttonText2.copyWith(
                    color: AppColors.stepperTextColor,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class ReviewDetailsCard extends StatelessWidget {
  final List<Widget> detailsList;
  final VoidCallback onAddNewField;

  const ReviewDetailsCard({
    super.key,
    required this.detailsList,
    required this.onAddNewField,
  });

  @override
  Widget build(BuildContext context) {
    return ReviewCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const ReviewSectionLabel('DETAILS'),
          SizedBox(height: 12.sp),
          ...detailsList,
          SizedBox(height: 16.sp),
          Center(
            child: TextButton.icon(
              onPressed: onAddNewField,
              icon: Icon(
                Icons.add,
                color: AppColors.stepperTextColor,
                size: 16.sp,
              ),
              label: Text(
                'Add new field',
                style: AppTextStyles.buttonText2.copyWith(
                  color: AppColors.stepperTextColor,
                  fontSize: 12.sp,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
