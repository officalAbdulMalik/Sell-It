import 'dart:io';

import 'package:cell_it/configs/app_images/app_images.dart';
import 'package:cell_it/core/services/image_upload_service.dart';
import 'package:cell_it/core/utils/responsive.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:image_picker/image_picker.dart';

class ReviewImageCarousel extends StatefulWidget {
  /// Initial network URLs coming from the AI analysis.
  final List<String> images;

  /// Called whenever the committed (uploaded) image list changes.
  final ValueChanged<List<String>>? onImagesChanged;

  const ReviewImageCarousel({
    super.key,
    this.images = const [],
    this.onImagesChanged,
  });

  @override
  State<ReviewImageCarousel> createState() => _ReviewImageCarouselState();
}

// Each slot in the carousel.
class _ImageSlot {
  /// Local file path shown immediately after picking.
  final String localPath;

  /// Cloudinary URL once upload finishes (null while uploading).
  String? remoteUrl;

  /// True if upload failed.
  bool failed = false;

  _ImageSlot({required this.localPath, this.remoteUrl});

  /// The URL to expose to the parent — remote if done, local while uploading.
  String get effectiveUrl => remoteUrl ?? localPath;
}

class _ReviewImageCarouselState extends State<ReviewImageCarousel> {
  late List<_ImageSlot> _slots;

  @override
  void initState() {
    super.initState();
    // Seed from initial network URLs — treat them as already uploaded.
    _slots = widget.images
        .map((url) => _ImageSlot(localPath: url, remoteUrl: url))
        .toList();
  }

  // ─── Helpers ────────────────────────────────────────────────────────────────

  Future<void> _pickAndUpload() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: ImageSource.gallery);
    if (picked == null || !mounted) return;

    String? ext;
    if (picked.name.contains('.')) {
      ext = picked.name.split('.').last.toLowerCase();
    }
    
    // Check extension only if it exists, since ImagePicker already restricts to images.
    // Allow HEIC/HEIF which are common on modern devices.
    if (ext != null && !['jpg', 'jpeg', 'png', 'gif', 'webp', 'bmp', 'heic', 'heif'].contains(ext)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Invalid file format. Only image files are supported.'),
        ),
      );
      return;
    }

    final slot = _ImageSlot(localPath: picked.path);
    setState(() => _slots.add(slot));

    // Upload silently in the background — no spinner shown.
    try {
      final url = await ImageUploadService.upload(
        File(picked.path),
        filename: picked.name,
      );
      if (!mounted) return;
      setState(() => slot.remoteUrl = url);
    } catch (e) {
      if (!mounted) return;
      setState(() => slot.failed = true);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Upload failed: ${e.toString()}')));
    }

    _notifyParent();
  }

  void _deleteSlot(int index) {
    setState(() => _slots.removeAt(index));
    _notifyParent();
  }

  void _notifyParent() {
    widget.onImagesChanged?.call(_slots.map((s) => s.effectiveUrl).toList());
  }

  // ─── Build ──────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    if (Responsive.isTablet(context)) {
      return LayoutBuilder(
        builder: (context, constraints) {
          final spacing = 12.w;
          final itemWidth = (constraints.maxWidth - spacing) / 2;
          return Wrap(
            spacing: spacing,
            runSpacing: 12.h,
            children: List.generate(_slots.length + 1, (index) {
              if (index == _slots.length) {
                return _AddImageTile(onTap: _pickAndUpload, width: itemWidth);
              }
              final slot = _slots[index];
              return _ImageTile(
                slot: slot,
                onDelete: () => _deleteSlot(index),
                width: itemWidth,
              );
            }),
          );
        },
      );
    }

    return SizedBox(
      height: 120.h,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: _slots.length + 1,
        itemBuilder: (context, index) {
          if (index == _slots.length) {
            return _AddImageTile(onTap: _pickAndUpload);
          }
          final slot = _slots[index];
          return _ImageTile(slot: slot, onDelete: () => _deleteSlot(index));
        },
      ),
    );
  }
}

// ─── Image tile ───────────────────────────────────────────────────────────────

