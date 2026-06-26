import 'package:cell_it/configs/app_images/app_images.dart';
import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/configs/styles/app_text_styles.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class LocationsBottomSheet extends StatelessWidget {
  const LocationsBottomSheet({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.9,
      decoration: BoxDecoration(
        color: AppColors.whiteColor,
        borderRadius: BorderRadius.vertical(top: Radius.circular(32.r)),
      ),
      child: Column(
        children: [
          _buildHeader(context),
          Expanded(
            child: ListView(
              padding: EdgeInsets.zero,
              children: [
                _buildCurrentLocationTile(),
                SizedBox(height: 13.h),
                _buildSectionHeader('RECENT'),
                _buildRecentLocationTile('Brooklyn, New York', 'New York, USA'),
                // _buildDivider(),
                _buildRecentLocationTile('Downtown Dubai', 'Dubai, UAE'),
                // _buildDivider(),
                _buildRecentLocationTile('Austin, Texas', 'Texas, USA'),
                // _buildDivider(),
                SizedBox(height: 13.h),
                _buildSectionHeader('POPULAR CITIES'),

                _buildPopularCitiesGrid(),
                SizedBox(height: 30.h),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(20.w, 16.h, 20.w, 16.h),
      child: Column(
        children: [
          Container(
            width: 40.w,
            height: 4.h,
            margin: EdgeInsets.only(bottom: 16.h),
            decoration: BoxDecoration(
              color: const Color(0xFFE2E8F0),
              borderRadius: BorderRadius.circular(2.r),
            ),
          ),
          Row(
            children: [
              GestureDetector(
                onTap: () => Navigator.pop(context),
                child: Image.asset(
                  AppImages.arrowleft,
                  height: 24.h,
                  width: 24.w,
                ),
              ),
              SizedBox(width: 16.w),
              Text('Locations', style: AppTextStyles.labelText1),
            ],
          ),
          SizedBox(height: 20.h),
          Container(
            height: 48.h,
            decoration: BoxDecoration(
              color: const Color(0xFFF8FAFC),
              borderRadius: BorderRadius.circular(8.r),
            ),
            child: TextFormField(
              textAlignVertical: TextAlignVertical.center,
              decoration: InputDecoration(
                border: InputBorder.none,
                contentPadding: EdgeInsets.symmetric(
                  horizontal: 16.w,
                  vertical: 14.h,
                ),
                hintText: 'Search City',
                hintStyle: AppTextStyles.bodyMedium17,
                prefixIcon: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 14.w),
                  child: Image.asset(
                    AppImages.searchIcon,
                    width: 16.w,
                    height: 16.h,
                  ),
                ),
                prefixIconConstraints: BoxConstraints(
                  minWidth: 40.w,
                  minHeight: 40.w,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCurrentLocationTile() {
    return Container(
      decoration: BoxDecoration(
        border: Border.symmetric(
          horizontal: BorderSide(
            color: AppColors.locationBorderColor,
            width: 1.w,
          ),
        ),
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 16.h),
        child: Row(
          children: [
            Container(
              width: 48.w,
              height: 48.w,
              decoration: const BoxDecoration(
                color: Color(0xFFE8F0FF),
                shape: BoxShape.circle,
              ),
              alignment: Alignment.center,
              child: Image.asset(
                AppImages.location1,
                width: 20.w,
                height: 20.h,
              ),
            ),
            SizedBox(width: 16.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Use my current location',
                    style: AppTextStyles.buttonText3.copyWith(
                      color: AppColors.blackTextColor,
                    ),
                  ),
                  SizedBox(height: 4.h),
                  Text(
                    'Detected: Brooklyn, New York',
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
              size: 28.sp,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 20.w),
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
    return Container(
      decoration: BoxDecoration(
        border: Border.symmetric(
          horizontal: BorderSide(
            color: AppColors.locationBorderColor,
            width: 1.w,
          ),
        ),
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 12.h),
        child: Row(
          children: [
            Container(
              width: 48.w,
              height: 48.w,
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
            SizedBox(width: 12.w),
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
                  SizedBox(height: 5.h),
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
              size: 28.sp,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPopularCitiesGrid() {
    final List<Map<String, String>> popularCities = [
      {'city': 'New York', 'country': 'USA'},
      {'city': 'Dubai', 'country': 'UAE'},
      {'city': 'London', 'country': 'UK'},
      {'city': 'Toronto', 'country': 'Canada'},
      {'city': 'Sydney', 'country': 'Australia'},
      {'city': 'Singapore', 'country': 'SG'},
    ];

    return Padding(
      padding: EdgeInsets.fromLTRB(20.w, 16.h, 20.w, 0),
      child: GridView.builder(
        itemCount: popularCities.length,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        padding: EdgeInsets.zero,
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 3,
          mainAxisSpacing: 12.h,
          crossAxisSpacing: 12.w,
          childAspectRatio: 0.95,
        ),
        itemBuilder: (context, index) {
          final city = popularCities[index]['city']!;
          final country = popularCities[index]['country']!;
          return Container(
            decoration: BoxDecoration(
              color: AppColors.whiteColor,
              borderRadius: BorderRadius.circular(14.r),
              border: Border.all(color: AppColors.locationBorderColor),
            ),
            padding: EdgeInsets.all(11.w),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 28.w,
                  height: 28.w,
                  decoration: const BoxDecoration(
                    color: Color(0xFFF5F6F8),
                    shape: BoxShape.circle,
                  ),
                  alignment: Alignment.center,
                  child: Image.asset(
                    AppImages.location1,
                    width: 13.w,
                    height: 13.h,
                    color: AppColors.cardLightTextColor,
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
                SizedBox(height: 2.h),
                Text(
                  country,
                  style: AppTextStyles.bodyMedium20.copyWith(
                    color: AppColors.cardLightTextColor,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
