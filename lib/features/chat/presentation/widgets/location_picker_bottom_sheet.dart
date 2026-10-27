import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/configs/styles/app_text_styles.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';
import 'package:cell_it/core/localization/app_locale.dart';

class LocationPickerBottomSheet extends StatefulWidget {
  final void Function(double lat, double lng) onSendLocation;

  const LocationPickerBottomSheet({super.key, required this.onSendLocation});

  @override
  State<LocationPickerBottomSheet> createState() =>
      _LocationPickerBottomSheetState();
}

class _LocationPickerBottomSheetState extends State<LocationPickerBottomSheet> {
  LatLng? _currentLocation;
  LatLng? _selectedLocation;
  final MapController _mapController = MapController();
  bool _isLoading = true;
  bool _permissionDenied = false;

  @override
  void initState() {
    super.initState();
    _fetchCurrentLocation();
  }

  Future<void> _fetchCurrentLocation() async {
    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        if (mounted) {
          setState(() {
            _isLoading = false;
            _permissionDenied = true;
          });
        }
        return;
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          if (mounted) {
            setState(() {
              _isLoading = false;
              _permissionDenied = true;
            });
          }
          return;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        if (mounted) {
          setState(() {
            _isLoading = false;
            _permissionDenied = true;
          });
        }
        return;
      }

      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );
      final latLng = LatLng(position.latitude, position.longitude);
      if (mounted) {
        setState(() {
          _currentLocation = latLng;
          _selectedLocation = latLng;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _permissionDenied = true;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.7,
      decoration: BoxDecoration(
        color: AppColors.whiteColor,
        borderRadius: BorderRadius.vertical(top: Radius.circular(32.r)),
      ),
      child: Column(
        children: [
          SizedBox(height: 12.sp),
          // Grabber
          Container(
            width: 40.sp,
            height: 4.sp,
            decoration: BoxDecoration(
              color: AppColors.ScrollColor,
              borderRadius: BorderRadius.circular(4.r),
            ),
          ),
          SizedBox(height: 16.sp),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 20.sp),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  context.l10n.selectLocation,
                  style: AppTextStyles.headerText.copyWith(fontSize: 18.sp),
                ),
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
          ),
          Expanded(
            child: _isLoading
                ? Center(
                    child: CircularProgressIndicator(
                      color: AppColors.stepperTextColor,
                    ),
                  )
                : _permissionDenied
                ? Center(
                    child: Text(
                      context.l10n.locationPermissionDeniedOrDisabled,
                      style: AppTextStyles.bodyMedium17,
                    ),
                  )
                : Stack(
                    children: [
                      FlutterMap(
                        mapController: _mapController,
                        options: MapOptions(
                          initialCenter: _currentLocation ?? const LatLng(0, 0),
                          initialZoom: 15.0,
                          onPositionChanged: (position, hasGesture) {
                            if (hasGesture && position.center != null) {
                              setState(() {
                                _selectedLocation = position.center;
                              });
                            }
                          },
                        ),
                        children: [
                          TileLayer(
                            urlTemplate:
                                'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                            userAgentPackageName: 'com.cell_it.app',
                          ),
                        ],
                      ),
                      // Center Pin
                      Center(
                        child: Padding(
                          padding: const EdgeInsets.only(bottom: 40.0),
                          child: Icon(
                            Icons.location_on,
                            size: 40,
                            color: AppColors.redColor,
                          ),
                        ),
                      ),
                      Positioned(
                        bottom: 16,
                        right: 16,
                        child: FloatingActionButton(
                          backgroundColor: AppColors.whiteColor,
                          child: Icon(
                            Icons.my_location,
                            color: AppColors.stepperTextColor,
                          ),
                          onPressed: () {
                            if (_currentLocation != null) {
                              _mapController.move(_currentLocation!, 15.0);
                              setState(() {
                                _selectedLocation = _currentLocation;
                              });
                            }
                          },
                        ),
                      ),
                    ],
                  ),
          ),
          if (!_isLoading && !_permissionDenied)
            Padding(
              padding: EdgeInsets.all(16.sp),
              child: SizedBox(
                width: double.infinity,
                height: 48.sp,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.stepperTextColor,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                  ),
                  onPressed: () {
                    if (_selectedLocation != null) {
                      widget.onSendLocation(
                        _selectedLocation!.latitude,
                        _selectedLocation!.longitude,
                      );
                      Navigator.pop(context);
                    }
                  },
                  child: Text(
                    context.l10n.shareLocation,
                    style: AppTextStyles.title3.copyWith(
                      color: AppColors.whiteColor,
                      fontSize: 16.sp,
                    ),
                  ),
                ),
              ),
            ),
          SizedBox(height: MediaQuery.of(context).padding.bottom),
        ],
      ),
    );
  }
}
