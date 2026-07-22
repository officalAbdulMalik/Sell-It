import 'package:cell_it/configs/app_images/app_images.dart';
import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/configs/styles/app_text_styles.dart';
import 'package:cell_it/core/utils/auth_gate.dart';
import 'package:cell_it/core/widgets/bottom_sheets/chat_bot_bottom_sheet.dart';
import 'package:cell_it/core/widgets/bottom_sheets/contact_support_bottom_sheet.dart';
import 'package:cell_it/features/home/presentation/widgets/custom_search_text_field.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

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
    final keyboardHeight = MediaQuery.of(context).viewInsets.bottom;
    final screenHeight = MediaQuery.of(context).size.height;
    final filteredFaqs = _filteredFaqs;

    return AnimatedPadding(
      duration: const Duration(milliseconds: 150),
      curve: Curves.easeOut,
      padding: EdgeInsets.only(bottom: keyboardHeight),
      child: Container(
        constraints: BoxConstraints(maxHeight: screenHeight * 0.9),
        decoration: BoxDecoration(
          color: AppColors.whiteColor,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(context),
            Flexible(child: _buildBody(context, filteredFaqs)),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(20.w, 16.h, 20.w, 16.h),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: Color(0xFFF1F5F9))),
      ),
      child: Column(
        children: [
          const wrapperContainer(),
          Row(
            children: [
              const BackIconWidget(),
              SizedBox(width: 12.w),
              Text('Help Center', style: AppTextStyles.labelText1),
            ],
          ),
          SizedBox(height: 20.h),
          CustomSearchTextField(
            imagePath: AppImages.searchIcon,
            searchController: _searchController,
            fillColor: AppColors.bgColor,
            hintText: "Search Topics",
          ),
        ],
      ),
    );
  }

  Widget _buildBody(BuildContext context, List<Map<String, String>> faqs) {
    if (faqs.isEmpty && _searchQuery.isNotEmpty) {
      return ListView(
        padding: EdgeInsets.fromLTRB(20.w, 24.h, 20.w, 104.h),
        children: [
          SizedBox(height: 40.h),
          Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Image.asset(AppImages.notfound, height: 80.w, width: 80.w),
                SizedBox(height: 24.h),
                Text(
                  'No Result Found',
                  style: AppTextStyles.headerText.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                SizedBox(height: 8.h),
                Text(
                  'We couldn\'t find any articles matching "$_searchQuery". Try a different term or get in touch with us.',
                  textAlign: TextAlign.center,
                  style: AppTextStyles.buttonText1.copyWith(
                    color: AppColors.subtitleTextColor,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: 40.h),
          _buildContactButtons(context),
        ],
      );
    }

    return ListView(
      padding: EdgeInsets.fromLTRB(20.w, 24.h, 20.w, 104.h),
      children: [
        Text('FAQs', style: AppTextStyles.title.copyWith(fontSize: 24.sp)),
        SizedBox(height: 20.h),
        ...faqs.map((faq) => _buildFaqItem(faq['question']!, faq['answer']!)),
      ],
    );
  }

  Widget _buildContactButtons(BuildContext context) {
    return Column(
      children: [
        SizedBox(
          width: double.infinity,
          height: 52.h,
          child: ElevatedButton.icon(
            onPressed: () {
              Navigator.pop(context);
              AuthGate.check(context, () {
                showModalBottomSheet(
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
            icon: Image.asset(AppImages.sss, height: 18.h, width: 18.w),
            label: Text(
              'Contact Support',
              style: AppTextStyles.buttonText.copyWith(
                color: AppColors.whiteColor,
                fontSize: 15.sp,
              ),
            ),
          ),
        ),
        SizedBox(height: 18.h),
        SizedBox(
          width: double.infinity,
          height: 47.h,
          child: OutlinedButton.icon(
            onPressed: () {
              Navigator.pop(context);
              AuthGate.check(context, () {
                showModalBottomSheet(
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
              height: 20.h,
              width: 20.w,
              color: AppColors.titleTextColor,
            ),
            label: Text(
              'Chat with our Bot',
              style: AppTextStyles.buttonText.copyWith(
                color: AppColors.titleTextColor,
                fontSize: 15.sp,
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
          margin: EdgeInsets.only(bottom: 12.h),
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
              childrenPadding: EdgeInsets.fromLTRB(16.w, 0, 16.w, 16.h),
              expandedAlignment: Alignment.centerLeft,
              children: [
                Text(
                  answer,
                  style: AppTextStyles.buttonText1.copyWith(
                    color: AppColors.subtitleTextColor,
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
      child: Image.asset(AppImages.arrowleft, height: 24.h, width: 24.w),
    );
  }
}

class wrapperContainer extends StatelessWidget {
  const wrapperContainer({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 38.w,
      height: 5.h,
      margin: EdgeInsets.only(bottom: 16.h),
      decoration: BoxDecoration(
        color: const Color(0xFFE2E8F0),
        borderRadius: BorderRadius.circular(2.r),
      ),
    );
  }
}
