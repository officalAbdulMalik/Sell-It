import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:cell_it/configs/app_images/app_images.dart';
import 'package:cell_it/core/utils/auth_gate.dart';
import 'package:cell_it/features/create_ad/presentation/pages/create_listing_screen.dart';
import 'package:cell_it/features/home/presentation/widgets/custom_search_text_field.dart';
import 'package:cell_it/features/home/presentation/widgets/home_top_bar.dart';
import 'package:cell_it/features/home/presentation/widgets/tablet_navigation_bar.dart';
import 'package:cell_it/features/navigation/presentation/pages/main_navigation_screen.dart';

class TabletAdDetailsHeader extends StatelessWidget {
  const TabletAdDetailsHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.white,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          HomeTopBar(
            onAvatarTap: () {
              Navigator.of(context).pushAndRemoveUntil(
                MaterialPageRoute(
                  builder: (_) => const MainNavigationScreen(initialIndex: 4),
                ),
                (route) => false,
              );
            },
          ),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 32.sp),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(height: 16.sp),
                CustomSearchTextField(
                  imagePath: AppImages.searchIcon,
                  searchController: TextEditingController(),
                  readOnly: true,
                  onTap: () {},
                ),
                SizedBox(height: 16.sp),
                TabletNavigationBar(
                  onHomeTap: () {
                    Navigator.of(context).pushAndRemoveUntil(
                      MaterialPageRoute(
                        builder:
                            (_) => const MainNavigationScreen(initialIndex: 0),
                      ),
                      (route) => false,
                    );
                  },
                  onChatTap: () {
                    AuthGate.check(context, () {
                      Navigator.of(context).pushAndRemoveUntil(
                        MaterialPageRoute(
                          builder:
                              (_) =>
                                  const MainNavigationScreen(initialIndex: 1),
                        ),
                        (route) => false,
                      );
                    });
                  },
                  onMyAdsTap: () {
                    AuthGate.check(context, () {
                      Navigator.of(context).pushAndRemoveUntil(
                        MaterialPageRoute(
                          builder:
                              (_) =>
                                  const MainNavigationScreen(initialIndex: 3),
                        ),
                        (route) => false,
                      );
                    });
                  },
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
                SizedBox(height: 16.sp),
              ],
            ),
          ),
          const Divider(color: Color(0xFFF1F1F3), height: 1, thickness: 1),
        ],
      ),
    );
  }
}
