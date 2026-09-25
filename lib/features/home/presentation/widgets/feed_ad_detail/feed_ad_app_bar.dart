import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:cell_it/configs/app_images/app_images.dart';
import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/core/utils/auth_gate.dart';
import 'package:cell_it/features/favorites/presentation/bloc/favorite_bloc.dart';
import 'package:cell_it/features/favorites/presentation/bloc/favorite_event.dart';
import 'package:cell_it/features/favorites/presentation/bloc/favorite_state.dart';
import 'package:cell_it/features/home/data/models/feed_item_model.dart';
import 'package:cell_it/features/home/presentation/bloc/feed_ad_bloc.dart';
import 'package:cell_it/features/home/presentation/bloc/feed_ad_state.dart';

class FeedAdAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String adId;
  final FeedItemModel? previewItem;
  final VoidCallback onShare;

  const FeedAdAppBar({
    super.key,
    required this.adId,
    this.previewItem,
    required this.onShare,
  });

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: AppColors.bgColor,
      elevation: 0,
      scrolledUnderElevation: 0,
      leading: Padding(
        padding: EdgeInsets.only(left: 16.sp),
        child: IconButton(
          icon: Image.asset(AppImages.arrowleft, width: 24.sp, height: 24.sp),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      actions: [
        GestureDetector(
          onTap: onShare,
          child: Container(
            height: 34.sp,
            width: 34.sp,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(17.r),
              color: AppColors.containerColor,
            ),
            child: Center(
              child: Image.asset(
                AppImages.share,
                height: 13.sp,
                width: 13.sp,
              ),
            ),
          ),
        ),
        SizedBox(width: 7.sp),
        BlocBuilder<FavoriteBloc, FavoriteState>(
          builder: (context, favState) {
            final isFav = favState.isFavorite(adId);
            return GestureDetector(
              onTap: () {
                AuthGate.check(context, () {
                  final state = context.read<FeedAdBloc>().state;
                  final item = (state is FeedAdLoaded)
                      ? state.ad
                      : previewItem;
                  context.read<FavoriteBloc>().add(
                    ToggleFavorite(adId, optimisticItem: item),
                  );
                });
              },
              child: Container(
                height: 34.sp,
                width: 34.sp,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(17.r),
                  color: AppColors.stepperTextColor.withValues(alpha: 0.18),
                  border: Border.all(
                    color: AppColors.stepperTextColor.withValues(alpha: 0.30),
                  ),
                ),
                child: Icon(
                  isFav
                      ? Icons.favorite_rounded
                      : Icons.favorite_border_rounded,
                  color: AppColors.stepperTextColor,
                  size: 13.sp,
                ),
              ),
            );
          },
        ),
        SizedBox(width: 12.sp),
      ],
    );
  }
}
