import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/configs/styles/app_text_styles.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:cell_it/features/create_ad/data/models/analyze_video_response_model.dart';
import 'package:cell_it/core/localization/app_locale.dart';

class AdPreviewDetailsTab extends StatefulWidget {
  final BuybackAnalyzeResponseModel data;

  const AdPreviewDetailsTab({super.key, required this.data});

  @override
  State<AdPreviewDetailsTab> createState() => _AdPreviewDetailsTabState();
}

class _AdPreviewDetailsTabState extends State<AdPreviewDetailsTab> {
  bool _showAll = false;

  List<Widget> _getRawFields() {
    final List<Widget> list = [];
    final d = widget.data.details;

    if (d.brand.isNotEmpty) {
      list.add(_DetailRow(label: context.l10n.fieldBrand, value: d.brand));
    }
    if (d.model.isNotEmpty) {
      list.add(_DetailRow(label: context.l10n.fieldModel, value: d.model));
    }
    if (d.year.isNotEmpty) {
      list.add(_DetailRow(label: context.l10n.fieldYear, value: d.year));
    }
    if (d.processor.isNotEmpty) {
      list.add(
        _DetailRow(label: context.l10n.fieldProcessor, value: d.processor),
      );
    }
    if (d.memory.isNotEmpty) {
      list.add(_DetailRow(label: context.l10n.fieldMemory, value: d.memory));
    }
    if (d.storage.isNotEmpty) {
      list.add(_DetailRow(label: context.l10n.fieldStorage, value: d.storage));
    }
    if (d.screenCondition.isNotEmpty) {
      list.add(
        _DetailRow(
          label: context.l10n.fieldScreenCondition,
          value: d.screenCondition,
        ),
      );
    }
    if (d.bodyCondition.isNotEmpty) {
      list.add(
        _DetailRow(
          label: context.l10n.fieldBodyCondition,
          value: d.bodyCondition,
        ),
      );
    }

    for (final field in widget.data.additionalFields) {
      if (field.label.isNotEmpty && field.value.isNotEmpty) {
        list.add(_DetailRow(label: field.label, value: field.value));
      }
    }

    list.add(
      _DetailRow(
        label: context.l10n.suggestedPrice,
        value: context.l10n.priceRs('${widget.data.suggestedPrice}'),
      ),
    );
    return list;
  }

  @override
  Widget build(BuildContext context) {
    final rawFields = _getRawFields();
    final totalCount = rawFields.length;

    final List<Widget> visibleList = _showAll
        ? rawFields
        : rawFields.take(5).toList();

    final List<Widget> fields = [];
    for (int i = 0; i < visibleList.length; i++) {
      fields.add(visibleList[i]);
      if (i < visibleList.length - 1) {
        fields.add(
          Divider(
            color: Colors.grey.withValues(alpha: 0.2),
            height: 1,
            thickness: 1,
          ),
        );
      }
    }

    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(vertical: 8.sp),
      decoration: BoxDecoration(
        color: AppColors.whiteColor,
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ...fields,
          if (totalCount > 5) ...[
            SizedBox(height: 12.sp),
            GestureDetector(
              onTap: () {
                setState(() {
                  _showAll = !_showAll;
                });
              },
              child: Center(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      _showAll
                          ? context.l10n.showLess
                          : context.l10n.showAllFields(totalCount),
                      style: AppTextStyles.buttonText2.copyWith(
                        color: AppColors.stepperTextColor,
                        fontSize: 12.sp,
                      ),
                    ),
                    Icon(
                      _showAll
                          ? Icons.keyboard_arrow_up
                          : Icons.keyboard_arrow_down,
                      color: AppColors.stepperTextColor,
                      size: 16.sp,
                    ),
                  ],
                ),
              ),
            ),
          ],
          SizedBox(height: 12.sp),
        ],
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final String label;
  final String value;

  const _DetailRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 16.sp, horizontal: 16.sp),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                fontFamily: 'PlusJakartaSans',
                fontSize: 13.sp,
                fontWeight: FontWeight.w700,
                color: AppColors.blackTextColor,
              ),
            ),
          ),
          Expanded(
            flex: 2,
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: TextStyle(
                fontFamily: 'PlusJakartaSans',
                fontSize: 13.sp,
                fontWeight: FontWeight.w600,
                color: AppColors.stepperTextColor,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
