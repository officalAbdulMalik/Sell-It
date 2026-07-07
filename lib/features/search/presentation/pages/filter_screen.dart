import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/configs/styles/app_text_styles.dart';
import 'package:geolocator/geolocator.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:cell_it/features/search/presentation/bloc/search_bloc.dart';
import 'package:cell_it/features/search/presentation/bloc/search_state.dart';
import 'package:cell_it/features/search/presentation/bloc/search_event.dart';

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
  bool _trendingListings = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.whiteColor,
      appBar: AppBar(
        backgroundColor: AppColors.whiteColor,
        elevation: 0,
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back,
            color: AppColors.titleTextColor,
            size: 24.sp,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Filters',
          style: AppTextStyles.title2.copyWith(color: AppColors.titleTextColor),
        ),
        actions: [
          TextButton(
            onPressed: () {
              setState(() {
                _priceRange = const RangeValues(0, 3000);
                _selectedDistance = '';
                _selectedCondition = '';
                _selectedPosted = '';
                _featuredListings = false;
                _trendingListings = true;
              });
            },
            child: Text(
              'Reset',
              style: AppTextStyles.buttonText2.copyWith(
                color: AppColors.stepperTextColor,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          SizedBox(width: 8.w),
        ],
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 16.h),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSectionTitle('PRICE RANGE'),
            SizedBox(height: 12.h),
            Row(
              children: [
                Expanded(
                  child: Container(
                    padding: EdgeInsets.symmetric(
                      vertical: 12.h,
                      horizontal: 16.w,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF4F5F7),
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                    child: Text(
                      'Min - Rs ${_priceRange.start.toInt()}',
                      style: AppTextStyles.title4.copyWith(
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ),
                SizedBox(width: 12.w),
                Expanded(
                  child: Container(
                    padding: EdgeInsets.symmetric(
                      vertical: 12.h,
                      horizontal: 16.w,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF4F5F7),
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                    child: Text(
                      _priceRange.end >= 3000
                          ? 'Max - Any'
                          : 'Max - Rs ${_priceRange.end.toInt()}',
                      style: AppTextStyles.title4.copyWith(
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 16.h),
            SliderTheme(
              data: SliderTheme.of(context).copyWith(
                activeTrackColor: AppColors.stepperTextColor,
                inactiveTrackColor: const Color(0xFFE2E4E9),
                thumbColor: AppColors.whiteColor,
                overlayColor: AppColors.stepperTextColor.withValues(alpha: 0.2),
                trackHeight: 4.h,
                activeTickMarkColor: Colors.transparent,
                inactiveTickMarkColor: Colors.transparent,
              ),
              child: RangeSlider(
                values: _priceRange,
                min: 0,
                max: 3000,
                divisions: 30,
                onChanged: (RangeValues values) {
                  setState(() {
                    _priceRange = values;
                  });
                },
              ),
            ),
            SizedBox(height: 32.h),
            _buildSectionTitle('LOCATION'),
            SizedBox(height: 12.h),
            Row(
              children: [
                Icon(
                  Icons.location_on,
                  color: AppColors.stepperTextColor,
                  size: 16.sp,
                ),
                SizedBox(width: 8.w),
                Text(
                  'Peshawar, Pakistan',
                  style: AppTextStyles.title4.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(width: 4.w),
                Icon(
                  Icons.keyboard_arrow_right,
                  color: AppColors.stepperTextColor,
                  size: 18.sp,
                ),
              ],
            ),
            SizedBox(height: 16.h),
            _buildSegmentedControl(
              options: ['5 km', '25 km', '50 km', 'Anywhere'],
              selectedValue: _selectedDistance,
              onChanged: (val) => setState(() => _selectedDistance = val),
            ),
            SizedBox(height: 32.h),
            _buildSectionTitle('CONDITION'),
            SizedBox(height: 16.h),
            _buildSegmentedControl(
              options: ['Any', 'New', 'Used'],
              selectedValue: _selectedCondition,
              onChanged: (val) => setState(() => _selectedCondition = val),
            ),
            SizedBox(height: 32.h),
            _buildSectionTitle('POSTED'),
            SizedBox(height: 16.h),
            _buildSegmentedControl(
              options: ['Today', 'This week', 'This month', 'Any'],
              selectedValue: _selectedPosted,
              onChanged: (val) => setState(() => _selectedPosted = val),
            ),
            SizedBox(height: 32.h),
            _buildSwitchTile(
              title: 'Featured listings',
              value: _featuredListings,
              onChanged: (val) => setState(() => _featuredListings = val),
            ),
            SizedBox(height: 16.h),
            _buildSwitchTile(
              title: 'Trending listings',
              value: _trendingListings,
              onChanged: (val) => setState(() => _trendingListings = val),
            ),
            SizedBox(height: 100.h), // space for bottom button
          ],
        ),
      ),
      bottomSheet: Container(
        padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 16.h),
        color: AppColors.whiteColor,
        child: ElevatedButton(
          onPressed: () async {
            // Show a tiny loading indicator for location fetching if needed
            String apiCondition = '';
            if (_selectedCondition == 'New')
              apiCondition = 'new';
            else if (_selectedCondition == 'Used')
              apiCondition = 'used';

            String apiPosted = '';
            if (_selectedPosted == 'Today')
              apiPosted = 'day';
            else if (_selectedPosted == 'This week')
              apiPosted = 'week';
            else if (_selectedPosted == 'This month')
              apiPosted = 'month';

            int? apiRadius;
            if (_selectedDistance != 'Anywhere' &&
                _selectedDistance.isNotEmpty) {
              try {
                apiRadius = int.parse(
                  _selectedDistance.replaceAll(RegExp(r'[^0-9]'), ''),
                );
              } catch (_) {}
            }

            double? lat;
            double? lng;

            try {
              bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
              if (serviceEnabled && apiRadius != null) {
                LocationPermission permission =
                    await Geolocator.checkPermission();
                if (permission == LocationPermission.whileInUse ||
                    permission == LocationPermission.always) {
                  Position position = await Geolocator.getCurrentPosition(
                    desiredAccuracy: LocationAccuracy.low,
                  );
                  lat = position.latitude;
                  lng = position.longitude;
                }
              }
            } catch (e) {
              print('Error fetching location for filter: $e');
            }

            final filters = {
              if (_priceRange.start > 0) 'minPrice': _priceRange.start.toInt(),
              if (_priceRange.end < 3000) 'maxPrice': _priceRange.end.toInt(),
              if (apiCondition.isNotEmpty) 'condition': apiCondition,
              if (apiPosted.isNotEmpty) 'postedWithin': apiPosted,
              if (lat != null) 'lat': lat,
              if (lng != null) 'lng': lng,
              if (lat != null && lng != null && apiRadius != null)
                'radius': apiRadius,
            };
            if (context.mounted) {
              final searchBloc = context.read<SearchBloc>();
              searchBloc.add(SearchFilterApplied(filters));

              // Wait for search to complete before popping
              await searchBloc.stream.firstWhere(
                (state) => state is! SearchLoading,
              );

              if (context.mounted) {
                Navigator.pop(context);
              }
            }
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.stepperTextColor,
            minimumSize: Size(double.infinity, 54.h),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16.r),
            ),
            elevation: 0,
          ),
          child: BlocBuilder<SearchBloc, SearchState>(
            builder: (context, state) {
              if (state is SearchLoading) {
                return SizedBox(
                  height: 24.h,
                  width: 24.h,
                  child: const CircularProgressIndicator(
                    color: AppColors.whiteColor,
                    strokeWidth: 2,
                  ),
                );
              }
              return Text(
                'Apply Filters',
                style: AppTextStyles.buttonText.copyWith(
                  color: AppColors.whiteColor,
                  fontWeight: FontWeight.w600,
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: AppTextStyles.descriptions2.copyWith(
        color: AppColors.cardLightTextColor,
        letterSpacing: 0.5,
      ),
    );
  }

  Widget _buildSegmentedControl({
    required List<String> options,
    required String selectedValue,
    required ValueChanged<String> onChanged,
  }) {
    return Container(
      padding: EdgeInsets.all(4.w),
      decoration: BoxDecoration(
        color: const Color(0xFFF8F9FA),
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: const Color(0xFFF1F3F5)),
      ),
      child: Row(
        children: options.map((option) {
          final isSelected = option == selectedValue;
          return Expanded(
            child: GestureDetector(
              onTap: () => onChanged(option),
              behavior: HitTestBehavior.opaque,
              child: Container(
                padding: EdgeInsets.symmetric(vertical: 10.h),
                decoration: isSelected
                    ? BoxDecoration(
                        color: AppColors.whiteColor,
                        borderRadius: BorderRadius.circular(12.r),
                        boxShadow: const [
                          BoxShadow(
                            color: Color(0x0C000000),
                            blurRadius: 4,
                            offset: Offset(0, 2),
                          ),
                        ],
                      )
                    : null,
                child: Center(
                  child: Text(
                    option,
                    style: AppTextStyles.title4.copyWith(
                      color: isSelected
                          ? AppColors.titleTextColor
                          : AppColors.cardLightTextColor,
                      fontWeight: isSelected
                          ? FontWeight.w600
                          : FontWeight.w400,
                      fontSize: 12.sp,
                    ),
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildSwitchTile({
    required String title,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: AppTextStyles.title4.copyWith(
            color: AppColors.titleTextColor,
            fontWeight: FontWeight.w500,
          ),
        ),
        CupertinoSwitch(
          value: value,
          onChanged: onChanged,
          activeTrackColor: AppColors.stepperTextColor,
        ),
      ],
    );
  }
}
