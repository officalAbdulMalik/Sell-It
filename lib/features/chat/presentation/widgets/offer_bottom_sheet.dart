import 'dart:developer';
import 'package:cell_it/configs/app_images/app_images.dart';
import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/configs/styles/app_text_styles.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:cell_it/core/localization/app_locale.dart';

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
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Labels are translated, so build them here rather than in initState.
    _offers = _buildOffers(widget.adPrice);
  }

  List<Map<String, dynamic>> _buildOffers(int adPrice) {
    if (adPrice <= 0) {
      return [
        {'amount': '0', 'percentage': '90%', 'label': context.l10n.bestChance},
        {'amount': '0', 'percentage': '85%', 'label': context.l10n.fairOffer},
        {'amount': '0', 'percentage': '80%', 'label': context.l10n.lowOffer},
      ];
    }
    return [
      {
        'amount': (adPrice * 0.90).round().toString(),
        'percentage': '90%',
        'label': context.l10n.bestChance,
      },
      {
        'amount': (adPrice * 0.85).round().toString(),
        'percentage': '85%',
        'label': context.l10n.fairOffer,
      },
      {
        'amount': (adPrice * 0.80).round().toString(),
        'percentage': '80%',
        'label': context.l10n.lowOffer,
      },
    ];
  }

  @override
  Widget build(BuildContext context) {
    final isLandscape =
        MediaQuery.of(context).orientation == Orientation.landscape;
    return Container(
      width: double.infinity,
      margin: EdgeInsets.zero,
      decoration: BoxDecoration(
        color: AppColors.whiteColor,
        boxShadow: null,
        borderRadius: BorderRadius.vertical(top: Radius.circular(32.r)),
      ),
      child: SingleChildScrollView(
        padding: EdgeInsets.only(
          top: 12.sp,
          bottom: MediaQuery.of(context).padding.bottom + 16.sp,
          left: 20.sp,
          right: 20.sp,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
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
            SizedBox(height: isLandscape ? 10.sp : 18.sp),
            Row(
              children: [
                ...[
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    behavior: HitTestBehavior.opaque,
                    child: Image.asset(
                      AppImages.arrowleft,
                      matchTextDirection: true,
                      height: 24.sp,
                      width: 24.sp,
                    ),
                  ),
                  SizedBox(width: 3.sp),
                ],
                Text(context.l10n.makeAnOffer, style: AppTextStyles.headerText),
              ],
            ),
            SizedBox(height: isLandscape ? 10.sp : 18.sp),
            Container(
              width: double.infinity,
              padding: EdgeInsets.symmetric(
                horizontal: 16.sp,
                vertical: isLandscape ? 6.sp : 14.sp,
              ),
              decoration: BoxDecoration(
                color: AppColors.bgColor,
                borderRadius: BorderRadius.circular(14.r),
              ),
              child: Row(
                children: [
                  Text('\Rs ', style: AppTextStyles.bodyMedium15),
                  SizedBox(width: 8.sp),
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
            SizedBox(height: isLandscape ? 8.sp : 15.sp),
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
                        left: index == 0 ? 0 : 6.sp,
                        right: index == _offers.length - 1 ? 0 : 6.sp,
                      ),
                      padding: EdgeInsets.symmetric(
                        vertical: (isLandscape ? 5.sp : 8.sp),
                        horizontal: 2.sp,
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
                              fontSize: 15.sp,
                              color: isSelected
                                  ? AppColors.stepperTextColor
                                  : AppColors.chatIconColor,
                            ),
                          ),
                          SizedBox(height: 2.sp),
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              '${offer['percentage']} · ${offer['label']}',
                              maxLines: 1,
                              style: AppTextStyles.bodyMedium20.copyWith(
                                fontSize: 10.sp,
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
            SizedBox(height: isLandscape ? 12.sp : 23.sp),
            GestureDetector(
              onTap: () {
                log("offer click  ${_selectedOfferIndex.toString()}");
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
                height: 47.sp,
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
            // Dots stay in place and pulse opacity 0.3 -> 1.0 (no bounce),
            // matching the app's other button loaders.
            final opacity = offset < 0.5
                ? 0.3 + (offset * 2) * 0.7
                : 1.0 - ((offset - 0.5) * 2) * 0.7;
            return Opacity(
              opacity: opacity,
              child: Container(
                margin: EdgeInsets.symmetric(horizontal: 3.sp),
                width: 7.sp,
                height: 7.sp,
                decoration: const BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                ),
              ),
            );
          },
        );
      }),
    );
  }
}
