import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/configs/styles/app_text_styles.dart';
import 'package:cell_it/core/constants/api_url.dart';
import 'package:cell_it/configs/app_images/app_images.dart';
import 'package:cell_it/core/widgets/universal_product_card.dart';
import 'package:cell_it/features/home/presentation/pages/feed_ad_detail_screen.dart';
import 'package:cell_it/features/profile/data/models/public_profile_model.dart';
import 'package:cell_it/features/profile/data/repository/profile_repository.dart';
import 'package:cell_it/features/profile/presentation/bloc/all_listings_bloc/all_listings_bloc.dart';
import 'package:cell_it/features/profile/presentation/bloc/all_listings_bloc/all_listings_event.dart';
import 'package:cell_it/features/profile/presentation/bloc/all_listings_bloc/all_listings_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:cell_it/core/utils/price_formatter.dart';
import 'package:cell_it/core/utils/date_formatter.dart';

class AllListingsScreen extends StatelessWidget {
  final String title;
  final List<ListingData> initialListings;
  final String address;
  final String userId;
  final String listType;
  final int totalPages;

  const AllListingsScreen({
    super.key,
    required this.title,
    required this.initialListings,
    required this.address,
    required this.userId,
    required this.listType,
    required this.totalPages,
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => AllListingsBloc(
        profileRepository: ProfileRepository(),
        userId: userId,
        listType: listType,
        initialState: AllListingsLoaded(
          listings: initialListings,
          currentPage: 1,
          totalPages: totalPages,
          hasReachedMax: totalPages <= 1,
        ),
      ),
      child: _AllListingsView(
        title: title,
        address: address,
      ),
    );
  }
}

class _AllListingsView extends StatefulWidget {
  final String title;
  final String address;

  const _AllListingsView({
    required this.title,
    required this.address,
  });

  @override
  State<_AllListingsView> createState() => _AllListingsViewState();
}

class _AllListingsViewState extends State<_AllListingsView> {
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_isBottom) {
      context.read<AllListingsBloc>().add(FetchNextPage());
    }
  }

  bool get _isBottom {
    if (!_scrollController.hasClients) return false;
    final maxScroll = _scrollController.position.maxScrollExtent;
    final currentScroll = _scrollController.offset;
    return currentScroll >= (maxScroll * 0.9);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgColor,
      appBar: AppBar(
        title: Text(widget.title, style: AppTextStyles.title2),
        backgroundColor: AppColors.whiteColor,
        elevation: 0,
        centerTitle: true,
        iconTheme: const IconThemeData(color: AppColors.blackColor),
      ),
      body: BlocBuilder<AllListingsBloc, AllListingsState>(
        builder: (context, state) {
          if (state is! AllListingsLoaded) return const SizedBox.shrink();

          if (state.listings.isEmpty) {
            return Center(
              child: Text(
                'No listings found',
                style: AppTextStyles.profileSubtitle,
              ),
            );
          }

          return Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  controller: _scrollController,
                  padding: EdgeInsets.all(16.w),
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final crossAxisCount = 2;
                      final spacing = 12.w;
                      final itemWidth =
                          (constraints.maxWidth - spacing) / crossAxisCount;

                      return Wrap(
                        spacing: spacing,
                        runSpacing: 12.h,
                        children: state.listings.map((item) {
                          return SizedBox(
                            width: itemWidth,
                            child: UniversalProductCard(
                              id: item.id ?? '',
                              title: item.aiAnalysis?.suggestedTitle ??
                                  'No Title',
                              price: formatPrice(
                                  item.aiAnalysis?.estimatedMarketPrice),
                              location: widget.address,
                              timeAgo: DateFormatter.formatTimeAgo(
                                  item.createdAt),
                              tag: widget.title.toLowerCase().contains('sold')
                                  ? 'SOLD'
                                  : 'NEW',
                              imageUrl: (item.thumbnailUrl != null &&
                                      item.thumbnailUrl!.isNotEmpty)
                                  ? ApiUrl.resolveUrl(item.thumbnailUrl!)
                                  : (item.extractedImages?.isNotEmpty == true
                                      ? ApiUrl.resolveUrl(
                                          item.extractedImages!.first)
                                      : AppImages.notfound),
                              videoUrl: item.videoUrl,
                              rawItem: item,
                              onTap: () {
                                Navigator.of(context, rootNavigator: true)
                                    .push(
                                  MaterialPageRoute(
                                    builder: (_) => FeedAdDetailScreen(
                                        id: item.id ?? ''),
                                  ),
                                );
                              },
                            ),
                          );
                        }).toList(),
                      );
                    },
                  ),
                ),
              ),
              if (state.isFetchingMore)
                Padding(
                  padding: EdgeInsets.symmetric(vertical: 16.h),
                  child: const Center(
                    child: CircularProgressIndicator(),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}
