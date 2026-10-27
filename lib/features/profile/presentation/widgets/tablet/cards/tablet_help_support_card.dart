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
import 'package:cell_it/core/localization/app_locale.dart';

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

  List<Map<String, String>> get _supportFaqs => [
    {'question': context.l10n.faq1Question, 'answer': context.l10n.faq1Answer},
    {'question': context.l10n.faq2Question, 'answer': context.l10n.faq2Answer},
    {'question': context.l10n.faq3Question, 'answer': context.l10n.faq3Answer},
    {'question': context.l10n.faq4Question, 'answer': context.l10n.faq4Answer},
    {'question': context.l10n.faq5Question, 'answer': context.l10n.faq5Answer},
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
            SnackBar(
              content: Text(context.l10n.attachmentTooLarge),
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
        SnackBar(
          content: Text(context.l10n.fillSubjectMessageBoth),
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
      await repository
          .submitSupportRequest(
            subject: subject,
            message: message,
            attachmentUrl: attachmentUrl,
          )
          .timeout(
            const Duration(seconds: 15),
            onTimeout: () {
              throw Exception(AppLocale.tr.requestTimedOutTryAgain);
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
        SnackBar(
          content: Text(context.l10n.supportRequestSubmitted),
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
                : context.l10n.failedToSubmitSupport,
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
          context.l10n.faqs,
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
              context.l10n.noResultFound,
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
              context.l10n.noFaqMatchQuery(searchQuery),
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
                  context.l10n.contactSupport,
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
                  context.l10n.chatWithBot,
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
          context.l10n.searchResultsCount(faqs.length),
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
              context.l10n.contactSupport,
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
                    padding: EdgeInsets.symmetric(
                      horizontal: 10.sp,
                      vertical: 6.sp,
                    ),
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
                          context.l10n.faqs,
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
                    padding: EdgeInsets.symmetric(
                      horizontal: 10.sp,
                      vertical: 6.sp,
                    ),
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
                          context.l10n.chatbot,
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
          context.l10n.subjectLabel,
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
              hintText: context.l10n.describeIssueHint,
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
          context.l10n.messageLabel,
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
              hintText: context.l10n.issueDetailHint,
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
              border: Border.all(color: const Color(0xFFCBD5E1), width: 1),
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
                        context.l10n.addButton,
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
                    context.l10n.submitRequest,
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
        TabletRightHeader(
          title: context.l10n.helpAndSupport,
          subtitle: context.l10n.helpSupportSubtitle,
        ),
        SizedBox(height: 16.sp),
        const Divider(height: 1, color: Color(0xFFF1F5F9)),
        SizedBox(height: 16.sp),
        // Pill Tabs: Support | Privacy Policy | Terms of Use | Disclaimer
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              _buildHelpTabItem(0, context.l10n.support),
              SizedBox(width: 8.sp),
              _buildHelpTabItem(1, context.l10n.privacyPolicy),
              SizedBox(width: 8.sp),
              _buildHelpTabItem(2, context.l10n.termsOfUse),
              SizedBox(width: 8.sp),
              _buildHelpTabItem(3, context.l10n.disclaimer),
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
                  hintText: context.l10n.searchTopicsOrFaqs,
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
                      context,
                      _helpSearchController.text.trim(),
                    )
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
            title: context.l10n.privacyPolicy,
            lastUpdated: context.l10n.lastUpdatedJan2026,
            content: context.l10n.privacyPolicyBody,
          )
        else if (_selectedHelpTabIndex == 2)
          _buildLegalTextContent(
            title: context.l10n.termsOfUse,
            lastUpdated: context.l10n.lastUpdatedJan2026,
            content: context.l10n.termsOfUseBody,
          )
        else
          _buildLegalTextContent(
            title: context.l10n.disclaimer,
            lastUpdated: context.l10n.lastUpdatedJan2026,
            content: context.l10n.disclaimerBody,
          ),
      ],
    );
  }
}
