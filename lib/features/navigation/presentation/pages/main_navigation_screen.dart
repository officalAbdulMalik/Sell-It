import 'package:cell_it/configs/app_images/app_images.dart';
import 'package:cell_it/features/ad_details/presentation/pages/ad_details_screen.dart';
import 'package:cell_it/features/home/domain/entities/home_product_data.dart';
import 'package:cell_it/features/home/presentation/pages/home_screen.dart';
import 'package:cell_it/features/chat/presentation/pages/chat_screen.dart';
import 'package:cell_it/features/create_ad/presentation/pages/create_listing_screen.dart';
import 'package:cell_it/features/my_ads/presentation/pages/my_ads_screen.dart';
import 'package:cell_it/features/profile/presentation/screens/profile_screen.dart';
import 'package:cell_it/features/navigation/presentation/widgets/app_bottom_bar.dart';
import 'package:cell_it/features/navigation/presentation/widgets/navigation_placeholder.dart';
import 'package:cell_it/core/utils/auth_gate.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:cell_it/features/my_ads/presentation/bloc/my_ads_bloc.dart';
import 'package:cell_it/features/my_ads/presentation/bloc/my_ads_event.dart';
import 'package:cell_it/features/my_ads/data/repository/my_ads_repository.dart';

class MainNavigationScreen extends StatefulWidget {
  final int initialIndex;

  const MainNavigationScreen({super.key, this.initialIndex = 0});

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  late int _currentIndex;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
  }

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
    // Index 1 = Chat, Index 3 = My Ads, Index 4 = Account
    if (index == 1 || index == 3 || index == 4) {
      AuthGate.check(context, () {
        setState(() => _currentIndex = index);
      });
    } else {
      setState(() => _currentIndex = index);
    }
  }

  void _handleSellTap() {
    AuthGate.check(context, () {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => const CreateListingScreen()),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final currentPage = _pages[_currentIndex];
    final Widget body = switch (_currentIndex) {
      0 => const HomeScreen(),
      1 => const ChatScreen(),
      3 => const MyAdsScreen(),
      4 => const ProfileScreen(),
      _ => NavigationPlaceholder(
        title: currentPage.title,
        subtitle: currentPage.subtitle,
      ),
    };

    return BlocProvider(
      create: (context) =>
          MyAdsBloc(repository: MyAdsRepository())..add(GetMyAdsRequested()),
      child: Scaffold(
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
      ),
    );
  }
}

// ── Screen-local data model ───────────────────────────────────────────────────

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
