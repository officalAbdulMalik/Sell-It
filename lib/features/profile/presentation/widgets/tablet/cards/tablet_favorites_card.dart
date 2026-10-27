import 'dart:async';

import 'package:cell_it/configs/app_images/app_images.dart';
import 'package:cell_it/configs/styles/app_text_styles.dart';
import 'package:cell_it/core/constants/api_url.dart';
import 'package:cell_it/core/utils/date_formatter.dart';
import 'package:cell_it/core/widgets/universal_product_card.dart';
import 'package:cell_it/features/favorites/presentation/bloc/favorite_bloc.dart';
import 'package:cell_it/features/favorites/presentation/bloc/favorite_event.dart';
import 'package:cell_it/features/favorites/presentation/bloc/favorite_state.dart';
import 'package:cell_it/features/home/presentation/pages/feed_ad_detail_screen.dart';
import 'package:cell_it/features/home/presentation/widgets/custom_search_text_field.dart';
import 'package:cell_it/features/profile/presentation/widgets/tablet/tablet_right_header.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:cell_it/core/localization/app_locale.dart';

class TabletFavoritesCard extends StatefulWidget {
  const TabletFavoritesCard({super.key});

  @override
  State<TabletFavoritesCard> createState() => _TabletFavoritesCardState();
}

class _TabletFavoritesCardState extends State<TabletFavoritesCard> {
  final TextEditingController _favoriteSearchController =
      TextEditingController();
  Timer? _favoriteDebounce;

  @override
  void initState() {
    super.initState();
    _favoriteSearchController.addListener(_onFavoriteSearchChanged);
  }

  void _onFavoriteSearchChanged() {
    if (_favoriteDebounce?.isActive ?? false) _favoriteDebounce!.cancel();
    _favoriteDebounce = Timer(const Duration(milliseconds: 500), () {
      context.read<FavoriteBloc>().add(
        LoadFavorites(query: _favoriteSearchController.text),
      );
    });
  }

  @override
  void dispose() {
    _favoriteDebounce?.cancel();
    _favoriteSearchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TabletRightHeader(
          title: context.l10n.favourite,
          subtitle: context.l10n.favouriteSubtitle,
        ),
        SizedBox(height: 18.sp),
        CustomSearchTextField(
          imagePath: AppImages.searchIcon,
          searchController: _favoriteSearchController,
          hintText: context.l10n.searchAd,
          onChanged: (val) {
            setState(() {});
          },
        ),
        SizedBox(height: 16.sp),
        BlocBuilder<FavoriteBloc, FavoriteState>(
          builder: (context, state) {
            if (state.status == FavoriteStatus.loading &&
                state.favorites.isEmpty) {
              return LayoutBuilder(
                builder: (context, constraints) {
                  final spacing = 16.sp;
                  final itemWidth = (constraints.maxWidth - spacing) / 2;
                  return Wrap(
                    spacing: spacing,
                    runSpacing: 16.sp,
                    children: List.generate(
                      4,
                      (index) => Container(
                        width: itemWidth,
                        height: 240.sp,
                        decoration: BoxDecoration(
                          color: const Color(0xFFF1F5F9),
                          borderRadius: BorderRadius.circular(22.r),
                        ),
                      ),
                    ),
                  );
                },
              );
            }

            final activeFavorites = state.favorites
                .where((item) => state.isFavorite(item.id))
                .toList();

            final query = _favoriteSearchController.text.trim().toLowerCase();
            final filteredFavorites = query.isEmpty
                ? activeFavorites
                : activeFavorites.where((item) {
                    final title = item.displayTitle.toLowerCase();
                    final location = item.location.toLowerCase();
                    final category = item.category.toLowerCase();
                    return title.contains(query) ||
                        location.contains(query) ||
                        category.contains(query);
                  }).toList();

            if (filteredFavorites.isEmpty) {
              return Padding(
                padding: EdgeInsets.symmetric(vertical: 40.sp),
                child: Center(
                  child: Text(
                    query.isNotEmpty
                        ? context.l10n.noResultsForQuery(query)
                        : context.l10n.noFavoritesYet,
                    style: AppTextStyles.descriptions2,
                  ),
                ),
              );
            }

            return LayoutBuilder(
              builder: (context, constraints) {
                const crossAxisCount = 2;
                final spacing = 16.sp;
                final itemWidth =
                    (constraints.maxWidth - spacing) / crossAxisCount;

                return Wrap(
                  spacing: spacing,
                  runSpacing: 16.sp,
                  children: filteredFavorites.map((item) {
                    final tag = item.aiAnalysis.detectedCondition.isNotEmpty
                        ? item.aiAnalysis.detectedCondition
                        : 'USED';
                    final imageUrl = item.firstImage.isNotEmpty
                        ? ApiUrl.resolveUrl(item.firstImage)
                        : AppImages.notfound;
                    final locationText = item.location.isNotEmpty
                        ? item.location
                        : 'Austin, TX';

                    return SizedBox(
                      width: itemWidth,
                      child: UniversalProductCard(
                        id: item.id,
                        title: item.displayTitle,
                        price: item.displayPrice,
                        location: locationText,
                        timeAgo: DateFormatter.formatTimeAgo(item.createdAt),
                        tag: tag,
                        imageUrl: imageUrl,
                        videoUrl: item.videoUrl,
                        rawItem: item,
                        onTap: () {
                          Navigator.of(context, rootNavigator: true).push(
                            MaterialPageRoute(
                              builder: (_) => FeedAdDetailScreen(id: item.id),
                            ),
                          );
                        },
                      ),
                    );
                  }).toList(),
                );
              },
            );
          },
        ),
      ],
    );
  }
}
