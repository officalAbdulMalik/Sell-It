import 'package:cell_it/configs/app_images/app_images.dart';
import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/configs/styles/app_text_styles.dart';
import 'package:cell_it/features/my_ads/data/repository/my_ads_repository.dart';
import 'package:cell_it/features/my_ads/presentation/bloc/edit_ad/edit_ad_bloc.dart';
import 'package:cell_it/features/my_ads/presentation/bloc/edit_ad/edit_ad_event.dart';
import 'package:cell_it/features/my_ads/presentation/bloc/edit_ad/edit_ad_state.dart';
import 'package:cell_it/features/my_ads/presentation/bloc/my_ad_detail/my_ad_detail_bloc.dart';
import 'package:cell_it/features/my_ads/presentation/bloc/my_ad_detail/my_ad_detail_event.dart';
import 'package:cell_it/features/my_ads/presentation/bloc/my_ad_detail/my_ad_detail_state.dart';
import 'package:cell_it/features/create_ad/presentation/widgets/review_bottom_button.dart';
import 'package:cell_it/features/create_ad/presentation/widgets/review_image_carousel.dart';
import 'package:cell_it/configs/components/custom_text_field.dart';
import 'package:cell_it/features/my_ads/presentation/pages/edit_ad_preview_screen.dart';
import 'package:cell_it/features/create_ad/data/models/analyze_video_response_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class EditAdScreenProvider extends StatelessWidget {
  final String adId;

  const EditAdScreenProvider({super.key, required this.adId});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (context) =>
              MyAdDetailBloc(repository: MyAdsRepository())
                ..add(FetchMyAdDetail(adId)),
        ),
        BlocProvider(
          create: (context) => EditAdBloc(repository: MyAdsRepository()),
        ),
      ],
      child: EditAdScreen(adId: adId),
    );
  }
}

class EditAdScreen extends StatefulWidget {
  final String adId;

  const EditAdScreen({super.key, required this.adId});

  @override
  State<EditAdScreen> createState() => _EditAdScreenState();
}

class _EditAdScreenState extends State<EditAdScreen> {
  String _title = '';
  String _brand = '';
  String _model = '';
  String _condition = '';
  double _price = 0;
  String _category = '';
  String _description = '';
  String _year = '';
  String _processor = '';
  String _memory = '';
  String _storage = '';
  List<dynamic> _additionalFields = [];
  List<String> _images = [];

  bool _initialized = false;

  void _initializeData(MyAdDetailLoaded state) {
    if (_initialized) return;
    final data = state.detail.data;
    if (data == null) return;

    _title = data.aiAnalysis.suggestedTitle;
    _brand = data.aiAnalysis.brand;
    _model = data.aiAnalysis.model;
    _condition = data.aiAnalysis.detectedCondition;
    _price = data.aiAnalysis.estimatedMarketPrice;
    _category = data.aiAnalysis.category;
    _description = data.aiAnalysis.description;
    _year = data.aiAnalysis.year;
    _processor = data.aiAnalysis.processor;
    _memory = data.aiAnalysis.memory;
    _storage = data.aiAnalysis.storage;
    _additionalFields = List.from(data.additionalFields);
    _images = List<String>.from(data.extractedImages);

    _initialized = true;
  }

