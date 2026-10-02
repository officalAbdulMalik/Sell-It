import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:cell_it/configs/app_images/app_images.dart';
import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/configs/styles/app_text_styles.dart';
import 'package:cell_it/configs/components/custom_app_bar.dart';
import 'package:cell_it/configs/components/custom_text_field.dart';
import 'package:cell_it/core/constants/api_url.dart';
import 'package:cell_it/core/constants/local/token_manager.dart';
import 'package:cell_it/features/my_ads/presentation/bloc/edit_ad/edit_ad_bloc.dart';
import 'package:cell_it/features/my_ads/presentation/bloc/edit_ad/edit_ad_event.dart';
import 'package:cell_it/features/my_ads/presentation/bloc/edit_ad/edit_ad_state.dart';
import 'package:cell_it/features/my_ads/presentation/bloc/my_ad_detail/my_ad_detail_bloc.dart';
import 'package:cell_it/features/my_ads/presentation/bloc/my_ad_detail/my_ad_detail_event.dart';
import 'package:cell_it/features/my_ads/presentation/bloc/my_ad_detail/my_ad_detail_state.dart';
import 'package:cell_it/features/create_ad/presentation/widgets/review_bottom_button.dart';
import 'package:cell_it/features/create_ad/presentation/widgets/city_search_bottom_sheet.dart';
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
  File? _localThumbnailFile;

  bool _initialized = false;
  bool _isUploadingThumbnail = false;

  /// `/marketplace/my-ads/:id` and `/listing/:adId/...` are different ID
  /// spaces — `widget.adId` (the `/marketplace` document id) 404s against
  /// `/listing`. The ad detail response carries the listing's own id
  /// separately as `adId`; that's what the thumbnail sign call needs.
  String? _listingAdId;

  @override
  void initState() {
    super.initState();
    context.read<MyAdDetailBloc>().add(FetchMyAdDetail(widget.adId));
  }

  void _initializeData(MyAdDetailLoaded state) {
    if (_initialized) return;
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
    _additionalFields = List.from(data.additionalFields);
    _images = List<String>.from(data.extractedImages);
    _location = data.location;
    _thumbnailUrl = data.thumbnailUrl;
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
    if (_isUploadingThumbnail) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please wait, image is still uploading...'),
          duration: Duration(seconds: 2),
        ),
      );
      return;
    }

    // Guards against a fast double-tap firing EditAdSubmitted twice before
    // the BlocBuilder-driven button disable takes effect — two identical
    // success SnackBars (SnackBar wraps its content in a Hero keyed by that
    // content) mounted at once crashes with a duplicate Hero tag.
    if (context.read<EditAdBloc>().state is EditAdLoading) return;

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
    final picked = await picker.pickImage(
      source: source,
      imageQuality: 85,
    );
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
      await CachedNetworkImage.evictFromCache(ApiUrl.resolveUrl(key));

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
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Upload failed: ${e.toString()}')));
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
      throw Exception('Could not get an upload URL for the thumbnail.');
    }

    final decoded = jsonDecode(signResponse.body);
    final signJson = decoded is Map && decoded['data'] is Map
        ? Map<String, dynamic>.from(decoded['data'] as Map)
        : Map<String, dynamic>.from(decoded as Map);

    final uploadUrl = (signJson['url'] ?? signJson['uploadUrl'])?.toString();
    final key = (signJson['key'] ?? signJson['thumbnailKey'])?.toString();

    if (uploadUrl == null || uploadUrl.isEmpty || key == null || key.isEmpty) {
      throw Exception('Thumbnail sign response is missing url/key.');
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

  Widget _buildThumbnailCard(bool isTablet) {
    return _ReviewCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _SectionLabel('THUMBNAIL'),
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
                        ? Image.network(
                            ApiUrl.resolveUrl(_thumbnailUrl),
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
            // Defensive re-evict — the URL may have been re-cached (another
            // screen rendering this ad) in the gap between the thumbnail
            // upload and this save actually landing.
            if (_thumbnailUrl != null && _thumbnailUrl!.isNotEmpty) {
              CachedNetworkImage.evictFromCache(
                ApiUrl.resolveUrl(_thumbnailUrl),
              );
            }
            final messenger = ScaffoldMessenger.of(context);
            messenger.clearSnackBars();
            messenger.showSnackBar(
              const SnackBar(content: Text('Ad updated successfully!')),
            );
            // Pop with `true` instead of resetting the whole nav stack — the
            // callers (MyAdCard, MyAdDetailScreen) already await this result
            // and call the my-ads API themselves to refresh, but that only
            // fires if this screen actually returns to them.
            Navigator.of(context).pop(true);
          } else if (state is EditAdFailure) {
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(SnackBar(content: Text(state.error)));
          }
        },
        child: Scaffold(
          backgroundColor: AppColors.bgColor,
          appBar: CustomAppBar(
            title: 'Edit Ad',
            onBackPressed: () => Navigator.of(context).pop(),
          ),
          body: BlocBuilder<MyAdDetailBloc, MyAdDetailState>(
            builder: (context, state) {
              if (state is MyAdDetailLoading || state is MyAdDetailInitial) {
                return const _EditAdShimmerLoading();
              } else if (state is MyAdDetailError) {
                return Center(
                  child: Text('Failed to load ad: ${state.message}'),
                );
              } else if (state is MyAdDetailLoaded) {
                _initializeData(state);
                final isTablet = Responsive.isTablet(context);

                Widget titleCard = _ReviewCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const _SectionLabel('TITLE'),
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
                          hintText: 'Enter Title',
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
                            const _SectionLabel('PRICE'),
                            SizedBox(height: 4.sp),
                            TextFormField(
                              initialValue: _price == 0
                                  ? ''
                                  : _price.toStringAsFixed(0),
                              keyboardType: const TextInputType.numberWithOptions(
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
                                hintText: 'Enter Price',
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
                            const _SectionLabel('CONDITION'),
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
                                _condition.isNotEmpty
                                    ? _condition
                                    : 'New',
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
                      const _SectionLabel('CATEGORY'),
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
                          hintText: 'Enter Category',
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
                      const _SectionLabel('DESCRIPTION'),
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
                          hintText: 'Enter Description',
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
                                    : 'No locations',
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
                        child: const _SectionLabel('DETAILS'),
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
                                'Add new field',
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
                    final isSubmitting = editState is EditAdLoading;
                    return ReviewBottomButton(
                      label: 'Update',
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
                        Expanded(
                          flex: 5,
                          child: _buildThumbnailCard(true),
                        ),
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
                    hintText: 'Enter $label',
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
    final isTablet = Responsive.isTablet(context);
    return Dialog(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.r)),
      child: Container(
        width: isTablet ? 440.sp : 327.sp,
        padding: EdgeInsets.all(isTablet ? 20.sp : 16.sp),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Add New Field',
                style: AppTextStyles.headerText.copyWith(
                  fontSize: isTablet ? 18.sp : 18.sp,
                  fontWeight: FontWeight.w700,
                ),
              ),
              SizedBox(height: 16.sp),
              Text(
                'Field Name',
                style: AppTextStyles.labelText.copyWith(
                  fontSize: isTablet ? 13.sp : 12.sp,
                ),
              ),
              SizedBox(height: 6.sp),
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
              SizedBox(height: 16.sp),
              Text(
                'Value',
                style: AppTextStyles.labelText.copyWith(
                  fontSize: isTablet ? 13.sp : 12.sp,
                ),
              ),
              SizedBox(height: 6.sp),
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
              SizedBox(height: 24.sp),
              Row(
                children: [
                  Expanded(
                    child: SizedBox(
                      height: isTablet ? 48.sp : 44.sp,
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
                            fontSize: isTablet ? 15.sp : 14.sp,
                            color: AppColors.stepperTextColor,
                          ),
                        ),
                      ),
                    ),
                  ),
                  SizedBox(width: 12.sp),
                  Expanded(
                    child: SizedBox(
                      height: isTablet ? 48.sp : 44.sp,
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
                            fontSize: isTablet ? 15.sp : 14.sp,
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
            _buildShimmerCard(
              height: isTablet ? 300.sp : 200.sp,
            ),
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
