import 'dart:io';

import 'package:cell_it/configs/app_images/app_images.dart';
import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/configs/styles/app_text_styles.dart';
import 'package:cell_it/features/create_ad/data/models/analyze_video_response_model.dart';
import 'package:cell_it/features/create_ad/presentation/widgets/custom_step_app_bar.dart';
import 'package:cell_it/features/create_ad/presentation/widgets/review_bottom_button.dart';
import 'package:cell_it/features/create_ad/presentation/pages/ad_preview_screen.dart';
import 'package:cell_it/features/create_ad/presentation/widgets/city_search_bottom_sheet.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:cell_it/core/constants/api_url.dart';
import 'package:cell_it/core/constants/local/token_manager.dart';
import 'package:cell_it/core/utils/responsive.dart';
import 'package:dotted_border/dotted_border.dart';

import 'package:cell_it/configs/components/custom_text_field.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:image_picker/image_picker.dart';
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
    if (_isUploading) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text(
            'Uploading thumbnail, please wait...',
            style: TextStyle(color: Colors.white),
          ),
          backgroundColor: Colors.orange,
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

    if (_thumbnailUrl == null || _thumbnailUrl!.isEmpty) {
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
          thumbnailUrl: _thumbnailUrl!,
          city: _city,
          address: _address,
          lat: _lat,
          lng: _lng,
        ),
      ),
    );
  }

  void _addNewDetailField() {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Not implemented')));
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

        setState(() {
          _localThumbnailPath = picked.path;
          _thumbnailUrl = null; // Reset URL in case it's a re-pick
          _isUploading = true;
        });

        try {
          final url = await ImageUploadService.upload(
            File(picked.path),
            filename: picked.name,
          );
          if (mounted) {
            setState(() {
              _thumbnailUrl = url;
              _isUploading = false;
            });
          }
        } catch (e) {
          if (mounted) {
            setState(() {
              _isUploading = false;
            });
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(SnackBar(content: Text(e.toString())));
          }
        }
      },
    );
  }

  List<Widget> _buildDetailsList() {
    final List<Widget> list = [];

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
        label: 'Storage',
        value: _storage.isNotEmpty ? _storage : 'Not Detected',
        onEdit: () => _editField('Storage', _storage, (val) => _storage = val),
        onDelete: _storage.isNotEmpty
            ? () => setState(() => _storage = '')
            : null,
      ),
    );
    list.add(
      _ReviewDetailRow(
        label: 'Screen Condition',
        value: _screenCondition.isNotEmpty ? _screenCondition : 'Not Detected',
        onEdit: () => _editField(
          'Screen Condition',
          _screenCondition,
          (val) => _screenCondition = val,
        ),
        onDelete: _screenCondition.isNotEmpty
            ? () => setState(() => _screenCondition = '')
            : null,
      ),
    );
    list.add(
      _ReviewDetailRow(
        label: 'Body Condition',
        value: _bodyCondition.isNotEmpty ? _bodyCondition : 'Not Detected',
        onEdit: () => _editField(
          'Body Condition',
          _bodyCondition,
          (val) => _bodyCondition = val,
        ),
        onDelete: _bodyCondition.isNotEmpty
            ? () => setState(() => _bodyCondition = '')
            : null,
      ),
    );

    return list;
  }

  @override
  Widget build(BuildContext context) {
    if (Responsive.isTablet(context)) {
      return PopScope(
        canPop: true,
        onPopInvokedWithResult: (didPop, result) {
          if (didPop) return;
          _onBackPressed();
        },
        child: Scaffold(
          backgroundColor: const Color(0xFF222222),
          body: _buildTabletLayout(),
        ),
      );
    }
    return _buildMobileLayout();
  }

  Widget _buildTabletLayout() {
    return Center(
      child: Container(
        constraints: const BoxConstraints(maxWidth: 1000),
        decoration: const BoxDecoration(color: AppColors.whiteColor),
        child: Column(
          children: [
            SafeArea(bottom: false, child: _buildTabletHeader()),
            Expanded(
              child: SingleChildScrollView(
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: 40.w,
                    vertical: 40.h,
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Left Column: Photos Grid
                      Expanded(flex: 10, child: _buildTabletPhotosGrid()),
                      SizedBox(width: 32.w),
                      // Right Column: Form Fields
                      Expanded(
                        flex: 15,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildTitleCard(),
                            Row(
                              children: [
                                Expanded(child: _buildPriceCard()),
                                SizedBox(width: 12.w),
                                Expanded(child: _buildConditionCard()),
                              ],
                            ),
                            _buildCategoryCard(),
                            _buildDescriptionCard(),
                            _buildLocationCard(),
                            _buildDetailsCard(),
                            SizedBox(height: 32.h),
                            SizedBox(
                              width: double.infinity,
                              child: ElevatedButton(
                                onPressed: _onPreviewListing,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColors.stepperTextColor,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12.r),
                                  ),
                                  padding: EdgeInsets.symmetric(vertical: 24.h),
                                ),
                                child: Text(
                                  'Preview Listing',
                                  style: AppTextStyles.buttonText4.copyWith(
                                    color: Colors.white,
                                    fontSize: 16.sp,
                                  ),
                                ),
                              ),
                            ),
                            SizedBox(height: 80.h),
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

  Widget _buildTabletHeader() {
    return Container(
      color: Colors.white,
      padding: EdgeInsets.symmetric(horizontal: 32.w, vertical: 16.h),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
            icon: Icon(
              Icons.arrow_back,
              color: AppColors.color1E1E1E,
              size: 24.sp,
            ),
            onPressed: _onBackPressed,
          ),
          Text(
            'Review Details',
            style: AppTextStyles.appBarTitle.copyWith(fontSize: 20.sp),
          ),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
            decoration: BoxDecoration(
              color: const Color(0xFFE0E7FF),
              borderRadius: BorderRadius.circular(20.r),
            ),
            child: Text(
              '3 / 4',
              style: TextStyle(
                color: AppColors.stepperTextColor,
                fontSize: 14.sp,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTabletPhotosGrid() {
    final images = widget.imagePaths.isNotEmpty
        ? widget.imagePaths
        : (_localThumbnailPath != null ? [_localThumbnailPath!] : []);

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 16.w,
        mainAxisSpacing: 16.h,
        childAspectRatio: 1.0,
      ),
      itemCount: images.length + 1,
      itemBuilder: (context, index) {
        if (index == images.length) {
          return GestureDetector(
            onTap: _pickAndUploadThumbnail,
            child: DottedBorder(
              color: const Color(0xFF8F9BFF),
              strokeWidth: 1,
              dashPattern: const [6, 4],
              borderType: BorderType.RRect,
              radius: Radius.circular(12.r),
              child: Container(
                decoration: BoxDecoration(
                  color: const Color(0xFFF8F9FE),
                  borderRadius: BorderRadius.circular(12.r),
                ),
                alignment: Alignment.center,
                child: Container(
                  width: 48.w,
                  height: 48.w,
                  decoration: BoxDecoration(
                    color: AppColors.stepperTextColor,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(Icons.add, color: Colors.white, size: 32.sp),
                ),
              ),
            ),
          );
        }

        return Stack(
          children: [
            Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12.r),
                image: DecorationImage(
                  image: FileImage(File(images[index])),
                  fit: BoxFit.cover,
                ),
              ),
            ),
            Positioned(
              top: 8.h,
              right: 8.w,
              child: GestureDetector(
                onTap: () {},
                child: Container(
                  padding: EdgeInsets.all(6.w),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.9),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.delete_outline,
                    color: Colors.red,
                    size: 20.sp,
                  ),
                ),
              ),
            ),
          ],
        );
      },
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
            SizedBox(height: 4.h),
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
            SizedBox(height: 4.h),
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
            SizedBox(height: 8.h),
            Container(
              padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 4.h),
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
            SizedBox(height: 4.h),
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
            SizedBox(height: 4.h),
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
            SizedBox(height: 8.h),
            Row(
              children: [
                Image.asset(AppImages.locationIcon, width: 11.w, height: 13.h),
                SizedBox(width: 4.w),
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
          SizedBox(height: 12.h),
          ..._buildDetailsList(),
          SizedBox(height: 16.h),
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
              padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 120.h),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  GestureDetector(
                    onTap: _pickAndUploadThumbnail,
                    child: Container(
                      width: double.infinity,
                      height: 150.h,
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
                                      color: Colors.black.withOpacity(0.3),
                                    ),
                                  Positioned(
                                    top: 8.h,
                                    right: 8.w,
                                    child: Container(
                                      padding: EdgeInsets.all(4.w),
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
                                SizedBox(height: 8.h),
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
                  SizedBox(height: 16.h),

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
              if (onDelete != null)
                GestureDetector(
                  onTap: onDelete,
                  child: Icon(
                    Icons.delete_outline,
                    size: 18.sp,
                    color: AppColors.redColor,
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
                style: AppTextStyles.title4.copyWith(fontSize: 12.sp),
              ),
              SizedBox(height: 16.h),
              Text(
                'Value',
                style: AppTextStyles.buttonText1.copyWith(
                  fontSize: 12.sp,
                  color: AppColors.blackTextColor,
                ),
              ),
              SizedBox(height: 5.h),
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
