import 'package:cell_it/configs/app_images/app_images.dart';
import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/configs/styles/app_text_styles.dart';
import 'package:cell_it/features/create_ad/data/models/analyze_video_response_model.dart';
import 'package:cell_it/features/create_ad/presentation/widgets/custom_step_app_bar.dart';
import 'package:cell_it/features/create_ad/presentation/widgets/leave_ad_creation_dialog.dart';
import 'package:cell_it/features/create_ad/presentation/widgets/review_bottom_button.dart';
import 'package:cell_it/features/create_ad/presentation/widgets/review_image_carousel.dart';
import 'package:cell_it/configs/components/custom_text_field.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class ReviewDetailsScreen extends StatefulWidget {
  final AnalyzeVideoResponseModel data;
  final String videoPath;

  const ReviewDetailsScreen({
    super.key,
    required this.data,
    required this.videoPath,
  });

  @override
  State<ReviewDetailsScreen> createState() => _ReviewDetailsScreenState();
}

class _ReviewDetailsScreenState extends State<ReviewDetailsScreen> {
  late String _brand;
  late String _model;
  late String _year;
  late String _processor;
  late String _memory;
  late String _storage;
  late List<AnalyzeVideoAdditionalField> _additionalFields;

  @override
  void initState() {
    super.initState();
    _brand = widget.data.brand;
    _model = widget.data.model;
    _year = widget.data.year;
    _processor = widget.data.processor;
    _memory = widget.data.memory;
    _storage = widget.data.storage;
    _additionalFields = List.from(widget.data.additionalFields);
  }

  AnalyzeVideoResponseModel get _updatedData {
    return widget.data.copyWith(
      brand: _brand,
      model: _model,
      year: _year,
      processor: _processor,
      memory: _memory,
      storage: _storage,
      additionalFields: _additionalFields,
    );
  }

  void _addNewField() async {
    final result = await showDialog<Map<String, String>>(
      context: context,
      builder: (context) => const _AddDetailDialog(),
    );

    if (result != null) {
      final label = result['label'] ?? '';
      final value = result['value'] ?? '';
      if (label.isNotEmpty && value.isNotEmpty) {
        setState(() {
          _additionalFields.add(AnalyzeVideoAdditionalField(
            label: label,
            value: value,
          ));
        });
      }
    }
  }

