import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/configs/components/custom_text_field.dart';
import 'package:cell_it/configs/styles/app_text_styles.dart';
import 'package:cell_it/core/localization/app_locale.dart';

/// Modal dialog for editing a single field value.
class EditFieldDialog extends StatefulWidget {
  final String title;
  final String initialValue;

  const EditFieldDialog({
    super.key,
    required this.title,
    required this.initialValue,
  });

  @override
  State<EditFieldDialog> createState() => _EditFieldDialogState();
}

class _EditFieldDialogState extends State<EditFieldDialog> {
  late TextEditingController _valueController;
  final _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    _valueController = TextEditingController(text: widget.initialValue);
  }

  @override
  void dispose() {
    _valueController.dispose();
    super.dispose();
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
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                context.l10n.editFieldTitle(widget.title),
                style: AppTextStyles.title4.copyWith(fontSize: 12.sp),
              ),
              SizedBox(height: 16.sp),
              Text(
                context.l10n.valueLabel,
                style: AppTextStyles.buttonText1.copyWith(
                  fontSize: 12.sp,
                  color: AppColors.blackTextColor,
                ),
              ),
              SizedBox(height: 5.sp),
              CustomTextField(
                controller: _valueController,
                hintText: context.l10n.enterValue,
                maxLines: widget.title.toLowerCase() == 'description' ? 4 : 1,
                validator: (val) {
                  if (val == null || val.trim().isEmpty) {
                    return context.l10n.enterValuePlease;
                  }
                  return null;
                },
              ),
              SizedBox(height: 24.sp),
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
                            borderRadius: BorderRadius.circular(10.r),
                          ),
                        ),
                        child: Text(
                          context.l10n.cancel,
                          style: TextStyle(
                            fontFamily: 'Plus Jakarta Sans',
                            fontWeight: FontWeight.w600,
                            fontSize: 14.sp,
                            color: AppColors.stepperTextColor,
                          ),
                        ),
                      ),
                    ),
                  ),
                  SizedBox(width: 12.sp),
                  Expanded(
                    child: SizedBox(
                      height: 44.sp,
                      child: ElevatedButton(
                        onPressed: () {
                          if (_formKey.currentState!.validate()) {
                            Navigator.of(
                              context,
                            ).pop(_valueController.text.trim());
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.stepperTextColor,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10.r),
                          ),
                          elevation: 0,
                        ),
                        child: Text(
                          context.l10n.saveButton,
                          style: TextStyle(
                            fontFamily: 'Plus Jakarta Sans',
                            fontWeight: FontWeight.w600,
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
    );
  }
}
