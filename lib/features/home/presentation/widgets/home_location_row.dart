import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/configs/styles/app_text_styles.dart';
import 'package:cell_it/features/home/presentation/widgets/locations_bottom_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import 'package:cell_it/core/services/location_service.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:cell_it/features/home/presentation/bloc/home_feed_bloc.dart';
import 'package:cell_it/features/home/presentation/bloc/home_feed_state.dart';
import 'package:cell_it/core/utils/app_bottom_sheet.dart';
import 'package:cell_it/core/utils/responsive.dart';
import 'package:cell_it/core/localization/app_locale.dart';

class HomeLocationRow extends StatefulWidget {
  const HomeLocationRow({super.key});

  @override
  State<HomeLocationRow> createState() => _HomeLocationRowState();
}

class _HomeLocationRowState extends State<HomeLocationRow> {
  String _location = LocationService.defaultLocation;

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
    final isTablet = Responsive.isTablet(context);

    return GestureDetector(
      onTap: () async {
        final isTablet = Responsive.isTablet(context);
        final selectedCity = isTablet
            ? await showDialog<String>(
                context: context,
                barrierDismissible: true,
                builder: (context) => const LocationsBottomSheet(),
              )
            : await AppBottomSheet.show<String>(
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
          try {
            if (context.mounted) {
              context.read<HomeFeedBloc>().add(const HomeFeedFetchRequested());
            }
          } catch (_) {}
        }
      },
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.location_on_outlined,
            size: isTablet ? 16.sp : 15.sp,
            color: AppColors.primaryColor,
          ),
          SizedBox(width: 4.sp),
          Flexible(
            child: Text(
              LocationService.displayName(context.l10n, _location),
              style: AppTextStyles.buttonText.copyWith(
                fontSize: isTablet ? 13.sp : 12.sp,
                fontWeight: FontWeight.w600,
                color: AppColors.blackTextColor,
              ),
              overflow: TextOverflow.ellipsis,
              maxLines: 1,
            ),
          ),
          SizedBox(width: 2.sp),
          Icon(
            Icons.keyboard_arrow_down_rounded,
            size: isTablet ? 18.sp : 16.sp,
            color: AppColors.primaryColor,
          ),
        ],
      ),
    );
  }
}
