import 'dart:async';
import 'package:flutter/material.dart';
import '../../../../../configs/color/colors.dart';
import '../../../../../configs/routes/routes_name.dart';
import '../../../../../core/constants/local/token_manager.dart';
import '../../../../../core/services/notification_service.dart';


class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();

    Timer(const Duration(seconds: 3), () async {
      if (mounted) {
        final pending = NotificationService.pendingNotificationData;

        if (pending != null) {
          NotificationService.pendingNotificationData = null; // consume it
          final type = pending['type']?.toString();

          if (type == 'CHAT') {
            // Navigate to the Chat tab (index 1) instead of Home (index 0)
            // so pressing back lands on the chat inbox, not home feed
            Navigator.pushReplacementNamed(
              context,
              RoutesName.home,
              arguments: {'initialIndex': 1},
            );
          } else {
            Navigator.pushReplacementNamed(context, RoutesName.home);
          }

          // Wait for the navigator to be ready, then push the screen
          WidgetsBinding.instance.addPostFrameCallback((_) async {
            await NotificationService().handleNotificationNavigation(pending);
          });
        } else {
          // No notification — go to home as normal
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
