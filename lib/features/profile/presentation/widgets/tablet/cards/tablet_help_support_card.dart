import 'dart:io';

import 'package:cell_it/core/services/image_upload_service.dart';
import 'package:cell_it/features/chat_bot/data/repository/chat_bot_repository.dart';
import 'package:cell_it/features/chat_bot/presentation/bloc/chat_bot_bloc.dart';
import 'package:cell_it/features/chat_bot/presentation/bloc/chat_bot_event.dart';
import 'package:cell_it/features/profile/presentation/widgets/tablet/tablet_chat_bot_view.dart';
import 'package:cell_it/features/profile/presentation/widgets/tablet/tablet_faq_item.dart';
import 'package:cell_it/features/profile/presentation/widgets/tablet/tablet_right_header.dart';
import 'package:cell_it/features/support/data/repository/contact_support_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:image_picker/image_picker.dart';

class TabletHelpSupportCard extends StatefulWidget {
  final ValueChanged<int>? onSubModeChanged;

  const TabletHelpSupportCard({super.key, this.onSubModeChanged});

  @override
  State<TabletHelpSupportCard> createState() => _TabletHelpSupportCardState();
}

class _TabletHelpSupportCardState extends State<TabletHelpSupportCard> {
  int _selectedHelpTabIndex = 0;
  int _supportSubMode = 0; // 0 = FAQ, 1 = Contact Support, 2 = Chatbot
  final TextEditingController _helpSearchController = TextEditingController();
  final TextEditingController _supportSubjectController =
      TextEditingController();
  final TextEditingController _supportMessageController =
      TextEditingController();
  XFile? _supportAttachment;
  bool _isSubmittingSupport = false;

  static final List<Map<String, String>> _supportFaqs = [
    {
      'question': 'How fast can I start selling on the platform?',
      'answer':
          'Most sellers can set up their profile and list their first products within an hour. Custom setups or verification may take a little longer.',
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
      'question': 'What happens if my ad is not approved?',
      'answer':
          'You will receive detailed feedback on what needs to be changed. Once updated, you can resubmit for review.',
    },
    {
      'question': 'Do you support secure payments and delivery?',
      'answer':
          'Yes, we use industry-standard encryption for payments and automatically handle delivery and escrow securely.',
    },
  ];

  @override
  void dispose() {
    _helpSearchController.dispose();
    _supportSubjectController.dispose();
    _supportMessageController.dispose();
    super.dispose();
  }

  void _updateSubMode(int mode) {
    setState(() {
      _supportSubMode = mode;
    });
    widget.onSubModeChanged?.call(mode);
  }

