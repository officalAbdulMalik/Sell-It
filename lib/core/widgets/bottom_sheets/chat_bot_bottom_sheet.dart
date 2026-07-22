import 'package:cell_it/configs/app_images/app_images.dart';
import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/configs/styles/app_text_styles.dart';
import 'package:cell_it/features/chat_bot/data/repository/chat_bot_repository.dart';
import 'package:cell_it/features/chat_bot/presentation/bloc/chat_bot_bloc.dart';
import 'package:cell_it/features/chat_bot/presentation/bloc/chat_bot_event.dart';
import 'package:cell_it/features/chat_bot/presentation/bloc/chat_bot_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:shimmer/shimmer.dart';

class ChatBotBottomSheet extends StatelessWidget {
  const ChatBotBottomSheet({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) =>
          ChatBotBloc(repository: ChatBotRepository())
            ..add(FetchChatBotHistory()),
      child: const _ChatBotBottomSheetView(),
    );
  }
}

class _ChatBotBottomSheetView extends StatefulWidget {
  const _ChatBotBottomSheetView();

  @override
  State<_ChatBotBottomSheetView> createState() =>
      _ChatBotBottomSheetViewState();
}

class _ChatBotBottomSheetViewState extends State<_ChatBotBottomSheetView> {
  final TextEditingController _messageController = TextEditingController();

  @override
  void dispose() {
    _messageController.dispose();
    super.dispose();
  }

  void _sendMessage() {
    final text = _messageController.text;
    if (text.trim().isEmpty) return;
    context.read<ChatBotBloc>().add(SendChatBotMessage(text));
    _messageController.clear();
  }

