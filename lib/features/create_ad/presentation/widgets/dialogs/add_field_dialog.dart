import 'package:flutter/material.dart';
import 'package:cell_it/features/create_ad/data/models/category_field_l10n.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/configs/components/custom_text_field.dart';
import 'package:cell_it/configs/styles/app_text_styles.dart';
import 'package:cell_it/features/create_ad/data/models/analyze_video_response_model.dart';
import 'package:cell_it/features/create_ad/data/models/category_fields_config.dart';
import 'package:cell_it/core/localization/app_locale.dart';

/// Modal dialog for adding a new detail field (suggested or custom).
class AddFieldDialog extends StatefulWidget {
  final String category;
  final Set<String> existingFieldLabels;

  const AddFieldDialog({
    super.key,
    required this.category,
    required this.existingFieldLabels,
  });

  @override
  State<AddFieldDialog> createState() => _AddFieldDialogState();
}

class _AddFieldDialogState extends State<AddFieldDialog> {
  final _valueController = TextEditingController();
  final _customFieldController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  late List<CategoryFieldOption> _availableFields;
  CategoryFieldOption? _selectedField;
  String? _selectedValue;
  bool _isCustomField = false;
  bool _isCustomValue = false;

  @override
  void initState() {
    super.initState();
    final allFields = CategoryFieldsConfig.getFieldsForCategory(
      widget.category,
    );

    _availableFields = allFields.where((f) {
      final normName = f.name.trim().toLowerCase();
      return !widget.existingFieldLabels.contains(normName);
    }).toList();

    if (_availableFields.isNotEmpty) {
      _selectedField = _availableFields.first;
      if (_selectedField!.predefinedValues.isNotEmpty) {
        _selectedValue = _selectedField!.predefinedValues.first;
        _valueController.text = _selectedValue!;
      }
    } else {
      _isCustomField = true;
    }
  }

  @override
  void dispose() {
    _valueController.dispose();
    _customFieldController.dispose();
    super.dispose();
  }

