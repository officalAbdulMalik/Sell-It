import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/configs/styles/app_text_styles.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:cell_it/features/create_ad/data/models/analyze_video_response_model.dart';

class AdPreviewDetailsTab extends StatefulWidget {
  final AnalyzeVideoResponseModel data;

  const AdPreviewDetailsTab({super.key, required this.data});

  @override
  State<AdPreviewDetailsTab> createState() => _AdPreviewDetailsTabState();
}

class _AdPreviewDetailsTabState extends State<AdPreviewDetailsTab> {
  bool _showAll = false;

  List<Widget> _buildFields() {
    final List<Widget> list = [];

    if (widget.data.brand.isNotEmpty) {
      list.add(_DetailRow(label: 'Brand', value: widget.data.brand));
    }
    if (widget.data.model.isNotEmpty) {
      list.add(_DetailRow(label: 'Model', value: widget.data.model));
    }
    if (widget.data.year.isNotEmpty) {
      list.add(_DetailRow(label: 'Year', value: widget.data.year));
    }
    if (widget.data.processor.isNotEmpty) {
      list.add(_DetailRow(label: 'Processor', value: widget.data.processor));
    }
    if (widget.data.memory.isNotEmpty) {
      list.add(_DetailRow(label: 'Memory', value: widget.data.memory));
    }
    if (widget.data.storage.isNotEmpty) {
      list.add(_DetailRow(label: 'Storage', value: widget.data.storage));
    }

    for (var f in widget.data.additionalFields) {
      if (f.label.isNotEmpty && f.value.isNotEmpty) {
        list.add(_DetailRow(label: f.label, value: f.value));
      }
    }

    list.add(
      _DetailRow(
        label: 'Retail Price',
        value: 'Rs ${widget.data.estimatedMarketPrice}',
      ),
    );

    final List<Widget> visibleList = _showAll ? list : list.take(5).toList();

    final List<Widget> result = [];
    for (int i = 0; i < visibleList.length; i++) {
      result.add(visibleList[i]);
      if (i < visibleList.length - 1) {
        result.add(
          Divider(
            color: Colors.grey.withValues(alpha: 0.2),
            height: 1,
            thickness: 1,
          ),
        );
      }
    }
    return result;
  }

  @override
  Widget build(BuildContext context) {
    final fields = _buildFields();

    final List<Widget> allFieldsList = [];
    if (widget.data.brand.isNotEmpty) allFieldsList.add(const SizedBox());
    if (widget.data.model.isNotEmpty) allFieldsList.add(const SizedBox());
    if (widget.data.year.isNotEmpty) allFieldsList.add(const SizedBox());
    if (widget.data.processor.isNotEmpty) allFieldsList.add(const SizedBox());
    if (widget.data.memory.isNotEmpty) allFieldsList.add(const SizedBox());
    if (widget.data.storage.isNotEmpty) allFieldsList.add(const SizedBox());
    for (var f in widget.data.additionalFields) {
      if (f.label.isNotEmpty && f.value.isNotEmpty) {
        allFieldsList.add(const SizedBox());
      }
    }
    allFieldsList.add(const SizedBox()); // Retail Price
    final int totalFieldsCount = allFieldsList.length;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(vertical: 8.h),
      decoration: BoxDecoration(
        color: AppColors.whiteColor,
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ...fields,
          if (totalFieldsCount > 5) ...[
            SizedBox(height: 12.h),
            GestureDetector(
              onTap: () {
                setState(() {
                  _showAll = !_showAll;
                });
              },
              child: Center(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      _showAll
                          ? 'Show less'
                          : 'Show all $totalFieldsCount fields',
                      style: AppTextStyles.buttonText2.copyWith(
                        color: AppColors.stepperTextColor,
                        fontSize: 12.sp,
                      ),
                    ),
                    Icon(
                      _showAll
                          ? Icons.keyboard_arrow_up
                          : Icons.keyboard_arrow_down,
                      color: AppColors.stepperTextColor,
                      size: 16.sp,
                    ),
                  ],
                ),
              ),
            ),
          ],
          SizedBox(height: 12.h),
        ],
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final String label;
  final String value;

  const _DetailRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 16.h, horizontal: 16.w),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                fontFamily: 'PlusJakartaSans',
                fontSize: 13.sp,
                fontWeight: FontWeight.w700,
                color: AppColors.blackTextColor,
              ),
            ),
          ),
          Expanded(
            flex: 2,
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: TextStyle(
                fontFamily: 'PlusJakartaSans',
                fontSize: 13.sp,
                fontWeight: FontWeight.w600,
                color: AppColors.stepperTextColor,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
