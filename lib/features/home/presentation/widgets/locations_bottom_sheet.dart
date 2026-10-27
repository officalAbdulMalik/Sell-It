import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:cell_it/core/constants/api_url.dart';
import 'package:cell_it/core/constants/local/token_manager.dart';
import 'package:cell_it/configs/app_images/app_images.dart';
import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/configs/styles/app_text_styles.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:cell_it/features/home/presentation/widgets/custom_search_text_field.dart';
import 'package:cell_it/core/services/location_service.dart';
import 'package:cell_it/core/utils/responsive.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:cell_it/core/localization/app_locale.dart';

class LocationsBottomSheet extends StatefulWidget {
  const LocationsBottomSheet({super.key});

  @override
  State<LocationsBottomSheet> createState() => _LocationsBottomSheetState();
}

class _LocationsBottomSheetState extends State<LocationsBottomSheet> {
  final TextEditingController _searchController = TextEditingController();
  Timer? _debounce;
  bool _isLoading = false;
  List<dynamic> _searchResults = [];
  bool _isSearching = false;
  String _currentLocation = 'Detecting location...';

  /// Cities the user actually picked (popular grid, search), newest first.
  List<Map<String, String>> _recent = [];
  static const _recentKey = 'recent_locations';
  static const _maxRecent = 5;

  @override
  void initState() {
    super.initState();
    _fetchCurrentLocation();
    _loadRecent();
  }

