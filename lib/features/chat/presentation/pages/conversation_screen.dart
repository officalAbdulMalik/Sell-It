import 'package:cell_it/configs/app_images/app_images.dart';
import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/core/utils/dismiss_keyboard.dart';
import 'package:cell_it/configs/styles/app_text_styles.dart';
import 'package:cell_it/features/chat/presentation/widgets/chat_message_widget.dart';
import 'package:cell_it/features/chat/presentation/widgets/product_info_card.dart';
import 'package:cell_it/features/chat/presentation/widgets/chat_input_area.dart';
import 'package:cell_it/features/chat/presentation/bloc/room_bloc/room_bloc.dart';
import 'package:cell_it/features/chat/presentation/bloc/room_bloc/room_event.dart';
import 'package:cell_it/features/chat/presentation/bloc/room_bloc/room_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class ConversationScreen extends StatefulWidget {
  final String adId;
  const ConversationScreen({super.key, required this.adId});

  @override
  State<ConversationScreen> createState() => _ConversationScreenState();
}

class _ConversationScreenState extends State<ConversationScreen> {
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
      child: BlocProvider(
        create: (context) =>
            RoomBloc()..add(InitRoomRequested(adId: widget.adId)),
        child: Scaffold(
          backgroundColor: AppColors.bgColor,
          appBar: _buildAppBar(context),
          body: BlocConsumer<RoomBloc, RoomState>(
            listener: (context, state) {
              if (state is RoomLoaded) {
                _scrollToBottom();
              }
            },
            builder: (context, state) {
              if (state is RoomInitial || state is RoomLoading) {
                return Center(
                  child: CircularProgressIndicator(
                    color: AppColors.stepperTextColor,
                  ),
                );
              } else if (state is RoomFailure) {
                return Center(child: Text(state.message));
              } else if (state is RoomLoaded) {
                final messages = state.messages;
                return Column(
                  children: [
                    const ProductInfoCard(),
                    Expanded(
                      child: ListView.builder(
                        controller: _scrollController,
                        padding: EdgeInsets.only(top: 8.h, bottom: 20.h),
                        itemCount: messages.length,
                        itemBuilder: (context, index) {
                          final msg = messages[index];
                          // For dummy UI purpose, assume isMe is false unless we check ID
                          // Real app checks msg.senderId == TokenManager.instance.getUserId()
                          final isMe = false; // Add your logic here
                          final chatMsgData = ChatMessageData(
                            text: msg.message,
                            time: _formatTime(msg.createdAt),
                            isMe: isMe,
                          );
                          return ChatMessageWidget(message: chatMsgData);
                        },
                      ),
                    ),
                    ChatInputArea(
                      onSendOffer: (amount, original, percent) {
                        // Dummy
                      },
                      onSendAudio: (duration) {
                        // Dummy
                      },
                      onSendMessage: (text) {
                        context.read<RoomBloc>().add(
                          SendMessageRequested(message: text),
                        );
                      },
                    ),
                  ],
                );
              }
              return const SizedBox();
            },
          ),
        ),
      ),
    );
  }

  String _formatTime(String dateString) {
    if (dateString.isEmpty) return '';
    try {
      final date = DateTime.parse(dateString).toLocal();
      return '${date.hour}:${date.minute.toString().padLeft(2, '0')}';
    } catch (e) {
      return '';
    }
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
