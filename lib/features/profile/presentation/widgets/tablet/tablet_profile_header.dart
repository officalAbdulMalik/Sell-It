import 'package:cell_it/configs/app_images/app_images.dart';
import 'package:cell_it/core/utils/auth_gate.dart';
import 'package:cell_it/features/create_ad/presentation/pages/create_listing_screen.dart';
import 'package:cell_it/features/home/presentation/widgets/custom_search_text_field.dart';
import 'package:cell_it/features/home/presentation/widgets/tablet_navigation_bar.dart';
import 'package:cell_it/features/navigation/presentation/pages/main_navigation_screen.dart';
import 'package:cell_it/features/search/presentation/pages/search_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class TabletProfileHeader extends StatelessWidget {
  final TextEditingController searchController;
  final void Function(int)? onNavigateTab;

  const TabletProfileHeader({
    super.key,
    required this.searchController,
    this.onNavigateTab,
  });

  void _navigateToTab(BuildContext context, int index) {
    if (onNavigateTab != null) {
      onNavigateTab!(index);
    } else {
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(
          builder: (_) => MainNavigationScreen(initialIndex: index),
        ),
        (route) => false,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        CustomSearchTextField(
          imagePath: AppImages.searchIcon,
          searchController: searchController,
          hintText: 'Search for products',
          readOnly: true,
          onTap: () {
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (context) => const SearchScreen(),
              ),
            );
          },
        ),
        SizedBox(height: 15.sp),
        TabletNavigationBar(
          activeIndex: -1,
          onHomeTap: () => _navigateToTab(context, 0),
          onChatTap: () => _navigateToTab(context, 1),
          onMyAdsTap: () => _navigateToTab(context, 3),
          onSellTap: () {
            AuthGate.check(context, () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const CreateListingScreen(),
                ),
              );
            });
          },
        ),
        SizedBox(height: 20.sp),
      ],
    );
  }
}
