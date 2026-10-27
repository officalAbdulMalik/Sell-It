import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:cell_it/core/utils/image_cache_key.dart';
import 'package:cell_it/configs/app_images/app_images.dart';
import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/configs/styles/app_text_styles.dart';
import 'package:cell_it/configs/components/custom_app_bar.dart';
import 'package:cell_it/core/constants/api_url.dart';
import 'package:cell_it/core/constants/local/token_manager.dart';
import 'package:cell_it/core/utils/app_snack_bar.dart';
import 'package:cell_it/features/my_ads/presentation/bloc/edit_ad/edit_ad_bloc.dart';
import 'package:cell_it/features/my_ads/presentation/bloc/my_ad_detail/my_ad_detail_bloc.dart';
import 'package:cell_it/features/my_ads/presentation/bloc/my_ad_detail/my_ad_detail_event.dart';
import 'package:cell_it/features/my_ads/presentation/bloc/my_ad_detail/my_ad_detail_state.dart';
import 'package:cell_it/features/create_ad/presentation/widgets/review_bottom_button.dart';
import 'package:cell_it/features/create_ad/presentation/widgets/city_search_bottom_sheet.dart';
import 'package:cell_it/features/create_ad/presentation/widgets/dialogs/add_field_dialog.dart';
import 'package:cell_it/features/create_ad/data/models/analyze_video_response_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as p;
import 'package:shimmer/shimmer.dart';
import 'package:cell_it/core/widgets/bottom_sheets/image_source_bottom_sheet.dart';
import 'package:cell_it/core/utils/responsive.dart';
import 'package:cell_it/core/utils/condition_l10n.dart';
import 'package:cell_it/core/localization/app_locale.dart';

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

  /// Set only when the user picks a new location; sent on save the same way
  /// the create-ad publish does (top-level `city` / `address`).
  String? _city;
  String? _address;
  List<dynamic> _additionalFields = [];
  List<String> _images = [];
  String? _thumbnailUrl;
  File? _localThumbnailFile;

  bool _initialized = false;
  bool _isUploadingThumbnail = false;
  bool _isSubmitting = false;

  /// `/marketplace/my-ads/:id` and `/listing/:adId/...` are different ID
  /// spaces — `widget.adId` (the `/marketplace` document id) 404s against
  /// `/listing`. The ad detail response carries the listing's own id
  /// separately as `adId`; that's what the thumbnail sign call needs.
  String? _listingAdId;

  /// Whatever the global MyAdDetailBloc held when this screen opened. The
  /// first build runs before our own fetch starts, and that state can be the
  /// pre-edit copy of this same ad (e.g. after editing from the My Ads card,
  /// which only refreshes the list), so it must never seed the form.
  MyAdDetailState? _staleState;

  String? _originalThumbnailUrl;

  /// Evicts by the same signature-free key the image widgets cache under.
  Future<void> _evictImage(String? url) async {
    if (url == null || url.isEmpty) return;
    final resolved = ApiUrl.resolveUrl(url);
    await CachedNetworkImage.evictFromCache(
      resolved,
      cacheKey: imageCacheKey(resolved),
    );
  }

  /// Core detail rows, in display order. Saved together with
  /// [_additionalFields] as the listing's `attributes`.
  Map<String, String> get _coreFields => {
    'Brand': _brand,
    'Model': _model,
    'Year': _year,
    'Processor': _processor,
    'Memory': _memory,
    'Storage': _storage,
  };

  @override
  void initState() {
    super.initState();
    _staleState = context.read<MyAdDetailBloc>().state;
    context.read<EditAdBloc>().add(const ResetEditAdState());
    context.read<MyAdDetailBloc>().add(FetchMyAdDetail(widget.adId));
  }

  @override
  void dispose() {
    try {
      context.read<EditAdBloc>().add(const ResetEditAdState());
    } catch (_) {}
    super.dispose();
  }

  void _initializeData(MyAdDetailLoaded state) {
    if (_initialized || identical(state, _staleState)) return;
    final data = state.detail.data;
    if (data == null) return;

    // MyAdDetailBloc is a single global instance (see main.dart), not a
    // fresh one per screen — on first build it can still be holding the
    // previously-viewed/edited ad's data while this screen's own
    // FetchMyAdDetail(widget.adId) is still in flight. Without this check,
    // that stale ad's data gets consumed here and _initialized locks it in
    // before the real response for this ad ever arrives.
    final matchesThisAd = data.id == widget.adId || data.adId == widget.adId;
    if (!matchesThisAd) return;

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
    // Brand/Model (and the other core fields) are themselves read from the
    // attributes list that additionalFields is built from — skip those
    // labels here so they aren't listed twice.
    final seen = {
      for (final e in _coreFields.entries)
        if (e.value.isNotEmpty) e.key.toLowerCase(),
    };
    _additionalFields = [
      for (final f in data.additionalFields)
        if (f is Map &&
            (f['value']?.toString() ?? '').isNotEmpty &&
            seen.add(f['label']?.toString().trim().toLowerCase() ?? ''))
          Map<String, dynamic>.from(f),
    ];
    _images = List<String>.from(data.extractedImages);
    _location = data.location;
    _thumbnailUrl = data.thumbnailUrl;
    _originalThumbnailUrl = data.thumbnailUrl;
    _listingAdId = data.adId ?? data.id;
    debugPrint(
      '=== EDIT_AD_IDS === widget.adId: ${widget.adId}, data.id: ${data.id}, '
      'data.adId: ${data.adId}, using: $_listingAdId',
    );
    debugPrint(
      '=== EDIT_AD_THUMBNAIL === resolved: $_thumbnailUrl, '
      'display url: ${_thumbnailUrl == null ? null : ApiUrl.resolveUrl(_thumbnailUrl)}',
    );

    _initialized = true;
  }

  void _saveEdit() {
    if (_isSubmitting) return;

    if (_isUploadingThumbnail) {
      AppSnackBar.showInfo(context, context.l10n.imageStillUploading);
      return;
    }

    if (context.read<EditAdBloc>().state is EditAdLoading) return;

    setState(() {
      _isSubmitting = true;
    });

    // Same PATCH /listing/:adId body shape the create-ad flow sends on
    // publish (AnalyzeVideoBloc._onPublishListingRequested) — nested
    // title/description/price/category, plus the thumbnail key from the
    // sign+upload script run when the thumbnail was picked.

    print('=== EDIT_AD_SAVE === : thumbnailUrl: $_thumbnailUrl');

    final updateBody = <String, dynamic>{
      'title': {'en': _title},
      'description': {'en': _description},
      'condition': _condition,
      'price': {'amount': _price},
      'category': {'id': _category},
      if (_city != null) 'city': _city,
      if (_address != null) 'address': _address,
      // Same {key, value} shape the API returns attributes in. A row the
      // user deleted (blank value) is left out, so it's removed on save.
      'attributes': [
        for (final e in _coreFields.entries)
          if (e.value.trim().isNotEmpty)
            {'key': e.key, 'value': e.value.trim()},
        for (final f in _additionalFields)
          if ((f['label']?.toString().trim() ?? '').isNotEmpty &&
              (f['value']?.toString().trim() ?? '').isNotEmpty)
            {
              'key': f['label'].toString().trim(),
              'value': f['value'].toString().trim(),
            },
      ],
      // Only sent when a new thumbnail was actually picked this session
      // (_localThumbnailFile is only ever set by _pickThumbnail) — not just
      // because _thumbnailUrl holds the ad's existing one. Sending it on
      // every save, even unchanged, risks the backend re-triggering its
      // thumbnail processing pipeline on edits that never touched it.
      if (_localThumbnailFile != null &&
          _thumbnailUrl != null &&
          _thumbnailUrl!.isNotEmpty)
        'thumbnailKey': _thumbnailUrl,
    };

    debugPrint('=== EDIT_AD_SAVE === Body: ${jsonEncode(updateBody)}');

    context.read<EditAdBloc>().add(
      EditAdSubmitted(adId: _listingAdId ?? widget.adId, data: updateBody),
    );
  }

  void _showImageSourcePicker() {
    ImageSourceBottomSheet.show(
      context: context,
      onImageSourceSelected: (source) {
        _pickThumbnail(source);
      },
    );
  }

  Future<void> _pickThumbnail(ImageSource source) async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: source, imageQuality: 85);
    if (picked == null || !mounted) return;

    setState(() {
      _localThumbnailFile = File(picked.path);
      _isUploadingThumbnail = true;
    });

    try {
      final key = await _signAndUploadThumbnail(picked.path);

      // The backend stores every thumbnail for an ad under the same fixed
      // key (<adId>-thumbnail-raw.webp), so a re-upload doesn't change the
      // URL — CachedNetworkImage (used everywhere this thumbnail is shown:
      // MyAdCard, ImageHeader, etc.) keeps serving the stale bytes it
      // already cached under that URL unless evicted explicitly.
      await _evictImage(key);

      if (!mounted) return;
      setState(() {
        _thumbnailUrl = key;
        if (!_images.contains(key)) {
          _images.insert(0, key);
        }
        _isUploadingThumbnail = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isUploadingThumbnail = false;
      });
      AppSnackBar.showError(context, context.l10n.uploadFailed(e.toString()));
    }
  }

  /// Signs and uploads the picked thumbnail straight to storage — the same
  /// sign/PUT script the create-ad flow uses — just scoped to this already-
  /// existing ad. Returns the storage key (e.g.
  /// `ads/<adId>/<adId>-thumbnail-raw.webp`), which goes out in the save
  /// payload as `thumbnailUrl` (the field this screen already treats as a
  /// raw storage key elsewhere, e.g. `ApiUrl.resolveUrl(ad.thumbnailUrl)` in
  /// MyAdCard).
  Future<String> _signAndUploadThumbnail(String localPath) async {
    final token = TokenManager.instance.getToken() ?? '';

    final signUrl = ApiUrl.uploadSignFor(_listingAdId ?? widget.adId);
    debugPrint('=== EDIT_THUMBNAIL_UPLOAD_SIGN === URL: $signUrl');

    final signResponse = await http.post(
      Uri.parse(signUrl),
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
      body: jsonEncode({'type': 'thumbnail'}),
    );

    debugPrint(
      '=== EDIT_THUMBNAIL_UPLOAD_SIGN === Status: ${signResponse.statusCode}',
    );
    debugPrint('=== EDIT_THUMBNAIL_UPLOAD_SIGN === Body: ${signResponse.body}');

    if (signResponse.statusCode < 200 || signResponse.statusCode >= 300) {
      throw Exception(AppLocale.tr.noUploadUrl);
    }

    final decoded = jsonDecode(signResponse.body);
    final signJson = decoded is Map && decoded['data'] is Map
        ? Map<String, dynamic>.from(decoded['data'] as Map)
        : Map<String, dynamic>.from(decoded as Map);

    final uploadUrl = (signJson['url'] ?? signJson['uploadUrl'])?.toString();
    final key = (signJson['key'] ?? signJson['thumbnailKey'])?.toString();

    if (uploadUrl == null || uploadUrl.isEmpty || key == null || key.isEmpty) {
      throw Exception(AppLocale.tr.thumbnailSignMissing);
    }

    final ext = p.extension(localPath).toLowerCase();
    final contentType = ext == '.png' ? 'image/png' : 'image/jpeg';
    final bytes = await File(localPath).readAsBytes();

    final uploadResponse = await http.put(
      Uri.parse(uploadUrl),
      headers: {'Content-Type': contentType},
      body: bytes,
    );

    debugPrint(
      '=== EDIT_THUMBNAIL_UPLOAD === Status: ${uploadResponse.statusCode}',
    );

    if (uploadResponse.statusCode < 200 || uploadResponse.statusCode >= 300) {
      throw Exception(
        'Thumbnail upload failed (${uploadResponse.statusCode}).',
      );
    }

    return key;
  }

  /// Same dialog as the create-ad review step: category-based suggested
  /// fields (with predefined values) or a custom field.
  void _addNewField() async {
    final existingLabels = {
      for (final e in _coreFields.entries)
        if (e.value.isNotEmpty) e.key.toLowerCase(),
      for (final f in _additionalFields)
        if (f['label'] != null) f['label'].toString().trim().toLowerCase(),
    };

    final result = await showDialog<AnalyzeVideoAdditionalField>(
      context: context,
      builder: (context) => AddFieldDialog(
        category: _category,
        existingFieldLabels: existingLabels,
      ),
    );

    if (result != null && result.label.isNotEmpty && result.value.isNotEmpty) {
      setState(() {
        _additionalFields.add({'label': result.label, 'value': result.value});
      });
    }
  }

  List<Widget> _buildDetailsList() {
    final List<Widget> list = [];

    if (_brand.isNotEmpty) {
      list.add(
        _ReviewDetailRow(
          label: context.l10n.fieldBrand,
          value: _brand,
          onChanged: (v) => _brand = v,
          onDelete: () => setState(() => _brand = ''),
        ),
      );
    }
    if (_model.isNotEmpty) {
      list.add(
        _ReviewDetailRow(
          label: context.l10n.fieldModel,
          value: _model,
          onChanged: (v) => _model = v,
          onDelete: () => setState(() => _model = ''),
        ),
      );
    }
    if (_year.isNotEmpty) {
      list.add(
        _ReviewDetailRow(
          label: context.l10n.fieldYear,
          value: _year,
          onChanged: (v) => _year = v,
          onDelete: () => setState(() => _year = ''),
        ),
      );
    }
    if (_processor.isNotEmpty) {
      list.add(
        _ReviewDetailRow(
          label: context.l10n.fieldProcessor,
          value: _processor,
          onChanged: (v) => _processor = v,
          onDelete: () => setState(() => _processor = ''),
        ),
      );
    }
    if (_memory.isNotEmpty) {
      list.add(
        _ReviewDetailRow(
          label: context.l10n.fieldMemory,
          value: _memory,
          onChanged: (v) => _memory = v,
          onDelete: () => setState(() => _memory = ''),
        ),
      );
    }
    if (_storage.isNotEmpty) {
      list.add(
        _ReviewDetailRow(
          label: context.l10n.fieldStorage,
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

  Widget _buildThumbnailCard(bool isTablet) {
    return _ReviewCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _SectionLabel(context.l10n.sectionThumbnail),
          SizedBox(height: 10.sp),
          Stack(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12.r),
                child: _localThumbnailFile != null
                    ? Image.file(
                        _localThumbnailFile!,
                        width: double.infinity,
                        height: isTablet ? 300.sp : 200.sp,
                        fit: BoxFit.cover,
                      )
                    : (_thumbnailUrl != null && _thumbnailUrl!.isNotEmpty)
                    // Cached: My Ads / ad detail already loaded this exact
                    // URL, so it shows instantly instead of re-downloading.
                    ? CachedNetworkImage(
                        imageUrl: ApiUrl.resolveUrl(_thumbnailUrl),
                        cacheKey: imageCacheKey(
                          ApiUrl.resolveUrl(_thumbnailUrl),
                        ),
                        width: double.infinity,
                        height: isTablet ? 300.sp : 200.sp,
                        fit: BoxFit.cover,
                        fadeInDuration: Duration.zero,
                        placeholder: (context, url) => Container(
                          width: double.infinity,
                          height: isTablet ? 300.sp : 200.sp,
                          color: Colors.grey.shade200,
                        ),
                        errorWidget: (context, url, error) => Container(
                          width: double.infinity,
                          height: isTablet ? 300.sp : 200.sp,
                          color: Colors.grey.shade200,
                          child: Icon(
                            Icons.image,
                            size: isTablet ? 50.sp : 40.sp,
                            color: Colors.grey.shade400,
                          ),
                        ),
                      )
                    : Container(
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
              Positioned(
                top: 10.sp,
                right: 10.sp,
                child: GestureDetector(
                  onTap: _showImageSourcePicker,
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
                      size: isTablet ? 20.sp : 18.sp,
                      color: AppColors.blackColor,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: true,
      child: BlocListener<EditAdBloc, EditAdState>(
        listener: (context, state) {
          if (state is EditAdSuccess) {
            _isSubmitting = false;
            if (_localThumbnailFile != null) {
              _evictImage(_thumbnailUrl);
              // The new upload reuses the same storage path, so the cached
              // copy of the image this screen opened with is now stale.
              _evictImage(_originalThumbnailUrl);
            }
            // Pop with `true` to notify the caller to refresh data and show confirmation
            Navigator.of(context).pop(true);
          } else if (state is EditAdFailure) {
            setState(() {
              _isSubmitting = false;
            });
            AppSnackBar.showError(context, state.error);
          }
        },
        child: Scaffold(
          backgroundColor: AppColors.bgColor,
          appBar: CustomAppBar(
            title: context.l10n.editAd,
            onBackPressed: () => Navigator.of(context).pop(),
          ),
          body: BlocBuilder<MyAdDetailBloc, MyAdDetailState>(
            builder: (context, state) {
              if (state is MyAdDetailLoading || state is MyAdDetailInitial) {
                return const _EditAdShimmerLoading();
              } else if (state is MyAdDetailError) {
                return Center(
                  child: Text(
                    context.l10n.failedToLoadAdWithMessage(state.message),
                  ),
                );
              } else if (state is MyAdDetailLoaded) {
                _initializeData(state);
                // Stale / other-ad data was skipped: keep the shimmer until
                // the fresh response fills the form (TextFormField only
                // reads initialValue once, so building it empty would stick).
                if (!_initialized) return const _EditAdShimmerLoading();
                final isTablet = Responsive.isTablet(context);

                Widget titleCard = _ReviewCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _SectionLabel(context.l10n.sectionTitle),
                      SizedBox(height: 6.sp),
                      TextFormField(
                        initialValue: _title,
                        onChanged: (val) => _title = val,
                        style: TextStyle(
                          fontFamily: 'PlusJakartaSans',
                          fontSize: isTablet ? 14.sp : 13.sp,
                          fontWeight: FontWeight.w600,
                          color: AppColors.blackTextColor,
                        ),
                        decoration: InputDecoration(
                          border: InputBorder.none,
                          isDense: true,
                          contentPadding: EdgeInsets.zero,
                          hintText: context.l10n.enterTitle,
                          hintStyle: TextStyle(
                            fontFamily: 'PlusJakartaSans',
                            fontSize: isTablet ? 14.sp : 13.sp,
                            color: AppColors.TextFieldHintColor,
                          ),
                        ),
                      ),
                    ],
                  ),
                );

                Widget priceConditionCard = Row(
                  children: [
                    Expanded(
                      child: _ReviewCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _SectionLabel(context.l10n.sectionPrice),
                            SizedBox(height: 4.sp),
                            TextFormField(
                              initialValue: _price == 0
                                  ? ''
                                  : _price.toStringAsFixed(0),
                              keyboardType:
                                  const TextInputType.numberWithOptions(
                                    decimal: true,
                                  ),
                              inputFormatters: [
                                FilteringTextInputFormatter.allow(
                                  RegExp(r'^\d*\.?\d{0,2}'),
                                ),
                              ],
                              onChanged: (val) =>
                                  _price = double.tryParse(val) ?? 0,
                              style: TextStyle(
                                fontFamily: 'PlusJakartaSans',
                                fontSize: isTablet ? 20.sp : 22.sp,
                                fontWeight: FontWeight.w700,
                                color: AppColors.blackTextColor,
                              ),
                              decoration: InputDecoration(
                                border: InputBorder.none,
                                isDense: true,
                                contentPadding: EdgeInsets.zero,
                                prefixText: 'Rs ',
                                prefixStyle: TextStyle(
                                  fontFamily: 'PlusJakartaSans',
                                  fontSize: isTablet ? 20.sp : 22.sp,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.blackTextColor,
                                ),
                                hintText: context.l10n.enterPrice,
                                hintStyle: TextStyle(
                                  fontFamily: 'PlusJakartaSans',
                                  fontSize: isTablet ? 20.sp : 22.sp,
                                  color: AppColors.TextFieldHintColor,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    SizedBox(width: 10.sp),
                    Expanded(
                      child: _ReviewCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _SectionLabel(context.l10n.sectionCondition),
                            SizedBox(height: 8.sp),
                            Container(
                              padding: EdgeInsets.symmetric(
                                horizontal: 12.sp,
                                vertical: 4.sp,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFFEEF2FF),
                                borderRadius: BorderRadius.circular(20.r),
                              ),
                              child: Text(
                                conditionLabel(
                                  context.l10n,
                                  _condition.isNotEmpty ? _condition : 'New',
                                ),
                                style: TextStyle(
                                  fontFamily: 'PlusJakartaSans',
                                  color: AppColors.primaryColor,
                                  fontWeight: FontWeight.w600,
                                  fontSize: isTablet ? 12.sp : 11.sp,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                );

                Widget categoryCard = _ReviewCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _SectionLabel(context.l10n.sectionCategory),
                      SizedBox(height: 6.sp),
                      TextFormField(
                        initialValue: _category,
                        onChanged: (val) => _category = val,
                        style: TextStyle(
                          fontFamily: 'PlusJakartaSans',
                          fontSize: isTablet ? 14.sp : 13.sp,
                          fontWeight: FontWeight.w600,
                          color: AppColors.blackTextColor,
                        ),
                        decoration: InputDecoration(
                          border: InputBorder.none,
                          isDense: true,
                          contentPadding: EdgeInsets.zero,
                          hintText: context.l10n.enterCategory,
                          hintStyle: TextStyle(
                            fontFamily: 'PlusJakartaSans',
                            fontSize: isTablet ? 14.sp : 13.sp,
                            color: AppColors.TextFieldHintColor,
                          ),
                        ),
                      ),
                    ],
                  ),
                );

                Widget descriptionCard = _ReviewCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _SectionLabel(context.l10n.sectionDescription),
                      SizedBox(height: 6.sp),
                      TextFormField(
                        initialValue: _description,
                        onChanged: (val) => _description = val,
                        maxLines: null,
                        style: TextStyle(
                          fontFamily: 'PlusJakartaSans',
                          color: AppColors.blackTextColor,
                          fontSize: isTablet ? 14.sp : 13.sp,
                          fontWeight: FontWeight.w500,
                        ),
                        decoration: InputDecoration(
                          border: InputBorder.none,
                          isDense: true,
                          contentPadding: EdgeInsets.zero,
                          hintText: context.l10n.enterDescription,
                          hintStyle: TextStyle(
                            fontFamily: 'PlusJakartaSans',
                            fontSize: isTablet ? 14.sp : 13.sp,
                            color: AppColors.TextFieldHintColor,
                          ),
                        ),
                      ),
                    ],
                  ),
                );

                Widget locationCard = GestureDetector(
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
                        _city = result['city']?.toString();
                        _address = result['address']?.toString();
                        _location = [_address, _city].firstWhere(
                          (v) => v != null && v.isNotEmpty,
                          orElse: () => 'Unknown Location',
                        )!;
                      });
                    }
                  },
                  child: _ReviewCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _SectionLabel(context.l10n.sectionLocation),
                        SizedBox(height: 8.sp),
                        Row(
                          children: [
                            Icon(
                              Icons.location_on,
                              color: AppColors.primaryColor,
                              size: isTablet ? 20.sp : 18.sp,
                            ),
                            SizedBox(width: 8.sp),
                            Expanded(
                              child: Text(
                                _location.isNotEmpty
                                    ? _location
                                    : context.l10n.noLocations,
                                style: TextStyle(
                                  fontFamily: 'PlusJakartaSans',
                                  fontSize: isTablet ? 14.sp : 13.sp,
                                  color: AppColors.blackTextColor,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );

                Widget detailsCard = _ReviewCard(
                  padding: EdgeInsets.only(top: 11.sp, bottom: 10.sp),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: 14.sp),
                        child: _SectionLabel(context.l10n.sectionDetails),
                      ),
                      SizedBox(height: 12.sp),

                      ..._buildDetailsList(),

                      SizedBox(height: 12.sp),
                      Center(
                        child: GestureDetector(
                          onTap: _addNewField,
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.add,
                                color: AppColors.stepperTextColor,
                                size: isTablet ? 20.sp : 18.sp,
                              ),
                              SizedBox(width: 4.sp),
                              Text(
                                context.l10n.addNewField,
                                style: TextStyle(
                                  fontFamily: 'PlusJakartaSans',
                                  color: AppColors.stepperTextColor,
                                  fontSize: isTablet ? 14.sp : 14.sp,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      SizedBox(height: 4.sp),
                    ],
                  ),
                );

                Widget saveButton = BlocBuilder<EditAdBloc, EditAdState>(
                  builder: (context, editState) {
                    final isSubmitting =
                        _isSubmitting || editState is EditAdLoading;
                    return ReviewBottomButton(
                      label: context.l10n.update,
                      isLoading: isSubmitting,
                      isFixed: false,
                      onPressed: isSubmitting ? () {} : _saveEdit,
                    );
                  },
                );

                if (isTablet) {
                  return SingleChildScrollView(
                    padding: EdgeInsets.fromLTRB(20.sp, 16.sp, 20.sp, 32.sp),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Left Column: Thumbnail card
                        Expanded(flex: 5, child: _buildThumbnailCard(true)),
                        SizedBox(width: 20.sp),
                        // Right Column: All form cards
                        Expanded(
                          flex: 7,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              titleCard,
                              priceConditionCard,
                              categoryCard,
                              descriptionCard,
                              locationCard,
                              detailsCard,
                              SizedBox(height: 16.sp),
                              saveButton,
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                }

                return SingleChildScrollView(
                  padding: EdgeInsets.fromLTRB(16.sp, 19.sp, 16.sp, 32.sp),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildThumbnailCard(false),
                      titleCard,
                      priceConditionCard,
                      categoryCard,
                      descriptionCard,
                      locationCard,
                      detailsCard,
                      SizedBox(height: 24.sp),
                      saveButton,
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
  final EdgeInsetsGeometry? padding;

  const _ReviewCard({required this.child, this.padding});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: EdgeInsets.only(bottom: 12.sp),
      padding:
          padding ??
          EdgeInsets.only(top: 11.sp, left: 14.sp, right: 14.sp, bottom: 10.sp),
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
    final isTablet = Responsive.isTablet(context);
    return Text(
      text,
      style: AppTextStyles.title3.copyWith(
        color: AppColors.cardLightTextColor,
        fontSize: isTablet ? 12.sp : 11.sp,
        fontWeight: FontWeight.w700,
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
    final isTablet = Responsive.isTablet(context);
    return Column(
      children: [
        Padding(
          padding: EdgeInsets.symmetric(
            vertical: isTablet ? 12.sp : 14.sp,
            horizontal: 14.sp,
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  label,
                  style: TextStyle(
                    fontFamily: 'PlusJakartaSans',
                    color: AppColors.blackTextColor,
                    fontWeight: FontWeight.w700,
                    fontSize: isTablet ? 14.sp : 13.sp,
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
                    fontSize: isTablet ? 14.sp : 13.sp,
                  ),
                  decoration: InputDecoration(
                    border: InputBorder.none,
                    isDense: true,
                    contentPadding: EdgeInsets.zero,
                    hintText: context.l10n.enterField(label),
                    hintStyle: TextStyle(
                      fontFamily: 'PlusJakartaSans',
                      color: AppColors.TextFieldHintColor,
                      fontSize: isTablet ? 14.sp : 13.sp,
                    ),
                  ),
                ),
              ),
              SizedBox(width: 12.sp),
              if (onDelete != null)
                GestureDetector(
                  onTap: onDelete,
                  child: Image.asset(
                    AppImages.deleteIcon,
                    height: isTablet ? 20.sp : 18.sp,
                    width: isTablet ? 20.sp : 18.sp,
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

class _EditAdShimmerLoading extends StatelessWidget {
  const _EditAdShimmerLoading();

  @override
  Widget build(BuildContext context) {
    final isTablet = Responsive.isTablet(context);
    return Shimmer.fromColors(
      baseColor: Colors.grey.shade300,
      highlightColor: Colors.grey.shade100,
      child: SingleChildScrollView(
        physics: const NeverScrollableScrollPhysics(),
        padding: EdgeInsets.fromLTRB(
          isTablet ? 20.sp : 16.sp,
          isTablet ? 16.sp : 19.sp,
          isTablet ? 20.sp : 16.sp,
          32.sp,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Thumbnail Shimmer Card
            _buildShimmerCard(height: isTablet ? 300.sp : 200.sp),
            SizedBox(height: 12.sp),
            // Title Shimmer Card
            _buildShimmerCard(height: 65.sp),
            SizedBox(height: 12.sp),
            // Price & Condition Shimmer Card
            _buildShimmerCard(height: 70.sp),
            SizedBox(height: 12.sp),
            // Category Shimmer Card
            _buildShimmerCard(height: 65.sp),
            SizedBox(height: 12.sp),
            // Description Shimmer Card
            _buildShimmerCard(height: 95.sp),
            SizedBox(height: 12.sp),
            // Location Shimmer Card
            _buildShimmerCard(height: 65.sp),
            SizedBox(height: 12.sp),
            // Details Shimmer Card
            _buildShimmerCard(height: 130.sp),
            SizedBox(height: 24.sp),
            // Button Shimmer
            Container(
              width: double.infinity,
              height: isTablet ? 54.sp : 48.sp,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12.r),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildShimmerCard({required double height}) {
    return Container(
      width: double.infinity,
      height: height,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12.r),
      ),
    );
  }
}
