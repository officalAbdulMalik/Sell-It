import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:cell_it/core/utils/share_helper.dart';
import 'package:cell_it/features/home/domain/entities/home_product_data.dart';
import 'package:cell_it/core/localization/app_locale.dart';

/// Share and favorite buttons bar for tablet view.
class TabletShareBar extends StatelessWidget {
  final HomeProductData product;

  const TabletShareBar({super.key, required this.product});

  @override
  Widget build(BuildContext context) {
    final deepLink = 'cellit://ad/${product.id}';
    final shareText = context.l10n.shareListingNoConditionText(
      '${product.title}',
      '${product.price}',
      deepLink,
    );

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        // 1. Copy Link
        GestureDetector(
          onTap: () {
            Clipboard.setData(ClipboardData(text: deepLink));
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(context.l10n.linkCopied),
                duration: Duration(seconds: 2),
              ),
            );
          },
          child: Container(
            width: 32.sp,
            height: 32.sp,
            decoration: const BoxDecoration(
              color: Color(0xFFEFF4FF),
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: Icon(
              Icons.link_rounded,
              size: 17.sp,
              color: const Color(0xFF3B82F6),
            ),
          ),
        ),
        SizedBox(width: 7.sp),

        // 2. WhatsApp
        GestureDetector(
          onTap: () async {
            final uri = Uri.parse(
              'whatsapp://send?text=${Uri.encodeComponent(shareText)}',
            );
            final fallbackUri = Uri.parse(
              'https://api.whatsapp.com/send?text=${Uri.encodeComponent(shareText)}',
            );
            try {
              if (await canLaunchUrl(uri)) {
                await launchUrl(uri, mode: LaunchMode.externalApplication);
              } else if (await canLaunchUrl(fallbackUri)) {
                await launchUrl(
                  fallbackUri,
                  mode: LaunchMode.externalApplication,
                );
              }
            } catch (_) {}
          },
          child: Container(
            width: 32.sp,
            height: 32.sp,
            decoration: const BoxDecoration(
              color: Color(0xFF25D366),
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: Icon(
              Icons.chat_bubble_rounded,
              size: 15.sp,
              color: Colors.white,
            ),
          ),
        ),
        SizedBox(width: 7.sp),

        // 3. Facebook
        GestureDetector(
          onTap: () async {
            final uri = Uri.parse(
              'https://www.facebook.com/sharer/sharer.php?u=${Uri.encodeComponent(deepLink)}',
            );
            try {
              if (await canLaunchUrl(uri)) {
                await launchUrl(uri, mode: LaunchMode.externalApplication);
              }
            } catch (_) {}
          },
          child: Container(
            width: 32.sp,
            height: 32.sp,
            decoration: const BoxDecoration(
              color: Color(0xFF1877F2),
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: Text(
              'f',
              style: TextStyle(
                fontSize: 18.sp,
                fontWeight: FontWeight.w900,
                color: Colors.white,
                fontFamily: 'Roboto',
              ),
            ),
          ),
        ),
        SizedBox(width: 7.sp),

        // 4. X (Twitter)
        GestureDetector(
          onTap: () async {
            final uri = Uri.parse(
              'https://twitter.com/intent/tweet?text=${Uri.encodeComponent(shareText)}',
            );
            try {
              if (await canLaunchUrl(uri)) {
                await launchUrl(uri, mode: LaunchMode.externalApplication);
              }
            } catch (_) {}
          },
          child: Container(
            width: 32.sp,
            height: 32.sp,
            decoration: const BoxDecoration(
              color: Colors.black,
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: Text(
              '𝕏',
              style: TextStyle(
                fontSize: 14.sp,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ),
        ),
        SizedBox(width: 7.sp),

        // 5. Email
        GestureDetector(
          onTap: () async {
            final uri = Uri.parse(
              'mailto:?subject=${Uri.encodeComponent(context.l10n.shareListingEmailSubject('${product.title}'))}&body=${Uri.encodeComponent(shareText)}',
            );
            try {
              if (await canLaunchUrl(uri)) {
                await launchUrl(uri);
              }
            } catch (_) {}
          },
          child: Container(
            width: 32.sp,
            height: 32.sp,
            decoration: const BoxDecoration(
              color: Color(0xFFE2E8F0),
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: Icon(
              Icons.mail_outline_rounded,
              size: 15.sp,
              color: const Color(0xFF1E293B),
            ),
          ),
        ),
        SizedBox(width: 7.sp),

        // 6. Native Share / Close
        Builder(
          builder: (shareContext) => GestureDetector(
            onTap: () {
              final box = shareContext.findRenderObject() as RenderBox?;
              Rect? origin;
              if (box != null && box.hasSize) {
                origin = box.localToGlobal(Offset.zero) & box.size;
              }
              ShareHelper.shareAd(
                context: shareContext,
                imageUrl: product.imageUrl,
                text: shareText,
                sharePositionOrigin: origin,
              );
            },
            child: Container(
              width: 32.sp,
              height: 32.sp,
              decoration: const BoxDecoration(
                color: Color(0xFF0F172A),
                shape: BoxShape.circle,
              ),
              alignment: Alignment.center,
              child: Icon(
                Icons.close_rounded,
                size: 15.sp,
                color: Colors.white,
              ),
            ),
          ),
        ),
        SizedBox(width: 7.sp),

        // 7. Favorite Heart
        Container(
          width: 32.sp,
          height: 32.sp,
          decoration: const BoxDecoration(
            color: Color(0xFFE0E7FF),
            shape: BoxShape.circle,
          ),
          alignment: Alignment.center,
          child: Icon(
            Icons.favorite_border_rounded,
            color: const Color(0xFF6366F1),
            size: 16.sp,
          ),
        ),
      ],
    );
  }
}
