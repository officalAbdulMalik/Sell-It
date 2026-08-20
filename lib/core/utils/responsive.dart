import 'package:flutter/material.dart';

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

  // Breakpoints
  static bool isMobile(BuildContext context) =>
      MediaQuery.sizeOf(context).width < 600;

  static bool isTablet(BuildContext context) =>
      MediaQuery.sizeOf(context).width >= 600 &&
      MediaQuery.sizeOf(context).width < 1100;

  static bool isDesktop(BuildContext context) =>
      MediaQuery.sizeOf(context).width >= 1100;

  /// Helper method to enable tablet mode condition only when specified for a screen.
  static bool isTabletForScreen(BuildContext context, {bool enabled = true}) {
    if (!enabled) return false;
    return isTablet(context);
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final width = size.width;
    final height = size.height;
    final String deviceType = width >= 1100
        ? 'Desktop'
        : (width >= 600 ? 'Tablet' : 'Mobile');

    debugPrint('==============================');
    debugPrint('Device Type: $deviceType');
    debugPrint('Width: $width');
    debugPrint('Height: $height');
    debugPrint('==============================');

    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth >= 1100) {
          return desktop ?? tablet ?? mobile;
        } else if (constraints.maxWidth >= 600) {
          return tablet ?? mobile;
        } else {
          return mobile;
        }
      },
    );
  }
}

/// Utility class for screen-specific tablet mode configurations
class ScreenResponsive {
  /// Check if tablet layout should be rendered for a specific screen
  static bool checkTablet(BuildContext context, {required bool enableTabletMode}) {
    if (!enableTabletMode) return false;
    return Responsive.isTablet(context);
  }
}
