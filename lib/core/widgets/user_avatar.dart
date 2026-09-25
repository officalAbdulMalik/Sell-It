import 'dart:io';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:cell_it/core/constants/api_url.dart';
import 'package:flutter/material.dart';

/// A circular user avatar widget that displays a profile picture if available,
/// or falls back to a clean grey user icon placeholder when no picture is set.
class UserAvatar extends StatelessWidget {
  final String? imageUrl;
  final File? imageFile;
  final double radius;
  final Color? backgroundColor;
  final Color? iconColor;

  const UserAvatar({
    super.key,
    this.imageUrl,
    this.imageFile,
    this.radius = 30.0,
    this.backgroundColor,
    this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    final bg = backgroundColor ?? const Color(0xFFE5E7EB);
    final fg = iconColor ?? const Color(0xFF9CA3AF);
    final size = radius * 2;

    if (imageFile != null) {
      return ClipOval(
        child: Image.file(
          imageFile!,
          width: size,
          height: size,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => _buildPlaceholder(bg, fg, size),
        ),
      );
    }

    final hasNetworkImage =
        imageUrl != null && imageUrl!.trim().isNotEmpty;
    if (hasNetworkImage) {
      final resolved = ApiUrl.resolveUrl(imageUrl!.trim());
      return ClipOval(
        child: CachedNetworkImage(
          imageUrl: resolved,
          width: size,
          height: size,
          fit: BoxFit.cover,
          placeholder: (_, __) => _buildPlaceholder(bg, fg, size),
          errorWidget: (_, __, ___) => _buildPlaceholder(bg, fg, size),
        ),
      );
    }

    return _buildPlaceholder(bg, fg, size);
  }

  Widget _buildPlaceholder(Color bg, Color fg, double size) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: bg,
        shape: BoxShape.circle,
      ),
      child: Center(
        child: Icon(
          Icons.person_rounded,
          size: radius * 1.15,
          color: fg,
        ),
      ),
    );
  }
}
