import 'package:cell_it/configs/app_images/app_images.dart';
import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/configs/styles/app_text_styles.dart';
import 'package:cell_it/features/home/presentation/widgets/locations_bottom_sheet.dart';
import 'package:cell_it/core/utils/responsive.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:cell_it/core/services/location_service.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:cell_it/features/home/presentation/bloc/home_feed_bloc.dart';
import 'package:cell_it/features/home/presentation/bloc/home_feed_state.dart';
import 'package:cell_it/core/utils/app_bottom_sheet.dart';

class HomeLocationRow extends StatefulWidget {
  const HomeLocationRow({super.key});

  @override
  State<HomeLocationRow> createState() => _HomeLocationRowState();
}

class _HomeLocationRowState extends State<HomeLocationRow> {
  String _location = 'Fetching location...';

  @override
  void initState() {
    super.initState();
    _fetchLocation();
  }

  Future<void> _fetchLocation() async {
    final loc = await LocationService.getCurrentLocation();
    if (mounted) {
      setState(() {
        _location = loc;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () async {
        final selectedCity = await AppBottomSheet.show<String>(
          context: context,
          isScrollControlled: true,
          backgroundColor: Colors.transparent,
          useRootNavigator: true,
          builder: (context) => const LocationsBottomSheet(),
        );

        if (selectedCity != null && selectedCity.isNotEmpty) {
          await LocationService.setLocation(selectedCity);
          await _fetchLocation();
          if (!mounted) return;
          context.read<HomeFeedBloc>().add(const HomeFeedFetchRequested());
        }
      },
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Image.asset(
            AppImages.locationIcon,
            width: 15.w,
            height: 15.h,
            color: Responsive.isTablet(context) ? AppColors.primaryColor : null,
          ),
          SizedBox(width: 4.w),
          Text(
            _location,
            style: AppTextStyles.buttonText.copyWith(
              fontSize: 12.sp,
              fontWeight: FontWeight.w700,
              color: AppColors.blackTextColor,
            ),
          ),
          SizedBox(width: 4.w),
          Image.asset(
            AppImages.downarrow,
            width: 15.w,
            height: 15.h,
            color: Responsive.isTablet(context) ? AppColors.primaryColor : null,
          ),
        ],
      ),
    );
  }
}
