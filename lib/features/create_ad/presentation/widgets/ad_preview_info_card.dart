import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/features/create_ad/data/models/analyze_video_response_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class AdPreviewInfoCard extends StatelessWidget {
  final BuybackAnalyzeResponseModel data;
  final String? city;
  final String? address;

  const AdPreviewInfoCard({
    super.key,
    required this.data,
    this.city,
    this.address,
  });

  @override
  Widget build(BuildContext context) {
    String locationText = 'Location not set';
    if (address != null && address!.trim().isNotEmpty) {
      locationText = address!.trim();
    } else if (city != null && city!.trim().isNotEmpty) {
      locationText = city!.trim();
    }

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(20.sp),
      decoration: BoxDecoration(
        color: AppColors.whiteColor,
        borderRadius: BorderRadius.circular(16.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Rs ${data.suggestedPrice}',
                style: TextStyle(
                  fontFamily: 'PlusJakartaSans',
                  fontSize: 26.sp,
                  fontWeight: FontWeight.w800,
                  color: const Color(0xFF0F172A),
                ),
              ),
              Container(
                padding: EdgeInsets.symmetric(
                  horizontal: 12.sp,
                  vertical: 4.sp,
                ),
                decoration: BoxDecoration(
                  color: AppColors.stepperTextColor,
                  borderRadius: BorderRadius.circular(12.r),
                ),
                child: Text(
                  data.condition.isNotEmpty
                      ? data.condition.toUpperCase()
                      : 'USED',
                  style: TextStyle(
                    fontFamily: 'PlusJakartaSans',
                    color: Colors.white,
                    fontSize: 11.sp,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 12.sp),
          Text(
            data.title.isNotEmpty ? data.title : 'No Title',
            style: TextStyle(
              fontFamily: 'PlusJakartaSans',
              fontSize: 15.sp,
              fontWeight: FontWeight.w700,
              color: const Color(0xFF1E293B),
            ),
          ),
          SizedBox(height: 10.sp),
          Row(
            children: [
              Icon(
                Icons.location_on_outlined,
                color: AppColors.stepperTextColor,
                size: 16.sp,
              ),
              SizedBox(width: 4.sp),
              Text(
                locationText,
                style: TextStyle(
                  fontFamily: 'PlusJakartaSans',
                  fontSize: 12.sp,
                  color: const Color(0xFF64748B),
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