  List<Widget> _buildDetailsList() {
    final List<Widget> list = [];

    if (_brand.isNotEmpty) {
      list.add(_ReviewDetailRow(
        label: 'Brand',
        value: _brand,
        onDelete: () => setState(() => _brand = ''),
      ));
    }
    if (_model.isNotEmpty) {
      list.add(_ReviewDetailRow(
        label: 'Model',
        value: _model,
        onDelete: () => setState(() => _model = ''),
      ));
    }
    if (_year.isNotEmpty) {
      list.add(_ReviewDetailRow(
        label: 'Year',
        value: _year,
        onDelete: () => setState(() => _year = ''),
      ));
    }
    if (_processor.isNotEmpty) {
      list.add(_ReviewDetailRow(
        label: 'Processor',
        value: _processor,
        onDelete: () => setState(() => _processor = ''),
      ));
    }
    if (_memory.isNotEmpty) {
      list.add(_ReviewDetailRow(
        label: 'Memory',
        value: _memory,
        onDelete: () => setState(() => _memory = ''),
      ));
    }
    if (_storage.isNotEmpty) {
      list.add(_ReviewDetailRow(
        label: 'Storage',
        value: _storage,
        onDelete: () => setState(() => _storage = ''),
      ));
    }

    for (int i = 0; i < _additionalFields.length; i++) {
      final field = _additionalFields[i];
      final index = i;
      list.add(_ReviewDetailRow(
        label: field.label,
        value: field.value,
        onDelete: () => setState(() => _additionalFields.removeAt(index)),
      ));
    }

    list.add(const _ReviewDetailRow(
      label: 'Feature',
      value: 'Detail',
      isChecked: true,
    ));

    return list;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgColor,
      appBar: const CustomStepAppBar(
        title: 'Review Details',
        currentStep: 3,
        totalSteps: 4,
      ),
      body: Stack(
        children: [
          // Scrollable Content
          SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 120.h),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ReviewImageCarousel(images: widget.data.extractedImages),
                SizedBox(height: 16.h),

                // TITLE Card
                _ReviewCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const _SectionLabel('TITLE'),
                      SizedBox(height: 4.h),
                      Text(
                        widget.data.suggestedTitle.isNotEmpty
                            ? widget.data.suggestedTitle
                            : 'No Title',
                        style: AppTextStyles.title.copyWith(fontSize: 16.sp),
                      ),
                    ],
                  ),
                ),

                // PRICE and CONDITION Cards
                Row(
                  children: [
                    Expanded(
                      child: _ReviewCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const _SectionLabel('PRICE'),
                            SizedBox(height: 4.h),
                            Text(
                              '\$${widget.data.estimatedMarketPrice}',
                              style: AppTextStyles.title.copyWith(
                                fontSize: 20.sp,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    SizedBox(width: 12.w),
                    Expanded(
                      child: _ReviewCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const _SectionLabel('CONDITION'),
                            SizedBox(height: 8.h),
                            Container(
                              padding: EdgeInsets.symmetric(
                                horizontal: 12.w,
                                vertical: 4.h,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.stepperTextColor.withValues(
                                  alpha: 0.1,
                                ),
                                borderRadius: BorderRadius.circular(20.r),
                              ),
                              child: Text(
                                widget.data.detectedCondition.isNotEmpty
                                    ? widget.data.detectedCondition
                                    : 'Unknown',
                                style: AppTextStyles.buttonText2.copyWith(
                                  color: AppColors.stepperTextColor,
                                  fontSize: 12.sp,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),

                // CATEGORY Card
                _ReviewCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const _SectionLabel('CATEGORY'),
                      SizedBox(height: 4.h),
                      Text(
                        widget.data.category.isNotEmpty
                            ? widget.data.category
                            : 'No Category',
                        style: AppTextStyles.description1.copyWith(
                          color: AppColors.titleTextColor,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),

                // DESCRIPTION Card
                _ReviewCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const _SectionLabel('DESCRIPTION'),
                      SizedBox(height: 4.h),
                      Text(
                        widget.data.description.isNotEmpty
                            ? widget.data.description
                            : 'No Description',
                        style: AppTextStyles.description1.copyWith(
                          color: AppColors.blackTextColor,
                          fontSize: 12.sp,
                        ),
                      ),
                    ],
                  ),
                ),

                // LOCATION Card
                _ReviewCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const _SectionLabel('LOCATION'),
                      SizedBox(height: 4.h),
                      Row(
                        children: [
                          Image.asset(
                            AppImages.location1,
                            height: 13.h,
                            width: 11.w,
                          ),
                          SizedBox(width: 4.w),
                          Text(
                            'San Francisco, CA',
                            style: AppTextStyles.description1.copyWith(
                              color: AppColors.blackTextColor,
                              fontSize: 13.sp,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                // DETAILS Card
                _ReviewCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const _SectionLabel('DETAILS'),
                      SizedBox(height: 12.h),
                      
                      ..._buildDetailsList(),

                      SizedBox(height: 12.h),
                      Center(
                        child: TextButton.icon(
                          onPressed: _addNewField,
                          icon: Icon(
                            Icons.add,
                            color: AppColors.stepperTextColor,
                            size: 18.sp,
                          ),
                          label: Text(
                            'Add new field',
                            style: AppTextStyles.buttonText2.copyWith(
                              color: AppColors.stepperTextColor,
                              fontSize: 10.sp,
                            ),
                          ),
                        ),
                      ),
                      const Divider(color: AppColors.ScrollColor, height: 1),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Fixed Bottom Button
          ReviewBottomButton(
            label: 'Preview Listing',
            onPressed: () {
              showDialog(
                context: context,
                builder: (context) =>
                    LeaveAdCreationDialog(data: _updatedData, videoPath: widget.videoPath),
              );
            },
          ),
        ],
      ),
    );
  }
}

// ── Private helper widgets (screen-local, no separate file needed) ────────────

class _ReviewCard extends StatelessWidget {
  final Widget child;

  const _ReviewCard({required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: EdgeInsets.only(bottom: 12.h),
      padding: EdgeInsets.only(top: 16, left: 16.w, right: 16.w, bottom: 5.h),
      decoration: BoxDecoration(
        color: AppColors.whiteColor,
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: child,
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final String text;

  const _SectionLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: AppTextStyles.description1.copyWith(
        fontSize: 10.sp,
        fontWeight: FontWeight.w600,
        color: AppColors.TextFieldHintColor,
        letterSpacing: 0.5,
      ),
    );
  }
}

class _ReviewDetailRow extends StatelessWidget {
  final String label;
  final String value;
  final bool isChecked;
  final VoidCallback? onDelete;

  const _ReviewDetailRow({
    required this.label,
    required this.value,
    this.isChecked = false,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: EdgeInsets.symmetric(vertical: 16.h),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  label,
                  style: AppTextStyles.description1.copyWith(
                    color: AppColors.titleTextColor,
                    fontWeight: FontWeight.w600,
                    fontSize: 13.sp,
                  ),
                ),
              ),
              Text(
                value,
                style: AppTextStyles.description1.copyWith(
                  color: AppColors.stepperTextColor,
                  fontWeight: FontWeight.w500,
                  fontSize: 13.sp,
                ),
              ),
              SizedBox(width: 8.w),
              if (isChecked)
                Container(
                  padding: EdgeInsets.all(2.w),
                  decoration: BoxDecoration(
                    color: AppColors.stepperTextColor.withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Image.asset(
                    AppImages.checked,
                    height: 15.h,
                    width: 15.w,
                  ),
                )
              else if (onDelete != null)
                GestureDetector(
                  onTap: onDelete,
                  child: Image.asset(
                    AppImages.delete,
                    height: 15.h,
                    width: 15.w,
                    color: AppColors.redColor,
                  ),
                ),
            ],
          ),
        ),
        Divider(
          color: Colors.grey.withValues(alpha: 0.2),
          height: 1,
          thickness: 1,
        ),
      ],
    );
  }
}

class _AddDetailDialog extends StatefulWidget {
  const _AddDetailDialog();

  @override
  State<_AddDetailDialog> createState() => _AddDetailDialogState();
}

class _AddDetailDialogState extends State<_AddDetailDialog> {
  final _labelController = TextEditingController();
  final _valueController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    _labelController.dispose();
    _valueController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.r)),
      child: Container(
        width: 327.w,
        padding: EdgeInsets.fromLTRB(16.w, 24.h, 16.w, 24.h),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Add New Field',
                style: AppTextStyles.headerText.copyWith(
                  fontSize: 18.sp,
                  fontWeight: FontWeight.w700,
                ),
              ),
              SizedBox(height: 16.h),
              Text(
                'Field Name',
                style: AppTextStyles.labelText.copyWith(fontSize: 12.sp),
              ),
              SizedBox(height: 6.h),
              CustomTextField(
                controller: _labelController,
                hintText: 'e.g. Warranty',
                validator: (val) {
                  if (val == null || val.trim().isEmpty) {
                    return 'Please enter field name';
                  }
                  return null;
                },
              ),
              SizedBox(height: 16.h),
              Text(
                'Value',
                style: AppTextStyles.labelText.copyWith(fontSize: 12.sp),
              ),
              SizedBox(height: 6.h),
              CustomTextField(
                controller: _valueController,
                hintText: 'e.g. 1 Year Apple Care',
                validator: (val) {
                  if (val == null || val.trim().isEmpty) {
                    return 'Please enter value';
                  }
                  return null;
                },
              ),
              SizedBox(height: 24.h),
              Row(
                children: [
                  Expanded(
                    child: SizedBox(
                      height: 44.h,
                      child: TextButton(
                        onPressed: () => Navigator.of(context).pop(),
                        style: TextButton.styleFrom(
                          backgroundColor: AppColors.stepperTextColor.withValues(alpha: 0.1),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10.r),
                          ),
                        ),
                        child: Text(
                          'Cancel',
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
                  SizedBox(width: 12.w),
                  Expanded(
                    child: SizedBox(
                      height: 44.h,
                      child: ElevatedButton(
                        onPressed: () {
                          if (_formKey.currentState!.validate()) {
                            Navigator.of(context).pop({
                              'label': _labelController.text.trim(),
                              'value': _valueController.text.trim(),
                            });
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
                          'Add',
                          style: TextStyle(
                            fontFamily: 'Plus Jakarta Sans',
                            fontWeight: FontWeight.w600,
                            fontSize: 14.sp,
                            color: Colors.white,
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
