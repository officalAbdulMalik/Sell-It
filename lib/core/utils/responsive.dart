import 'package:flutter/material.dart';
import 'dart:developer' as logger;

class Responsive extends StatelessWidget {
  final Widget mobile;
  final Widget? tablet;
  final Widget? desktop;

  const Responsive({
    super.key,
    required this.mobile,
    this.tablet,
    this.desktop,
  });

  // This isMobile, isTablet, isDesktop help us later
  static bool isMobile(BuildContext context) =>
      MediaQuery.sizeOf(context).width < 600;

  static bool isTablet(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    return width >= 600 && width < 1100;
  }

  static bool isDesktop(BuildContext context) =>
      MediaQuery.sizeOf(context).width >= 1100;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        // If our width is more than 1100 then we consider it a desktop
        if (constraints.maxWidth >= 1100) {
          return desktop ?? tablet ?? mobile;
        }
        // If width it less then 1100 and more then 600 we consider it as tablet
        else if (constraints.maxWidth >= 600) {
          return tablet ?? mobile;
        }
        // Or less then that we called it mobile
        else {
          return mobile;
        }
      },
    );
  }
}
