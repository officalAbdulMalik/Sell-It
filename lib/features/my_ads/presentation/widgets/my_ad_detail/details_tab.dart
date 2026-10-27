import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/features/my_ads/data/models/my_ad_model.dart';
import 'package:cell_it/features/my_ads/data/models/my_ad_detail_response_model.dart';
import 'package:cell_it/core/utils/condition_l10n.dart';
import 'package:cell_it/core/localization/app_locale.dart';

class DetailsTab extends StatefulWidget {
  final MyAdModel ad;
  final MyAdDetailResponseModel? detailResponse;

  const DetailsTab({super.key, required this.ad, this.detailResponse});

  @override
  State<DetailsTab> createState() => _DetailsTabState();
}

class _DetailsTabState extends State<DetailsTab> {
  bool _isExpanded = false;

  @override
  Widget build(BuildContext context) {
    final List<Map<String, String>> fields = [];
    final seenLabels = <String>{};

    // Brand/Model on aiAnalysis are themselves read from the attributes list,
    // which is also additionalFields — so each label is added only once
    // (case-insensitive, first one wins).
    void addField(String label, String value) {
      final l = label.trim();
      final v = value.trim();
      if (l.isEmpty || v.isEmpty) return;
      if (seenLabels.add(l.toLowerCase())) {
        fields.add({'label': l, 'value': v});
      }
    }

    final ai = widget.detailResponse?.data?.aiAnalysis;

    // 1. Core AI fields
    if (ai != null) {
      addField(context.l10n.fieldBrand, ai.brand);
      addField(context.l10n.fieldModel, ai.model);
      addField(context.l10n.fieldYear, ai.year);
      addField(context.l10n.fieldProcessor, ai.processor);
      addField(context.l10n.fieldMemory, ai.memory);
      addField(context.l10n.fieldStorage, ai.storage);
      addField(
        context.l10n.fieldCondition,
        ai.detectedCondition.isEmpty
            ? ''
            : conditionLabel(context.l10n, ai.detectedCondition),
      );
    } else {
      // Fallback: check widget.ad.attributes
      for (final attr in widget.ad.attributes) {
        if (attr is Map) {
          addField(
            (attr['key'] ?? attr['label'])?.toString() ?? '',
            attr['value']?.toString() ?? '',
          );
        }
      }
      addField(context.l10n.fieldCategory, widget.ad.category);
      addField(
        context.l10n.fieldCondition,
        (widget.ad.condition ?? '').isEmpty
            ? ''
            : conditionLabel(context.l10n, widget.ad.condition!),
      );
    }

    // 2. Additional Fields from response
    for (final f in widget.detailResponse?.data?.additionalFields ?? const []) {
      if (f is Map) {
        addField(f['label']?.toString() ?? '', f['value']?.toString() ?? '');
      }
    }

    // 3. Always include price
    addField(context.l10n.fieldPrice, widget.ad.price);

    if (fields.isEmpty) {
      return Padding(
        padding: EdgeInsets.all(16.sp),
        child: Center(child: Text(context.l10n.noDetailsAvailable)),
      );
    }

    const int defaultShowCount = 6;
    final bool hasMore = fields.length > defaultShowCount;
    final int visibleCount = (_isExpanded || !hasMore)
        ? fields.length
        : defaultShowCount;

    return Padding(
      padding: EdgeInsets.only(bottom: 100.h),
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.whiteColor,
          borderRadius: BorderRadius.circular(16.r),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (int i = 0; i < visibleCount; i++)
              _DetailRow(
                label: fields[i]['label']!,
                value: fields[i]['value']!,
                showDivider: (i == visibleCount - 1) ? hasMore : true,
              ),
            if (hasMore)
              GestureDetector(
                onTap: () {
                  setState(() {
                    _isExpanded = !_isExpanded;
                  });
                },
                behavior: HitTestBehavior.opaque,
                child: Padding(
                  padding: EdgeInsets.symmetric(vertical: 16.sp),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        _isExpanded
                            ? context.l10n.showLess
                            : context.l10n.showAllFields(fields.length),
                        style: TextStyle(
                          fontSize: 13.sp,
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFF4C6FFF),
                        ),
                      ),
                      SizedBox(width: 4.sp),
                      Icon(
                        _isExpanded
                            ? Icons.keyboard_arrow_up_rounded
                            : Icons.keyboard_arrow_down_rounded,
                        color: const Color(0xFF4C6FFF),
                        size: 18.sp,
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final String label;
  final String value;
  final bool showDivider;

  const _DetailRow({
    required this.label,
    required this.value,
    this.showDivider = true,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: EdgeInsets.symmetric(vertical: 16.sp, horizontal: 16.sp),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  label,
                  style: TextStyle(
                    fontFamily: 'PlusJakartaSans',
                    fontSize: 10.sp,
                    fontWeight: FontWeight.w700,
                    color: AppColors.blackTextColor,
                  ),
                ),
              ),
              Flexible(
                child: Text(
                  value,
                  textAlign: TextAlign.end,
                  overflow: TextOverflow.ellipsis,
                  maxLines: 2,
                  style: TextStyle(
                    fontFamily: 'DM Sans',
                    fontSize: 11.sp,
                    fontWeight: FontWeight.w600,
                    color: AppColors.stepperTextColor,
                  ),
                ),
              ),
            ],
          ),
        ),
        if (showDivider)
          Divider(height: 1, thickness: 1, color: Colors.grey.shade100),
      ],
    );
  }
}
