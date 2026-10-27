import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/configs/styles/app_text_styles.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:cell_it/features/ad_details/data/models/ad_details_model.dart';
import 'package:cell_it/core/utils/responsive.dart';
import 'package:cell_it/core/utils/condition_l10n.dart';
import 'package:cell_it/core/localization/app_locale.dart';

class AdDetailsSection extends StatefulWidget {
  final AdDetailsModel? data;
  const AdDetailsSection({super.key, this.data});

  @override
  State<AdDetailsSection> createState() => _AdDetailsSectionState();
}

class _AdDetailsSectionState extends State<AdDetailsSection> {
  bool _showAll = false;

  List<Map<String, String>> _getAllFields() {
    if (widget.data == null) return [];

    final data = widget.data!;
    final List<Map<String, String>> fields = [];

    if (data.brand.isNotEmpty)
      fields.add({context.l10n.fieldBrand: data.brand});
    if (data.model.isNotEmpty)
      fields.add({context.l10n.fieldModel: data.model});
    if (data.category.isNotEmpty)
      fields.add({context.l10n.fieldCategory: data.category});
    if (data.year.isNotEmpty) fields.add({context.l10n.fieldYear: data.year});
    if (data.processor.isNotEmpty)
      fields.add({context.l10n.fieldProcessor: data.processor});
    if (data.memory.isNotEmpty)
      fields.add({context.l10n.fieldMemory: data.memory});
    if (data.storage.isNotEmpty)
      fields.add({context.l10n.fieldStorage: data.storage});
    if (data.detectedCondition.isNotEmpty)
      fields.add({
        context.l10n.fieldCondition: conditionLabel(
          context.l10n,
          data.detectedCondition,
        ),
      });

    for (var f in data.additionalFields) {
      if (f.label.isNotEmpty && f.value.isNotEmpty) {
        fields.add({f.label: f.value});
      }
    }

    return fields;
  }

  @override
  Widget build(BuildContext context) {
    final isTablet = Responsive.isTablet(context);
    final allFieldsData = _getAllFields();
    final fieldsToShow = _showAll
        ? allFieldsData
        : allFieldsData.take(7).toList();

    return Container(
      decoration: BoxDecoration(
        color: AppColors.whiteColor,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: AppColors.whiteColor.withValues(alpha: 0.07)),
      ),
      child: Column(
        children: [
          ListView.separated(
            padding: EdgeInsets.zero,
            physics: const NeverScrollableScrollPhysics(),
            shrinkWrap: true,
            itemCount: fieldsToShow.length,
            separatorBuilder: (context, index) => Divider(
              height: 1,
              thickness: 1,
              color: AppColors.cardLightTextColor.withValues(alpha: 0.20),
            ),
            itemBuilder: (context, index) {
              final field = fieldsToShow[index];
              final key = field.keys.first;
              final value = field.values.first;
              return Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: isTablet ? 20.sp : 15.sp,
                  vertical: isTablet ? 14.sp : 10.5.sp,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      key,
                      style: AppTextStyles.title2.copyWith(
                        fontSize: isTablet ? 13.sp : 10.sp,
                        color: AppColors.blackTextColor,
                      ),
                    ),
                    Text(
                      value,
                      style: TextStyle(
                        fontFamily: 'DM Sans',
                        fontSize: isTablet ? 13.sp : 11.sp,
                        fontWeight: FontWeight.w600,
                        color: AppColors.stepperTextColor,
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
          if (allFieldsData.length > 7)
            GestureDetector(
              onTap: () {
                setState(() {
                  _showAll = !_showAll;
                });
              },
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: 16.sp),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      _showAll
                          ? context.l10n.showLess
                          : context.l10n.showAllFields(allFieldsData.length),
                      style: TextStyle(
                        fontFamily: 'PlusJakartaSans',
                        fontSize: isTablet ? 13.sp : 10.sp,
                        fontWeight: FontWeight.w600,
                        color: AppColors.stepperTextColor,
                      ),
                    ),
                    SizedBox(width: 4.sp),
                    Icon(
                      _showAll
                          ? Icons.keyboard_arrow_up_rounded
                          : Icons.keyboard_arrow_down_rounded,
                      color: AppColors.stepperTextColor,
                      size: isTablet ? 22.sp : 19.sp,
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
