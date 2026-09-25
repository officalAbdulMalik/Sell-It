import 'package:flutter/material.dart';

class CustomRangeSliderTrackShape extends RangeSliderTrackShape {
  final double thumbRadius;

  const CustomRangeSliderTrackShape({this.thumbRadius = 12.0});

  @override
  Rect getPreferredRect({
    required RenderBox parentBox,
    required SliderThemeData sliderTheme,
    Offset offset = Offset.zero,
    bool isEnabled = false,
    bool isDiscrete = false,
  }) {
    final double trackHeight = sliderTheme.trackHeight ?? 4.0;
    final double trackLeft = offset.dx + thumbRadius;
    final double trackTop =
        offset.dy + (parentBox.size.height - trackHeight) / 2;
    final double trackWidth = parentBox.size.width - (thumbRadius * 2);
    return Rect.fromLTWH(trackLeft, trackTop, trackWidth, trackHeight);
  }

  @override
  void paint(
    PaintingContext context,
    Offset offset, {
    required RenderBox parentBox,
    required SliderThemeData sliderTheme,
    required Animation<double> enableAnimation,
    required Offset startThumbCenter,
    required Offset endThumbCenter,
    bool isEnabled = false,
    bool isDiscrete = false,
    required TextDirection textDirection,
  }) {
    final Canvas canvas = context.canvas;
    final double trackHeight = sliderTheme.trackHeight ?? 4.0;
    final double trackTop =
        offset.dy + (parentBox.size.height - trackHeight) / 2;
    final Rect fullTrackRect = Rect.fromLTWH(
      offset.dx,
      trackTop,
      parentBox.size.width,
      trackHeight,
    );

    final Paint inactivePaint = Paint()
      ..color = sliderTheme.inactiveTrackColor ?? const Color(0xFFECECEF)
      ..style = PaintingStyle.fill;

    final Paint activePaint = Paint()
      ..color = sliderTheme.activeTrackColor ?? const Color(0xFF4C6FFF)
      ..style = PaintingStyle.fill;

    // Draw full width inactive track with rounded corners
    final RRect fullRRect = RRect.fromRectAndRadius(
      fullTrackRect,
      Radius.circular(trackHeight / 2),
    );
    canvas.drawRRect(fullRRect, inactivePaint);

    // Draw active track between thumbs with rounded corners
    final Rect activeTrackRect = Rect.fromLTRB(
      startThumbCenter.dx,
      trackTop,
      endThumbCenter.dx,
      trackTop + trackHeight,
    );
    final RRect activeRRect = RRect.fromRectAndRadius(
      activeTrackRect,
      Radius.circular(trackHeight / 2),
    );
    canvas.drawRRect(activeRRect, activePaint);
  }
}

class CustomRangeSliderThumbShape extends RangeSliderThumbShape {
  final double enabledThumbRadius;

  const CustomRangeSliderThumbShape({this.enabledThumbRadius = 12.0});

  @override
  Size getPreferredSize(bool isEnabled, bool isDiscrete) {
    return Size.fromRadius(enabledThumbRadius);
  }

  @override
  void paint(
    PaintingContext context,
    Offset center, {
    required Animation<double> activationAnimation,
    required Animation<double> enableAnimation,
    bool isDiscrete = false,
    bool isEnabled = false,
    bool? isOnTop,
    required SliderThemeData sliderTheme,
    TextDirection textDirection = TextDirection.ltr,
    Thumb thumb = Thumb.start,
    bool isPressed = false,
  }) {
    final Canvas canvas = context.canvas;

    // Draw shadow: X=0, Y=1, Blur=6 (sigma=3.0), Color=#000000 at 25% opacity
    final Paint shadowPaint = Paint()
      ..color = const Color(0xFF000000).withValues(alpha: 0.25)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3.0);
    canvas.drawCircle(
      center + const Offset(0, 1),
      enabledThumbRadius,
      shadowPaint,
    );

    // Draw white thumb circle (24x24)
    final Paint thumbPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;
    canvas.drawCircle(center, enabledThumbRadius, thumbPaint);
  }
}
