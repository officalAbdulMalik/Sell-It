import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/features/create_ad/presentation/widgets/extraction_status_item.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class AiExtractionCard extends StatelessWidget {
  final int percent;
  final String currentStep;
  final Map<String, dynamic> statusMatrix;
  final VoidCallback? onTap;

  const AiExtractionCard({
    super.key,
    this.percent = 0,
    this.currentStep = 'AI is extracting details',
    this.statusMatrix = const {},
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    // Helper to determine status from matrix
    ExtractionStatus getStatus(String key) {
      if (!statusMatrix.containsKey(key)) return ExtractionStatus.skeleton;
      final val = statusMatrix[key];
      final valStr = val?.toString().toLowerCase();
      if (val == true || valStr == 'done' || valStr == 'completed') {
        return ExtractionStatus.done;
      }
      if (valStr == 'skeleton' || valStr == 'pending' || valStr == 'waiting') {
        return ExtractionStatus.skeleton;
      }
      return ExtractionStatus.working;
    }

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(20.sp),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Row
          Row(
            children: [
              Container(
                width: 44.sp,
                height: 44.sp,
                decoration: BoxDecoration(
                  color: const Color(0xFFEEF2FF),
                  borderRadius: BorderRadius.circular(12.r),
                ),
                child: Center(
                  child: Icon(
                    Icons.auto_awesome,
                    color: AppColors.stepperTextColor,
                    size: 22.sp,
                  ),
                ),
              ),
              SizedBox(width: 12.sp),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'AI is extracting details',
                      style: TextStyle(
                        fontFamily: 'PlusJakartaSans',
                        fontSize: 16.sp,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF1E293B),
                      ),
                    ),
                    SizedBox(height: 3.sp),
                    Text(
                      percent >= 100
                          ? 'Extraction completed'
                          : 'About ${((100 - percent) * 0.2).clamp(1, 20).toInt()} seconds remaining',
                      style: TextStyle(
                        fontFamily: 'PlusJakartaSans',
                        fontSize: 12.sp,
                        color: const Color(0xFF64748B),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                '$percent%',
                style: TextStyle(
                  fontFamily: 'PlusJakartaSans',
                  fontSize: 15.sp,
                  fontWeight: FontWeight.w700,
                  color: AppColors.stepperTextColor,
                ),
              ),
            ],
          ),
          SizedBox(height: 16.sp),
          // Global Progress Bar
          LinearProgressIndicator(
            value: percent / 100.0,
            backgroundColor: const Color(0xFFE2E8F0),
            valueColor: AlwaysStoppedAnimation<Color>(
              AppColors.stepperTextColor,
            ),
            minHeight: 5.sp,
            borderRadius: BorderRadius.circular(4.r),
          ),
          SizedBox(height: 12.sp),
          // Status Items
          ExtractionStatusItem(
            title: 'Title',
            status: getStatus('title'),
            showDivider: true,
          ),
          ExtractionStatusItem(
            title: 'Category',
            status: getStatus('category'),
            showDivider: true,
          ),
          ExtractionStatusItem(
            title: 'Condition',
            status: getStatus('condition'),
            showDivider: true,
          ),
          ExtractionStatusItem(
            title: 'Price',
            status: getStatus('price'),
            showDivider: true,
          ),
          ExtractionStatusItem(
            title: 'Description',
            status: getStatus('description'),
            showDivider: true,
          ),
          ExtractionStatusItem(
            title: 'Details',
            status: getStatus('details'),
            showDivider: true,
          ),
          ExtractionStatusItem(
            title: 'Photos',
            status: getStatus('photos'),
            showDivider: false,
          ),
        ],
      ),
    );
  }
}
