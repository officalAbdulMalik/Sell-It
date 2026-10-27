import 'package:cell_it/features/chat_bot/presentation/bloc/chat_bot_bloc.dart';
import 'package:cell_it/features/chat_bot/presentation/bloc/chat_bot_event.dart';
import 'package:cell_it/features/chat_bot/presentation/bloc/chat_bot_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:cell_it/core/localization/app_locale.dart';

class TabletChatBotView extends StatefulWidget {
  final VoidCallback onBackToFaqs;
  final VoidCallback onSwitchToContactSupport;

  const TabletChatBotView({
    super.key,
    required this.onBackToFaqs,
    required this.onSwitchToContactSupport,
  });

  @override
  State<TabletChatBotView> createState() => _TabletChatBotViewState();
}

class _TabletChatBotViewState extends State<TabletChatBotView> {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _sendMessage(BuildContext context) {
    final text = _messageController.text.trim();
    if (text.isEmpty) return;
    context.read<ChatBotBloc>().add(SendChatBotMessage(text));
    _messageController.clear();
    _scrollToBottom();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              context.l10n.chatbot,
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
                  onTap: widget.onBackToFaqs,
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
                  onTap: widget.onSwitchToContactSupport,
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
                          Icons.mail_outline_rounded,
                          size: 14.sp,
                          color: const Color(0xFF64748B),
                        ),
                        SizedBox(width: 4.sp),
                        Text(
                          context.l10n.contactForm,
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
              ],
            ),
          ],
        ),
        SizedBox(height: 14.sp),
        // Independent scrollable chat messages area
        Expanded(
          child: BlocConsumer<ChatBotBloc, ChatBotState>(
            listener: (context, state) {
              _scrollToBottom();
            },
            builder: (context, state) {
              if (state.status == ChatBotStatus.loading) {
                return const Center(
                  child: CircularProgressIndicator(color: Color(0xFF4C6FFF)),
                );
              }

              final messages = state.messages;

              if (messages.isEmpty && !state.isSending) {
                return ListView(
                  controller: _scrollController,
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: EdgeInsets.symmetric(vertical: 8.sp),
                  children: [
                    _buildBubble(
                      context: context,
                      text: context.l10n.chatbotWelcome,
                      isUser: false,
                    ),
                    SizedBox(height: 12.sp),
                    _buildBubble(
                      context: context,
                      text: context.l10n.chatbotSampleUser,
                      isUser: true,
                    ),
                    SizedBox(height: 12.sp),
                    _buildBubble(
                      context: context,
                      text: context.l10n.chatbotSampleReply,
                      isUser: false,
                    ),
                  ],
                );
              }

              // Reverse messages to display top-to-bottom chronologically
              final displayMessages = messages.reversed.toList();

              return ListView.builder(
                controller: _scrollController,
                physics: const AlwaysScrollableScrollPhysics(),
                padding: EdgeInsets.symmetric(vertical: 8.sp),
                itemCount: displayMessages.length,
                itemBuilder: (context, index) {
                  final msg = displayMessages[index];
                  final isUser = msg.role == 'user';
                  return Padding(
                    padding: EdgeInsets.only(bottom: 12.sp),
                    child: _buildBubble(
                      context: context,
                      text: msg.content,
                      isUser: isUser,
                    ),
                  );
                },
              );
            },
          ),
        ),
        SizedBox(height: 14.sp),
        // Pinned Bottom Message Input Bar (Never scrolls off)
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12.r),
            border: Border.all(color: const Color(0xFFE2E8F0)),
          ),
          padding: EdgeInsets.symmetric(horizontal: 14.sp, vertical: 4.sp),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _messageController,
                  onSubmitted: (_) => _sendMessage(context),
                  style: TextStyle(
                    fontFamily: 'PlusJakartaSans',
                    fontSize: 13.5.sp,
                    color: const Color(0xFF1E293B),
                  ),
                  decoration: InputDecoration(
                    hintText: context.l10n.writeYourMessage,
                    hintStyle: TextStyle(
                      fontFamily: 'PlusJakartaSans',
                      fontSize: 13.5.sp,
                      color: const Color(0xFF94A3B8),
                    ),
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.symmetric(vertical: 12.sp),
                  ),
                ),
              ),
              SizedBox(width: 8.sp),
              BlocBuilder<ChatBotBloc, ChatBotState>(
                builder: (context, state) {
                  final isSending = state.isSending;
                  return GestureDetector(
                    onTap: isSending ? null : () => _sendMessage(context),
                    child: Container(
                      width: 36.sp,
                      height: 36.sp,
                      decoration: BoxDecoration(
                        color: const Color(0xFF4C6FFF),
                        borderRadius: BorderRadius.circular(8.r),
                      ),
                      alignment: Alignment.center,
                      child: isSending
                          ? const TabletThreeDotsLoading()
                          : Icon(
                              Icons.send_rounded,
                              color: Colors.white,
                              size: 18.sp,
                            ),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildBubble({
    required BuildContext context,
    required String text,
    required bool isUser,
  }) {
    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.46,
        ),
        padding: EdgeInsets.symmetric(horizontal: 16.sp, vertical: 12.sp),
        decoration: BoxDecoration(
          color: isUser ? const Color(0xFFE2E8F0) : Colors.white,
          borderRadius: BorderRadius.circular(12.r),
          border: isUser ? null : Border.all(color: const Color(0xFFF1F5F9)),
        ),
        child: Text(
          text,
          style: TextStyle(
            fontFamily: 'PlusJakartaSans',
            fontSize: 13.5.sp,
            fontWeight: FontWeight.w500,
            color: const Color(0xFF1E293B),
            height: 1.4,
          ),
        ),
      ),
    );
  }
}

class TabletThreeDotsLoading extends StatefulWidget {
  const TabletThreeDotsLoading({super.key});

  @override
  State<TabletThreeDotsLoading> createState() => _TabletThreeDotsLoadingState();
}

class _TabletThreeDotsLoadingState extends State<TabletThreeDotsLoading>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      mainAxisSize: MainAxisSize.min,
      children: List.generate(3, (i) {
        return AnimatedBuilder(
          animation: _controller,
          builder: (_, __) {
            final offset = (_controller.value + i / 3) % 1.0;
            final dy = offset < 0.5 ? -3 * offset : -3 * (1 - offset);
            return Container(
              margin: const EdgeInsets.symmetric(horizontal: 1.5),
              transform: Matrix4.translationValues(0, dy * 4, 0),
              width: 4.5,
              height: 4.5,
              decoration: const BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
              ),
            );
          },
        );
      }),
    );
  }
}
