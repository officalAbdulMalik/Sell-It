import 'package:flutter/material.dart';
import 'package:cell_it/features/create_ad/data/models/category_field_l10n.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:cell_it/core/di/injection_container.dart';
import 'package:cell_it/core/services/location_service.dart';
import 'package:cell_it/core/widgets/bottom_sheets/image_source_bottom_sheet.dart';
import 'package:cell_it/features/create_ad/data/models/analyze_video_response_model.dart';
import 'package:cell_it/features/create_ad/presentation/pages/ad_preview_screen.dart';
import 'package:cell_it/features/create_ad/presentation/widgets/city_search_bottom_sheet.dart';
import 'package:cell_it/features/create_ad/presentation/widgets/create_ad_barrel.dart';
import 'package:cell_it/features/create_ad/presentation/widgets/discard_ad_dialog.dart';
import 'package:cell_it/core/localization/app_locale.dart';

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
  late final ThumbnailUploadBloc _thumbnailUploadBloc;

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
  String? _thumbnailKey;
  bool _isUploading = false;

  @override
  void initState() {
    super.initState();
    _thumbnailUploadBloc = sl<ThumbnailUploadBloc>();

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

  @override
  void dispose() {
    _thumbnailUploadBloc.close();
    super.dispose();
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
          EditFieldDialog(title: title, initialValue: currentValue),
    );
    if (result != null && result.isNotEmpty) {
      setState(() {
        onSaved(result);
      });
    }
  }

  Future<bool> _handleBackConfirmation() async {
    final shouldDiscard = await DiscardAdDialog.show(context);
    if (shouldDiscard && mounted) {
      Navigator.pop(context);
      return true;
    }
    return false;
  }

  void _onBackPressed() {
    _handleBackConfirmation();
  }

  void _onPreviewListing() {
    if (_localThumbnailPath == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            context.l10n.pleaseAddThumbnail,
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
          getThumbnailKey: () => _thumbnailKey,
          city: _city,
          address: _address,
          lat: _lat,
          lng: _lng,
        ),
      ),
    );
  }

  void _addNewDetailField() async {
    final existingLabels = <String>{};
    if (_brand.isNotEmpty) existingLabels.add('Brand');
    if (_model.isNotEmpty) existingLabels.add('Model');
    if (_storage.isNotEmpty) existingLabels.add('Storage');
    if (_screenCondition.isNotEmpty) existingLabels.add('Screen Condition');
    if (_bodyCondition.isNotEmpty) existingLabels.add('Body Condition');
    for (final field in _additionalFields) {
      if (field.label.isNotEmpty) {
        existingLabels.add(field.label.trim().toLowerCase());
      }
    }

    final result = await showDialog<AnalyzeVideoAdditionalField>(
      context: context,
      builder: (context) => AddFieldDialog(
        category: _category,
        existingFieldLabels: existingLabels,
      ),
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

        _thumbnailUploadBloc.add(
          UploadThumbnailRequested(
            adId: widget.data.assessmentId,
            localPath: picked.path,
          ),
        );
      },
    );
  }

  Future<void> _onEditLocation() async {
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
  }

  List<Widget> _buildDetailsList() {
    final List<Widget> list = [];

    if (_brand.isNotEmpty) {
      list.add(
        ReviewDetailRow(
          label: context.l10n.fieldBrand,
          value: _brand,
          onEdit: () => _editField(
            context.l10n.fieldBrand,
            _brand,
            (val) => _brand = val,
          ),
          onDelete: () => setState(() => _brand = ''),
        ),
      );
    }

    if (_model.isNotEmpty) {
      list.add(
        ReviewDetailRow(
          label: context.l10n.fieldModel,
          value: _model,
          onEdit: () => _editField(
            context.l10n.fieldModel,
            _model,
            (val) => _model = val,
          ),
          onDelete: () => setState(() => _model = ''),
        ),
      );
    }

    if (_storage.isNotEmpty) {
      list.add(
        ReviewDetailRow(
          label: context.l10n.fieldStorage,
          value: _storage,
          onEdit: () => _editField(
            context.l10n.fieldStorage,
            _storage,
            (val) => _storage = val,
          ),
          onDelete: () => setState(() => _storage = ''),
        ),
      );
    }

    if (_screenCondition.isNotEmpty) {
      list.add(
        ReviewDetailRow(
          label: context.l10n.fieldScreenCondition,
          value: _screenCondition,
          onEdit: () => _editField(
            context.l10n.fieldScreenCondition,
            _screenCondition,
            (val) => _screenCondition = val,
          ),
          onDelete: () => setState(() => _screenCondition = ''),
        ),
      );
    }

    if (_bodyCondition.isNotEmpty) {
      list.add(
        ReviewDetailRow(
          label: context.l10n.fieldBodyCondition,
          value: _bodyCondition,
          onEdit: () => _editField(
            context.l10n.fieldBodyCondition,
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
        ReviewDetailRow(
          key: ValueKey(field.label),
          label: CategoryFieldL10n.name(context.l10n, field.label),
          value: field.value.isNotEmpty
              ? field.value
              : context.l10n.notDetected,
          onEdit: () => _editField(
            CategoryFieldL10n.name(context.l10n, field.label),
            field.value,
            (val) {
              setState(() {
                _additionalFields[i] = AnalyzeVideoAdditionalField(
                  label: field.label,
                  value: val,
                );
              });
            },
          ),
          onDelete: () => setState(() => _additionalFields.removeAt(i)),
        ),
      );
    }

    return list;
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<ThumbnailUploadBloc, ThumbnailUploadState>(
      bloc: _thumbnailUploadBloc,
      listener: (context, state) {
        if (state is ThumbnailUploadInProgress) {
          setState(() {
            _localThumbnailPath = state.localPath;
            _thumbnailKey = null;
            _isUploading = true;
          });
        } else if (state is ThumbnailUploadSuccess) {
          setState(() {
            _localThumbnailPath = state.localPath;
            _thumbnailKey = state.thumbnailKey;
            _isUploading = false;
          });
        } else if (state is ThumbnailUploadFailure) {
          setState(() {
            _isUploading = false;
          });
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.message),
              backgroundColor: AppColors.redColor,
            ),
          );
        }
      },
      builder: (context, state) {
        final detailsList = _buildDetailsList();

        if (Responsive.isTablet(context)) {
          return TabletReviewDetailsView(
            localThumbnailPath: _localThumbnailPath,
            thumbnailKey: _thumbnailKey,
            isUploading: _isUploading,
            onPickThumbnail: _pickAndUploadThumbnail,
            title: _title,
            price: _suggestedPrice,
            condition: _condition,
            category: _category,
            description: _description,
            location: _location,
            detailsList: detailsList,
            onEditTitle: () => _editField(
              context.l10n.fieldTitle,
              _title,
              (val) => _title = val,
            ),
            onEditPrice: () => _editField(
              context.l10n.fieldPrice,
              _suggestedPrice,
              (val) => _suggestedPrice = val,
            ),
            onEditCondition: () => _editField(
              context.l10n.fieldCondition,
              _condition,
              (val) => _condition = val,
            ),
            onEditCategory: () => _editField(
              context.l10n.fieldCategory,
              _category,
              (val) => _category = val,
            ),
            onEditDescription: () => _editField(
              context.l10n.description,
              _description,
              (val) => _description = val,
            ),
            onEditLocation: _onEditLocation,
            onAddNewDetailField: _addNewDetailField,
            onPreviewListing: _onPreviewListing,
            onBackPressed: _onBackPressed,
          );
        }

        return MobileReviewDetailsView(
          localThumbnailPath: _localThumbnailPath,
          thumbnailKey: _thumbnailKey,
          isUploading: _isUploading,
          onPickThumbnail: _pickAndUploadThumbnail,
          title: _title,
          price: _suggestedPrice,
          condition: _condition,
          category: _category,
          description: _description,
          location: _location,
          detailsList: detailsList,
          onEditTitle: () => _editField(
            context.l10n.fieldTitle,
            _title,
            (val) => _title = val,
          ),
          onEditPrice: () => _editField(
            context.l10n.fieldPrice,
            _suggestedPrice,
            (val) => _suggestedPrice = val,
          ),
          onEditCondition: () => _editField(
            context.l10n.fieldCondition,
            _condition,
            (val) => _condition = val,
          ),
          onEditCategory: () => _editField(
            context.l10n.fieldCategory,
            _category,
            (val) => _category = val,
          ),
          onEditDescription: () => _editField(
            context.l10n.description,
            _description,
            (val) => _description = val,
          ),
          onEditLocation: _onEditLocation,
          onAddNewDetailField: _addNewDetailField,
          onPreviewListing: _onPreviewListing,
          onBackPressed: _onBackPressed,
        );
      },
    );
  }
}