  void _previewEdit() {
    final payload = {
      "title": _title,
      "brand": _brand,
      "model": _model,
      "detectedCondition": _condition,
      "estimatedMarketPrice": _price,
      "category": _category,
      "description": _description,
      "images": _images,
      "imageUrl": _images.isNotEmpty ? _images.first : "",
      "additionalFields": _additionalFields,
    };

    final dataForPreview = AnalyzeVideoResponseModel(
      assessmentId: widget.adId,
      suggestedTitle: _title,
      brand: _brand,
      model: _model,
      detectedCondition: _condition,
      estimatedMarketPrice: _price,
      category: _category,
      description: _description,
      year: _year,
      processor: _processor,
      memory: _memory,
      storage: _storage,
      additionalFields: _additionalFields.map((e) => AnalyzeVideoAdditionalField(
        label: e['label'] ?? '', 
        value: e['value'] ?? '',
      )).toList(),
      extractedImages: _images,
      status: 'pending',
      createdAt: '',
      updatedAt: '',
    );

    final editBloc = context.read<EditAdBloc>();

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => BlocProvider.value(
          value: editBloc,
          child: EditAdPreviewScreen(
            data: dataForPreview,
            adId: widget.adId,
            payload: payload,
          ),
        ),
      ),
    ).then((saved) {
      if (saved == true) {
        Navigator.pop(context, true);
      }
    });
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
          _additionalFields.add({'label': label, 'value': value});
        });
      }
    }
  }

  Future<void> _showLeaveDialog() async {
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => Dialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16.r),
        ),
        child: Container(
          width: 327.w,
          padding: EdgeInsets.fromLTRB(10.w, 28.h, 10.w, 28.h),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Image.asset(AppImages.danger, height: 125.h, width: 125.w),
              SizedBox(height: 24.h),
              Text(
                'Leave ad editing?',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: 'Plus Jakarta Sans',
                  fontWeight: FontWeight.w700,
                  fontSize: 24.sp,
                  height: 32 / 24,
                  letterSpacing: 0.5,
                  color: const Color(0xFF343A40),
                ),
              ),
              SizedBox(height: 8.h),
              Text(
                "Your unsaved changes will be lost.",
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: 'Plus Jakarta Sans',
                  fontWeight: FontWeight.w500,
                  fontSize: 12.sp,
                  height: 22 / 12,
                  letterSpacing: 0.5,
                  color: const Color(0xFF6C6C6C),
                ),
              ),
              SizedBox(height: 32.h),
              // Yes — leave
              SizedBox(
                width: double.infinity,
                height: 50.h,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.of(dialogContext).pop(); // close dialog
                    Navigator.of(context).pop(); // go back
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.stepperTextColor,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                    elevation: 0,
                  ),
                  child: Text(
                    'Yes',
                    style: TextStyle(
                      fontFamily: 'Plus Jakarta Sans',
                      fontWeight: FontWeight.w600,
                      fontSize: 16.sp,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
              SizedBox(height: 12.h),
              // No — stay
              SizedBox(
                width: double.infinity,
                height: 50.h,
                child: TextButton(
                  onPressed: () => Navigator.of(dialogContext).pop(),
                  style: TextButton.styleFrom(
                    backgroundColor: AppColors.stepperTextColor.withValues(
                      alpha: 0.15,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                  ),
                  child: Text(
                    'No',
                    style: TextStyle(
                      fontFamily: 'Plus Jakarta Sans',
                      fontWeight: FontWeight.w600,
                      fontSize: 16.sp,
                      color: AppColors.stepperTextColor,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _buildDetailsList() {
    final List<Widget> list = [];

    if (_brand.isNotEmpty) {
      list.add(
        _ReviewDetailRow(
          label: 'Brand',
          value: _brand,
          onChanged: (v) => _brand = v,
          onDelete: () => setState(() => _brand = ''),
        ),
      );
    }
    if (_model.isNotEmpty) {
      list.add(
        _ReviewDetailRow(
          label: 'Model',
          value: _model,
          onChanged: (v) => _model = v,
          onDelete: () => setState(() => _model = ''),
        ),
      );
    }
    if (_year.isNotEmpty) {
      list.add(
        _ReviewDetailRow(
          label: 'Year',
          value: _year,
          onChanged: (v) => _year = v,
          onDelete: () => setState(() => _year = ''),
        ),
      );
    }
    if (_processor.isNotEmpty) {
      list.add(
        _ReviewDetailRow(
          label: 'Processor',
          value: _processor,
          onChanged: (v) => _processor = v,
          onDelete: () => setState(() => _processor = ''),
        ),
      );
    }
    if (_memory.isNotEmpty) {
      list.add(
        _ReviewDetailRow(
          label: 'Memory',
          value: _memory,
          onChanged: (v) => _memory = v,
          onDelete: () => setState(() => _memory = ''),
        ),
      );
    }
    if (_storage.isNotEmpty) {
      list.add(
        _ReviewDetailRow(
          label: 'Storage',
          value: _storage,
          onChanged: (v) => _storage = v,
          onDelete: () => setState(() => _storage = ''),
        ),
      );
    }

    for (int i = 0; i < _additionalFields.length; i++) {
      final field = _additionalFields[i];
      final index = i;
      list.add(
        _ReviewDetailRow(
          label: field['label'] ?? '',
          value: field['value'] ?? '',
          onChanged: (v) {
            _additionalFields[index]['value'] = v;
          },
          onDelete: () => setState(() => _additionalFields.removeAt(index)),
        ),
      );
    }

    return list;
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: true,
      child: BlocListener<EditAdBloc, EditAdState>(
        listener: (context, state) {
          if (state is EditAdSuccess) {
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(SnackBar(content: Text(state.message)));
            Navigator.pop(context, true); // Pop back and signify success
          } else if (state is EditAdFailure) {
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(SnackBar(content: Text(state.error)));
          }
        },
        child: Scaffold(
          backgroundColor: AppColors.bgColor,
          appBar: AppBar(
            backgroundColor: AppColors.whiteColor,
            elevation: 0,
            leading: IconButton(
              icon: Icon(
                Icons.arrow_back,
                color: AppColors.blackColor,
                size: 20.sp,
              ),
              onPressed: () => Navigator.of(context).pop(),
            ),
            title: Text(
              'Edit Ad',
              style: AppTextStyles.title.copyWith(fontSize: 16.sp),
            ),
            centerTitle: false,
          ),
          body: BlocBuilder<MyAdDetailBloc, MyAdDetailState>(
            builder: (context, state) {
              if (state is MyAdDetailLoading || state is MyAdDetailInitial) {
                return Center(
                  child: CircularProgressIndicator(
                    color: AppColors.stepperTextColor,
                  ),
                );
              } else if (state is MyAdDetailError) {
                return Center(
                  child: Text('Failed to load ad: ${state.message}'),
                );
              } else if (state is MyAdDetailLoaded) {
                _initializeData(state);

                return SingleChildScrollView(
                  padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 32.h),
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
                          _ReviewCard(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const _SectionLabel('TITLE'),
                                SizedBox(height: 4.h),
                                TextFormField(
                                  initialValue: _title,
                                  onChanged: (val) => _title = val,
                                  style: AppTextStyles.title.copyWith(fontSize: 16.sp),
                                  decoration: InputDecoration(
                                    border: InputBorder.none,
                                    isDense: true,
                                    contentPadding: EdgeInsets.zero,
                                    hintText: 'Enter Title',
                                    hintStyle: AppTextStyles.title.copyWith(
                                      fontSize: 16.sp,
                                      color: AppColors.TextFieldHintColor,
                                    ),
                                  ),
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
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      const _SectionLabel('PRICE'),
                                      SizedBox(height: 4.h),
                                      Text(
                                        '\$$_price',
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
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      const _SectionLabel('CONDITION'),
                                      SizedBox(height: 8.h),
                                      Container(
                                        padding: EdgeInsets.symmetric(
                                          horizontal: 12.w,
                                          vertical: 4.h,
                                        ),
                                        decoration: BoxDecoration(
                                          color: AppColors.stepperTextColor
                                              .withValues(alpha: 0.1),
                                          borderRadius: BorderRadius.circular(
                                            20.r,
                                          ),
                                        ),
                                        child: Text(
                                          _condition.isNotEmpty
                                              ? _condition
                                              : 'Unknown',
                                          style: AppTextStyles.buttonText2
                                              .copyWith(
                                                color:
                                                    AppColors.stepperTextColor,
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
                                TextFormField(
                                  initialValue: _category,
                                  onChanged: (val) => _category = val,
                                  style: AppTextStyles.description1.copyWith(
                                    color: AppColors.titleTextColor,
                                    fontWeight: FontWeight.w500,
                                  ),
                                  decoration: InputDecoration(
                                    border: InputBorder.none,
                                    isDense: true,
                                    contentPadding: EdgeInsets.zero,
                                    hintText: 'Enter Category',
                                    hintStyle: AppTextStyles.description1.copyWith(
                                      color: AppColors.TextFieldHintColor,
                                    ),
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
                                TextFormField(
                                  initialValue: _description,
                                  onChanged: (val) => _description = val,
                                  maxLines: null,
                                  style: AppTextStyles.description1.copyWith(
                                    color: AppColors.blackTextColor,
                                    fontSize: 12.sp,
                                  ),
                                  decoration: InputDecoration(
                                    border: InputBorder.none,
                                    isDense: true,
                                    contentPadding: EdgeInsets.zero,
                                    hintText: 'Enter Description',
                                    hintStyle: AppTextStyles.description1.copyWith(
                                      color: AppColors.TextFieldHintColor,
                                      fontSize: 12.sp,
                                    ),
                                  ),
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
                                const Divider(
                                  color: AppColors.ScrollColor,
                                  height: 1,
                                ),
                              ],
                            ),
                          ),
                          SizedBox(height: 24.h),
                          BlocBuilder<EditAdBloc, EditAdState>(
                            builder: (context, editState) {
                              final isSubmitting = editState is EditAdLoading;
                              return ReviewBottomButton(
                                label: 'Preview Listing',
                                onPressed: isSubmitting ? () {} : _previewEdit,
                              );
                            },
                          ),
                        ],
                      ),
                    );
              }
              return const SizedBox.shrink();
            },
          ),
        ),
      ),
    );
  }
}

// ── Private helper widgets ────────────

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
  final ValueChanged<String>? onChanged;
  final VoidCallback? onDelete;

  const _ReviewDetailRow({
    required this.label,
    required this.value,
    this.onChanged,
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
                  ),
                ),
              ),
              Expanded(
                flex: 2,
                child: TextFormField(
                  initialValue: value == 'Not Detected' ? '' : value,
                  onChanged: onChanged,
                  style: AppTextStyles.description1.copyWith(
                    color: AppColors.blackTextColor,
                  ),
                  decoration: InputDecoration(
                    border: InputBorder.none,
                    isDense: true,
                    contentPadding: EdgeInsets.zero,
                    hintText: 'Enter $label',
                    hintStyle: AppTextStyles.description1.copyWith(
                      color: AppColors.TextFieldHintColor,
                    ),
                  ),
                ),
              ),
              SizedBox(width: 8.w),
              if (onDelete != null)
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
