import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:geolocator/geolocator.dart';
import 'package:cell_it/configs/app_images/app_images.dart';
import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/configs/styles/app_text_styles.dart';
import 'package:cell_it/features/search/presentation/bloc/search_bloc.dart';
import 'package:cell_it/features/search/presentation/bloc/search_event.dart';
import 'package:cell_it/features/search/presentation/bloc/search_state.dart';
import 'package:cell_it/features/search/presentation/widgets/filter/filter_barrel.dart';
import 'package:cell_it/core/localization/app_locale.dart';

class FilterScreen extends StatefulWidget {
  const FilterScreen({super.key});

  @override
  State<FilterScreen> createState() => _FilterScreenState();
}

class _FilterScreenState extends State<FilterScreen> {
  RangeValues _priceRange = const RangeValues(0, 3000);
  String _selectedDistance = '';
  String _selectedCondition = '';
  String _selectedPosted = '';
  bool _featuredListings = false;
  bool _trendingListings = false;

  late final TextEditingController _minPriceController;
  late final TextEditingController _maxPriceController;
  final FocusNode _minFocusNode = FocusNode();
  final FocusNode _maxFocusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    _minPriceController = TextEditingController(
      text: _priceRange.start > 0 ? _priceRange.start.toInt().toString() : '',
    );
    _maxPriceController = TextEditingController(
      text: _priceRange.end >= 3000 ? '' : _priceRange.end.toInt().toString(),
    );
  }

  @override
  void dispose() {
    _minPriceController.dispose();
    _maxPriceController.dispose();
    _minFocusNode.dispose();
    _maxFocusNode.dispose();
    super.dispose();
  }

  void _onMinPriceChanged(String val) {
    setState(() {
      final minVal = double.tryParse(val) ?? 0.0;
      final maxVal = _priceRange.end;
      _priceRange = RangeValues(
        minVal.clamp(0.0, 3000.0),
        maxVal < minVal ? minVal.clamp(0.0, 3000.0) : maxVal,
      );
      if (maxVal < minVal && !_maxFocusNode.hasFocus) {
        _maxPriceController.text = _priceRange.end >= 3000
            ? ''
            : _priceRange.end.toInt().toString();
      }
    });
  }

  void _onMaxPriceChanged(String val) {
    setState(() {
      final maxVal = val.isEmpty || (double.tryParse(val) ?? 3000.0) >= 3000.0
          ? 3000.0
          : (double.tryParse(val) ?? 3000.0);
      final minVal = _priceRange.start;
      _priceRange = RangeValues(
        minVal > maxVal ? maxVal.clamp(0.0, 3000.0) : minVal,
        maxVal.clamp(0.0, 3000.0),
      );
      if (minVal > maxVal && !_minFocusNode.hasFocus) {
        _minPriceController.text = _priceRange.start > 0
            ? _priceRange.start.toInt().toString()
            : '';
      }
    });
  }

  void _onReset() {
    setState(() {
      _priceRange = const RangeValues(0, 3000);
      _minPriceController.text = '';
      _maxPriceController.text = '';
      _selectedDistance = '';
      _selectedCondition = '';
      _selectedPosted = '';
      _featuredListings = false;
      _trendingListings = true;
    });
  }

  Future<void> _onApplyFilters() async {
    String apiCondition = '';
    if (_selectedCondition == 'New') {
      apiCondition = 'new';
    } else if (_selectedCondition == 'Used') {
      apiCondition = 'used';
    }

    String apiPosted = '';
    if (_selectedPosted == 'Today') {
      apiPosted = 'today';
    } else if (_selectedPosted == 'This week') {
      apiPosted = 'week';
    } else if (_selectedPosted == 'This month') {
      apiPosted = 'month';
    }

    int? apiRadius;
    if (_selectedDistance != 'Anywhere' && _selectedDistance.isNotEmpty) {
      try {
        apiRadius = int.parse(
          _selectedDistance.replaceAll(RegExp(r'[^0-9]'), ''),
        );
      } catch (_) {}
    }

    double? lat;
    double? lng;

    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (serviceEnabled && apiRadius != null) {
        final permission = await Geolocator.checkPermission();
        if (permission == LocationPermission.whileInUse ||
            permission == LocationPermission.always) {
          final position = await Geolocator.getCurrentPosition(
            locationSettings: const LocationSettings(
              accuracy: LocationAccuracy.low,
            ),
          );
          lat = position.latitude;
          lng = position.longitude;
        }
      }
    } catch (e) {
      debugPrint('Error fetching location for filter: $e');
    }

    final filters = {
      if (_priceRange.start > 0) 'minPrice': _priceRange.start.toInt(),
      if (_priceRange.end < 3000) 'maxPrice': _priceRange.end.toInt(),
      if (apiCondition.isNotEmpty) 'condition': apiCondition,
      if (apiPosted.isNotEmpty) 'postedWithin': apiPosted,
      if (lat != null) 'lat': lat,
      if (lng != null) 'lng': lng,
      if (lat != null && lng != null && apiRadius != null) 'radius': apiRadius,
    };

    if (mounted) {
      FocusScope.of(context).unfocus();
      final searchBloc = context.read<SearchBloc>();
      searchBloc.add(SearchFilterApplied(filters));

      // Wait for search to complete before popping
      await searchBloc.stream.firstWhere((state) => state is! SearchLoading);

      if (mounted) {
        Navigator.pop(context);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.whiteColor,
      appBar: AppBar(
        titleSpacing: 0,
        centerTitle: false,
        backgroundColor: AppColors.whiteColor,
        elevation: 0,
        leading: IconButton(
          icon: Image.asset(
            AppImages.arrowleft,
            matchTextDirection: true,
            width: 24.sp,
            height: 24.sp,
          ),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          context.l10n.filters,
          style: AppTextStyles.labelText1.copyWith(
            color: AppColors.blackTextColor,
            fontWeight: FontWeight.w500,
          ),
        ),
        actions: [
          TextButton(
            onPressed: _onReset,
            child: Text(
              context.l10n.reset,
              style: AppTextStyles.bodyMedium17.copyWith(
                color: AppColors.stepperTextColor,
              ),
            ),
          ),
          SizedBox(width: 8.sp),
        ],
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.symmetric(horizontal: 16.sp, vertical: 10.sp),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            FilterPriceRangeSection(
              priceRange: _priceRange,
              minPriceController: _minPriceController,
              maxPriceController: _maxPriceController,
              minFocusNode: _minFocusNode,
              maxFocusNode: _maxFocusNode,
              onMinPriceChanged: _onMinPriceChanged,
              onMaxPriceChanged: _onMaxPriceChanged,
              onRangeChanged: (values) {
                setState(() {
                  _priceRange = values;
                  if (!_minFocusNode.hasFocus) {
                    _minPriceController.text = values.start > 0
                        ? values.start.toInt().toString()
                        : '';
                  }
                  if (!_maxFocusNode.hasFocus) {
                    _maxPriceController.text = values.end >= 3000
                        ? ''
                        : values.end.toInt().toString();
                  }
                });
              },
            ),
            SizedBox(height: 20.sp),
            FilterLocationSection(
              selectedDistance: _selectedDistance,
              onDistanceChanged: (val) =>
                  setState(() => _selectedDistance = val),
            ),
            SizedBox(height: 20.sp),
            FilterSectionTitle(context.l10n.conditionSection),
            SizedBox(height: 10.sp),
            FilterSegmentedControl(
              options: const ['Any', 'New', 'Used'],
              selectedValue: _selectedCondition,
              onChanged: (val) => setState(() => _selectedCondition = val),
            ),
            SizedBox(height: 20.sp),
            FilterSectionTitle(context.l10n.postedSection),
            SizedBox(height: 10.sp),
            FilterSegmentedControl(
              options: const ['Today', 'This week', 'This month', 'Any'],
              selectedValue: _selectedPosted,
              onChanged: (val) => setState(() => _selectedPosted = val),
            ),
            SizedBox(height: 20.sp),
            FilterSwitchTile(
              title: context.l10n.featuredListings,
              value: _featuredListings,
              onChanged: (val) => setState(() => _featuredListings = val),
            ),
            SizedBox(height: 16.sp),
            FilterSwitchTile(
              title: context.l10n.trendingListings,
              value: _trendingListings,
              onChanged: (val) => setState(() => _trendingListings = val),
            ),
            SizedBox(height: 100.sp),
          ],
        ),
      ),
      bottomSheet: FilterApplyButton(onApply: _onApplyFilters),
    );
  }
}
