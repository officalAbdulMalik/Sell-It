import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/features/my_ads/data/models/my_ad_model.dart';
import 'package:cell_it/features/my_ads/data/models/my_ad_detail_response_model.dart';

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
    List<Map<String, String>> fields = [];
    final ai = widget.detailResponse?.data?.aiAnalysis;

    // 1. Core AI fields
    if (ai != null) {
      if (ai.brand.isNotEmpty)
        fields.add({'label': 'Brand', 'value': ai.brand});
      if (ai.model.isNotEmpty)
        fields.add({'label': 'Model', 'value': ai.model});
      if (ai.year.isNotEmpty) fields.add({'label': 'Year', 'value': ai.year});
      if (ai.processor.isNotEmpty)
        fields.add({'label': 'Processor', 'value': ai.processor});
      if (ai.memory.isNotEmpty)
        fields.add({'label': 'Memory', 'value': ai.memory});
      if (ai.storage.isNotEmpty)
        fields.add({'label': 'Storage', 'value': ai.storage});
      if (ai.detectedCondition.isNotEmpty)
        fields.add({'label': 'Condition', 'value': ai.detectedCondition});
    } else {
      // Fallback: check widget.ad.attributes
      if (widget.ad.attributes.isNotEmpty) {
        for (var attr in widget.ad.attributes) {
          if (attr is Map) {
            final key = (attr['key'] ?? attr['label'])?.toString() ?? '';
            final val = attr['value']?.toString() ?? '';
            if (key.isNotEmpty && val.isNotEmpty) {
              fields.add({'label': key, 'value': val});
            }
          }
        }
      }
      if (widget.ad.category.isNotEmpty &&
          !fields.any((f) => f['label'] == 'Category'))
        fields.add({'label': 'Category', 'value': widget.ad.category});
      if (widget.ad.condition != null &&
          widget.ad.condition!.isNotEmpty &&
          !fields.any((f) => f['label'] == 'Condition')) {
        fields.add({'label': 'Condition', 'value': widget.ad.condition!});
      }
    }

    // 2. Additional Fields from response
    if (widget.detailResponse?.data?.additionalFields != null) {
      for (var f in widget.detailResponse!.data!.additionalFields) {
        if (f is Map && f['label'] != null && f['value'] != null) {
          final label = f['label'].toString();
          final value = f['value'].toString();
          if (label.isNotEmpty && value.isNotEmpty) {
            fields.add({'label': label, 'value': value});
          }
        }
      }
    }

    // 3. Always include price
    fields.add({'label': 'Price', 'value': widget.ad.price});

    if (fields.isEmpty) {
      return Padding(
        padding: EdgeInsets.all(16.sp),
        child: const Center(child: Text('No details available')),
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
                            ? 'Show less'
                            : 'Show all ${fields.length} fields',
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