class _ImageTile extends StatelessWidget {
  final _ImageSlot slot;
  final VoidCallback onDelete;
  final double? width;

  const _ImageTile({required this.slot, required this.onDelete, this.width});

  @override
  Widget build(BuildContext context) {
    final isNetworkUrl = slot.localPath.startsWith('http');
    final actualWidth = width ?? 150.w;
    final actualHeight = width ?? 150.h; // keep it square if width is provided

    return Container(
      width: actualWidth,
      height: actualHeight,
      margin: width == null ? EdgeInsets.only(right: 7.w) : null,
      child: Stack(
        children: [
          // Image (local or network)
          ClipRRect(
            borderRadius: BorderRadius.circular(10.r),
            child: SizedBox(
              width: actualWidth,
              height: actualHeight,
              child: isNetworkUrl
                  ? Image.network(
                      slot.localPath,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => _brokenImage(),
                    )
                  : Image.file(
                      File(slot.localPath),
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => _brokenImage(),
                    ),
            ),
          ),

          // Subtle failed overlay
          if (slot.failed)
            ClipRRect(
              borderRadius: BorderRadius.circular(12.r),
              child: Container(
                width: actualWidth,
                height: actualHeight,
                color: Colors.black.withOpacity(0.35),
                child: Icon(
                  Icons.cloud_off_rounded,
                  color: Colors.white,
                  size: 22.sp,
                ),
              ),
            ),

          // Delete button — top right
          Positioned(
            top: 6.h,
            right: 6.w,
            child: GestureDetector(
              onTap: onDelete,
              child: Image.asset(
                AppImages.deleteIcon,
                height: 25.h,
                width: 25.w,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _brokenImage() => Container(
    color: const Color(0xFFE2E8F0),
    child: const Icon(Icons.broken_image_outlined, color: Colors.grey),
  );
}

// ─── "+" add tile with dashed border ─────────────────────────────────────────

class _AddImageTile extends StatelessWidget {
  final VoidCallback onTap;
  final double? width;

  const _AddImageTile({required this.onTap, this.width});

  @override
  Widget build(BuildContext context) {
    final actualWidth = width ?? 150.w;
    final actualHeight = width ?? 150.h; // keep it square

    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: actualWidth,
        height: actualHeight,
        color: Color(0xffEDF1FF),
        margin: width == null ? EdgeInsets.only(right: 7.w) : null,
        child: CustomPaint(
          painter: _DashedBorderPainter(
            borderRadius: 12.r,
            color: const Color(0xFF4C6FFF),
            dashWidth: 6,
            dashSpace: 4,
            strokeWidth: 1.8,
          ),
          child: Center(
            child: Container(
              width: 50.w,
              height: 50.w,
              decoration: const BoxDecoration(
                color: Color(0xFF4C6FFF),
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.add_rounded, color: Colors.white, size: 28.sp),
            ),
          ),
        ),
      ),
    );
  }
}

// ─── Dashed border painter ────────────────────────────────────────────────────

class _DashedBorderPainter extends CustomPainter {
  final double borderRadius;
  final Color color;
  final double dashWidth;
  final double dashSpace;
  final double strokeWidth;

  const _DashedBorderPainter({
    required this.borderRadius,
    required this.color,
    required this.dashWidth,
    required this.dashSpace,
    required this.strokeWidth,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke;

    final rrect = RRect.fromRectAndRadius(
      Rect.fromLTWH(
        strokeWidth / 2,
        strokeWidth / 2,
        size.width - strokeWidth,
        size.height - strokeWidth,
      ),
      Radius.circular(borderRadius),
    );

    final path = Path()..addRRect(rrect);

    for (final metric in path.computeMetrics()) {
      double distance = 0;
      while (distance < metric.length) {
        canvas.drawPath(
          metric.extractPath(distance, distance + dashWidth),
          paint,
        );
        distance += dashWidth + dashSpace;
      }
    }
  }

  @override
  bool shouldRepaint(_DashedBorderPainter old) =>
      old.color != color ||
      old.dashWidth != dashWidth ||
      old.dashSpace != dashSpace;
}