  @override
  Widget build(BuildContext context) {
    // Determine bottom padding for keyboard
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Container(
      height: MediaQuery.of(context).size.height * 0.9,
      padding: EdgeInsets.only(bottom: bottomInset),
      decoration: BoxDecoration(
        color: AppColors.whiteColor,
        borderRadius: BorderRadius.vertical(top: Radius.circular(32.r)),
      ),
      child: Column(
        children: [
          _buildHeader(context),
          Expanded(
            child: BlocBuilder<ChatBotBloc, ChatBotState>(
              builder: (context, state) {
                if (state.status == ChatBotStatus.loading) {
                  return ListView.builder(
                    padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 24.h),
                    itemCount: 5,
                    itemBuilder: (context, index) {
                      final isBot = index % 2 == 0;
                      return Align(
                        alignment: isBot ? Alignment.centerLeft : Alignment.centerRight,
                        child: Shimmer.fromColors(
                          baseColor: Colors.grey[300]!,
                          highlightColor: Colors.grey[100]!,
                          child: Container(
                            margin: EdgeInsets.only(
                              bottom: 16.h,
                              right: isBot ? 40.w : 0,
                              left: isBot ? 0 : 40.w,
                            ),
                            width: isBot ? 220.w : 160.w,
                            height: 60.h,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(16.r),
                            ),
                          ),
                        ),
                      );
                    },
                  );
                } else if (state.status == ChatBotStatus.failure) {
                  return Center(
                    child: Padding(
                      padding: EdgeInsets.symmetric(horizontal: 20.w),
                      child: Text(
                        state.errorMessage,
                        style: AppTextStyles.bodyMedium17.copyWith(
                          color: Colors.red,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  );
                }

                if (state.messages.isEmpty && !state.isSending) {
                  return Center(
                    child: Text(
                      'No messages yet. Start chatting!',
                      style: AppTextStyles.bodyMedium17.copyWith(
                        color: AppColors.titleTextColor,
                      ),
                    ),
                  );
                }

                return ListView.builder(
                  reverse: true,
                  padding: EdgeInsets.symmetric(
                    horizontal: 20.w,
                    vertical: 24.h,
                  ),
                  itemCount: state.messages.length,
                  itemBuilder: (context, index) {
                    final message = state.messages[index];
                    return Padding(
                      padding: EdgeInsets.only(bottom: 16.h),
                      child: message.role == 'assistant'
                          ? _buildBotMessage(message.content)
                          : _buildUserMessage(message.content),
                    );
                  },
                );
              },
            ),
          ),
          _buildSuggestedPrompts(),
          _buildBottomInput(),
        ],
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
          Container(
            width: 40.w,
            height: 4.h,
            margin: EdgeInsets.only(bottom: 16.h),
            decoration: BoxDecoration(
              color: const Color(0xFFE2E8F0),
              borderRadius: BorderRadius.circular(2.r),
            ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Image.asset(AppImages.sparkles, height: 18.h, width: 18.w),
                  SizedBox(width: 8.w),
                  Text('Chat Bot', style: AppTextStyles.headerText),
                ],
              ),
              GestureDetector(
                onTap: () => Navigator.pop(context),
                child: Container(
                  padding: EdgeInsets.all(8.r),
                  decoration: const BoxDecoration(
                    color: Color(0xFFF1F5F9),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.close_rounded,
                    color: AppColors.titleTextColor,
                    size: 16.sp,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBotMessage(String message) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
        margin: EdgeInsets.only(right: 40.w),
        decoration: BoxDecoration(
          color: AppColors.whiteColor,
          borderRadius: BorderRadius.circular(16.r),
          border: Border.all(color: AppColors.borderOutlineColor),
        ),
        child: Text(
          message,
          style: AppTextStyles.buttonText1.copyWith(
            color: AppColors.titleTextColor,
          ),
        ),
      ),
    );
  }

  Widget _buildUserMessage(String message) {
    return Align(
      alignment: Alignment.centerRight,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
        margin: EdgeInsets.only(left: 40.w),
        decoration: BoxDecoration(
          color: AppColors.ScrollColor,
          borderRadius: BorderRadius.circular(16.r),
        ),
        child: Text(
          message,
          style: AppTextStyles.buttonText1.copyWith(
            color: AppColors.titleTextColor,
          ),
        ),
      ),
    );
  }

  Widget _buildSuggestedPrompts() {
    final prompts = [
      "How do I list an item?",
      "What are the fees?",
      "Contact Support",
    ];

    return Container(
      height: 40.h,
      margin: EdgeInsets.only(bottom: 8.h),
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.symmetric(horizontal: 20.w),
        itemCount: prompts.length,
        separatorBuilder: (_, __) => SizedBox(width: 8.w),
        itemBuilder: (context, index) {
          final prompt = prompts[index];
          return GestureDetector(
            onTap: () {
              context.read<ChatBotBloc>().add(SendChatBotMessage(prompt));
            },
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
              decoration: BoxDecoration(
                color: AppColors.bgColor,
                borderRadius: BorderRadius.circular(20.r),
                border: Border.all(color: AppColors.borderOutlineColor),
              ),
              alignment: Alignment.center,
              child: Text(
                prompt,
                style: AppTextStyles.buttonText1.copyWith(
                  color: AppColors.titleTextColor,
                  fontSize: 12.sp,
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildBottomInput() {
    return Container(
      padding: EdgeInsets.fromLTRB(20.w, 16.h, 20.w, 104.h), // Extra space for persistent bottom bar
      decoration: const BoxDecoration(
        color: AppColors.whiteColor,
        border: Border(top: BorderSide(color: Color(0xFFF1F5F9))),
      ),
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.bgColor,
          borderRadius: BorderRadius.circular(12.r),
          border: Border.all(color: AppColors.borderOutlineColor),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(
              child: TextFormField(
                controller: _messageController,
                decoration: InputDecoration(
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.symmetric(
                    horizontal: 16.w,
                    vertical: 14.h,
                  ),
                  hintText: 'Write your message',
                  hintStyle: AppTextStyles.bodyMedium17,
                ),
                onFieldSubmitted: (_) => _sendMessage(),
              ),
            ),
            Padding(
              padding: EdgeInsets.only(right: 8.w),
              child: BlocBuilder<ChatBotBloc, ChatBotState>(
                builder: (context, state) {
                  final isSending = state.isSending;
                  return GestureDetector(
                    onTap: isSending ? null : _sendMessage,
                    child: Container(
                      height: 40.w,
                      width: 40.w,
                      decoration: BoxDecoration(
                        color: isSending
                            ? AppColors.stepperTextColor.withOpacity(0.6)
                            : AppColors.stepperTextColor,
                        borderRadius: BorderRadius.circular(10.r),
                      ),
                      child: isSending
                          ? const _ThreeDotsLoading()
                          : Padding(
                              padding: const EdgeInsets.all(8.0),
                              child: Image.asset(
                                AppImages.send,
                                height: 16.h,
                                width: 16.w,
                              ),
                            ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
} // end _ChatBotBottomSheetViewState

// ─── 3-dot loading for send button ───────────────────────────────────────────

class _ThreeDotsLoading extends StatefulWidget {
  const _ThreeDotsLoading();

  @override
  State<_ThreeDotsLoading> createState() => _ThreeDotsLoadingState();
}

class _ThreeDotsLoadingState extends State<_ThreeDotsLoading>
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
              margin: const EdgeInsets.symmetric(horizontal: 2),
              transform: Matrix4.translationValues(0, dy * 4, 0),
              width: 5,
              height: 5,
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
