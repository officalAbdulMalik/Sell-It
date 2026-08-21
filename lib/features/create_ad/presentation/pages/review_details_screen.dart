import 'dart:io';

import 'package:cell_it/configs/app_images/app_images.dart';
import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/configs/styles/app_text_styles.dart';
import 'package:cell_it/features/create_ad/data/models/analyze_video_response_model.dart';
import 'package:cell_it/features/create_ad/presentation/widgets/custom_step_app_bar.dart';
import 'package:cell_it/features/create_ad/presentation/widgets/review_bottom_button.dart';
import 'package:cell_it/features/create_ad/presentation/pages/ad_preview_screen.dart';
import 'package:cell_it/features/create_ad/presentation/widgets/city_search_bottom_sheet.dart';
import 'package:dotted_border/dotted_border.dart';
import 'package:cell_it/configs/components/custom_text_field.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:image_picker/image_picker.dart';
import 'package:cell_it/features/create_ad/presentation/widgets/custom_tablet_step_header.dart';
import 'package:cell_it/core/utils/responsive.dart';
import 'package:cell_it/core/services/image_upload_service.dart';
import 'package:cell_it/core/services/location_service.dart';
import 'package:cell_it/core/widgets/bottom_sheets/image_source_bottom_sheet.dart';

class ReviewDetailsScreen extends StatefulWidget {
  final BuybackAnalyzeResponseModel data;
  final String videoPath;
  final List<String> imagePaths;

  const ReviewDetailsScreen({
    super.key,
    required this.data,
    required this.videoPath,
    this.imagePaths = const [],
  });

  @override
  State<ReviewDetailsScreen> createState() => _ReviewDetailsScreenState();
}

class _ReviewDetailsScreenState extends State<ReviewDetailsScreen> {
  late String _title;
  late String _suggestedPrice;
  late String _condition;
  late String _category;
  late String _description;
  late String _location;
  double? _lat;
  double? _lng;
  String? _city;
  String? _address;
  // Details
  late String _brand;
  late String _model;
  late String _storage;
  late String _screenCondition;
  late String _bodyCondition;
  List<AnalyzeVideoAdditionalField> _additionalFields = [];

  String? _localThumbnailPath;
  String? _thumbnailUrl;
  bool _isUploading = false;

  @override
  void initState() {
    super.initState();
    _title = widget.data.title;
    _suggestedPrice = widget.data.suggestedPrice.toString();
    _condition = widget.data.condition;
    _category = widget.data.category;
    _description = widget.data.description;
    _location = 'Fetching location...';
    _fetchCurrentLocation();
    _brand = widget.data.details.brand;
    _model = widget.data.details.model;
    _storage = widget.data.details.storage;
    _screenCondition = widget.data.details.screenCondition;
    _bodyCondition = widget.data.details.bodyCondition;
    _additionalFields = List.from(widget.data.additionalFields);
  }

  Future<void> _fetchCurrentLocation() async {
    final locationDetails = await LocationService.getCurrentLocationDetails();
    if (mounted) {
      setState(() {
        if (locationDetails != null) {
          _lat = locationDetails['lat'] as double?;
          _lng = locationDetails['lng'] as double?;
          _city = locationDetails['city'] as String?;
          _address = locationDetails['address'] as String?;
          _location = _address ?? 'Unknown Location';
        } else {
          _location = 'Location Not Available';
        }
      });
    }
  }

  BuybackAnalyzeResponseModel get _updatedData {
    return widget.data.copyWith(
      title: _title,
      suggestedPrice: num.tryParse(_suggestedPrice) ?? 0,
      condition: _condition,
      category: _category,
      description: _description,
      details: widget.data.details.copyWith(
        brand: _brand,
        model: _model,
        storage: _storage,
        screenCondition: _screenCondition,
        bodyCondition: _bodyCondition,
      ),
      additionalFields: _additionalFields,
    );
  }

