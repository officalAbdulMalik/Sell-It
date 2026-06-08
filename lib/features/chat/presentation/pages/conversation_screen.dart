import 'package:cell_it/configs/app_images/app_images.dart';
import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/core/utils/dismiss_keyboard.dart';
import 'package:cell_it/configs/styles/app_text_styles.dart';
import 'package:cell_it/features/chat/presentation/widgets/chat_message_widget.dart';
import 'package:cell_it/features/chat/presentation/widgets/product_info_card.dart';
import 'package:cell_it/features/chat/presentation/widgets/chat_input_area.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class ConversationScreen extends StatefulWidget {
  const ConversationScreen({super.key});

  @override
  State<ConversationScreen> createState() => _ConversationScreenState();
}

class _ConversationScreenState extends State<ConversationScreen> {
  final List<ChatMessageData> messages = [
    const ChatMessageData(
      text: 'Hi! I saw your iPhone listing. Is it still available? 👋',
      time: '10:22 AM',
      isMe: false,
    ),
    const ChatMessageData(
      text: 'Yes, still available! Only 6 months old, great condition.',
      time: '10:24 AM',
      isMe: true,
    ),
    const ChatMessageData(
      text: 'Awesome! Would you take \$780 for it?',
      time: '10:25 AM',
      isMe: false,
    ),
    const ChatMessageData(
      text: 'I can do \$820 — comes with the original box and all accessories.',
      time: '10:26 AM',
      isMe: true,
    ),
    const ChatMessageData(
      text: '',
      time: '10:24 AM',
      isMe: true,
      isLocation: true,
    ),
    const ChatMessageData(
      text: '',
      time: '10:25 AM',
      isMe: false,
      isAudio: true,
      audioDuration: '0:14',
    ),
    const ChatMessageData(
      text: 'Awesome! Would you take \$780 for it?',
      time: '10:25 AM',
      isMe: false,
    ),
    const ChatMessageData(
      text: 'Sure, Sunday works! Around 2 PM?',
      time: '10:26 AM',
      isMe: true,
    ),
    const ChatMessageData(
      text: '',
      time: '10:30 AM',
      isMe: true,
      isAudio: true,
      audioDuration: '0:11',
    ),
  ];

  final ScrollController _scrollController = ScrollController();

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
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
    return DismissKeyboard(
      child: Scaffold(
        backgroundColor: AppColors.bgColor,
        appBar: _buildAppBar(context),
        body: Column(
          children: [
            const ProductInfoCard(),
            Expanded(
              child: ListView.builder(
                controller: _scrollController,
                padding: EdgeInsets.only(top: 8.h, bottom: 20.h),
                itemCount: messages.length,
                itemBuilder: (context, index) {
                  return ChatMessageWidget(message: messages[index]);
                },
              ),
            ),
            ChatInputArea(
              onSendOffer: (amount, original, percent) {
                setState(() {
                  messages.add(
                    ChatMessageData(
                      text: '',
                      time: '10:28 AM',
                      isMe: false,
                      isOffer: true,
                      offerAmount: amount,
                      originalPrice: original,
                      percentage: percent,
                    ),
                  );
                });
                _scrollToBottom();
              },
              onSendAudio: (duration) {
                setState(() {
                  messages.add(
                    ChatMessageData(
                      text: '',
                      time: '10:32 AM',
                      isMe: true,
                      isAudio: true,
                      audioDuration: duration,
                    ),
                  );
                });
                _scrollToBottom();
              },
            ),
          ],
        ),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar(BuildContext context) {
    return AppBar(
      backgroundColor: AppColors.whiteColor,
      elevation: 0,
      leading: IconButton(
        icon: Image.asset(AppImages.arrowleft, height: 24.h, width: 24),
        onPressed: () => Navigator.pop(context),
      ),
      titleSpacing: 0,
      title: Row(
        children: [
          CircleAvatar(
            backgroundColor: AppColors.intigoColor,
            radius: 20.r,
            child: Text(
              'SK',
              style: AppTextStyles.title4.copyWith(color: AppColors.whiteColor),
            ),
          ),
          SizedBox(width: 10.w),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Sarah K.', style: AppTextStyles.title8),
              Row(
                children: [
                  Container(
                    width: 8.w,
                    height: 8.w,
                    decoration: const BoxDecoration(
                      color: AppColors.liveColor,
                      shape: BoxShape.circle,
                    ),
                  ),
                  SizedBox(width: 4.w),
                  Text(
                    'Online now',
                    style: AppTextStyles.descriptions.copyWith(
                      color: AppColors.liveColor,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
      actions: [
        IconButton(
          icon: const Icon(Icons.more_vert, color: AppColors.dotsColor),
          onPressed: () {},
        ),
      ],
    );
  }
}
