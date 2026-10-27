import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/configs/styles/app_text_styles.dart';
import 'package:cell_it/core/di/injection_container.dart' as di;
import 'package:cell_it/core/utils/auth_gate.dart';
import 'package:cell_it/core/utils/responsive.dart';
import 'package:cell_it/features/home/presentation/bloc/feed_ad_state.dart';
import 'package:cell_it/features/profile/presentation/bloc/public_profile_bloc/public_profile_bloc.dart';
import 'package:cell_it/features/profile/presentation/bloc/public_profile_bloc/public_profile_event.dart';
import 'package:cell_it/features/profile/presentation/screens/public_profile_screen.dart';
import 'package:cell_it/core/localization/app_locale.dart';

class FeedAdSellerCard extends StatelessWidget {
  final FeedAdSeller seller;
  final String adId;
  final String adStatus;

  const FeedAdSellerCard({
    super.key,
    required this.seller,
    required this.adId,
    required this.adStatus,
  });

  String get _initials {
    final parts = seller.name.trim().split(' ');
    if (parts.length >= 2) return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    if (parts[0].isNotEmpty) return parts[0][0].toUpperCase();
    return '?';
  }

  String get _subtitle {
    if (seller.createdAt.isNotEmpty) {
      try {
        final date = DateTime.parse(seller.createdAt).toLocal();
        final formattedDate = DateFormat('MMM yyyy').format(date);
        return AppLocale.tr.memberSinceListings(
          formattedDate,
          seller.listingsCount,
        );
      } catch (e) {
        // Fallback
      }
    }
    return '';
  }

  @override
  Widget build(BuildContext context) {
    final isTablet = Responsive.isTablet(context);

    return GestureDetector(
      onTap: () {
        AuthGate.check(context, () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => BlocProvider(
                create: (context) =>
                    di.sl<PublicProfileBloc>()
                      ..add(FetchPublicProfileEvent(seller.sellerId)),
                child: const PublicProfileScreen(),
              ),
            ),
          );
        });
      },
      child: Container(
        padding: EdgeInsets.all(isTablet ? 14.sp : 12.sp),
        decoration: BoxDecoration(
          color: AppColors.whiteColor,
          borderRadius: BorderRadius.circular(12.r),
        ),
        child: Row(
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                Container(
                  width: isTablet ? 48.sp : 44.sp,
                  height: isTablet ? 48.sp : 44.sp,
                  decoration: BoxDecoration(
                    color: AppColors.stepperTextColor,
                    borderRadius: BorderRadius.circular(isTablet ? 12.r : 11.r),
                    border: Border.all(
                      color: AppColors.whiteColor.withValues(alpha: 0.13),
                      width: 2.sp,
                    ),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    _initials,
                    style: AppTextStyles.title2.copyWith(
                      color: AppColors.whiteColor.withValues(alpha: 0.92),
                      fontSize: 16.sp,
                    ),
                  ),
                ),
                if (adStatus == 'active')
                  Positioned(
                    right: -2.sp,
                    bottom: -2.sp,
                    child: Container(
                      width: isTablet ? 12.sp : 14.sp,
                      height: isTablet ? 12.sp : 14.sp,
                      decoration: BoxDecoration(
                        color: AppColors.activeStatusColor,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: AppColors.whiteColor,
                          width: 1.5.sp,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            SizedBox(width: isTablet ? 12.sp : 10.sp),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    seller.name,
                    style: AppTextStyles.title3.copyWith(
                      fontSize: isTablet ? 15.sp : null,
                    ),
                  ),
                  SizedBox(height: 2.sp),
                  Text(
                    _subtitle,
                    style: AppTextStyles.bodyMedium20.copyWith(
                      color: AppColors.TabColor,
                      fontSize: isTablet ? 12.sp : null,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
