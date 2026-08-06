import 'package:cell_it/core/utils/responsive.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class AppBottomSheet {
  static Future<T?> show<T>({
    required BuildContext context,
    required WidgetBuilder builder,
    Color? backgroundColor,
    double? elevation,
    ShapeBorder? shape,
    Clip? clipBehavior,
    BoxConstraints? constraints,
    Color? barrierColor,
    bool isScrollControlled = false,
    bool useRootNavigator = false,
    bool isDismissible = true,
    bool enableDrag = true,
    bool? showDragHandle,
    bool useSafeArea = false,
    RouteSettings? routeSettings,
    AnimationController? transitionAnimationController,
    Offset? anchorPoint,
  }) {
    if (Responsive.isTablet(context)) {
      return showDialog<T>(
        context: context,
        useRootNavigator: useRootNavigator,
        barrierDismissible: isDismissible,
        barrierColor: barrierColor ?? Colors.black54,
        routeSettings: routeSettings,
        builder: (context) {
          return Dialog(
            backgroundColor: backgroundColor ?? Colors.white,
            shape:
                shape ??
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            clipBehavior: clipBehavior ?? Clip.none,
            elevation: elevation,
            insetPadding: EdgeInsets.symmetric(
              horizontal: 142.w,
              vertical: 24.h,
            ),
            child: ConstrainedBox(
              constraints:
                  constraints ??
                  BoxConstraints(
                    minWidth: double.infinity,
                    maxHeight: MediaQuery.of(context).size.height * 0.85,
                  ),
              child: builder(context),
            ),
          );
        },
      );
    } else {
      return showModalBottomSheet<T>(
        context: context,
        builder: builder,
        backgroundColor: backgroundColor,
        elevation: elevation,
        shape: shape,
        clipBehavior: clipBehavior,
        constraints: constraints,
        barrierColor: barrierColor,
        isScrollControlled: isScrollControlled,
        useRootNavigator: useRootNavigator,
        isDismissible: isDismissible,
        enableDrag: enableDrag,
        showDragHandle: showDragHandle,
        useSafeArea: useSafeArea,
        routeSettings: routeSettings,
        transitionAnimationController: transitionAnimationController,
        anchorPoint: anchorPoint,
      );
    }
  }
}