  void _editField(
    String title,
    String currentValue,
    ValueChanged<String> onSaved,
  ) async {
    final result = await showDialog<String>(
      context: context,
      builder: (context) =>
          _EditFieldDialog(title: title, initialValue: currentValue),
    );
    if (result != null && result.isNotEmpty) {
      setState(() {
        onSaved(result);
      });
    }
  }

  void _onBackPressed() {
    Navigator.pop(context);
  }

  void _onPreviewListing() {
    if (_localThumbnailPath == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text(
            'Please add a thumbnail',
            style: TextStyle(color: Colors.white),
          ),
          backgroundColor: AppColors.redColor,
          behavior: SnackBarBehavior.floating,
          margin: EdgeInsets.only(
            bottom: MediaQuery.of(context).size.height - 200,
            left: 20,
            right: 20,
          ),
        ),
      );
      return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AdPreviewScreen(
          videoPath: widget.videoPath,
          data: _updatedData,
          getThumbnailUrl: () => _thumbnailUrl,
          city: _city,
          address: _address,
          lat: _lat,
          lng: _lng,
        ),
      ),
    );
  }

  void _addNewDetailField() async {
    final result = await showDialog<AnalyzeVideoAdditionalField>(
      context: context,
      builder: (context) => const _AddFieldDialog(),
    );
    if (result != null) {
      setState(() {
        _additionalFields.add(result);
      });
    }
  }

  void _pickAndUploadThumbnail() {
    ImageSourceBottomSheet.show(
      context: context,
      onImageSourceSelected: (source) async {
        final picker = ImagePicker();
        final XFile? picked = await picker.pickImage(
          source: source,
          imageQuality: 85,
        );
        if (picked == null || !mounted) return;

        // Instantly display local image in UI with NO loading spinner!
        setState(() {
          _localThumbnailPath = picked.path;
        });

        // Run upload asynchronously in background
        _isUploading = true;
        ImageUploadService.upload(File(picked.path), filename: picked.name)
            .then((url) {
              if (mounted) {
                setState(() {
                  _thumbnailUrl = url;
                  _isUploading = false;
                });
              }
            })
            .catchError((e) {
              if (mounted) {
                setState(() {
                  _isUploading = false;
                });
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Thumbnail upload failed: $e')),
                );
              }
            });
      },
    );
  }

  List<Widget> _buildDetailsList() {
    final List<Widget> list = [];

    if (_brand.isNotEmpty) {
      list.add(
        _ReviewDetailRow(
          label: 'Brand',
          value: _brand,
          onEdit: () => _editField('Brand', _brand, (val) => _brand = val),
          onDelete: () => setState(() => _brand = ''),
        ),
      );
    }

    if (_model.isNotEmpty) {
      list.add(
        _ReviewDetailRow(
          label: 'Model',
          value: _model,
          onEdit: () => _editField('Model', _model, (val) => _model = val),
          onDelete: () => setState(() => _model = ''),
        ),
      );
    }

    if (_storage.isNotEmpty) {
      list.add(
        _ReviewDetailRow(
          label: 'Storage',
          value: _storage,
          onEdit: () =>
              _editField('Storage', _storage, (val) => _storage = val),
          onDelete: () => setState(() => _storage = ''),
        ),
      );
    }

    if (_screenCondition.isNotEmpty) {
      list.add(
        _ReviewDetailRow(
          label: 'Screen Condition',
          value: _screenCondition,
          onEdit: () => _editField(
            'Screen Condition',
            _screenCondition,
            (val) => _screenCondition = val,
          ),
          onDelete: () => setState(() => _screenCondition = ''),
        ),
      );
    }

    if (_bodyCondition.isNotEmpty) {
      list.add(
        _ReviewDetailRow(
          label: 'Body Condition',
          value: _bodyCondition,
          onEdit: () => _editField(
            'Body Condition',
            _bodyCondition,
            (val) => _bodyCondition = val,
          ),
          onDelete: () => setState(() => _bodyCondition = ''),
        ),
      );
    }

    for (int i = 0; i < _additionalFields.length; i++) {
      final field = _additionalFields[i];
      list.add(
        _ReviewDetailRow(
          key: ValueKey(field.label),
          label: field.label,
          value: field.value.isNotEmpty ? field.value : 'Not Detected',
          onEdit: () => _editField(field.label, field.value, (val) {
            setState(() {
              _additionalFields[i] = AnalyzeVideoAdditionalField(
                label: field.label,
                value: val,
              );
            });
          }),
          onDelete: () => setState(() => _additionalFields.removeAt(i)),
        ),
      );
    }

    return list;
  }

  @override
  Widget build(BuildContext context) {
    if (Responsive.isTablet(context)) {
      return _buildTabletLayout();
    }
    return _buildMobileLayout();
  }

  Widget _buildTabletLayout() {
    return Scaffold(
      backgroundColor: AppColors.bgColor,
      body: SafeArea(
        child: Column(
          children: [
            CustomTabletStepHeader(
              title: 'Review Details',
              currentStep: 3,
              totalSteps: 4,
            ),
            Expanded(
              child: SingleChildScrollView(
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: 33.sp,
                    vertical: 24.sp,
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Left Column: Thumbnail card
                      Expanded(
                        flex: 5,
                        child: _buildThumbnailCard(isTablet: true),
                      ),
                      SizedBox(width: 24.sp),
                      // Right Column: Form Fields
                      Expanded(
                        flex: 7,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildTitleCard(),
                            Row(
                              children: [
                                Expanded(child: _buildPriceCard()),
                                SizedBox(width: 12.sp),
                                Expanded(child: _buildConditionCard()),
                              ],
                            ),
                            _buildCategoryCard(),
                            _buildDescriptionCard(),
                            _buildLocationCard(),
                            _buildDetailsCard(),
                            SizedBox(height: 24.sp),
                            SizedBox(
                              width: double.infinity,
                              child: ElevatedButton(
                                onPressed: _onPreviewListing,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColors.stepperTextColor,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12.r),
                                  ),
                                  padding: EdgeInsets.symmetric(
                                    vertical: 18.sp,
                                  ),
                                  elevation: 0,
                                ),
                                child: Text(
                                  'Preview Listing',
                                  style: AppTextStyles.buttonText4.copyWith(
                                    color: Colors.white,
                                    fontSize: 16.sp,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ),
                            SizedBox(height: 60.sp),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildThumbnailCard({bool isTablet = false}) {
    final hasLocalImage =
        _localThumbnailPath != null && _localThumbnailPath!.isNotEmpty;
    final hasRemoteUrl = _thumbnailUrl != null && _thumbnailUrl!.isNotEmpty;
    final hasThumbnail = hasLocalImage || hasRemoteUrl;

    return _ReviewCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _SectionLabel('THUMBNAIL IMAGE'),
          SizedBox(height: 10.sp),
          if (hasThumbnail)
            Stack(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(12.r),
                  child: hasLocalImage
                      ? Image.file(
                          File(_localThumbnailPath!),
                          width: double.infinity,
                          height: isTablet ? 300.sp : 200.sp,
                          fit: BoxFit.cover,
                        )
                      : Image.network(
                          _thumbnailUrl!,
                          width: double.infinity,
                          height: isTablet ? 300.sp : 200.sp,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) =>
                              Container(
                                width: double.infinity,
                                height: isTablet ? 300.sp : 200.sp,
                                color: Colors.grey.shade200,
                                child: Icon(
                                  Icons.image,
                                  size: isTablet ? 50.sp : 40.sp,
                                  color: Colors.grey.shade400,
                                ),
                              ),
                        ),
                ),
                Positioned(
                  top: 10.sp,
                  right: 10.sp,
                  child: GestureDetector(
                    onTap: _isUploading ? null : _pickAndUploadThumbnail,
                    child: Container(
                      padding: EdgeInsets.all(isTablet ? 8.sp : 6.sp),
                      decoration: BoxDecoration(
                        color: AppColors.whiteColor.withValues(alpha: 0.90),
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.12),
                            blurRadius: 6,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Icon(
                        Icons.edit_outlined,
                        color: AppColors.stepperTextColor,
                        size: isTablet ? 20.sp : 18.sp,
                      ),
                    ),
                  ),
                ),
              ],
            )
          else
            GestureDetector(
              onTap: _isUploading ? null : _pickAndUploadThumbnail,
              child: DottedBorder(
                color: const Color(0xFF8F9BFF),
                strokeWidth: 1.5,
                dashPattern: const [6, 4],
                borderType: BorderType.RRect,
                radius: Radius.circular(12.r),
                child: Container(
                  width: double.infinity,
                  height: isTablet ? 300.sp : 160.sp,
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8F9FE),
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                  alignment: Alignment.center,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        width: 48.sp,
                        height: 48.sp,
                        decoration: BoxDecoration(
                          color: AppColors.stepperTextColor,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.add,
                          color: Colors.white,
                          size: 30.sp,
                        ),
                      ),
                      SizedBox(height: 10.sp),
                      Text(
                        'Add Thumbnail Image',
                        style: TextStyle(
                          fontFamily: 'PlusJakartaSans',
                          color: AppColors.stepperTextColor,
                          fontWeight: FontWeight.w600,
                          fontSize: isTablet ? 14.sp : 13.sp,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildTitleCard() {
    return GestureDetector(
      onTap: () => _editField('Title', _title, (val) => _title = val),
      child: _ReviewCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const _SectionLabel('TITLE'),
            SizedBox(height: 4.sp),
            Text(
              _title.isNotEmpty ? _title : 'No Title',
              style: AppTextStyles.headerTextstyle.copyWith(fontSize: 13.sp),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPriceCard() {
    return GestureDetector(
      onTap: () =>
          _editField('Price', _suggestedPrice, (val) => _suggestedPrice = val),
      child: _ReviewCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const _SectionLabel('PRICE'),
            SizedBox(height: 4.sp),
            Text(
              'Rs $_suggestedPrice',
              style: AppTextStyles.headerTextstyle.copyWith(fontSize: 22.sp),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildConditionCard() {
    return GestureDetector(
      onTap: () =>
          _editField('Condition', _condition, (val) => _condition = val),
      child: _ReviewCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const _SectionLabel('CONDITION'),
            SizedBox(height: 8.sp),
            Container(
              padding: EdgeInsets.symmetric(horizontal: 12.sp, vertical: 4.sp),
              decoration: BoxDecoration(
                color: AppColors.stepperTextColor.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(20.r),
              ),
              child: Text(
                _condition.isNotEmpty ? _condition : 'Unknown',
                style: AppTextStyles.buttonText2.copyWith(
                  color: AppColors.stepperTextColor,
                  fontSize: 11.sp,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCategoryCard() {
    return GestureDetector(
      onTap: () => _editField('Category', _category, (val) => _category = val),
      child: _ReviewCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const _SectionLabel('CATEGORY'),
            SizedBox(height: 4.sp),
            Text(
              _category.isNotEmpty ? _category : 'Unknown',
              style: AppTextStyles.headerTextstyle.copyWith(fontSize: 13.sp),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDescriptionCard() {
    return GestureDetector(
      onTap: () =>
          _editField('Description', _description, (val) => _description = val),
      child: _ReviewCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const _SectionLabel('DESCRIPTION'),
            SizedBox(height: 4.sp),
            Text(
              _description.isNotEmpty ? _description : 'No Description',
              style: AppTextStyles.bodyMedium20.copyWith(
                color: AppColors.color1E1E1E,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLocationCard() {
    return GestureDetector(
      onTap: () async {
        final result = await showModalBottomSheet<Map<String, dynamic>>(
          context: context,
          isScrollControlled: true,
          backgroundColor: Colors.transparent,
          builder: (context) => const CitySearchBottomSheet(),
        );

        if (result != null && mounted) {
          setState(() {
            _city = result['city'];
            _address = result['address'];
            _lat = result['lat'];
            _lng = result['lng'];
            _location = _address ?? 'Unknown Location';
          });
        }
      },
      child: _ReviewCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const _SectionLabel('LOCATION'),
            SizedBox(height: 8.sp),
            Row(
              children: [
                Image.asset(
                  AppImages.locationIcon,
                  width: 11.sp,
                  height: 13.sp,
                ),
                SizedBox(width: 4.sp),
                Expanded(
                  child: Text(
                    _location.isNotEmpty ? _location : 'Unknown',
                    style: AppTextStyles.headerTextstyle.copyWith(
                      fontSize: 13.sp,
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
    );
  }

  Widget _buildDetailsCard() {
    return _ReviewCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _SectionLabel('DETAILS'),
          SizedBox(height: 12.sp),
          ..._buildDetailsList(),
          SizedBox(height: 16.sp),
          Center(
            child: TextButton.icon(
              onPressed: _addNewDetailField,
              icon: Icon(
                Icons.add,
                color: AppColors.stepperTextColor,
                size: 16.sp,
              ),
              label: Text(
                'Add new field',
                style: AppTextStyles.buttonText2.copyWith(
                  color: AppColors.stepperTextColor,
                  fontSize: 12.sp,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMobileLayout() {
    return PopScope(
      canPop: true,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        _onBackPressed();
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
            SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(16.sp, 16.sp, 16.sp, 120.sp),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  GestureDetector(
                    onTap: _pickAndUploadThumbnail,
                    child: Container(
                      width: double.infinity,
                      height: 150.sp,
                      decoration: BoxDecoration(
                        color: AppColors.whiteColor,
                        borderRadius: BorderRadius.circular(12.r),
                        border: Border.all(
                          color: _localThumbnailPath != null
                              ? Colors.transparent
                              : AppColors.stepperTextColor,
                          width: 1,
                        ),
                      ),
                      child: _localThumbnailPath != null
                          ? ClipRRect(
                              borderRadius: BorderRadius.circular(12.r),
                              child: Stack(
                                fit: StackFit.expand,
                                children: [
                                  Image.file(
                                    File(_localThumbnailPath!),
                                    fit: BoxFit.cover,
                                  ),
                                  if (_thumbnailUrl == null)
                                    Container(
                                      color: Colors.black.withValues(
                                        alpha: 0.3,
                                      ),
                                    ),
                                  Positioned(
                                    top: 8.sp,
                                    right: 8.sp,
                                    child: Container(
                                      padding: EdgeInsets.all(4.sp),
                                      decoration: const BoxDecoration(
                                        color: Colors.black54,
                                        shape: BoxShape.circle,
                                      ),
                                      child: Icon(
                                        Icons.edit,
                                        color: Colors.white,
                                        size: 16.sp,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            )
                          : Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.add_photo_alternate_outlined,
                                  size: 40.sp,
                                  color: AppColors.stepperTextColor,
                                ),
                                SizedBox(height: 8.sp),
                                Text(
                                  'Add Thumbnail',
                                  style: AppTextStyles.buttonText2.copyWith(
                                    color: AppColors.stepperTextColor,
                                  ),
                                ),
                              ],
                            ),
                    ),
                  ),
                  SizedBox(height: 16.sp),

                  _buildTitleCard(),
                  _buildPriceCard(),
                  _buildConditionCard(),
                  _buildCategoryCard(),
                  _buildDescriptionCard(),
                  _buildLocationCard(),
                  _buildDetailsCard(),
                ],
              ),
            ),
            ReviewBottomButton(
              label: 'Preview Listing',
              onPressed: _onPreviewListing,
            ),
          ],
        ),
      ),
    );
  }
}

// ── Private helper widgets ────────────────────────────────────────────────────

class _ReviewCard extends StatelessWidget {
  final Widget child;

  const _ReviewCard({required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: EdgeInsets.only(bottom: 12.sp),
      padding: EdgeInsets.only(
        top: 16,
        left: 16.sp,
        right: 16.sp,
        bottom: 5.sp,
      ),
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
        fontSize: 12.sp,
        fontWeight: FontWeight.w700,
        color: AppColors.TextFieldHintColor,
        letterSpacing: 0.5,
      ),
    );
  }
}

class _ReviewDetailRow extends StatelessWidget {
  final String label;
  final String value;
  final VoidCallback? onDelete;
  final VoidCallback? onEdit;

  const _ReviewDetailRow({
    super.key,
    required this.label,
    required this.value,
    this.onDelete,
    this.onEdit,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: EdgeInsets.symmetric(vertical: 16.sp),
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
              SizedBox(width: 8.sp),
              if (onDelete != null)
                GestureDetector(
                  onTap: onDelete,
                  behavior: HitTestBehavior.opaque,
                  child: Padding(
                    padding: EdgeInsets.only(
                      left: 8.sp,
                      top: 4.sp,
                      bottom: 4.sp,
                    ),
                    child: Image.asset(
                      AppImages.deleteIcon,
                      width: 15.sp,
                      height: 15.sp,
                    ),
                  ),
                ),
              if (onEdit != null && onDelete == null)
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
        width: 327.sp,
        padding: EdgeInsets.fromLTRB(16.sp, 24.sp, 16.sp, 24.sp),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Edit ${widget.title}',
                style: AppTextStyles.title4.copyWith(fontSize: 12.sp),
              ),
              SizedBox(height: 16.sp),
              Text(
                'Value',
                style: AppTextStyles.buttonText1.copyWith(
                  fontSize: 12.sp,
                  color: AppColors.blackTextColor,
                ),
              ),
              SizedBox(height: 5.sp),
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
                          'Save',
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

class _AddFieldDialog extends StatefulWidget {
  const _AddFieldDialog();

  @override
  State<_AddFieldDialog> createState() => _AddFieldDialogState();
}

class _AddFieldDialogState extends State<_AddFieldDialog> {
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
        width: 327.sp,
        padding: EdgeInsets.fromLTRB(16.sp, 24.sp, 16.sp, 24.sp),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Add Custom Field',
                style: AppTextStyles.title4.copyWith(fontSize: 12.sp),
              ),
              SizedBox(height: 16.sp),
              Text(
                'Field Name',
                style: AppTextStyles.buttonText1.copyWith(
                  fontSize: 12.sp,
                  color: AppColors.blackTextColor,
                ),
              ),
              SizedBox(height: 5.sp),
              CustomTextField(
                controller: _labelController,
                hintText: 'e.g. Color',
                validator: (val) {
                  if (val == null || val.trim().isEmpty) {
                    return 'Please enter field name';
                  }
                  return null;
                },
              ),
              SizedBox(height: 16.sp),
              Text(
                'Value',
                style: AppTextStyles.buttonText1.copyWith(
                  fontSize: 12.sp,
                  color: AppColors.blackTextColor,
                ),
              ),
              SizedBox(height: 5.sp),
              CustomTextField(
                controller: _valueController,
                hintText: 'e.g. Black',
                validator: (val) {
                  if (val == null || val.trim().isEmpty) {
                    return 'Please enter value';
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
                            borderRadius: BorderRadius.circular(100.r),
                          ),
                        ),
                        child: Text(
                          'Cancel',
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
                          if (_formKey.currentState!.validate()) {
                            Navigator.of(context).pop(
                              AnalyzeVideoAdditionalField(
                                label: _labelController.text.trim(),
                                value: _valueController.text.trim(),
                              ),
                            );
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.stepperTextColor,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(100.r),
                          ),
                        ),
                        child: Text(
                          'Add',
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
    );
  }
}