  void _onFieldSelected(CategoryFieldOption field) {
    setState(() {
      _selectedField = field;
      _isCustomField = false;
      _isCustomValue = false;
      if (field.predefinedValues.isNotEmpty) {
        _selectedValue = field.predefinedValues.first;
        _valueController.text = _selectedValue!;
      } else {
        _selectedValue = null;
        _valueController.clear();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.r)),
      child: Container(
        width: 327.sp,
        padding: EdgeInsets.fromLTRB(16.sp, 24.sp, 16.sp, 24.sp),
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      context.l10n.addDetailField,
                      style: AppTextStyles.title4.copyWith(fontSize: 14.sp),
                    ),
                    if (widget.category.isNotEmpty)
                      Flexible(
                        child: Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 8.sp,
                            vertical: 3.sp,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.filtercontainerBgColor,
                            borderRadius: BorderRadius.circular(6.r),
                          ),
                          child: Text(
                            widget.category.split('>').last.trim(),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.cardText2.copyWith(
                              fontSize: 10.sp,
                              color: AppColors.stepperTextColor,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
                SizedBox(height: 16.sp),

                // ── Field Name Selection ──────────────────────────────────────────
                Text(
                  context.l10n.selectField,
                  style: AppTextStyles.buttonText1.copyWith(
                    fontSize: 12.sp,
                    color: AppColors.blackTextColor,
                  ),
                ),
                SizedBox(height: 6.sp),

                if (_availableFields.isNotEmpty && !_isCustomField) ...[
                  Container(
                    width: double.infinity,
                    padding: EdgeInsets.symmetric(horizontal: 12.sp),
                    decoration: BoxDecoration(
                      color: AppColors.whiteColor,
                      borderRadius: BorderRadius.circular(8.r),
                      border: Border.all(color: AppColors.dividerColor),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<CategoryFieldOption>(
                        value: _selectedField,
                        isExpanded: true,
                        icon: const Icon(
                          Icons.keyboard_arrow_down,
                          color: AppColors.secondaryColor,
                        ),
                        items: [
                          ..._availableFields.map(
                            (f) => DropdownMenuItem(
                              value: f,
                              child: Text(
                                CategoryFieldL10n.name(context.l10n, f.name),
                                style: AppTextStyles.buttonText1.copyWith(
                                  color: AppColors.blackTextColor,
                                  fontSize: 13.sp,
                                ),
                              ),
                            ),
                          ),
                          DropdownMenuItem<CategoryFieldOption>(
                            value: null,
                            child: Text(
                              context.l10n.customField,
                              style: AppTextStyles.buttonText2.copyWith(
                                color: AppColors.stepperTextColor,
                                fontSize: 13.sp,
                              ),
                            ),
                          ),
                        ],
                        onChanged: (val) {
                          if (val == null) {
                            setState(() {
                              _isCustomField = true;
                              _isCustomValue = false;
                              _selectedField = null;
                              _selectedValue = null;
                              _valueController.clear();
                            });
                          } else {
                            _onFieldSelected(val);
                          }
                        },
                      ),
                    ),
                  ),
                ] else ...[
                  CustomTextField(
                    controller: _customFieldController,
                    hintText: context.l10n.fieldNameHint,
                    validator: (val) {
                      if (val == null || val.trim().isEmpty) {
                        return context.l10n.enterFieldName;
                      }
                      return null;
                    },
                  ),
                  if (_availableFields.isNotEmpty) ...[
                    SizedBox(height: 4.sp),
                    Align(
                      alignment: Alignment.centerRight,
                      child: GestureDetector(
                        onTap: () {
                          setState(() {
                            _isCustomField = false;
                            _selectedField = _availableFields.first;
                            _onFieldSelected(_availableFields.first);
                          });
                        },
                        child: Text(
                          context.l10n.chooseFromSuggested,
                          style: AppTextStyles.buttonText2.copyWith(
                            fontSize: 11.sp,
                            color: AppColors.stepperTextColor,
                          ),
                        ),
                      ),
                    ),
                  ],
                ],

                SizedBox(height: 16.sp),

                // ── Field Value Selection / Input ────────────────────────────────
                Text(
                  context.l10n.valueLabel,
                  style: AppTextStyles.buttonText1.copyWith(
                    fontSize: 12.sp,
                    color: AppColors.blackTextColor,
                  ),
                ),
                SizedBox(height: 6.sp),

                if (_selectedField != null &&
                    _selectedField!.predefinedValues.isNotEmpty) ...[
                  Container(
                    width: double.infinity,
                    padding: EdgeInsets.symmetric(horizontal: 12.sp),
                    decoration: BoxDecoration(
                      color: AppColors.whiteColor,
                      borderRadius: BorderRadius.circular(8.r),
                      border: Border.all(color: AppColors.dividerColor),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        value: _isCustomValue
                            ? '__custom__'
                            : (_selectedField!.predefinedValues.contains(
                                    _selectedValue,
                                  )
                                  ? _selectedValue
                                  : null),
                        hint: Text(
                          context.l10n.selectOption,
                          style: AppTextStyles.descriptions.copyWith(
                            fontSize: 13.sp,
                            color: AppColors.subtitleTextColor,
                          ),
                        ),
                        isExpanded: true,
                        icon: const Icon(
                          Icons.keyboard_arrow_down,
                          color: AppColors.secondaryColor,
                        ),
                        items: [
                          ..._selectedField!.predefinedValues.map((v) {
                            return DropdownMenuItem(
                              value: v,
                              child: Text(
                                CategoryFieldL10n.value(context.l10n, v),
                                style: AppTextStyles.buttonText1.copyWith(
                                  color: AppColors.blackTextColor,
                                  fontSize: 13.sp,
                                ),
                              ),
                            );
                          }),
                          if (_selectedField!.allowCustomValue)
                            DropdownMenuItem<String>(
                              value: '__custom__',
                              child: Text(
                                context.l10n.customValue,
                                style: AppTextStyles.buttonText2.copyWith(
                                  color: AppColors.stepperTextColor,
                                  fontSize: 13.sp,
                                ),
                              ),
                            ),
                        ],
                        onChanged: (val) {
                          if (val == '__custom__') {
                            setState(() {
                              _isCustomValue = true;
                              _selectedValue = '__custom__';
                              _valueController.clear();
                            });
                          } else if (val != null) {
                            setState(() {
                              _isCustomValue = false;
                              _selectedValue = val;
                              _valueController.text = val;
                            });
                          }
                        },
                      ),
                    ),
                  ),
                  if (_isCustomValue) ...[
                    SizedBox(height: 8.sp),
                    CustomTextField(
                      controller: _valueController,
                      hintText: _selectedField!.hintText.isNotEmpty
                          ? CategoryFieldL10n.hint(
                              context.l10n,
                              _selectedField!.hintText,
                            )
                          : context.l10n.enterCustomValue,
                      validator: (val) {
                        if (val == null || val.trim().isEmpty) {
                          return context.l10n.enterValuePlease;
                        }
                        return null;
                      },
                    ),
                  ],
                ] else ...[
                  CustomTextField(
                    controller: _valueController,
                    hintText: _selectedField?.hintText.isNotEmpty == true
                        ? CategoryFieldL10n.hint(
                            context.l10n,
                            _selectedField!.hintText,
                          )
                        : context.l10n.valueHint,
                    validator: (val) {
                      if (val == null || val.trim().isEmpty) {
                        return context.l10n.enterValuePlease;
                      }
                      return null;
                    },
                  ),
                ],

                SizedBox(height: 24.sp),

                // ── Actions ──────────────────────────────────────────────────────
                Row(
                  children: [
                    Expanded(
                      child: SizedBox(
                        height: 44.sp,
                        child: TextButton(
                          onPressed: () => Navigator.of(context).pop(),
                          style: TextButton.styleFrom(
                            backgroundColor: AppColors.stepperTextColor
                                .withValues(alpha: 0.1),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(100.r),
                            ),
                          ),
                          child: Text(
                            context.l10n.cancel,
                            style: AppTextStyles.buttonText3.copyWith(
                              color: AppColors.stepperTextColor,
                              fontSize: 12.sp,
                            ),
                          ),
                        ),
                      ),
                    ),
                    SizedBox(width: 8.sp),
                    Expanded(
                      child: SizedBox(
                        height: 44.sp,
                        child: ElevatedButton(
                          onPressed: () {
                            if (_formKey.currentState != null &&
                                !_formKey.currentState!.validate()) {
                              return;
                            }
                            final label = _isCustomField
                                ? _customFieldController.text.trim()
                                : (_selectedField?.name ?? '').trim();
                            final value = _isCustomValue
                                ? _valueController.text.trim()
                                : (_selectedValue != null &&
                                          _selectedValue != '__custom__'
                                      ? _selectedValue!.trim()
                                      : _valueController.text.trim());

                            if (label.isEmpty) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    context.l10n.selectOrEnterFieldName,
                                  ),
                                ),
                              );
                              return;
                            }

                            if (value.isEmpty) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    context.l10n.selectOrEnterValue,
                                  ),
                                ),
                              );
                              return;
                            }

                            Navigator.of(context).pop(
                              AnalyzeVideoAdditionalField(
                                label: label,
                                value: value,
                              ),
                            );
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.stepperTextColor,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(100.r),
                            ),
                          ),
                          child: Text(
                            context.l10n.addButton,
                            style: AppTextStyles.buttonText2.copyWith(
                              color: AppColors.whiteColor,
                              fontSize: 12.sp,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