  Future<void> _loadRecent() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_recentKey);
      if (raw == null || !mounted) return;
      setState(() {
        _recent = (jsonDecode(raw) as List)
            .whereType<Map>()
            .map(
              (e) => {
                'city': e['city']?.toString() ?? '',
                'subtitle': e['subtitle']?.toString() ?? '',
              },
            )
            .where((e) => e['city']!.isNotEmpty)
            .toList();
      });
    } catch (_) {
      // Corrupt entry: just show no recents.
    }
  }

  /// Records [city] as the most recent pick (de-duplicated, capped at
  /// [_maxRecent]) and closes the sheet with it.
  Future<void> _selectCity(String city, [String subtitle = '']) async {
    final name = city.trim();
    if (name.isEmpty) return;
    final updated = [
      {'city': name, 'subtitle': subtitle.trim()},
      ..._recent.where((e) => e['city']!.toLowerCase() != name.toLowerCase()),
    ].take(_maxRecent).toList();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_recentKey, jsonEncode(updated));
    } catch (_) {}
    if (mounted) Navigator.pop(context, name);
  }

  /// Current location, recents (only when there are any) and popular cities.
  Widget _buildDefaultList({required double bottomPadding}) {
    return ListView(
      padding: EdgeInsets.zero,
      children: [
        _buildCurrentLocationTile(),
        SizedBox(height: 13.sp),
        if (_recent.isNotEmpty) ...[
          _buildSectionHeader(context.l10n.recent),
          for (final r in _recent)
            _buildRecentLocationTile(r['city']!, r['subtitle']!),
          SizedBox(height: 13.sp),
        ],
        _buildSectionHeader(context.l10n.popularCities),
        _buildPopularCitiesGrid(),
        SizedBox(height: bottomPadding),
      ],
    );
  }

  Future<void> _fetchCurrentLocation({bool promptPermission = false}) async {
    final loc = await LocationService.getDeviceLocation(
      promptPermission: promptPermission,
    );
    if (mounted) {
      setState(() {
        _currentLocation = loc;
      });
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    _debounce?.cancel();
    super.dispose();
  }

  void _onSearchChanged(String query) {
    if (_debounce?.isActive ?? false) _debounce!.cancel();
    final trimmedQuery = query.trim();

    if (trimmedQuery.isEmpty) {
      setState(() {
        _isSearching = false;
        _searchResults = [];
      });
      return;
    }

    setState(() {
      _isSearching = true;
      _isLoading = true;
    });

    _debounce = Timer(const Duration(milliseconds: 500), () {
      _searchPlaces(trimmedQuery);
    });
  }

  Future<void> _searchPlaces(String query) async {
    try {
      final token = TokenManager.instance.getToken();
      final url = ApiUrl.searchPlaces(query);
      final headers = <String, String>{
        'Content-Type': 'application/json',
        if (token != null && token.isNotEmpty) 'Authorization': 'Bearer $token',
      };

      final response = await http.get(Uri.parse(url), headers: headers);
      if (response.statusCode == 200) {
        final jsonMap = jsonDecode(response.body);
        if (jsonMap['success'] == true && jsonMap['data'] != null) {
          if (mounted) {
            setState(() {
              _searchResults = jsonMap['data'];
            });
          }
        }
      }
    } catch (e) {
      // Ignore network errors for search
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isTablet = Responsive.isTablet(context);

    if (isTablet) {
      final screenSize = MediaQuery.of(context).size;
      final double dialogWidth = (screenSize.width * 0.78).clamp(480.0, 750.0);
      final double dialogHeight = (screenSize.height * 0.87).clamp(
        580.0,
        850.0,
      );

      return GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => Navigator.pop(context),
        child: Material(
          color: Colors.transparent,
          child: Center(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
              child: Container(
                width: dialogWidth,
                height: dialogHeight,
                margin: EdgeInsets.symmetric(
                  horizontal: 16.sp,
                  vertical: 16.sp,
                ),
                decoration: BoxDecoration(
                  color: AppColors.whiteColor,
                  borderRadius: BorderRadius.circular(28.r),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.12),
                      blurRadius: 32,
                      offset: const Offset(0, 12),
                    ),
                  ],
                ),
                clipBehavior: Clip.antiAlias,
                child: Column(
                  children: [
                    _buildHeader(context),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 20.sp),
                      child: CustomSearchTextField(
                        imagePath: AppImages.searchIcon,
                        searchController: _searchController,
                        hintText: context.l10n.searchCity,
                        fillColor: AppColors.bgColor,
                        onChanged: _onSearchChanged,
                        onSubmitted: (value) => _selectCity(value),
                      ),
                    ),
                    SizedBox(height: 16.sp),
                    Expanded(
                      child: _isSearching
                          ? _buildSearchResults()
                          : _buildDefaultList(bottomPadding: 30.sp),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    }

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => Navigator.pop(context),
      child: Padding(
        padding: EdgeInsets.only(top: 100.sp),
        child: GestureDetector(
          onTap: () {},
          child: Container(
            height: MediaQuery.of(context).size.height * 0.9,
            decoration: BoxDecoration(
              color: AppColors.whiteColor,
              borderRadius: BorderRadius.vertical(top: Radius.circular(32.r)),
            ),
            child: Column(
              children: [
                _buildHeader(context),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 20.sp),
                  child: CustomSearchTextField(
                    imagePath: AppImages.searchIcon,
                    searchController: _searchController,
                    hintText: context.l10n.searchCity,
                    fillColor: AppColors.bgColor,
                    onChanged: _onSearchChanged,
                    onSubmitted: (value) => _selectCity(value),
                  ),
                ),
                SizedBox(height: 16.sp),
                Expanded(
                  child: _isSearching
                      ? _buildSearchResults()
                      : _buildDefaultList(bottomPadding: 100.sp),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    final isTablet = Responsive.isTablet(context);

    return Container(
      padding: EdgeInsets.fromLTRB(20.sp, 16.sp, 20.sp, 16.sp),
      child: Column(
        children: [
          if (!isTablet) ...[
            Container(
              width: 40.sp,
              height: 4.sp,
              margin: EdgeInsets.only(bottom: 16.sp),
              decoration: BoxDecoration(
                color: const Color(0xFFE2E8F0),
                borderRadius: BorderRadius.circular(2.r),
              ),
            ),
          ],
          Row(
            children: [
              GestureDetector(
                onTap: () => Navigator.pop(context),
                child: isTablet
                    ? Icon(
                        Icons.close,
                        size: 24.sp,
                        color: AppColors.blackColor,
                      )
                    : Image.asset(
                        AppImages.arrowleft,
                        matchTextDirection: true,
                        height: 24.sp,
                        width: 24.sp,
                      ),
              ),
              SizedBox(width: 16.sp),
              Text(
                context.l10n.locations,
                style: AppTextStyles.labelText1.copyWith(
                  fontSize: isTablet ? 17.sp : null,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const Spacer(),
              GestureDetector(
                onTap: () {
                  Navigator.pop(context, 'All Locations');
                },
                child: Text(
                  context.l10n.resetAll,
                  style: AppTextStyles.labelText1.copyWith(
                    color: AppColors.primaryColor,
                    fontSize: isTablet ? 14.sp : 14.sp,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCurrentLocationTile() {
    return InkWell(
      onTap: () async {
        if (_currentLocation == 'Detecting location...') return;
        if (_currentLocation.contains('Disabled') ||
            _currentLocation.contains('Denied') ||
            _currentLocation == 'Select Location') {
          _fetchCurrentLocation(promptPermission: true);
          return;
        }
        final city = _currentLocation.split(',').first.trim();
        Navigator.pop(context, city);
      },
      child: Container(
        decoration: BoxDecoration(
          border: Border.symmetric(
            horizontal: BorderSide(
              color: AppColors.locationBorderColor,
              width: 1.sp,
            ),
          ),
        ),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 20.sp, vertical: 16.sp),
          child: Row(
            children: [
              Container(
                width: 48.sp,
                height: 48.sp,
                decoration: const BoxDecoration(
                  color: Color(0xFFE8F0FF),
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: Image.asset(
                  AppImages.currentlocation,
                  width: 20.sp,
                  height: 20.sp,
                ),
              ),
              SizedBox(width: 16.sp),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      context.l10n.useMyCurrentLocation,
                      style: AppTextStyles.buttonText3.copyWith(
                        color: AppColors.blackTextColor,
                      ),
                    ),
                    SizedBox(height: 4.sp),
                    Text(
                      context.l10n.detectedLocation(
                        LocationService.displayName(
                          context.l10n,
                          _currentLocation,
                        ),
                      ),
                      style: AppTextStyles.bodyMedium20.copyWith(
                        fontSize: 11.sp,
                        color: AppColors.cardLightTextColor,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.chevron_right_rounded,
                color: AppColors.stepperTextColor,
                size: 24.sp,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 20.sp),
      child: Text(
        title,
        style: TextStyle(
          fontFamily: 'PlusJakartaSans',
          fontSize: 11.sp,
          fontWeight: FontWeight.w700,
          color: AppColors.cardLightTextColor,
        ),
      ),
    );
  }

  Widget _buildRecentLocationTile(String city, String country) {
    return InkWell(
      onTap: () => _selectCity(city, country),
      child: Container(
        decoration: BoxDecoration(
          border: Border.symmetric(
            horizontal: BorderSide(
              color: AppColors.locationBorderColor,
              width: 1.sp,
            ),
          ),
        ),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 20.sp, vertical: 12.sp),
          child: Row(
            children: [
              Container(
                width: 48.sp,
                height: 48.sp,
                decoration: const BoxDecoration(
                  color: Color(0xFFF5F6F8),
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: Icon(
                  Icons.access_time_rounded,
                  color: AppColors.cardLightTextColor,
                  size: 22.sp,
                ),
              ),
              SizedBox(width: 12.sp),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      city,
                      style: AppTextStyles.buttonText2.copyWith(
                        color: AppColors.blackTextColor,
                      ),
                    ),
                    SizedBox(height: 5.sp),
                    Text(
                      country,
                      style: AppTextStyles.bodyMedium20.copyWith(
                        fontSize: 11.sp,
                        color: AppColors.cardLightTextColor,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.chevron_right_rounded,
                color: AppColors.stepperTextColor,
                size: 24.sp,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPopularCitiesGrid() {
    final List<Map<String, String>> popularCities = [
      {'city': 'Karachi', 'country': 'Pakistan'},
      {'city': 'Lahore', 'country': 'Pakistan'},
      {'city': 'Islamabad', 'country': 'Pakistan'},
      {'city': 'Rawalpindi', 'country': 'Pakistan'},
      {'city': 'Peshawar', 'country': 'Pakistan'},
      {'city': 'Multan', 'country': 'Pakistan'},
    ];

    final isTablet = Responsive.isTablet(context);

    return Padding(
      padding: EdgeInsets.fromLTRB(20.sp, 16.sp, 20.sp, 0),
      child: GridView.builder(
        itemCount: popularCities.length,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        padding: EdgeInsets.zero,
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 3,
          mainAxisSpacing: 12.sp,
          crossAxisSpacing: 12.sp,
          childAspectRatio: isTablet ? 1.35 : 0.95,
        ),
        itemBuilder: (context, index) {
          final city = popularCities[index]['city']!;
          final country = popularCities[index]['country']!;
          return InkWell(
            onTap: () => _selectCity(city, country),
            child: Container(
              decoration: BoxDecoration(
                color: AppColors.whiteColor,
                borderRadius: BorderRadius.circular(14.r),
                border: Border.all(color: AppColors.locationBorderColor),
              ),
              padding: EdgeInsets.all(11.sp),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 28.sp,
                    height: 28.sp,
                    decoration: const BoxDecoration(
                      color: Color(0xFFF5F6F8),
                      shape: BoxShape.circle,
                    ),
                    alignment: Alignment.center,
                    child: Image.asset(
                      AppImages.greylocation,
                      width: 13.sp,
                      height: 13.sp,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    city,
                    style: AppTextStyles.buttonText3.copyWith(
                      fontSize: 13.sp,
                      color: AppColors.blackTextColor,
                    ),
                  ),
                  SizedBox(height: 2.sp),
                  Text(
                    country,
                    style: AppTextStyles.bodyMedium20.copyWith(
                      color: AppColors.cardLightTextColor,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildSearchResults() {
    if (_isLoading) {
      return Center(
        child: CircularProgressIndicator(color: AppColors.stepperTextColor),
      );
    }

    if (_searchResults.isEmpty) {
      return Center(
        child: Text(
          context.l10n.noPlacesFound,
          style: AppTextStyles.bodyMedium20.copyWith(
            color: AppColors.cardLightTextColor,
          ),
        ),
      );
    }

    return ListView.builder(
      padding: EdgeInsets.zero,
      itemCount: _searchResults.length,
      itemBuilder: (context, index) {
        final place = _searchResults[index];
        final city = place['city'] ?? '';
        final adminName = place['admin_name'] ?? '';

        return InkWell(
          onTap: () => _selectCity(city, adminName),
          child: Container(
            decoration: BoxDecoration(
              border: Border(
                bottom: BorderSide(
                  color: AppColors.locationBorderColor,
                  width: 1.sp,
                ),
              ),
            ),
            padding: EdgeInsets.symmetric(horizontal: 20.sp, vertical: 16.sp),
            child: Row(
              children: [
                Container(
                  width: 48.sp,
                  height: 48.sp,
                  decoration: const BoxDecoration(
                    color: Color(0xFFF5F6F8),
                    shape: BoxShape.circle,
                  ),
                  alignment: Alignment.center,
                  child: Image.asset(
                    AppImages.greylocation,
                    width: 20.sp,
                    height: 20.sp,
                  ),
                ),
                SizedBox(width: 16.sp),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        city,
                        style: AppTextStyles.buttonText3.copyWith(
                          color: AppColors.blackTextColor,
                        ),
                      ),
                      SizedBox(height: 4.sp),
                      Text(
                        adminName,
                        style: AppTextStyles.bodyMedium20.copyWith(
                          fontSize: 11.sp,
                          color: AppColors.cardLightTextColor,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  Icons.chevron_right_rounded,
                  color: AppColors.stepperTextColor,
                  size: 24.sp,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
