import 'dart:async';
import 'package:cell_it/configs/app_images/app_images.dart';
import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/configs/components/custom_app_bar.dart';
import 'package:cell_it/configs/styles/app_text_styles.dart';
import 'package:cell_it/features/favorites/presentation/widgets/favorite_ad_card.dart';
import 'package:cell_it/features/home/presentation/widgets/custom_search_text_field.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:cell_it/features/favorites/presentation/bloc/favorite_bloc.dart';
import 'package:cell_it/features/favorites/presentation/bloc/favorite_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:cell_it/features/favorites/presentation/bloc/favorite_event.dart';
import 'package:cell_it/core/localization/app_locale.dart';

class FavoriteScreen extends StatefulWidget {
  const FavoriteScreen({super.key});

  @override
  State<FavoriteScreen> createState() => _FavoriteScreenState();
}

class _FavoriteScreenState extends State<FavoriteScreen> {
  final searchController = TextEditingController();
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    // Reload favorites when screen is opened
    context.read<FavoriteBloc>().add(const LoadFavorites());
    searchController.addListener(_onSearchChanged);
  }

  void _onSearchChanged() {
    if (_debounce?.isActive ?? false) _debounce!.cancel();
    _debounce = Timer(const Duration(milliseconds: 500), () {
      context.read<FavoriteBloc>().add(
        LoadFavorites(query: searchController.text),
      );
    });
  }

  @override
  void dispose() {
    _debounce?.cancel();
    searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      backgroundColor: AppColors.bgColor,
      appBar: CustomAppBar(
        title: context.l10n.favourite,
        titleStyle: AppTextStyles.labelText1.copyWith(
          color: AppColors.blackTextColor,
          fontWeight: FontWeight.w500,
        ),
      ),
      body: Padding(
        padding: EdgeInsets.symmetric(horizontal: 20.sp),
        child: Column(
          children: [
            SizedBox(height: 16.sp),
            CustomSearchTextField(
              imagePath: AppImages.searchIcon,
              searchController: searchController,
              hintText: context.l10n.searchAd,
            ),
            SizedBox(height: 9.sp),
            Expanded(
              child: BlocBuilder<FavoriteBloc, FavoriteState>(
                builder: (context, state) {
                  if (state.status == FavoriteStatus.loading &&
                      state.favorites.isEmpty) {
                    return ListView.builder(
                      padding: EdgeInsets.zero,
                      itemCount: 4,
                      itemBuilder: (context, index) =>
                          const _FavoriteAdSkeleton(),
                    );
                  } else if (state.favorites.isEmpty) {
                    return Center(
                      child: Text(
                        context.l10n.noFavoritesYet,
                        style: AppTextStyles.descriptions2,
                      ),
                    );
                  }

                  // Only show items that are still in favoriteIds set (optimistic UI deletion support)
                  final activeFavorites = state.favorites
                      .where((item) => state.isFavorite(item.id))
                      .toList();

                  if (activeFavorites.isEmpty) {
                    return Center(
                      child: Text(
                        context.l10n.noFavoritesYet,
                        style: AppTextStyles.descriptions2,
                      ),
                    );
                  }

                  return ListView.builder(
                    padding: EdgeInsets.zero,
                    itemCount: activeFavorites.length,
                    itemBuilder: (context, index) {
                      return FavoriteAdCard(item: activeFavorites[index]);
                    },
                  );
                },
              ),
            ),
            if (MediaQuery.of(context).viewInsets.bottom == 0)
              SizedBox(height: 70.sp),
          ],
        ),
      ),
    );
  }
}

class _FavoriteAdSkeleton extends StatelessWidget {
  const _FavoriteAdSkeleton();

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(bottom: 16.sp),
      padding: EdgeInsets.all(12.sp),
      decoration: BoxDecoration(
        color: AppColors.whiteColor,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: AppColors.borderOutlineColor),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Image skeleton
          Container(
            width: 100.sp,
            height: 100.sp,
            decoration: BoxDecoration(
              color: AppColors.borderOutlineColor,
              borderRadius: BorderRadius.circular(16.r),
            ),
          ),
          SizedBox(width: 16.sp),
          // Details skeleton
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: double.infinity,
                  height: 16.sp,
                  decoration: BoxDecoration(
                    color: AppColors.borderOutlineColor,
                    borderRadius: BorderRadius.circular(8.r),
                  ),
                ),
                SizedBox(height: 8.sp),
                Container(
                  width: 100.sp,
                  height: 14.sp,
                  decoration: BoxDecoration(
                    color: AppColors.borderOutlineColor,
                    borderRadius: BorderRadius.circular(8.r),
                  ),
                ),
                SizedBox(height: 12.sp),
                Container(
                  width: 80.sp,
                  height: 12.sp,
                  decoration: BoxDecoration(
                    color: AppColors.borderOutlineColor,
                    borderRadius: BorderRadius.circular(6.r),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
