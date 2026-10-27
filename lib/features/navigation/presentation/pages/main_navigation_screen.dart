import 'package:cell_it/core/services/deep_link_service.dart';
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
import 'package:persistent_bottom_nav_bar/persistent_bottom_nav_bar.dart';
import 'package:cell_it/core/utils/responsive.dart';
import 'package:cell_it/core/localization/app_locale.dart';

class MainNavigationScreen extends StatefulWidget {
  final int initialIndex;

  const MainNavigationScreen({super.key, this.initialIndex = 0});

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  late final PersistentTabController _controller;
  late final MyAdsBloc _myAdsBloc;
  late final List<CustomNavBarScreen> _screens;

  @override
  void initState() {
    super.initState();
    _controller = PersistentTabController(initialIndex: widget.initialIndex);
    _myAdsBloc = MyAdsBloc(repository: MyAdsRepository())
      ..add(GetMyAdsRequested());

    _screens = [
      CustomNavBarScreen(
        screen: HomeScreen(
          onNavigateTab: (index) {
            _handleTabSelection(index);
          },
        ),
      ),
      CustomNavBarScreen(
        screen: ChatScreen(
          onNavigateTab: (index) {
            _handleTabSelection(index);
          },
        ),
      ),
      // Index 2 = Sell button placeholder (the real action is the FAB onSellTap)
      CustomNavBarScreen(
        screen: NavigationPlaceholder(
          title: AppLocale.tr.sell,
          subtitle: AppLocale.tr.createListingFromAction,
        ),
      ),
      CustomNavBarScreen(
        screen: MyAdsScreen(
          onNavigateTab: (index) {
            _handleTabSelection(index);
          },
        ),
      ),
      CustomNavBarScreen(screen: const ProfileScreen()),
    ];

    // Mark the app as ready so subsequent deep links are handled immediately
    DeepLinkService.isAppReady = true;

    // Process any deep link that arrived during cold start.
    // addPostFrameCallback fires after this screen is fully mounted and visible.
    final pendingUri = DeepLinkService.pendingUri;
    if (pendingUri != null) {
      DeepLinkService.pendingUri = null; // consume
      WidgetsBinding.instance.addPostFrameCallback((_) {
        DeepLinkService().processPendingUri(pendingUri);
      });
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    _myAdsBloc.close();
    super.dispose();
  }

  void _handleTabSelection(int index) {
    // Auth-guard for Chat (1), My Ads (3), Account (4)
    if (index == 1 || index == 3 || index == 4) {
      AuthGate.check(context, () {
        if (index == 3 && _controller.index != 3) {
          _myAdsBloc.add(GetMyAdsRequested());
        }
        _controller.jumpToTab(index);
        setState(() {});
      });
    } else {
      _controller.jumpToTab(index);
      setState(() {});
    }
  }

  void _handleSellTap() {
    AuthGate.check(context, () {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const CreateListingScreen()),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final isTablet = Responsive.isTablet(context);

    // The outer Scaffold makes every tab's Scaffold a non-root one, so a
    // SnackBar is rendered once here instead of once per kept-alive tab
    // (duplicates share a Hero tag and crash on the next route push:
    // "There are multiple heroes that share the same tag").
    return Scaffold(
      backgroundColor: Colors.transparent,
      resizeToAvoidBottomInset: false,
      body: SafeArea(
        child: BlocProvider.value(
          value: _myAdsBloc,
          child: PersistentTabView.custom(
            context,
            controller: _controller,
            screens: _screens,
            itemCount: 5,
            stateManagement: true,
            handleAndroidBackButtonPress: true,
            resizeToAvoidBottomInset: false,
            hideNavigationBarWhenKeyboardAppears: true,
            navBarHeight: isTablet ? 0 : 98,
            confineToSafeArea: false,
            backgroundColor: Colors.transparent,
            customWidget: isTablet
                ? const SizedBox()
                : Material(
                    color: Colors.transparent,
                    child: AppBottomBar(
                      currentIndex: _controller.index,
                      onItemSelected: _handleTabSelection,
                      onSellTap: _handleSellTap,
                    ),
                  ),
          ),
        ),
      ),
    );
  }
}
