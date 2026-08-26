import 'package:cell_it/configs/app_images/app_images.dart';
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
          icon: Image.asset(AppImages.arrowleft, width: 24.sp, height: 24.sp),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          'Filters',
          style: AppTextStyles.labelText1.copyWith(
            color: AppColors.blackTextColor,
            fontWeight: FontWeight.w500,
          ),
        ),

        actions: [
          TextButton(
            onPressed: () {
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
            },
            child: Text(
              'Reset',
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
            _buildSectionTitle('PRICE RANGE'),
            SizedBox(height: 10.sp),
            Row(
              children: [
                Expanded(
                  child: Container(
                    height: 44.sp,
                    width: double.infinity,
                    alignment: Alignment.centerLeft,
                    padding: EdgeInsets.symmetric(horizontal: 14.sp),
                    decoration: BoxDecoration(
                      color: AppColors.colorF1F1F3,
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                    child: Row(
                      children: [
                        Text(
                          'Min - Rs',
                          style: AppTextStyles.bodyMedium18.copyWith(
                            fontSize: 14.sp,
                            color: AppColors.recentColor,
                          ),
                        ),
                        Expanded(
                          child: TextField(
                            controller: _minPriceController,
                            focusNode: _minFocusNode,
                            keyboardType: TextInputType.number,
                            style: AppTextStyles.bodyMedium18.copyWith(
                              fontSize: 14.sp,
                              color: AppColors.recentColor,
                            ),
                            decoration: InputDecoration(
                              hintText: '0',
                              hintStyle: AppTextStyles.bodyMedium18.copyWith(
                                fontSize: 14.sp,
                                color: AppColors.recentColor.withValues(
                                  alpha: 0.6,
                                ),
                              ),
                              border: InputBorder.none,
                              isDense: true,
                              contentPadding: EdgeInsets.zero,
                            ),
                            onChanged: _onMinPriceChanged,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                SizedBox(width: 8.sp),
                Expanded(
                  child: Container(
                    height: 44.sp,
                    width: double.infinity,
                    alignment: Alignment.centerLeft,
                    padding: EdgeInsets.symmetric(horizontal: 14.sp),
                    decoration: BoxDecoration(
                      color: AppColors.colorF1F1F3,
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                    child: Row(
                      children: [
                        Text(
                          _maxPriceController.text.isNotEmpty
                              ? 'Max - Rs'
                              : 'Max - ',
                          style: AppTextStyles.bodyMedium18.copyWith(
                            fontSize: 14.sp,
                            color: AppColors.recentColor,
                          ),
                        ),
                        Expanded(
                          child: TextField(
                            controller: _maxPriceController,
                            focusNode: _maxFocusNode,
                            keyboardType: TextInputType.number,
                            style: AppTextStyles.bodyMedium18.copyWith(
                              fontSize: 14.sp,
                              color: AppColors.recentColor,
                            ),
                            decoration: InputDecoration(
                              hintText: 'Any',
                              hintStyle: AppTextStyles.bodyMedium18.copyWith(
                                fontSize: 14.sp,
                                color: AppColors.recentColor.withValues(
                                  alpha: 0.6,
                                ),
                              ),
                              border: InputBorder.none,
                              isDense: true,
                              contentPadding: EdgeInsets.zero,
                            ),
                            onChanged: _onMaxPriceChanged,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 10.sp),
            SliderTheme(
              data: SliderTheme.of(context).copyWith(
                activeTrackColor: const Color(0xFF4C6FFF),
                inactiveTrackColor: const Color(0xFFECECEF),
                thumbColor: AppColors.whiteColor,
                overlayColor: const Color(0xFF4C6FFF).withValues(alpha: 0.15),
                trackHeight: 4.sp,
                rangeTrackShape: _CustomRangeSliderTrackShape(
                  thumbRadius: 12.r,
                ),
                rangeThumbShape: _CustomRangeSliderThumbShape(
                  enabledThumbRadius: 12.r,
                ),
                overlayShape: RoundSliderOverlayShape(overlayRadius: 20.r),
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
            ),
            SizedBox(height: 20.sp),
            _buildSectionTitle('LOCATION'),
            SizedBox(height: 10.sp),
            Row(
              children: [
                Image.asset(AppImages.locationIcon, width: 15.sp, height: 15.sp),
                SizedBox(width: 2.sp),
                Text(
                  'Peshawar, Pakistan',
                  style: AppTextStyles.title4.copyWith(fontSize: 12.sp),
                ),
                SizedBox(width: 2.sp),
                Icon(
                  Icons.keyboard_arrow_right,
                  color: AppColors.stepperTextColor,
                  size: 18.sp,
                ),
              ],
            ),
            SizedBox(height: 10.sp),
            _buildSegmentedControl(
              options: ['5 km', '25 km', '50 km', 'Anywhere'],
              selectedValue: _selectedDistance,
              onChanged: (val) => setState(() => _selectedDistance = val),
            ),
            SizedBox(height: 20.sp),
            _buildSectionTitle('CONDITION'),
            SizedBox(height: 10.sp),
            _buildSegmentedControl(
              options: ['Any', 'New', 'Used'],
              selectedValue: _selectedCondition,
              onChanged: (val) => setState(() => _selectedCondition = val),
            ),
            SizedBox(height: 20.sp),
            _buildSectionTitle('POSTED'),
            SizedBox(height: 10.sp),
            _buildSegmentedControl(
              options: ['Today', 'This week', 'This month', 'Any'],
              selectedValue: _selectedPosted,
              onChanged: (val) => setState(() => _selectedPosted = val),
            ),
            SizedBox(height: 20.sp),
            _buildSwitchTile(
              title: 'Featured listings',
              value: _featuredListings,
              onChanged: (val) => setState(() => _featuredListings = val),
            ),
            SizedBox(height: 16.sp),
            _buildSwitchTile(
              title: 'Trending listings',
              value: _trendingListings,
              onChanged: (val) => setState(() => _trendingListings = val),
            ),
            SizedBox(height: 100.sp), // space for bottom button
          ],
        ),
      ),
      bottomSheet: Container(
        padding: EdgeInsets.symmetric(horizontal: 16.sp, vertical: 16.sp),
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
              apiPosted = 'today';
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
              FocusScope.of(context).unfocus();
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
            minimumSize: Size(double.infinity, 47.sp),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8.r),
            ),
            elevation: 0,
          ),
          child: BlocBuilder<SearchBloc, SearchState>(
            builder: (context, state) {
              if (state is SearchLoading) {
                return SizedBox(
                  height: 24.sp,
                  width: 24.sp,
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
                  fontSize: 15.sp,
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
        color: AppColors.recentSearchTextColor,
        letterSpacing: 0.7,
      ),
    );
  }

  Widget _buildSegmentedControl({
    required List<String> options,
    required String selectedValue,
    required ValueChanged<String> onChanged,
  }) {
    return Container(
      height: 35.sp,
      alignment: Alignment.centerLeft,
      padding: EdgeInsets.symmetric(horizontal: 27.sp),
      decoration: BoxDecoration(
        color: AppColors.bgColor,
        borderRadius: BorderRadius.circular(10.r),
        // border: Border.all(color: AppColors.dividerColor),
      ),
      child: Row(
        children: options.map((option) {
          final isSelected = option == selectedValue;
          return Expanded(
            child: GestureDetector(
              onTap: () => onChanged(option),
              behavior: HitTestBehavior.opaque,
              child: Container(
                height: 30.sp,
                alignment: Alignment.center,
                // padding: EdgeInsets.symmetric(vertical: 10.sp),
                decoration: isSelected
                    ? BoxDecoration(
                        color: AppColors.whiteColor,
                        borderRadius: BorderRadius.circular(8.r),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.blackColor.withValues(alpha: 0.10),
                            blurRadius: 4,
                            offset: Offset(0, 1),
                            spreadRadius: 0,
                          ),
                        ],
                      )
                    : null,
                child: Center(
                  child: Text(
                    option,
                    style: AppTextStyles.bodyMedium17.copyWith(
                      color: isSelected
                          ? AppColors.recentColor
                          : AppColors.color55555C,

                      fontSize: 13.sp,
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
            color: AppColors.recentColor,
            fontWeight: FontWeight.w500,
            fontSize: 15.sp,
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

class _CustomRangeSliderTrackShape extends RangeSliderTrackShape {
  final double thumbRadius;

  const _CustomRangeSliderTrackShape({this.thumbRadius = 12.0});

  @override
  Rect getPreferredRect({
    required RenderBox parentBox,
    required SliderThemeData sliderTheme,
    Offset offset = Offset.zero,
    bool isEnabled = false,
    bool isDiscrete = false,
  }) {
    final double trackHeight = sliderTheme.trackHeight ?? 4.0;
    final double trackLeft = offset.dx + thumbRadius;
    final double trackTop =
        offset.dy + (parentBox.size.height - trackHeight) / 2;
    final double trackWidth = parentBox.size.width - (thumbRadius * 2);
    return Rect.fromLTWH(trackLeft, trackTop, trackWidth, trackHeight);
  }

  @override
  void paint(
    PaintingContext context,
    Offset offset, {
    required RenderBox parentBox,
    required SliderThemeData sliderTheme,
    required Animation<double> enableAnimation,
    required Offset startThumbCenter,
    required Offset endThumbCenter,
    bool isEnabled = false,
    bool isDiscrete = false,
    required TextDirection textDirection,
  }) {
    final Canvas canvas = context.canvas;
    final double trackHeight = sliderTheme.trackHeight ?? 4.0;
    final double trackTop =
        offset.dy + (parentBox.size.height - trackHeight) / 2;
    final Rect fullTrackRect = Rect.fromLTWH(
      offset.dx,
      trackTop,
      parentBox.size.width,
      trackHeight,
    );

    final Paint inactivePaint = Paint()
      ..color = sliderTheme.inactiveTrackColor ?? const Color(0xFFECECEF)
      ..style = PaintingStyle.fill;

    final Paint activePaint = Paint()
      ..color = sliderTheme.activeTrackColor ?? const Color(0xFF4C6FFF)
      ..style = PaintingStyle.fill;

    // Draw full width inactive track with rounded corners
    final RRect fullRRect = RRect.fromRectAndRadius(
      fullTrackRect,
      Radius.circular(trackHeight / 2),
    );
    canvas.drawRRect(fullRRect, inactivePaint);

    // Draw active track between thumbs with rounded corners
    final Rect activeTrackRect = Rect.fromLTRB(
      startThumbCenter.dx,
      trackTop,
      endThumbCenter.dx,
      trackTop + trackHeight,
    );
    final RRect activeRRect = RRect.fromRectAndRadius(
      activeTrackRect,
      Radius.circular(trackHeight / 2),
    );
    canvas.drawRRect(activeRRect, activePaint);
  }
}

class _CustomRangeSliderThumbShape extends RangeSliderThumbShape {
  final double enabledThumbRadius;

  const _CustomRangeSliderThumbShape({this.enabledThumbRadius = 12.0});

  @override
  Size getPreferredSize(bool isEnabled, bool isDiscrete) {
    return Size.fromRadius(enabledThumbRadius);
  }

  @override
  void paint(
    PaintingContext context,
    Offset center, {
    required Animation<double> activationAnimation,
    required Animation<double> enableAnimation,
    bool isDiscrete = false,
    bool isEnabled = false,
    bool? isOnTop,
    required SliderThemeData sliderTheme,
    TextDirection textDirection = TextDirection.ltr,
    Thumb thumb = Thumb.start,
    bool isPressed = false,
  }) {
    final Canvas canvas = context.canvas;

    // Draw shadow: X=0, Y=1, Blur=6 (sigma=3.0), Color=#000000 at 25% opacity
    final Paint shadowPaint = Paint()
      ..color = const Color(0xFF000000).withValues(alpha: 0.25)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3.0);
    canvas.drawCircle(
      center + const Offset(0, 1),
      enabledThumbRadius,
      shadowPaint,
    );

    // Draw white thumb circle (24x24)
    final Paint thumbPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;
    canvas.drawCircle(center, enabledThumbRadius, thumbPaint);
  }
}
