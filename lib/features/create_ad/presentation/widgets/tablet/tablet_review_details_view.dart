import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/configs/styles/app_text_styles.dart';
import 'package:cell_it/features/create_ad/presentation/widgets/cards/review_field_cards.dart';
import 'package:cell_it/features/create_ad/presentation/widgets/cards/review_thumbnail_card.dart';
import 'package:cell_it/features/create_ad/presentation/widgets/custom_tablet_step_header.dart';
import 'package:cell_it/core/localization/app_locale.dart';

class TabletReviewDetailsView extends StatelessWidget {
  final String? localThumbnailPath;
  final String? thumbnailKey;
  final bool isUploading;
  final VoidCallback onPickThumbnail;
  final String title;
  final String price;
  final String condition;
  final String category;
  final String description;
  final String location;
  final List<Widget> detailsList;
  final VoidCallback onEditTitle;
  final VoidCallback onEditPrice;
  final VoidCallback onEditCondition;
  final VoidCallback onEditCategory;
  final VoidCallback onEditDescription;
  final VoidCallback onEditLocation;
  final VoidCallback onAddNewDetailField;
  final VoidCallback onPreviewListing;
  final VoidCallback onBackPressed;

  const TabletReviewDetailsView({
    super.key,
    required this.localThumbnailPath,
    required this.thumbnailKey,
    required this.isUploading,
    required this.onPickThumbnail,
    required this.title,
    required this.price,
    required this.condition,
    required this.category,
    required this.description,
    required this.location,
    required this.detailsList,
    required this.onEditTitle,
    required this.onEditPrice,
    required this.onEditCondition,
    required this.onEditCategory,
    required this.onEditDescription,
    required this.onEditLocation,
    required this.onAddNewDetailField,
    required this.onPreviewListing,
    required this.onBackPressed,
  });

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        onBackPressed();
      },
      child: Center(
        child: Container(
          constraints: const BoxConstraints(maxWidth: 1000),
          decoration: const BoxDecoration(color: AppColors.bgColor),
          child: Column(
            children: [
              SafeArea(
                bottom: false,
                child: CustomTabletStepHeader(
                  title: context.l10n.reviewDetails,
                  currentStep: 3,
                  totalSteps: 4,
                  onBackPressed: onBackPressed,
                ),
              ),
              Expanded(
                child: SingleChildScrollView(
                  child: Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: 33.sp,
                      vertical: 24.sp,
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Left Column: Thumbnail card
                        Expanded(
                          flex: 5,
                          child: ReviewThumbnailCard(
                            localThumbnailPath: localThumbnailPath,
                            thumbnailKey: thumbnailKey,
                            isUploading: isUploading,
                            onPickThumbnail: onPickThumbnail,
                            isTablet: true,
                          ),
                        ),
                        SizedBox(width: 24.sp),
                        // Right Column: Form Fields
                        Expanded(
                          flex: 7,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              ReviewTitleCard(title: title, onTap: onEditTitle),
                              Row(
                                children: [
                                  Expanded(
                                    child: ReviewPriceCard(
                                      price: price,
                                      onTap: onEditPrice,
                                    ),
                                  ),
                                  SizedBox(width: 12.sp),
                                  Expanded(
                                    child: ReviewConditionCard(
                                      condition: condition,
                                      onTap: onEditCondition,
                                    ),
                                  ),
                                ],
                              ),
                              ReviewCategoryCard(
                                category: category,
                                onTap: onEditCategory,
                              ),
                              ReviewDescriptionCard(
                                description: description,
                                onTap: onEditDescription,
                              ),
                              ReviewLocationCard(
                                location: location,
                                onTap: onEditLocation,
                              ),
                              ReviewDetailsCard(
                                detailsList: detailsList,
                                onAddNewField: onAddNewDetailField,
                              ),
                              SizedBox(height: 24.sp),
                              SizedBox(
                                width: double.infinity,
                                child: ElevatedButton(
                                  onPressed: onPreviewListing,
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: AppColors.stepperTextColor,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12.r),
                                    ),
                                    padding: EdgeInsets.symmetric(
                                      vertical: 18.sp,
                                    ),
                                    elevation: 0,
                                  ),
                                  child: Text(
                                    context.l10n.previewListing,
                                    style: AppTextStyles.buttonText4.copyWith(
                                      color: Colors.white,
                                      fontSize: 16.sp,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ),
                              SizedBox(height: 60.sp),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
