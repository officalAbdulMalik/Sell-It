import 'package:cell_it/configs/color/colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:cell_it/core/utils/app_bottom_sheet.dart';
import 'package:cell_it/core/localization/app_locale.dart';

class BottomSheetItem {
  final String title;
  final String content;

  const BottomSheetItem({required this.title, required this.content});
}

class CustomSearchableBottomSheet extends StatefulWidget {
  final String title;
  final String searchHint;
  final String sectionHeader;
  final List<BottomSheetItem> items;

  const CustomSearchableBottomSheet({
    super.key,
    required this.title,
    required this.searchHint,
    required this.sectionHeader,
    required this.items,
  });

  /// Helper static method to easily show this bottom sheet anywhere in the app
  static Future<void> show({
    required BuildContext context,
    required String title,
    required String searchHint,
    required String sectionHeader,
    required List<BottomSheetItem> items,
  }) {
    return AppBottomSheet.show<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black.withValues(alpha: 0.5),
      builder: (context) => CustomSearchableBottomSheet(
        title: title,
        searchHint: searchHint,
        sectionHeader: sectionHeader,
        items: items,
      ),
    );
  }

  @override
  State<CustomSearchableBottomSheet> createState() =>
      _CustomSearchableBottomSheetState();
}

class _CustomSearchableBottomSheetState
    extends State<CustomSearchableBottomSheet> {
  final TextEditingController _searchController = TextEditingController();
  final Set<int> _expandedIndices = {};
  String _searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _toggleExpand(int index) {
    setState(() {
      if (_expandedIndices.contains(index)) {
        _expandedIndices.remove(index);
      } else {
        _expandedIndices.add(index);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;

    // Filter the items list based on search query
    final filteredItems = widget.items.where((item) {
      final query = _searchQuery.toLowerCase();
      return item.title.toLowerCase().contains(query) ||
          item.content.toLowerCase().contains(query);
    }).toList();

    return Container(
      constraints: BoxConstraints(maxHeight: screenHeight * 0.88),
      decoration: BoxDecoration(
        color: AppColors.whiteColor,
        borderRadius: BorderRadius.vertical(top: Radius.circular(32.r)),
      ),
      child: SafeArea(
        bottom: true,
        child: Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Drag Handle
              Center(
                child: Container(
                  margin: EdgeInsets.only(top: 10.sp, bottom: 14.sp),
                  width: 44.sp,
                  height: 4.sp,
                  decoration: BoxDecoration(
                    color: const Color(0xFFE2E8F0),
                    borderRadius: BorderRadius.circular(2.r),
                  ),
                ),
              ),

              // Title Row
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 16.sp),
                child: Row(
                  children: [
                    InkWell(
                      onTap: () => Navigator.pop(context),
                      borderRadius: BorderRadius.circular(24.r),
                      child: Padding(
                        padding: EdgeInsets.all(4.r),
                        child: Icon(
                          Icons.arrow_back_rounded,
                          size: 24.sp,
                          color: AppColors.titleTextColor,
                        ),
                      ),
                    ),
                    SizedBox(width: 12.sp),
                    Text(
                      widget.title,
                      style: TextStyle(
                        fontFamily: 'PlusJakartaSans',
                        fontSize: 20.sp,
                        fontWeight: FontWeight.w700,
                        color: AppColors.titleTextColor,
                      ),
                    ),
                  ],
                ),
              ),

              // Search Box
              Padding(
                padding: EdgeInsets.fromLTRB(20.sp, 16.sp, 20.sp, 16.sp),
                child: Container(
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8FAFC),
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                  child: TextField(
                    controller: _searchController,
                    onChanged: (value) {
                      setState(() {
                        _searchQuery = value;
                      });
                    },
                    style: TextStyle(
                      fontFamily: 'PlusJakartaSans',
                      fontSize: 14.sp,
                      color: AppColors.titleTextColor,
                    ),
                    decoration: InputDecoration(
                      hintText: widget.searchHint,
                      hintStyle: TextStyle(
                        fontFamily: 'PlusJakartaSans',
                        fontSize: 14.sp,
                        color: const Color(0xFF94A3B8),
                      ),
                      prefixIcon: Icon(
                        Icons.search_rounded,
                        size: 20.sp,
                        color: const Color(0xFF94A3B8),
                      ),
                      suffixIcon: _searchQuery.isNotEmpty
                          ? GestureDetector(
                              onTap: () {
                                _searchController.clear();
                                setState(() {
                                  _searchQuery = '';
                                });
                              },
                              child: Icon(
                                Icons.clear_rounded,
                                size: 18.sp,
                                color: const Color(0xFF94A3B8),
                              ),
                            )
                          : null,
                      border: InputBorder.none,
                      contentPadding: EdgeInsets.symmetric(vertical: 12.sp),
                    ),
                  ),
                ),
              ),

              // Divider (Faint border under search)
              Container(height: 1.sp, color: const Color(0xFFF1F5F9)),

              // Section Header
              Padding(
                padding: EdgeInsets.fromLTRB(20.sp, 20.sp, 20.sp, 12.sp),
                child: Text(
                  widget.sectionHeader,
                  style: TextStyle(
                    fontFamily: 'PlusJakartaSans',
                    fontSize: 22.sp,
                    fontWeight: FontWeight.w800,
                    color: AppColors.titleTextColor,
                  ),
                ),
              ),

              // Scrollable FAQ List
              if (filteredItems.isNotEmpty)
                Expanded(
                  child: ListView.builder(
                    padding: EdgeInsets.fromLTRB(20.sp, 0, 20.sp, 16.sp),
                    itemCount: filteredItems.length,
                    itemBuilder: (context, index) {
                      final item = filteredItems[index];
                      // Find real index to map expansion state correctly when filtered
                      final realIndex = widget.items.indexOf(item);

                      return _BottomSheetCard(
                        item: item,
                        isExpanded: _expandedIndices.contains(realIndex),
                        onTap: () => _toggleExpand(realIndex),
                      );
                    },
                  ),
                )
              else
                Expanded(
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.search_off_rounded,
                          size: 48.sp,
                          color: const Color(0xFF94A3B8),
                        ),
                        SizedBox(height: 12.sp),
                        Text(
                          context.l10n.noResultsFound,
                          style: TextStyle(
                            fontFamily: 'PlusJakartaSans',
                            fontSize: 15.sp,
                            fontWeight: FontWeight.w600,
                            color: const Color(0xFF64748B),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BottomSheetCard extends StatefulWidget {
  final BottomSheetItem item;
  final bool isExpanded;
  final VoidCallback onTap;

  const _BottomSheetCard({
    required this.item,
    required this.isExpanded,
    required this.onTap,
  });

  @override
  State<_BottomSheetCard> createState() => _BottomSheetCardState();
}

class _BottomSheetCardState extends State<_BottomSheetCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _iconTurns;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 200),
      vsync: this,
    );
    _iconTurns = Tween<double>(
      begin: 0.0,
      end: 0.25,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeIn));
    if (widget.isExpanded) {
      _controller.value = 1.0;
    }
  }

  @override
  void didUpdateWidget(covariant _BottomSheetCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isExpanded != oldWidget.isExpanded) {
      if (widget.isExpanded) {
        _controller.forward();
      } else {
        _controller.reverse();
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      margin: EdgeInsets.only(bottom: 12.sp),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12.r),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: widget.onTap,
            child: Padding(
              padding: EdgeInsets.all(16.r),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          widget.item.title,
                          style: TextStyle(
                            fontFamily: 'PlusJakartaSans',
                            fontSize: 15.sp,
                            fontWeight: FontWeight.w600,
                            color: AppColors.titleTextColor,
                            height: 1.3,
                          ),
                        ),
                      ),
                      SizedBox(width: 8.sp),
                      RotationTransition(
                        turns: _iconTurns,
                        child: Icon(
                          Icons.chevron_right_rounded,
                          size: 20.sp,
                          color: const Color(0xFF1E293B),
                        ),
                      ),
                    ],
                  ),
                  AnimatedCrossFade(
                    firstChild: const SizedBox.shrink(),
                    secondChild: Padding(
                      padding: EdgeInsets.only(top: 12.sp),
                      child: Text(
                        widget.item.content,
                        style: TextStyle(
                          fontFamily: 'PlusJakartaSans',
                          fontSize: 13.5.sp,
                          fontWeight: FontWeight.w500,
                          color: const Color(0xFF64748B),
                          height: 1.4,
                        ),
                      ),
                    ),
                    crossFadeState: widget.isExpanded
                        ? CrossFadeState.showSecond
                        : CrossFadeState.showFirst,
                    duration: const Duration(milliseconds: 180),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
