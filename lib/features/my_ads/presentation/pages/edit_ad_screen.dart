import 'package:cell_it/configs/app_images/app_images.dart';
import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/configs/styles/app_text_styles.dart';
import 'package:cell_it/core/services/image_upload_service.dart';
import 'package:cell_it/core/utils/responsive.dart';
import 'package:cell_it/core/widgets/bottom_sheets/help_center_bottom_sheet.dart';
import 'package:cell_it/features/my_ads/data/repository/my_ads_repository.dart';
import 'package:cell_it/features/my_ads/presentation/bloc/edit_ad/edit_ad_bloc.dart';
import 'package:cell_it/features/my_ads/presentation/bloc/edit_ad/edit_ad_event.dart';
import 'package:cell_it/features/my_ads/presentation/bloc/edit_ad/edit_ad_state.dart';
import 'package:cell_it/features/my_ads/presentation/bloc/my_ad_detail/my_ad_detail_bloc.dart';
import 'package:cell_it/features/my_ads/presentation/bloc/my_ad_detail/my_ad_detail_event.dart';
import 'package:cell_it/features/my_ads/presentation/bloc/my_ad_detail/my_ad_detail_state.dart';
import 'package:cell_it/features/create_ad/presentation/widgets/review_bottom_button.dart';
import 'package:cell_it/configs/components/custom_text_field.dart';
import 'package:cell_it/features/my_ads/presentation/pages/edit_ad_preview_screen.dart';
import 'package:cell_it/features/create_ad/data/models/analyze_video_response_model.dart';
import 'package:cell_it/features/create_ad/presentation/widgets/city_search_bottom_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import 'package:cell_it/features/navigation/presentation/pages/main_navigation_screen.dart';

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
  String _location = '';
  List<dynamic> _additionalFields = [];
  List<String> _images = [];
  String? _thumbnailUrl;
  String? _videoUrl;
  String? _status;
  Map<String, dynamic>? _rawLocation;
  File? _localThumbnailFile;

  bool _initialized = false;
  bool _isUploadingThumbnail = false;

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
    _location = data.location;
    _thumbnailUrl = data.thumbnailUrl;
    _videoUrl = data.videoUrl;
    _status = data.status;
    _rawLocation = data.rawLocation;

    _initialized = true;
  }

  void _saveEdit() {
    if (_isUploadingThumbnail) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please wait, image is still uploading...'),
          duration: Duration(seconds: 2),
        ),
      );
      return;
    }

    final payload = {
      "suggestedTitle": _title,
      if (_thumbnailUrl != null) "thumbnailUrl": _thumbnailUrl,
      if (_videoUrl != null) "videoUrl": _videoUrl,
      "brand": _brand,
      if (_rawLocation != null) "location": _rawLocation,
      "model": _model,
      "detectedCondition": _condition,
      "estimatedMarketPrice": _price,
      "category": _category,
      "description": _description,
      "year": _year,
      "processor": _processor,
      "memory": _memory,
      "storage": _storage,
      "additionalFields": _additionalFields,
      "status": _status ?? "active",
      "images": _images,
      "imageUrl": _images.isNotEmpty ? _images.first : "",
    };

    context.read<EditAdBloc>().add(
      EditAdSubmitted(adId: widget.adId, data: payload),
    );
  }

  Future<void> _pickThumbnail() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: ImageSource.gallery);
    if (picked == null || !mounted) return;

    setState(() {
      _localThumbnailFile = File(picked.path);
      _isUploadingThumbnail = true;
    });

    try {
      final url = await ImageUploadService.upload(
        File(picked.path),
        filename: picked.name,
      );
      if (!mounted) return;
      setState(() {
        _thumbnailUrl = url;
        _isUploadingThumbnail = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isUploadingThumbnail = false;
      });
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Upload failed: ${e.toString()}')));
    }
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
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Ad updated successfully!')),
            );
            Navigator.of(context).pushAndRemoveUntil(
              MaterialPageRoute(
                builder: (context) =>
                    const MainNavigationScreen(initialIndex: 3),
              ),
              (route) => false,
            );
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
            leading: Padding(
              padding: EdgeInsets.only(left: 32.w),
              child: const BackIconWidget(),
            ),
            title: Text(
              'Edit Ad',
              style: AppTextStyles.description.copyWith(
                fontSize: 18.sp,
                color: AppColors.blackTextColor,
              ),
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

                final formFields = [
                  // THUMBNAIL Card
                  _ReviewCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const _SectionLabel('THUMBNAIL'),
                        SizedBox(height: 8.h),
                        Stack(
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(12.r),
                              child: _localThumbnailFile != null
                                  ? Image.file(
                                      _localThumbnailFile!,
                                      width: double.infinity,
                                      height: 200.h,
                                      fit: BoxFit.cover,
                                    )
                                  : (_thumbnailUrl != null &&
                                          _thumbnailUrl!.isNotEmpty)
                                      ? Image.network(
                                          _thumbnailUrl!,
                                          width: double.infinity,
                                          height: 200.h,
                                          fit: BoxFit.cover,
                                        )
                                      : Container(
                                          width: double.infinity,
                                          height: 200.h,
                                          color: Colors.grey.shade200,
                                          child: Icon(
                                            Icons.image,
                                            size: 40.sp,
                                            color: Colors.grey.shade400,
                                          ),
                                        ),
                            ),
                            Positioned(
                              top: 8.h,
                              right: 8.w,
                              child: GestureDetector(
                                onTap: _pickThumbnail,
                                child: Container(
                                  padding: EdgeInsets.all(6.w),
                                  decoration: BoxDecoration(
                                    color: AppColors.whiteColor.withOpacity(
                                      0.8,
                                    ),
                                    shape: BoxShape.circle,
                                  ),
                                  child: Icon(
                                    Icons.edit,
                                    size: 16.sp,
                                    color: AppColors.blackColor,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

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
                          style: AppTextStyles.description.copyWith(
                            fontSize: 13.sp,
                            color: AppColors.blackTextColor,
                          ),
                          decoration: InputDecoration(
                            border: InputBorder.none,
                            isDense: true,
                            contentPadding: EdgeInsets.zero,
                            hintText: 'Enter Title',
                            hintStyle: AppTextStyles.description.copyWith(
                              fontSize: 13.sp,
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
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const _SectionLabel('PRICE'),
                              SizedBox(height: 4.h),
                              Text(
                                'Rs $_price',
                                style: AppTextStyles.description.copyWith(
                                  fontSize: 22.sp,
                                  color: AppColors.blackTextColor,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      SizedBox(width: 8.w),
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
                                    alpha: 0.10,
                                  ),
                                  borderRadius: BorderRadius.circular(999.r),
                                ),
                                child: Text(
                                  _condition.isNotEmpty
                                      ? _condition
                                      : 'Unknown',
                                  style: AppTextStyles.buttonText2.copyWith(
                                    color: AppColors.stepperTextColor,
                                    fontSize: 11.sp,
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
                          style: AppTextStyles.description.copyWith(
                            fontSize: 13.sp,
                            color: AppColors.blackTextColor,
                          ),
                          decoration: InputDecoration(
                            border: InputBorder.none,
                            isDense: true,
                            contentPadding: EdgeInsets.zero,
                            hintText: 'Enter Category',
                            hintStyle: AppTextStyles.description.copyWith(
                              fontSize: 13.sp,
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
                          style: AppTextStyles.description.copyWith(
                            color: AppColors.blackTextColor,
                            fontSize: 13.sp,
                          ),
                          decoration: InputDecoration(
                            border: InputBorder.none,
                            isDense: true,
                            contentPadding: EdgeInsets.zero,
                            hintText: 'Enter Description',
                            hintStyle: AppTextStyles.description.copyWith(
                              fontSize: 13.sp,
                              color: AppColors.TextFieldHintColor,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  // LOCATION Card
                  // LOCATION Card
                  GestureDetector(
                    onTap: () async {
                      final result =
                          await showModalBottomSheet<Map<String, dynamic>>(
                            context: context,
                            isScrollControlled: true,
                            backgroundColor: Colors.transparent,
                            builder: (context) => const CitySearchBottomSheet(),
                          );

                      if (result != null && mounted) {
                        setState(() {
                          _location =
                              result['address'] ??
                              result['city'] ??
                              'Unknown Location';
                        });
                      }
                    },
                    child: _ReviewCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const _SectionLabel('LOCATION'),
                          SizedBox(height: 8.h),
                          Row(
                            children: [
                              Icon(
                                Icons.location_on,
                                color: AppColors.stepperTextColor,
                                size: 20.sp,
                              ),
                              SizedBox(width: 8.w),
                              Expanded(
                                child: Text(
                                  _location.isNotEmpty
                                      ? _location
                                      : 'No locations',
                                  style: TextStyle(
                                    fontFamily: 'PlusJakartaSans',
                                    fontSize: 15.sp,
                                    color: AppColors.blackTextColor,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                              Text(
                                'Edit',
                                style: AppTextStyles.buttonText2.copyWith(
                                  color: AppColors.stepperTextColor,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),

                  // DETAILS Card
                  _ReviewCard(
                    padding: EdgeInsets.only(top: 11.h, bottom: 10.h),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: EdgeInsets.symmetric(horizontal: 14.w),
                          child: const _SectionLabel('DETAILS'),
                        ),
                        SizedBox(height: 12.h),

                        ..._buildDetailsList(),

                        SizedBox(height: 12.h),
                        Center(
                          child: GestureDetector(
                            onTap: _addNewField,
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.add,
                                  color: AppColors.stepperTextColor,
                                  size: 18.sp,
                                ),
                                SizedBox(width: 4.w),
                                Text(
                                  'Add new field',
                                  style: TextStyle(
                                    fontFamily: 'PlusJakartaSans',
                                    color: AppColors.stepperTextColor,
                                    fontSize: 14.sp,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        SizedBox(height: 4.h),
                      ],
                    ),
                  ),
                  SizedBox(height: 24.h),
                  BlocBuilder<EditAdBloc, EditAdState>(
                    builder: (context, editState) {
                      final isSubmitting = editState is EditAdLoading;
                      return ReviewBottomButton(
                        label: 'Save',
                        isLoading: isSubmitting,
                        isFixed: false,
                        onPressed: isSubmitting ? () {} : _saveEdit,
                      );
                    },
                  ),
                ];

                final isTablet = Responsive.isTablet(context);

                return SingleChildScrollView(
                  padding: isTablet
                      ? EdgeInsets.symmetric(horizontal: 90.w, vertical: 30.h)
                      : EdgeInsets.fromLTRB(16.w, 19.h, 16.w, 32.h),
                  child: isTablet
                      ? Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              flex: 10,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: formFields,
                              ),
                            ),
                          ],
                        )
                      : Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [...formFields],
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
  final EdgeInsetsGeometry? padding;

  const _ReviewCard({required this.child, this.padding});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: EdgeInsets.only(bottom: 12.h),
      padding:
          padding ??
          EdgeInsets.only(top: 11.h, left: 14.w, right: 14.w, bottom: 10.h),
      decoration: BoxDecoration(
        color: AppColors.whiteColor,
        borderRadius: BorderRadius.circular(10.r),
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
      style: AppTextStyles.title3.copyWith(color: AppColors.cardLightTextColor),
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
          padding: EdgeInsets.symmetric(vertical: 14.h, horizontal: 14.w),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  label,
                  style: TextStyle(
                    fontFamily: 'PlusJakartaSans',
                    color: AppColors.blackTextColor,
                    fontWeight: FontWeight.w700,
                    fontSize: 13.sp,
                  ),
                ),
              ),
              Expanded(
                flex: 2,
                child: TextFormField(
                  initialValue: value == 'Not Detected' ? '' : value,
                  onChanged: onChanged,
                  textAlign: TextAlign.right,
                  style: TextStyle(
                    fontFamily: 'PlusJakartaSans',
                    color: AppColors.stepperTextColor,
                    fontWeight: FontWeight.w600,
                    fontSize: 13.sp,
                  ),
                  decoration: InputDecoration(
                    border: InputBorder.none,
                    isDense: true,
                    contentPadding: EdgeInsets.zero,
                    hintText: 'Enter $label',
                    hintStyle: TextStyle(
                      fontFamily: 'PlusJakartaSans',
                      color: AppColors.TextFieldHintColor,
                      fontSize: 13.sp,
                    ),
                  ),
                ),
              ),
              SizedBox(width: 12.w),
              if (onDelete != null)
                GestureDetector(
                  onTap: onDelete,
                  child: Image.asset(
                    AppImages.deleteIcon,
                    height: 18.h,
                    width: 18.w,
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
