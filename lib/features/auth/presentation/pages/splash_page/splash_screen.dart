import 'dart:async';
import 'package:flutter/material.dart';
import '../../../../../configs/color/colors.dart';
import '../../../../../configs/routes/routes_name.dart';
import '../../../../../core/constants/local/token_manager.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();

    Timer(const Duration(seconds: 3), () {
      if (mounted) {
        if (TokenManager.instance.hasToken()) {
          // Already logged in → go straight to home
          Navigator.pushReplacementNamed(context, RoutesName.home);
        } else {
          // Not logged in → go to login
          Navigator.pushReplacementNamed(context, RoutesName.login);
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
            return Opacity(
              opacity: opacity,
              child: child,
            );
          },
          child: RichText(
            text: const TextSpan(
              style: TextStyle(
                fontFamily: 'PlusJakartaSans',
                fontSize: 48,
                fontWeight: FontWeight.w900,
                letterSpacing: -1.0,
              ),
              children: [
                TextSpan(
                  text: 'Sell ',
                  style: TextStyle(
                    color: AppColors.primaryColor,
                  ),
                ),
                TextSpan(
                  text: 'it',
                  style: TextStyle(
                    color: AppColors.titleTextColor,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
