import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/configs/components/button_component.dart';
import 'package:cell_it/configs/routes/routes_name.dart';
import 'package:cell_it/configs/styles/app_text_styles.dart';
import 'package:cell_it/configs/app_images/app_images.dart';
import 'package:cell_it/core/constants/local/shared_pref.dart';
import 'package:cell_it/core/constants/local/token_manager.dart';
import 'package:cell_it/core/widgets/bottom_sheets/chat_bot_bottom_sheet.dart';
import 'package:cell_it/features/ad_details/presentation/pages/ad_details_screen.dart';
import 'package:cell_it/features/auth/presentation/services/social_auth_service.dart';
import 'package:cell_it/features/home/domain/entities/home_product_data.dart';
import 'package:cell_it/features/home/presentation/pages/home_screen.dart';
import 'package:cell_it/features/chat/presentation/pages/chat_screen.dart';
import 'package:cell_it/features/create_ad/presentation/pages/create_listing_screen.dart';
import 'package:cell_it/features/navigation/presentation/widgets/app_bottom_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class MainNavigationScreen extends StatefulWidget {
  const MainNavigationScreen({super.key});

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  int _currentIndex = 0;

  late final List<_NavigationPageData> _pages = [
    const _NavigationPageData(
      title: 'Home',
      subtitle: 'Home screen content will appear here.',
      accentColor: Color(0xFFF4F7FF),
    ),
    const _NavigationPageData(
      title: 'Chat',
      subtitle: 'Chat conversations will appear here.',
      accentColor: Color(0xFFF8F8F8),
    ),
    const _NavigationPageData(
      title: 'Sell',
      subtitle: 'Create a new listing from this action.',
      accentColor: Color(0xFFF2F6FF),
    ),
    const _NavigationPageData(
      title: 'My Ads',
      subtitle: 'Manage your posted ads here.',
      accentColor: Color(0xFFF8F8F8),
    ),
    const _NavigationPageData(
      title: 'Account',
      subtitle: 'Profile and settings will appear here.',
      accentColor: Color(0xFFF8F8F8),
    ),
  ];

  void _handleTabSelection(int index) {
    // if (index == 1) {
    //   showModalBottomSheet(
    //     context: context,
    //     isScrollControlled: true,
    //     backgroundColor: Colors.transparent,
    //     builder: (context) => const ChatBotBottomSheet(),
    //   );
    //   return;
    // }
    if (index == 3) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => const AdDetailsScreen(
            product: HomeProductData(
              title: 'Apple MacBook Pro 16" M3 Pro',
              price: 'Rs 2,499',
              location: 'Peshawar, Pakistan',
              timeAgo: '25 days ago',
              tag: 'USED',
              imageUrl: AppImages.banner, // Use a dummy image
            ),
          ),
        ),
      );
      return;
    }
    setState(() => _currentIndex = index);
  }

  void _handleSellTap() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const CreateListingScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final currentPage = _pages[_currentIndex];
    final Widget body = switch (_currentIndex) {
      0 => const HomeScreen(),
      1 => const ChatScreen(),
      4 => const _AccountScreen(),
      _ => _NavigationPlaceholder(
        title: currentPage.title,
        subtitle: currentPage.subtitle,
      ),
    };

    return Scaffold(
      backgroundColor: currentPage.accentColor,
      extendBody: true,
      resizeToAvoidBottomInset: false,
      body: SafeArea(
        bottom: false,
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 220),
          child: body,
        ),
      ),
      bottomNavigationBar: AppBottomBar(
        currentIndex: _currentIndex,
        onItemSelected: _handleTabSelection,
        onSellTap: _handleSellTap,
      ),
    );
  }
}

class _NavigationPageData {
  final String title;
  final String subtitle;
  final Color accentColor;

  const _NavigationPageData({
    required this.title,
    required this.subtitle,
    required this.accentColor,
  });
}

class _NavigationPlaceholder extends StatelessWidget {
  final String title;
  final String subtitle;

  const _NavigationPlaceholder({required this.title, required this.subtitle});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(24.w, 24.h, 24.w, 140.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: AppTextStyles.bodyMedium10),
          SizedBox(height: 8.h),
          Text(subtitle, style: AppTextStyles.description),
          SizedBox(height: 28.h),
          Expanded(
            child: Container(
              width: double.infinity,
              decoration: BoxDecoration(
                color: AppColors.whiteColor.withValues(alpha: 0.72),
                borderRadius: BorderRadius.circular(28.r),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AccountScreen extends StatelessWidget {
  const _AccountScreen();

  Future<void> _logout(BuildContext context) async {
    await TokenManager.instance.clearToken();
    await SharedPref.instance.clearAuth();
    if (context.mounted) {
      Navigator.pushNamedAndRemoveUntil(
        context,
        RoutesName.login,
        (route) => false,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(24.w, 24.h, 24.w, 140.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Account', style: AppTextStyles.bodyMedium10),
          SizedBox(height: 8.h),
          Text(
            'Profile and settings will appear here.',
            style: AppTextStyles.description,
          ),
          SizedBox(height: 28.h),
          Expanded(
            child: Container(
              width: double.infinity,
              decoration: BoxDecoration(
                color: AppColors.whiteColor.withValues(alpha: 0.72),
                borderRadius: BorderRadius.circular(28.r),
              ),
              padding: EdgeInsets.all(24.w),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  ButtonComponent(
                    text: 'Logout',
                    showIconLeft: false,
                    showIcon: false,
                    backgroundColor: AppColors.redColor,
                    onPressed: () => _logout(context),
                  ),
                  SizedBox(height: 12.h),
                  ElevatedButton(
                    onPressed: () async {
                      await SocialAuthService().signInWithGoogle();
                      print("login successfull!");
                    },
                    child: Text('test'),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
