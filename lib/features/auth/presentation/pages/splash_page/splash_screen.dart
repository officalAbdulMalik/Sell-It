import 'dart:async';
import 'package:flutter/material.dart';
import '../../../../../configs/color/colors.dart';
import '../../../../../configs/routes/routes_name.dart';
import '../../../../../core/constants/local/token_manager.dart';
import '../../../../../core/services/notification_service.dart';
import '../../../../../core/services/deep_link_service.dart';


class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    NotificationService().syncFcmToken();

    Timer(const Duration(seconds: 3), () async {
      if (mounted) {
        final pending = NotificationService.pendingNotificationData;
        final pendingDeepLink = DeepLinkService.pendingUri;

        if (pending != null) {
          NotificationService.pendingNotificationData = null; // consume it
          final type = pending['type']?.toString();

          if (type == 'CHAT') {
            Navigator.pushReplacementNamed(
              context,
              RoutesName.home,
              arguments: {'initialIndex': 1},
            );
          } else {
            Navigator.pushReplacementNamed(context, RoutesName.home);
          }

          WidgetsBinding.instance.addPostFrameCallback((_) async {
            await NotificationService().handleNotificationNavigation(pending);
          });
        } else if (pendingDeepLink != null) {
          // Deep link received during cold start.
          // pendingUri stays set — MainNavigationScreen will consume and process it in initState.
          Navigator.pushReplacementNamed(context, RoutesName.home);
        } else {
          // No notification, no deep link — go to home as normal
          Navigator.pushReplacementNamed(context, RoutesName.home);
        }
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      body: Center(
        child: TweenAnimationBuilder<double>(
          tween: Tween<double>(begin: 0.0, end: 1.0),
          duration: const Duration(milliseconds: 800),
          curve: Curves.easeIn,
          builder: (context, opacity, child) {
            return Opacity(opacity: opacity, child: child);
          },
          child: RichText(
            text: TextSpan(
              style: TextStyle(
                fontFamily: 'PlusJakartaSans',
                fontSize: 48,
                fontWeight: FontWeight.w900,
                letterSpacing: -1.0,
              ),
              children: [
                TextSpan(
                  text: 'Sell ',
                  style: TextStyle(color: AppColors.stepperTextColor),
                ),
                TextSpan(
                  text: 'it',
                  style: TextStyle(color: AppColors.titleTextColor),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
