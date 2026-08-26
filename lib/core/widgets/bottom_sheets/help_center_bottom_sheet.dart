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
            ? BorderRadius.circular(24.r)
            : BorderRadius.vertical(top: Radius.circular(38.r)),
      ),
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
                width: 540.sp,
                height: 650.sp,
                margin: EdgeInsets.all(24.sp),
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
    if (faqs.isEmpty && _searchQuery.isNotEmpty) {
      return ListView(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        padding: EdgeInsets.fromLTRB(20.sp, 24.sp, 20.sp, 24.sp),
        children: [
          SizedBox(height: 50.sp),
          Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  height: 80.sp,
                  width: 80.sp,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.bgColor,
                  ),
                  child: Image.asset(
                    AppImages.notfound,
                    height: 48.sp,
                    width: 48.sp,
                  ),
                ),
                SizedBox(height: 24.sp),
                Text(
                  'No Result Found',
                  style: AppTextStyles.headerText.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                SizedBox(height: 8.sp),
                Text(
                  'We couldn\'t find any articles matching "$_searchQuery". Try a different term or get in touch with us.',
                  textAlign: TextAlign.center,
                  style: AppTextStyles.bodyMedium18.copyWith(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w500,
                    color: AppColors.subtitleTextColor,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: 32.sp),
          _buildContactButtons(context),
        ],
      );
    }

    return ListView(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: EdgeInsets.fromLTRB(16.sp, 16.sp, 16.sp, 24.sp),
      children: [
        Text('FAQs', style: AppTextStyles.title.copyWith(fontSize: 24.sp)),
        SizedBox(height: 20.sp),
        ...faqs.map((faq) => _buildFaqItem(faq['question']!, faq['answer']!)),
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

  Widget _buildFaqItem(String question, String answer) {
    return Builder(
      builder: (context) {
        return Container(
          margin: EdgeInsets.only(bottom: 12.sp),
          decoration: BoxDecoration(
            color: AppColors.bgColor,
            borderRadius: BorderRadius.circular(12.r),
          ),
          child: Theme(
            data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
            child: ExpansionTile(
              iconColor: AppColors.titleTextColor,
              collapsedIconColor: AppColors.titleTextColor,
              title: Text(
                question,
                style: AppTextStyles.buttonText1.copyWith(
                  color: AppColors.titleTextColor,
                ),
              ),
              childrenPadding: EdgeInsets.all(12.sp),
              expandedAlignment: Alignment.centerLeft,
              children: [
                Text(
                  answer,
                  style: AppTextStyles.bodyMedium17.copyWith(
                    color: AppColors.subtitleTextColor,
                    fontSize: 14.sp,
                  ),
                ),
              ],
            ),
          ),
        );
      },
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

class wrapperContainer extends StatelessWidget {
  const wrapperContainer({super.key});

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
