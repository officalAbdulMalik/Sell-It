import 'dart:math' as math;
import 'package:cell_it/configs/app_images/app_images.dart';
import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/configs/styles/app_text_styles.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:cell_it/core/utils/responsive.dart';

class OfferBottomSheet extends StatefulWidget {
  final void Function(
    String amount,
    String original,
    String percent,
    void Function(bool success) onComplete,
  )?
  onSendOffer;

  /// The actual listing price in whole units (e.g. 850 for Rs 850).
  final int adPrice;

  const OfferBottomSheet({super.key, this.onSendOffer, this.adPrice = 0});

  @override
  State<OfferBottomSheet> createState() => _OfferBottomSheetState();
}

class _OfferBottomSheetState extends State<OfferBottomSheet> {
  int _selectedOfferIndex = 0;
  bool _isLoading = false;
  late List<Map<String, dynamic>> _offers;

  @override
  void initState() {
    super.initState();
    _offers = _buildOffers(widget.adPrice);
  }

  List<Map<String, dynamic>> _buildOffers(int adPrice) {
    if (adPrice <= 0) {
      return [
        {'amount': '0', 'percentage': '90%', 'label': 'Best Chance'},
        {'amount': '0', 'percentage': '85%', 'label': 'Fair Offer'},
        {'amount': '0', 'percentage': '80%', 'label': 'Low Offer'},
      ];
    }
    return [
      {
        'amount': (adPrice * 0.90).round().toString(),
        'percentage': '90%',
        'label': 'Best Chance',
      },
      {
        'amount': (adPrice * 0.85).round().toString(),
        'percentage': '85%',
        'label': 'Fair Offer',
      },
      {
        'amount': (adPrice * 0.80).round().toString(),
        'percentage': '80%',
        'label': 'Low Offer',
      },
    ];
  }

