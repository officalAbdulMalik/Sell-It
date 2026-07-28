import 'package:cell_it/configs/app_images/app_images.dart';
import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/configs/styles/app_text_styles.dart';
import 'package:cell_it/features/create_ad/data/models/analyze_video_response_model.dart';
import 'package:cell_it/features/create_ad/presentation/widgets/custom_step_app_bar.dart';
import 'package:cell_it/features/create_ad/presentation/widgets/leave_ad_creation_dialog.dart';
import 'package:cell_it/features/create_ad/presentation/widgets/review_bottom_button.dart';
import 'package:cell_it/features/create_ad/presentation/widgets/review_image_carousel.dart';
import 'package:cell_it/features/create_ad/presentation/pages/ad_preview_screen.dart';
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
  late String _suggestedTitle;
  late String _estimatedMarketPrice;
  late String _detectedCondition;
  late String _category;
  late String _description;
  late String _brand;
  late String _model;
  late String _year;
  late String _processor;
  late String _memory;
  late String _storage;
  late List<AnalyzeVideoAdditionalField> _additionalFields;
  late List<String> _images; // tracks add/delete from carousel

  @override
  void initState() {
    super.initState();
    _suggestedTitle = widget.data.suggestedTitle;
    _estimatedMarketPrice = widget.data.estimatedMarketPrice.toString();
    _detectedCondition = widget.data.detectedCondition;
    _category = widget.data.category;
    _description = widget.data.description;
    _brand = widget.data.brand;
    _model = widget.data.model;
    _year = widget.data.year;
    _processor = widget.data.processor;
    _memory = widget.data.memory;
    _storage = widget.data.storage;
    _additionalFields = List.from(widget.data.additionalFields);
    _images = List<String>.from(widget.data.extractedImages);
  }

  AnalyzeVideoResponseModel get _updatedData {
    return widget.data.copyWith(
      suggestedTitle: _suggestedTitle,
      estimatedMarketPrice: num.tryParse(_estimatedMarketPrice),
      detectedCondition: _detectedCondition,
      category: _category,
      description: _description,
      brand: _brand,
      model: _model,
      year: _year,
      processor: _processor,
      memory: _memory,
      storage: _storage,
      additionalFields: _additionalFields,
      extractedImages: _images,
    );
  }

  List<String> get _deletedImages {
    return widget.data.extractedImages.where((img) => !_images.contains(img)).toList();
  }

  List<String> get _newImages {
    return _images.where((img) => !widget.data.extractedImages.contains(img)).toList();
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
          _additionalFields.add(
            AnalyzeVideoAdditionalField(label: label, value: value),
          );
        });
      }
    }
  }

  void _editField(String title, String currentValue, ValueChanged<String> onSaved) async {
    final result = await showDialog<String>(
      context: context,
      builder: (context) => _EditFieldDialog(title: title, initialValue: currentValue),
    );
    if (result != null && result.isNotEmpty) {
      setState(() {
        onSaved(result);
      });
    }
  }

  void _onBackPressed() {
    showDialog(
      context: context,
      builder: (context) => LeaveAdCreationDialog(
        data: widget.data,
        videoPath: widget.videoPath,
      ),
    );
  }

  List<Widget> _buildDetailsList() {
    final List<Widget> list = [];

    // Always show core fields so the user knows they exist
    list.add(
      _ReviewDetailRow(
        label: 'Brand',
        value: _brand.isNotEmpty ? _brand : 'Not Detected',
        onEdit: () => _editField('Brand', _brand, (val) => _brand = val),
        onDelete: _brand.isNotEmpty ? () => setState(() => _brand = '') : null,
      ),
    );
    list.add(
      _ReviewDetailRow(
        label: 'Model',
        value: _model.isNotEmpty ? _model : 'Not Detected',
        onEdit: () => _editField('Model', _model, (val) => _model = val),
        onDelete: _model.isNotEmpty ? () => setState(() => _model = '') : null,
      ),
    );
    list.add(
      _ReviewDetailRow(
        label: 'Year',
        value: _year.isNotEmpty ? _year : 'Not Detected',
        onEdit: () => _editField('Year', _year, (val) => _year = val),
        onDelete: _year.isNotEmpty ? () => setState(() => _year = '') : null,
      ),
    );
    list.add(
      _ReviewDetailRow(
        label: 'Processor',
        value: _processor.isNotEmpty ? _processor : 'Not Detected',
        onEdit: () => _editField('Processor', _processor, (val) => _processor = val),
        onDelete: _processor.isNotEmpty
            ? () => setState(() => _processor = '')
            : null,
      ),
    );
    list.add(
      _ReviewDetailRow(
        label: 'Memory',
        value: _memory.isNotEmpty ? _memory : 'Not Detected',
        onEdit: () => _editField('Memory', _memory, (val) => _memory = val),
        onDelete: _memory.isNotEmpty
            ? () => setState(() => _memory = '')
            : null,
      ),
    );
    list.add(
      _ReviewDetailRow(
        label: 'Storage',
        value: _storage.isNotEmpty ? _storage : 'Not Detected',
        onEdit: () => _editField('Storage', _storage, (val) => _storage = val),
        onDelete: _storage.isNotEmpty
            ? () => setState(() => _storage = '')
            : null,
      ),
    );

    for (int i = 0; i < _additionalFields.length; i++) {
      final field = _additionalFields[i];
      final index = i;
      list.add(
        _ReviewDetailRow(
          label: field.label,
          value: field.value,
          onEdit: () => _editField(field.label, field.value, (val) {
            _additionalFields[index] = AnalyzeVideoAdditionalField(
              label: field.label,
              value: val,
            );
          }),
          onDelete: () => setState(() => _additionalFields.removeAt(index)),
        ),
      );
    }

    return list;
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        _onBackPressed();
        return false;
      },
      child: Scaffold(
        backgroundColor: AppColors.bgColor,
        appBar: CustomStepAppBar(
          title: 'Review Details',
          currentStep: 3,
          totalSteps: 4,
          onBackPressed: _onBackPressed,
        ),
        body: Stack(
          children: [
          // Scrollable Content
          SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 120.h),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ReviewImageCarousel(
                  images: _images,
                  onImagesChanged: (updated) =>
                      setState(() => _images = List.from(updated)),
                ),
                SizedBox(height: 16.h),

                // TITLE Card
                GestureDetector(
                  onTap: () => _editField('Title', _suggestedTitle, (val) => _suggestedTitle = val),
                  child: _ReviewCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const _SectionLabel('TITLE'),
                        SizedBox(height: 4.h),
                        Text(
                          _suggestedTitle.isNotEmpty
                              ? _suggestedTitle
                              : 'No Title',
                          style: AppTextStyles.title.copyWith(fontSize: 16.sp),
                        ),
                      ],
                    ),
                  ),
                ),

                // PRICE and CONDITION Cards
                Row(
                  children: [
                    Expanded(
                      child: GestureDetector(
                        onTap: () => _editField('Price', _estimatedMarketPrice, (val) => _estimatedMarketPrice = val),
                        child: _ReviewCard(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const _SectionLabel('PRICE'),
                              SizedBox(height: 4.h),
                              Text(
                                'Rs $_estimatedMarketPrice',
                                style: AppTextStyles.title.copyWith(
                                  fontSize: 20.sp,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    SizedBox(width: 12.w),
                    Expanded(
                      child: GestureDetector(
                        onTap: () => _editField('Condition', _detectedCondition, (val) => _detectedCondition = val),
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
                                  _detectedCondition.isNotEmpty
                                      ? _detectedCondition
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
                    ),
                  ],
                ),

                // CATEGORY Card
                GestureDetector(
                  onTap: () => _editField('Category', _category, (val) => _category = val),
                  child: _ReviewCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const _SectionLabel('CATEGORY'),
                        SizedBox(height: 4.h),
                        Text(
                          _category.isNotEmpty
                              ? _category
                              : 'No Category',
                          style: AppTextStyles.description1.copyWith(
                            color: AppColors.titleTextColor,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // DESCRIPTION Card
                GestureDetector(
                  onTap: () => _editField('Description', _description, (val) => _description = val),
                  child: _ReviewCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const _SectionLabel('DESCRIPTION'),
                        SizedBox(height: 4.h),
                        Text(
                          _description.isNotEmpty
                              ? _description
                              : 'No Description',
                          style: AppTextStyles.description1.copyWith(
                            color: AppColors.blackTextColor,
                            fontSize: 12.sp,
                          ),
                        ),
                      ],
                    ),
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
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => AdPreviewScreen(
                    data: _updatedData,
                    videoPath: widget.videoPath,
                    deletedImages: _deletedImages,
                    newImages: _newImages,
                  ),
                ),
              );
            },
          ),
        ],
      ),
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
  final VoidCallback? onEdit;

  const _ReviewDetailRow({
    required this.label,
    required this.value,
    this.isChecked = false,
    this.onDelete,
    this.onEdit,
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
              Expanded(
                child: GestureDetector(
                  onTap: onEdit,
                  child: Text(
                    value,
                    textAlign: TextAlign.right,
                    style: AppTextStyles.description1.copyWith(
                      color: AppColors.stepperTextColor,
                      fontWeight: FontWeight.w500,
                      fontSize: 13.sp,
                    ),
                  ),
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
              if (onEdit != null && !isChecked && onDelete == null)
                GestureDetector(
                  onTap: onEdit,
                  child: Icon(
                    Icons.edit,
                    size: 16.sp,
                    color: AppColors.stepperTextColor,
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
                          backgroundColor: AppColors.stepperTextColor
                              .withValues(alpha: 0.1),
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

class _EditFieldDialog extends StatefulWidget {
  final String title;
  final String initialValue;

  const _EditFieldDialog({required this.title, required this.initialValue});

  @override
  State<_EditFieldDialog> createState() => _EditFieldDialogState();
}

class _EditFieldDialogState extends State<_EditFieldDialog> {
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
        width: 327.w,
        padding: EdgeInsets.fromLTRB(16.w, 24.h, 16.w, 24.h),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Edit ${widget.title}',
                style: AppTextStyles.headerText.copyWith(
                  fontSize: 18.sp,
                  fontWeight: FontWeight.w700,
                ),
              ),
              SizedBox(height: 16.h),
              Text(
                'Value',
                style: AppTextStyles.labelText.copyWith(fontSize: 12.sp),
              ),
              SizedBox(height: 6.h),
              CustomTextField(
                controller: _valueController,
                hintText: 'Enter value',
                maxLines: widget.title.toLowerCase() == 'description' ? 4 : 1,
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
                          backgroundColor: AppColors.stepperTextColor
                              .withValues(alpha: 0.1),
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
                            Navigator.of(context).pop(_valueController.text.trim());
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
                          'Save',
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
