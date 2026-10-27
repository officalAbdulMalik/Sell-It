import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/features/create_ad/presentation/widgets/cards/review_field_cards.dart';
import 'package:cell_it/features/create_ad/presentation/widgets/cards/review_thumbnail_card.dart';
import 'package:cell_it/features/create_ad/presentation/widgets/custom_step_app_bar.dart';
import 'package:cell_it/features/create_ad/presentation/widgets/review_bottom_button.dart';
import 'package:cell_it/core/localization/app_locale.dart';

class MobileReviewDetailsView extends StatelessWidget {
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

  const MobileReviewDetailsView({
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
      child: Scaffold(
        backgroundColor: AppColors.bgColor,
        appBar: CustomStepAppBar(
          title: context.l10n.reviewDetails,
          currentStep: 3,
          totalSteps: 4,
          onBackPressed: onBackPressed,
        ),
        body: Stack(
          children: [
            SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(16.sp, 16.sp, 16.sp, 120.sp),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ReviewThumbnailCard(
                    localThumbnailPath: localThumbnailPath,
                    thumbnailKey: thumbnailKey,
                    isUploading: isUploading,
                    onPickThumbnail: onPickThumbnail,
                  ),
                  SizedBox(height: 16.sp),
                  ReviewTitleCard(title: title, onTap: onEditTitle),
                  ReviewPriceCard(price: price, onTap: onEditPrice),
                  ReviewConditionCard(
                    condition: condition,
                    onTap: onEditCondition,
                  ),
                  ReviewCategoryCard(category: category, onTap: onEditCategory),
                  ReviewDescriptionCard(
                    description: description,
                    onTap: onEditDescription,
                  ),
                  ReviewLocationCard(location: location, onTap: onEditLocation),
                  ReviewDetailsCard(
                    detailsList: detailsList,
                    onAddNewField: onAddNewDetailField,
                  ),
                ],
              ),
            ),
            ReviewBottomButton(
              label: context.l10n.previewListing,
              onPressed: onPreviewListing,
            ),
          ],
        ),
      ),
    );
  }
}
