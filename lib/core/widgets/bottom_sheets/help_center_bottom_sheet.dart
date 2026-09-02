import 'package:cell_it/configs/app_images/app_images.dart';
import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/configs/styles/app_text_styles.dart';
import 'package:cell_it/core/utils/auth_gate.dart';
import 'package:cell_it/core/widgets/bottom_sheets/chat_bot_bottom_sheet.dart';
import 'package:cell_it/core/widgets/bottom_sheets/contact_support_bottom_sheet.dart';
import 'package:cell_it/features/home/presentation/widgets/custom_search_text_field.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:cell_it/core/utils/app_bottom_sheet.dart';

import 'package:cell_it/core/utils/responsive.dart';

class HelpCenterBottomSheet extends StatefulWidget {
  const HelpCenterBottomSheet({super.key});

  @override
  State<HelpCenterBottomSheet> createState() => _HelpCenterBottomSheetState();
}

class _HelpCenterBottomSheetState extends State<HelpCenterBottomSheet> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _searchController.addListener(() {
      setState(() {
        _searchQuery = _searchController.text;
      });
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  static final List<Map<String, String>> _faqs = [
    {
      'question': 'How fast can I start selling on the platform?',
      'answer':
          'Most sellers can set up their AI marketplace profile and list their first products within an hour. Larger AI tools or custom integrations may take a couple of days depending on setup complexity and verification requirements.',
    },
    {
      'question': 'What support do I get as a seller?',
      'answer':
          'We offer 24/7 dedicated support via chat and email for all sellers, along with a comprehensive knowledge base.',
    },
    {
      'question': 'Can I track my sales and customer activity?',
      'answer':
          'Yes, you have access to a complete dashboard with analytics covering sales, views, and customer interactions.',
    },
    {
      'question': 'What happens if my AI product is not approved?',
      'answer':
          'You will receive detailed feedback on what needs to be changed. Once updated, you can resubmit for review.',
    },
    {
      'question': 'What types of AI products can I sell?',
      'answer':
          'You can sell AI models, prompts, datasets, custom APIs, and AI-powered plugins or software.',
    },
    {
      'question': 'Do you support secure payments and digital delivery?',
      'answer':
          'Yes, we use industry-standard encryption for payments and automatically handle digital delivery securely.',
    },
  ];

  List<Map<String, String>> get _filteredFaqs {
    if (_searchQuery.isEmpty) return _faqs;
    return _faqs.where((faq) {
      return faq['question']!.toLowerCase().contains(
            _searchQuery.toLowerCase(),
          ) ||
          faq['answer']!.toLowerCase().contains(_searchQuery.toLowerCase());
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final isTablet = Responsive.isTablet(context);
    final filteredFaqs = _filteredFaqs;

    final sheetContent = Container(
      decoration: BoxDecoration(
        color: AppColors.whiteColor,
        borderRadius: isTablet
            ? BorderRadius.circular(28.r)
            : BorderRadius.vertical(top: Radius.circular(38.r)),
        boxShadow: isTablet
            ? [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.12),
                  blurRadius: 32,
                  offset: const Offset(0, 12),
                ),
              ]
            : null,
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (!isTablet) ...[
            SizedBox(height: 5.sp),
            Center(
              child: Container(
                width: 36.sp,
                height: 5.sp,
                decoration: BoxDecoration(
                  color: const Color(0xFFE2E8F0),
                  borderRadius: BorderRadius.circular(100.r),
                ),
              ),
            ),
          ],
          _buildHeader(context),
          Flexible(child: _buildBody(context, filteredFaqs)),
        ],
      ),
    );

    if (isTablet) {
      final screenSize = MediaQuery.of(context).size;
      final double dialogWidth = (screenSize.width * 0.78).clamp(480.0, 750.0);
      final double dialogHeight = (screenSize.height * 0.84).clamp(580.0, 850.0);

      return GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => Navigator.pop(context),
        child: Material(
          color: Colors.transparent,
          child: Center(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
              child: Container(
                width: dialogWidth,
                height: dialogHeight,
                margin: EdgeInsets.symmetric(
                  horizontal: 16.sp,
                  vertical: 16.sp,
                ),
                child: sheetContent,
              ),
            ),
          ),
        ),
      );
    }

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => Navigator.pop(context),
      child: Padding(
        padding: EdgeInsets.only(top: 54.sp),
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
          child: SizedBox(
            height: double.infinity,
            width: double.infinity,
            child: sheetContent,
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    final isTablet = Responsive.isTablet(context);

    if (isTablet) {
      return Padding(
        padding: EdgeInsets.fromLTRB(24.sp, 24.sp, 24.sp, 0),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Help Center',
                  style: TextStyle(
                    fontFamily: 'PlusJakartaSans',
                    fontSize: 18.sp,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF1E293B),
                  ),
                ),
                GestureDetector(
                  onTap: () => Navigator.pop(context),
                  child: Container(
                    width: 32.sp,
                    height: 32.sp,
                    decoration: const BoxDecoration(
                      color: Color(0xFFF1F5F9),
                      shape: BoxShape.circle,
                    ),
                    alignment: Alignment.center,
                    child: Icon(
                      Icons.close_rounded,
                      size: 16.sp,
                      color: const Color(0xFF64748B),
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 16.sp),
            Container(
              height: 44.sp,
              decoration: BoxDecoration(
                color: const Color(0xFFF8FAFC),
                borderRadius: BorderRadius.circular(12.r),
              ),
              padding: EdgeInsets.symmetric(horizontal: 14.sp),
              child: Row(
                children: [
                  Icon(
                    Icons.search_rounded,
                    size: 18.sp,
                    color: const Color(0xFF94A3B8),
                  ),
                  SizedBox(width: 10.sp),
                  Expanded(
                    child: TextField(
                      controller: _searchController,
                      style: TextStyle(
                        fontFamily: 'PlusJakartaSans',
                        fontSize: 14.sp,
                        color: const Color(0xFF1E293B),
                      ),
                      decoration: InputDecoration(
                        isDense: true,
                        contentPadding: EdgeInsets.zero,
                        border: InputBorder.none,
                        hintText: 'Search topics',
                        hintStyle: TextStyle(
                          fontFamily: 'PlusJakartaSans',
                          fontSize: 14.sp,
                          color: const Color(0xFF94A3B8),
                        ),
                      ),
                    ),
                  ),
                  if (_searchController.text.isNotEmpty)
                    GestureDetector(
                      onTap: () {
                        _searchController.clear();
                      },
                      child: Icon(
                        Icons.close,
                        size: 16.sp,
                        color: const Color(0xFF94A3B8),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      );
    }

    return Container(
      padding: EdgeInsets.fromLTRB(16.sp, 5.sp, 20.sp, 16.sp),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: Color(0xFFF1F5F9))),
      ),
      child: Column(
        children: [
          SizedBox(height: 20.sp),
          Row(
            children: [
              const BackIconWidget(),
              SizedBox(width: 12.sp),
              Text('Help Center', style: AppTextStyles.labelText1),
            ],
          ),
          SizedBox(height: 27.sp),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 8.sp),
            child: CustomSearchTextField(
              height: 48.sp,
              hasShadow: false,
              imagePath: AppImages.searchIcon,
              searchController: _searchController,
              fillColor: AppColors.bgColor,
              hintText: "Search topics",
            ),
          ),
          SizedBox(height: 25.sp),
        ],
      ),
    );
  }

  Widget _buildBody(BuildContext context, List<Map<String, String>> faqs) {
    final isTablet = Responsive.isTablet(context);

    if (faqs.isEmpty && _searchQuery.isNotEmpty) {
      return ListView(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        padding: EdgeInsets.fromLTRB(
          isTablet ? 24.sp : 20.sp,
          isTablet ? 20.sp : 24.sp,
          isTablet ? 24.sp : 20.sp,
          24.sp,
        ),
        children: [
          SizedBox(height: isTablet ? 30.sp : 50.sp),
          Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  height: isTablet ? 70.sp : 80.sp,
                  width: isTablet ? 70.sp : 80.sp,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.bgColor,
                  ),
                  child: Image.asset(
                    AppImages.notfound,
                    height: isTablet ? 40.sp : 48.sp,
                    width: isTablet ? 40.sp : 48.sp,
                  ),
                ),
                SizedBox(height: 18.sp),
                Text(
                  'No Result Found',
                  style: AppTextStyles.headerText.copyWith(
                    fontWeight: FontWeight.w700,
                    fontSize: isTablet ? 18.sp : null,
                  ),
                ),
                SizedBox(height: 8.sp),
                Text(
                  'We couldn\'t find any articles matching "$_searchQuery". Try a different term or get in touch with us.',
                  textAlign: TextAlign.center,
                  style: AppTextStyles.bodyMedium18.copyWith(
                    fontSize: isTablet ? 13.sp : 14.sp,
                    fontWeight: FontWeight.w500,
                    color: AppColors.subtitleTextColor,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: isTablet ? 24.sp : 32.sp),
          _buildContactButtons(context),
        ],
      );
    }

    return ListView(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: EdgeInsets.fromLTRB(
        isTablet ? 24.sp : 16.sp,
        isTablet ? 20.sp : 16.sp,
        isTablet ? 24.sp : 16.sp,
        24.sp,
      ),
      children: [
        Text(
          'FAQs',
          style: TextStyle(
            fontFamily: 'PlusJakartaSans',
            fontSize: isTablet ? 22.sp : 24.sp,
            fontWeight: FontWeight.w800,
            color: const Color(0xFF1E293B),
          ),
        ),
        SizedBox(height: isTablet ? 14.sp : 20.sp),
        ...faqs.asMap().entries.map((entry) {
          final index = entry.key;
          final faq = entry.value;
          return _FaqTile(
            key: ValueKey(faq['question']),
            question: faq['question']!,
            answer: faq['answer']!,
            initialExpanded: isTablet && index == 0,
          );
        }),
      ],
    );
  }

  Widget _buildContactButtons(BuildContext context) {
    return Column(
      children: [
        SizedBox(
          width: double.infinity,
          height: 47.sp,
          child: ElevatedButton.icon(
            onPressed: () {
              Navigator.pop(context);
              AuthGate.check(context, () {
                AppBottomSheet.show(
                  useRootNavigator: true,
                  context: context,
                  isScrollControlled: true,
                  backgroundColor: Colors.transparent,
                  builder: (context) => const ContactSupportBottomSheet(),
                );
              });
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.stepperTextColor,
              foregroundColor: AppColors.whiteColor,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12.r),
              ),
            ),
            icon: Image.asset(AppImages.sss, height: 18.sp, width: 18.sp),
            label: Text(
              'Contact Support',
              style: AppTextStyles.buttonText.copyWith(
                color: AppColors.whiteColor,
                fontSize: 15.sp,
                letterSpacing: 0.5,
              ),
            ),
          ),
        ),
        SizedBox(height: 18.sp),
        SizedBox(
          width: double.infinity,
          height: 47.sp,
          child: OutlinedButton.icon(
            onPressed: () {
              Navigator.pop(context);
              AuthGate.check(context, () {
                AppBottomSheet.show(
                  context: context,
                  isScrollControlled: true,
                  backgroundColor: Colors.transparent,
                  builder: (context) => const ChatBotBottomSheet(),
                );
              });
            },
            style: OutlinedButton.styleFrom(
              side: const BorderSide(color: Color(0xFFF1F5F9)),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12.r),
              ),
            ),
            icon: Image.asset(
              AppImages.bot,
              height: 20.sp,
              width: 20.sp,
              color: AppColors.titleTextColor,
            ),
            label: Text(
              'Chat with our Bot',
              style: AppTextStyles.buttonText.copyWith(
                color: AppColors.titleTextColor,
                fontSize: 15.sp,
                letterSpacing: 0.5,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _FaqTile extends StatefulWidget {
  final String question;
  final String answer;
  final bool initialExpanded;

  const _FaqTile({
    super.key,
    required this.question,
    required this.answer,
    this.initialExpanded = false,
  });

  @override
  State<_FaqTile> createState() => _FaqTileState();
}

class _FaqTileState extends State<_FaqTile> {
  late bool _isExpanded;

  @override
  void initState() {
    super.initState();
    _isExpanded = widget.initialExpanded;
  }

  @override
  Widget build(BuildContext context) {
    final isTablet = Responsive.isTablet(context);

    return Container(
      margin: EdgeInsets.only(bottom: isTablet ? 10.sp : 12.sp),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(isTablet ? 14.r : 12.r),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(isTablet ? 14.r : 12.r),
          onTap: () {
            setState(() {
              _isExpanded = !_isExpanded;
            });
          },
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: isTablet ? 16.sp : 16.sp,
              vertical: isTablet ? 14.sp : 14.sp,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(
                      child: Text(
                        widget.question,
                        style: TextStyle(
                          fontFamily: 'PlusJakartaSans',
                          fontSize: isTablet ? 13.5.sp : 14.sp,
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFF1E293B),
                          height: 1.3,
                        ),
                      ),
                    ),
                    SizedBox(width: 8.sp),
                    Icon(
                      _isExpanded
                          ? Icons.keyboard_arrow_down_rounded
                          : Icons.keyboard_arrow_right_rounded,
                      size: isTablet ? 20.sp : 22.sp,
                      color: const Color(0xFF1E293B),
                    ),
                  ],
                ),
                if (_isExpanded) ...[
                  SizedBox(height: 8.sp),
                  Text(
                    widget.answer,
                    style: TextStyle(
                      fontFamily: 'PlusJakartaSans',
                      fontSize: isTablet ? 12.sp : 13.5.sp,
                      fontWeight: FontWeight.w400,
                      color: const Color(0xFF64748B),
                      height: 1.45,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class BackIconWidget extends StatelessWidget {
  const BackIconWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => Navigator.pop(context),
      child: Image.asset(AppImages.arrowleft, height: 24.sp, width: 24.sp),
    );
  }
}

class WrapperContainer extends StatelessWidget {
  const WrapperContainer({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 36.sp,
      height: 5.sp,
      margin: EdgeInsets.only(bottom: 16.sp),
      decoration: BoxDecoration(
        color: const Color(0xFFE2E8F0),
        borderRadius: BorderRadius.circular(2.r),
      ),
    );
  }
}