  @override
  Widget build(BuildContext context) {
    final isLandscape =
        MediaQuery.of(context).orientation == Orientation.landscape;
    final isTablet = Responsive.isTablet(context);
    return Container(
      width: double.infinity,
      margin: isTablet
          ? EdgeInsets.only(left: 400.w, right: 81.w, bottom: 100.h)
          : EdgeInsets.zero,
      decoration: BoxDecoration(
        color: AppColors.whiteColor,
        boxShadow: isTablet
            ? [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.1),
                  blurRadius: 20,
                  spreadRadius: 5,
                ),
              ]
            : null,
        borderRadius: isTablet
            ? BorderRadius.circular(32.r)
            : BorderRadius.vertical(top: Radius.circular(32.r)),
      ),
      child: SingleChildScrollView(
        padding: EdgeInsets.only(
          top: 12.h,
          bottom: MediaQuery.of(context).padding.bottom + 16.h,
          left: 20.w,
          right: 20.w,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (!isTablet)
              Center(
                child: Container(
                  width: 36.w,
                  height: 5.h,
                  decoration: BoxDecoration(
                    color: AppColors.ScrollColor,
                    borderRadius: BorderRadius.circular(100.r),
                  ),
                ),
              ),
            SizedBox(height: isLandscape ? 10.h : 18.h),
            Row(
              children: [
                if (!isTablet) ...[
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    behavior: HitTestBehavior.opaque,
                    child: Image.asset(
                      AppImages.arrowleft,
                      height: 24.h,
                      width: 24.w,
                    ),
                  ),
                  SizedBox(width: 3.w),
                ],
                Text('Make an Offer', style: AppTextStyles.headerText),
              ],
            ),
            SizedBox(height: isLandscape ? 10.h : 18.h),
            Container(
              width: double.infinity,
              padding: EdgeInsets.symmetric(
                horizontal: 16.w,
                vertical: isLandscape ? 6.h : 14.h,
              ),
              decoration: BoxDecoration(
                color: AppColors.bgColor,
                borderRadius: BorderRadius.circular(14.r),
              ),
              child: Row(
                children: [
                  Text('\Rs ', style: AppTextStyles.bodyMedium15),
                  SizedBox(width: 8.w),
                  Text(
                    _offers[_selectedOfferIndex]['amount'],
                    style: AppTextStyles.descriptions2.copyWith(
                      fontSize: 22.sp,
                      color: AppColors.chatIconColor,
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: isLandscape ? 8.h : 15.h),
            Row(
              children: List.generate(_offers.length, (index) {
                final isSelected = _selectedOfferIndex == index;
                final offer = _offers[index];
                return Expanded(
                  child: GestureDetector(
                    onTap: () {
                      setState(() {
                        _selectedOfferIndex = index;
                      });
                    },
                    child: Container(
                      margin: EdgeInsets.only(
                        left: index == 0 ? 0 : 6.w,
                        right: index == _offers.length - 1 ? 0 : 6.w,
                      ),
                      padding: EdgeInsets.symmetric(
                        vertical: isTablet ? 2.h : (isLandscape ? 5.h : 8.h),
                        horizontal: 2.w,
                      ),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? AppColors.stepperTextColor.withValues(alpha: 0.08)
                            : AppColors.bgColor,
                        borderRadius: BorderRadius.circular(14.r),
                        border: Border.all(
                          color: isSelected
                              ? AppColors.stepperTextColor
                              : AppColors.offerContainerColor,
                          width: 2,
                        ),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            'Rs ${offer['amount']}',
                            style: AppTextStyles.title9.copyWith(
                              fontSize: isTablet ? 13.sp : 15.sp,
                              color: isSelected
                                  ? AppColors.stepperTextColor
                                  : AppColors.chatIconColor,
                            ),
                          ),
                          SizedBox(height: 2.h),
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              '${offer['percentage']} · ${offer['label']}',
                              maxLines: 1,
                              style: AppTextStyles.bodyMedium20.copyWith(
                                fontSize: isTablet ? 8.sp : 10.sp,
                                color: isSelected
                                    ? AppColors.stepperTextColor
                                    : AppColors.chatIconColor,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }),
            ),
            SizedBox(height: isLandscape ? 12.h : 23.h),
            GestureDetector(
              onTap: () {
                if (_isLoading) return;
                if (widget.onSendOffer != null) {
                  setState(() {
                    _isLoading = true;
                  });
                  widget.onSendOffer!(
                    _offers[_selectedOfferIndex]['amount'],
                    'Rs ${widget.adPrice}',
                    _offers[_selectedOfferIndex]['percentage'],
                    (success) {
                      if (mounted) {
                        setState(() {
                          _isLoading = false;
                        });
                        Navigator.pop(context);
                        if (!success) {
                          debugPrint('Offer failed or encountered an issue.');
                        }
                      }
                    },
                  );
                } else {
                  Navigator.pop(context);
                }
              },
              child: Container(
                width: double.infinity,
                height: isTablet ? 44.h : 47.h,
                decoration: BoxDecoration(
                  color: AppColors.stepperTextColor,
                  borderRadius: BorderRadius.circular(8.r),
                ),
                alignment: Alignment.center,
                child: _isLoading
                    ? const ThreeDotsLoading()
                    : Text(
                        'Send Offer . Rs ${_offers[_selectedOfferIndex]['amount']}',
                        style: AppTextStyles.buttonText.copyWith(
                          color: AppColors.whiteColor,
                          fontSize: 15.sp,
                        ),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class ThreeDotsLoading extends StatefulWidget {
  const ThreeDotsLoading({super.key});

  @override
  State<ThreeDotsLoading> createState() => _ThreeDotsLoadingState();
}

class _ThreeDotsLoadingState extends State<ThreeDotsLoading>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      mainAxisSize: MainAxisSize.min,
      children: List.generate(3, (i) {
        return AnimatedBuilder(
          animation: _controller,
          builder: (_, __) {
            final offset = (_controller.value + i / 3) % 1.0;
            final dy = math.sin(offset * 2 * math.pi) * 3;
            return Container(
              margin: EdgeInsets.symmetric(horizontal: 1.5.w),
              transform: Matrix4.translationValues(0, dy * 2, 0),
              width: 6.w,
              height: 6.w,
              decoration: const BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
              ),
            );
          },
        );
      }),
    );
  }
}