  Future<void> _pickSupportAttachment() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: ImageSource.gallery);
    if (picked != null) {
      final file = File(picked.path);
      final sizeInBytes = await file.length();
      if (sizeInBytes > 5 * 1024 * 1024) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Attachment must be under 5MB.'),
              backgroundColor: Color(0xFFEF4444),
            ),
          );
        }
        return;
      }
      setState(() => _supportAttachment = picked);
    }
  }

  Future<void> _submitSupportRequest() async {
    final subject = _supportSubjectController.text.trim();
    final message = _supportMessageController.text.trim();

    if (subject.isEmpty || message.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please fill in both subject and message.'),
          backgroundColor: Color(0xFFEF4444),
        ),
      );
      return;
    }

    setState(() => _isSubmittingSupport = true);

    try {
      String? attachmentUrl;
      if (_supportAttachment != null) {
        try {
          attachmentUrl = await ImageUploadService.upload(
            File(_supportAttachment!.path),
          );
        } catch (_) {
          attachmentUrl = _supportAttachment!.path;
        }
      }

      final repository = ContactSupportRepository();
      await repository.submitSupportRequest(
        subject: subject,
        message: message,
        attachmentUrl: attachmentUrl,
      ).timeout(
        const Duration(seconds: 15),
        onTimeout: () {
          throw Exception('Request timed out. Please try again.');
        },
      );

      if (!mounted) return;
      setState(() {
        _isSubmittingSupport = false;
        _supportSubjectController.clear();
        _supportMessageController.clear();
        _supportAttachment = null;
        _updateSubMode(0); // Return to FAQs on success
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Support request submitted successfully!'),
          backgroundColor: Color(0xFF10B981),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _isSubmittingSupport = false);
      final errorText = e.toString().replaceAll('Exception: ', '');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            errorText.isNotEmpty
                ? errorText
                : 'Failed to submit support request. Please try again.',
          ),
          backgroundColor: const Color(0xFFEF4444),
        ),
      );
    }
  }

  Widget _buildHelpTabItem(int index, String title) {
    final isSelected = _selectedHelpTabIndex == index;
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedHelpTabIndex = index;
          if (index != 0) {
            _helpSearchController.clear();
          }
        });
      },
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 18.sp, vertical: 8.sp),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF4C6FFF) : Colors.transparent,
          borderRadius: BorderRadius.circular(10.r),
        ),
        child: Text(
          title,
          style: TextStyle(
            fontFamily: 'PlusJakartaSans',
            fontSize: 13.sp,
            fontWeight: FontWeight.w600,
            color: isSelected ? Colors.white : const Color(0xFF64748B),
          ),
        ),
      ),
    );
  }

  Widget _buildFaqDefaultList(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'FAQs',
          style: TextStyle(
            fontFamily: 'PlusJakartaSans',
            fontSize: 16.sp,
            fontWeight: FontWeight.w700,
            color: const Color(0xFF1E293B),
          ),
        ),
        SizedBox(height: 14.sp),
        ..._supportFaqs.asMap().entries.map((entry) {
          final index = entry.key;
          final faq = entry.value;
          return TabletFaqItem(
            question: faq['question']!,
            answer: faq['answer']!,
            initialExpanded: index == 0,
          );
        }),
      ],
    );
  }

  Widget _buildNoResultFoundView(BuildContext context, String searchQuery) {
    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: 24.sp, horizontal: 16.sp),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 72.sp,
              height: 72.sp,
              decoration: const BoxDecoration(
                color: Color(0xFFF8FAFC),
                shape: BoxShape.circle,
              ),
              alignment: Alignment.center,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Icon(
                    Icons.search,
                    size: 34.sp,
                    color: const Color(0xFF1E293B),
                  ),
                  Positioned(
                    top: 10.sp,
                    left: 10.sp,
                    child: Container(
                      width: 14.sp,
                      height: 14.sp,
                      decoration: const BoxDecoration(
                        color: Color(0xFFF8FAFC),
                        shape: BoxShape.circle,
                      ),
                      alignment: Alignment.center,
                      child: Icon(
                        Icons.close,
                        size: 10.sp,
                        color: const Color(0xFF1E293B),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: 18.sp),
            Text(
              'No Result Found',
              style: TextStyle(
                fontFamily: 'PlusJakartaSans',
                fontSize: 18.sp,
                fontWeight: FontWeight.w700,
                color: const Color(0xFF1E293B),
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 8.sp),
            Text(
              'We couldn\'t find any articles matching "$searchQuery". Try a different term or get in touch with us.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: 'PlusJakartaSans',
                fontSize: 13.sp,
                color: const Color(0xFF64748B),
                height: 1.4,
              ),
            ),
            SizedBox(height: 28.sp),
            SizedBox(
              width: 320.sp,
              height: 46.sp,
              child: ElevatedButton.icon(
                onPressed: () {
                  setState(() {
                    _helpSearchController.clear();
                    _selectedHelpTabIndex = 0;
                    _updateSubMode(1);
                  });
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF4C6FFF),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                  elevation: 0,
                ),
                icon: Icon(
                  Icons.support_agent_rounded,
                  size: 20.sp,
                  color: Colors.white,
                ),
                label: Text(
                  'Contact Support',
                  style: TextStyle(
                    fontFamily: 'PlusJakartaSans',
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
            SizedBox(height: 12.sp),
            SizedBox(
              width: 320.sp,
              height: 46.sp,
              child: OutlinedButton.icon(
                onPressed: () {
                  setState(() {
                    _helpSearchController.clear();
                    _selectedHelpTabIndex = 0;
                    _updateSubMode(2);
                  });
                },
                style: OutlinedButton.styleFrom(
                  backgroundColor: Colors.white,
                  side: const BorderSide(color: Color(0xFFE2E8F0)),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                ),
                icon: Icon(
                  Icons.smart_toy_outlined,
                  size: 20.sp,
                  color: const Color(0xFF1E293B),
                ),
                label: Text(
                  'Chat with our Bot',
                  style: TextStyle(
                    fontFamily: 'PlusJakartaSans',
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF1E293B),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFaqSearchResults(List<Map<String, String>> faqs) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Search Results (${faqs.length})',
          style: TextStyle(
            fontFamily: 'PlusJakartaSans',
            fontSize: 15.sp,
            fontWeight: FontWeight.w700,
            color: const Color(0xFF1E293B),
          ),
        ),
        SizedBox(height: 12.sp),
        ...faqs.map((faq) {
          return TabletFaqItem(
            question: faq['question']!,
            answer: faq['answer']!,
            initialExpanded: true,
          );
        }),
      ],
    );
  }

  Widget _buildContactSupportContent(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Contact Support',
              style: TextStyle(
                fontFamily: 'PlusJakartaSans',
                fontSize: 16.sp,
                fontWeight: FontWeight.w700,
                color: const Color(0xFF1E293B),
              ),
            ),
            Row(
              children: [
                GestureDetector(
                  onTap: () => _updateSubMode(0),
                  child: Container(
                    padding:
                        EdgeInsets.symmetric(horizontal: 10.sp, vertical: 6.sp),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF1F5F9),
                      borderRadius: BorderRadius.circular(8.r),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.arrow_back_rounded,
                          size: 14.sp,
                          color: const Color(0xFF64748B),
                        ),
                        SizedBox(width: 4.sp),
                        Text(
                          'FAQs',
                          style: TextStyle(
                            fontFamily: 'PlusJakartaSans',
                            fontSize: 12.sp,
                            fontWeight: FontWeight.w600,
                            color: const Color(0xFF64748B),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                SizedBox(width: 8.sp),
                GestureDetector(
                  onTap: () => _updateSubMode(2),
                  child: Container(
                    padding:
                        EdgeInsets.symmetric(horizontal: 10.sp, vertical: 6.sp),
                    decoration: BoxDecoration(
                      color: const Color(0xFF4C6FFF),
                      borderRadius: BorderRadius.circular(8.r),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.smart_toy_outlined,
                          size: 14.sp,
                          color: Colors.white,
                        ),
                        SizedBox(width: 4.sp),
                        Text(
                          'Chatbot',
                          style: TextStyle(
                            fontFamily: 'PlusJakartaSans',
                            fontSize: 12.sp,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
        SizedBox(height: 16.sp),
        Text(
          'Subject',
          style: TextStyle(
            fontFamily: 'PlusJakartaSans',
            fontSize: 13.sp,
            fontWeight: FontWeight.w600,
            color: const Color(0xFF1E293B),
          ),
        ),
        SizedBox(height: 8.sp),
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(10.r),
            border: Border.all(color: const Color(0xFFE2E8F0)),
          ),
          child: TextField(
            controller: _supportSubjectController,
            style: TextStyle(
              fontFamily: 'PlusJakartaSans',
              fontSize: 13.sp,
              color: const Color(0xFF1E293B),
            ),
            decoration: InputDecoration(
              hintText: 'Describe your issue',
              hintStyle: TextStyle(
                fontFamily: 'PlusJakartaSans',
                fontSize: 13.sp,
                color: const Color(0xFFCBD5E1),
              ),
              border: InputBorder.none,
              contentPadding: EdgeInsets.symmetric(
                horizontal: 14.sp,
                vertical: 12.sp,
              ),
            ),
          ),
        ),
        SizedBox(height: 16.sp),
        Text(
          'Message',
          style: TextStyle(
            fontFamily: 'PlusJakartaSans',
            fontSize: 13.sp,
            fontWeight: FontWeight.w600,
            color: const Color(0xFF1E293B),
          ),
        ),
        SizedBox(height: 8.sp),
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(10.r),
            border: Border.all(color: const Color(0xFFE2E8F0)),
          ),
          child: TextField(
            controller: _supportMessageController,
            maxLines: 6,
            style: TextStyle(
              fontFamily: 'PlusJakartaSans',
              fontSize: 13.sp,
              color: const Color(0xFF1E293B),
            ),
            decoration: InputDecoration(
              hintText: 'Please describe your issue in detail...',
              hintStyle: TextStyle(
                fontFamily: 'PlusJakartaSans',
                fontSize: 13.sp,
                color: const Color(0xFFCBD5E1),
              ),
              border: InputBorder.none,
              contentPadding: EdgeInsets.all(14.sp),
            ),
          ),
        ),
        SizedBox(height: 16.sp),
        // Attachment Box
        GestureDetector(
          onTap: _pickSupportAttachment,
          behavior: HitTestBehavior.opaque,
          child: Container(
            width: 72.sp,
            height: 72.sp,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(8.r),
              border: Border.all(
                color: const Color(0xFFCBD5E1),
                width: 1,
              ),
            ),
            child: _supportAttachment != null
                ? Stack(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8.r),
                        child: Image.file(
                          File(_supportAttachment!.path),
                          width: 72.sp,
                          height: 72.sp,
                          fit: BoxFit.cover,
                        ),
                      ),
                      Positioned(
                        top: 2.sp,
                        right: 2.sp,
                        child: GestureDetector(
                          onTap: () {
                            setState(() {
                              _supportAttachment = null;
                            });
                          },
                          child: Container(
                            padding: EdgeInsets.all(2.sp),
                            decoration: const BoxDecoration(
                              color: Colors.black54,
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              Icons.close,
                              size: 12.sp,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ],
                  )
                : Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.attach_file,
                        size: 20.sp,
                        color: const Color(0xFF64748B),
                      ),
                      SizedBox(height: 4.sp),
                      Text(
                        'Add',
                        style: TextStyle(
                          fontFamily: 'PlusJakartaSans',
                          fontSize: 12.sp,
                          fontWeight: FontWeight.w500,
                          color: const Color(0xFF1E293B),
                        ),
                      ),
                    ],
                  ),
          ),
        ),
        SizedBox(height: 20.sp),
        SizedBox(
          width: 180.sp,
          height: 44.sp,
          child: ElevatedButton(
            onPressed: _isSubmittingSupport ? null : _submitSupportRequest,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF4C6FFF),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10.r),
              ),
              elevation: 0,
            ),
            child: _isSubmittingSupport
                ? SizedBox(
                    height: 18.sp,
                    width: 18.sp,
                    child: const CircularProgressIndicator(
                      color: Colors.white,
                      strokeWidth: 2,
                    ),
                  )
                : Text(
                    'Submit Request',
                    style: TextStyle(
                      fontFamily: 'PlusJakartaSans',
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
          ),
        ),
      ],
    );
  }

  Widget _buildLegalTextContent({
    required String title,
    required String lastUpdated,
    required String content,
  }) {
    return Container(
      padding: EdgeInsets.all(20.sp),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: const Color(0xFFF1F5F9)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontFamily: 'PlusJakartaSans',
              fontSize: 16.sp,
              fontWeight: FontWeight.w700,
              color: const Color(0xFF1E293B),
            ),
          ),
          SizedBox(height: 4.sp),
          Text(
            lastUpdated,
            style: TextStyle(
              fontFamily: 'PlusJakartaSans',
              fontSize: 12.sp,
              color: const Color(0xFF94A3B8),
            ),
          ),
          SizedBox(height: 14.sp),
          Text(
            content,
            style: TextStyle(
              fontFamily: 'PlusJakartaSans',
              fontSize: 13.sp,
              color: const Color(0xFF475569),
              height: 1.6,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final query = _helpSearchController.text.trim().toLowerCase();
    final isSearching = query.isNotEmpty;
    final filteredFaqs = isSearching
        ? _supportFaqs.where((f) {
            return f['question']!.toLowerCase().contains(query) ||
                f['answer']!.toLowerCase().contains(query);
          }).toList()
        : _supportFaqs;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const TabletRightHeader(
          title: 'Help & Support',
          subtitle: 'Help center and legal terms',
        ),
        SizedBox(height: 16.sp),
        const Divider(height: 1, color: Color(0xFFF1F5F9)),
        SizedBox(height: 16.sp),
        // Pill Tabs: Support | Privacy Policy | Terms of Use | Disclaimer
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              _buildHelpTabItem(0, 'Support'),
              SizedBox(width: 8.sp),
              _buildHelpTabItem(1, 'Privacy Policy'),
              SizedBox(width: 8.sp),
              _buildHelpTabItem(2, 'Terms of Use'),
              SizedBox(width: 8.sp),
              _buildHelpTabItem(3, 'Disclaimer'),
            ],
          ),
        ),
        SizedBox(height: 20.sp),
        if (_selectedHelpTabIndex == 0) ...[
          if (_supportSubMode == 0) ...[
            Container(
              decoration: BoxDecoration(
                color: const Color(0xFFF8FAFC),
                borderRadius: BorderRadius.circular(12.r),
                border: Border.all(color: const Color(0xFFE2E8F0)),
              ),
              child: TextField(
                controller: _helpSearchController,
                onChanged: (val) => setState(() {}),
                style: TextStyle(
                  fontFamily: 'PlusJakartaSans',
                  fontSize: 13.sp,
                  color: const Color(0xFF1E293B),
                ),
                decoration: InputDecoration(
                  prefixIcon: Icon(
                    Icons.search,
                    size: 20.sp,
                    color: const Color(0xFF94A3B8),
                  ),
                  suffixIcon: query.isNotEmpty
                      ? IconButton(
                          icon: Icon(
                            Icons.close,
                            size: 18.sp,
                            color: const Color(0xFF94A3B8),
                          ),
                          onPressed: () {
                            setState(() {
                              _helpSearchController.clear();
                            });
                          },
                        )
                      : null,
                  hintText: 'Search topics or FAQs...',
                  hintStyle: TextStyle(
                    fontFamily: 'PlusJakartaSans',
                    fontSize: 13.sp,
                    color: const Color(0xFF94A3B8),
                  ),
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.symmetric(
                    horizontal: 14.sp,
                    vertical: 12.sp,
                  ),
                ),
              ),
            ),
            SizedBox(height: 20.sp),
            if (isSearching)
              filteredFaqs.isEmpty
                  ? _buildNoResultFoundView(
                      context, _helpSearchController.text.trim())
                  : _buildFaqSearchResults(filteredFaqs)
            else
              _buildFaqDefaultList(context),
          ] else if (_supportSubMode == 1)
            _buildContactSupportContent(context)
          else
            SizedBox(
              height: 480.sp,
              child: BlocProvider(
                create: (context) =>
                    ChatBotBloc(repository: ChatBotRepository())
                      ..add(FetchChatBotHistory()),
                child: TabletChatBotView(
                  onBackToFaqs: () => _updateSubMode(0),
                  onSwitchToContactSupport: () => _updateSubMode(1),
                ),
              ),
            ),
        ] else if (_selectedHelpTabIndex == 1)
          _buildLegalTextContent(
            title: 'Privacy Policy',
            lastUpdated: 'Last updated: January 2026',
            content:
                'We respect your privacy and are committed to protecting your personal data. This privacy policy explains how we look after your personal data when you visit our application and tell you about your privacy rights and how the law protects you.\n\n1. Information We Collect\nWe may collect, use, store and transfer different kinds of personal data including Identity Data, Contact Data, Financial Data, and Transaction Data.\n\n2. How We Use Your Data\nWe only use your personal data when the law allows us to, such as to perform the contract with you, comply with legal obligations, or pursue our legitimate interests.',
          )
        else if (_selectedHelpTabIndex == 2)
          _buildLegalTextContent(
            title: 'Terms of Use',
            lastUpdated: 'Last updated: January 2026',
            content:
                'By accessing or using Sell It, you agree to be bound by these terms. If you disagree with any part of the terms, you may not access the service.\n\n1. Use License\nPermission is granted to temporarily use the materials for personal, non-commercial transitory viewing only.\n\n2. User Responsibilities\nYou are responsible for safeguarding your account details and for all activities that occur under your account.',
          )
        else
          _buildLegalTextContent(
            title: 'Disclaimer',
            lastUpdated: 'Last updated: January 2026',
            content:
                'The information provided by Sell It is for general guidance and marketplace interaction only. While we endeavor to keep the platform secure and verified, all transactions and agreements between buyers and sellers are conducted at their own discretion.\n\nSell It does not guarantee the quality, safety, or legality of items advertised.',
          ),
      ],
    );
  }
}
