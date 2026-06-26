import 'dart:convert';
import 'package:cell_it/core/constants/api_url.dart';
import 'package:cell_it/core/constants/local/shared_pref.dart';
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
import 'package:cell_it/features/home/presentation/bloc/feed_ad_bloc.dart';
import 'package:cell_it/features/home/presentation/bloc/feed_ad_event.dart';
import 'package:cell_it/features/home/presentation/bloc/feed_ad_state.dart';
import 'package:cell_it/features/create_ad/presentation/pages/create_listing_screen.dart';
import 'package:cell_it/features/navigation/presentation/pages/main_navigation_screen.dart';
import 'package:cell_it/features/navigation/presentation/widgets/app_bottom_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class ConversationScreen extends StatefulWidget {
  final String adId;
  final String sellerName;
  final String? roomId;

  const ConversationScreen({
    super.key,
    required this.adId,
    this.sellerName = 'Seller',
    this.roomId,
  });

  @override
  State<ConversationScreen> createState() => _ConversationScreenState();
}

class _ConversationScreenState extends State<ConversationScreen> {
  final ScrollController _scrollController = ScrollController();
  String _currentUserId = '';

  @override
  void initState() {
    super.initState();
    _loadUser();
  }

  void _loadUser() {
    _currentUserId = _getCurrentUserId();
    if (mounted) setState(() {});
  }

  String _getCurrentUserId() {
    if (_currentUserId.isNotEmpty) return _currentUserId;
    final userStr = SharedPref.instance.getUser();
    if (userStr != null && userStr.isNotEmpty) {
      try {
        final map = jsonDecode(userStr);
        return map['_id'] ?? map['id'] ?? '';
      } catch (e) {}
    }
    return '';
  }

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
      child: MultiBlocProvider(
        providers: [
          BlocProvider(
            create: (context) => RoomBloc()
              ..add(
                InitRoomRequested(adId: widget.adId, roomId: widget.roomId),
              ),
          ),
          BlocProvider(
            create: (context) =>
                FeedAdBloc()..add(FeedAdFetchRequested(widget.adId)),
          ),
        ],
        child: PopScope(
          canPop: false,
          onPopInvokedWithResult: (didPop, result) {
            if (didPop) return;
            Navigator.pushAndRemoveUntil(
              context,
              MaterialPageRoute(
                builder: (_) => const MainNavigationScreen(initialIndex: 1),
              ),
              (route) => false,
            );
          },
          child: Scaffold(
            backgroundColor: AppColors.bgColor,
          appBar: _buildAppBar(context),
          bottomNavigationBar: AppBottomBar(
            currentIndex: 1, // Chat tab
            onItemSelected: (index) {
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(
                  builder: (_) => MainNavigationScreen(initialIndex: index),
                ),
                (route) => false,
              );
            },
            onSellTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const CreateListingScreen()),
              );
            },
          ),
          body: BlocConsumer<RoomBloc, RoomState>(
            listener: (context, state) {
              if (state is RoomLoaded) {
                _scrollToBottom();
              }
            },
            builder: (context, state) {
              if (state is RoomInitial || state is RoomLoading) {
                return const _ConversationSkeleton();
              } else if (state is RoomFailure) {
                return Center(child: Text(state.message));
              } else if (state is RoomLoaded) {
                final messages = state.messages;
                return Column(
                  children: [
                    BlocBuilder<FeedAdBloc, FeedAdState>(
                      builder: (context, feedState) {
                        if (feedState is FeedAdLoaded) {
                          return ProductInfoCard(ad: feedState.ad);
                        } else if (feedState is FeedAdLoading) {
                          return const _AdSkeleton();
                        }
                        return const SizedBox.shrink();
                      },
                    ),
                    Expanded(
                      child: ListView.builder(
                        controller: _scrollController,
                        padding: EdgeInsets.only(top: 8.h, bottom: 20.h),
                        itemCount: messages.length,
                        itemBuilder: (context, index) {
                          final msg = messages[index];
                          final currentId = _getCurrentUserId();
                          final isMe =
                              msg.senderId == currentId && currentId.isNotEmpty;
                          final isAudio =
                              msg.messageType == 'audio' ||
                              msg.message.startsWith('[Audio:');
                          final isImage = msg.messageType == 'image';
                          final isOffer = msg.message.startsWith('[Offer:');

                          String? audioDuration;
                          String? audioPath;
                          String? imageUrl;
                          String? offerAmount;
                          String? originalPrice;
                          String? percentage;

                          if (msg.messageType == 'audio') {
                            audioPath = ApiUrl.resolveUrl(msg.mediaUrl);
                          } else if (msg.message.startsWith('[Audio:')) {
                            final content = msg.message.substring(
                              7,
                              msg.message.length - 1,
                            );
                            final parts = content.split(':');
                            if (parts.length >= 2) {
                              audioDuration = '${parts[0]}:${parts[1]}';
                              if (parts.length > 2) {
                                audioPath = parts.sublist(2).join(':');
                              }
                            }
                          } else if (isImage) {
                            imageUrl = ApiUrl.resolveUrl(msg.mediaUrl);
                          } else if (isOffer) {
                            final content = msg.message.substring(
                              7,
                              msg.message.length - 1,
                            );
                            final parts = content.split(':');
                            if (parts.isNotEmpty) offerAmount = parts[0];
                            if (parts.length > 1) originalPrice = parts[1];
                            if (parts.length > 2) percentage = parts[2];
                          }

                          final chatMsgData = ChatMessageData(
                            text: (isAudio || isOffer || isImage)
                                ? ''
                                : msg.message,
                            time: _formatTime(msg.createdAt),
                            isMe: isMe,
                            isAudio: isAudio,
                            isImage: isImage,
                            isOffer: isOffer,
                            audioDuration: audioDuration,
                            audioPath: audioPath,
                            imageUrl: imageUrl,
                            offerAmount: offerAmount,
                            originalPrice: originalPrice,
                            percentage: percentage,
                          );
                          return ChatMessageWidget(
                            message: chatMsgData,
                            onDeleteChat: () {
                              context.read<RoomBloc>().add(
                                DeleteRoomRequested(
                                  roomId: state.roomId,
                                  onComplete: (success) {
                                    if (success) {
                                      // Do nothing, the bloc will reload the room history automatically.
                                    } else {
                                      ScaffoldMessenger.of(
                                        context,
                                      ).showSnackBar(
                                        const SnackBar(
                                          content: Text(
                                            'Failed to delete chat.',
                                          ),
                                        ),
                                      );
                                    }
                                  },
                                ),
                              );
                            },
                          );
                        },
                      ),
                    ),
                    ChatInputArea(
                      isSending: state.isSending,
                      onSendOffer: (amount, original, percent, onComplete) {
                        context.read<RoomBloc>().add(
                          SendOfferRequested(
                            amount: amount,
                            originalPrice: original,
                            percentage: percent,
                            onComplete: onComplete,
                          ),
                        );
                      },
                      onSendAudio: (duration, path) {
                        context.read<RoomBloc>().add(
                          SendMessageRequested(
                            message: '[Audio:$duration:$path]',
                          ),
                        );
                      },
                      onSendMedia: (filePath, messageType) {
                        context.read<RoomBloc>().add(
                          SendMediaMessageRequested(
                            filePath: filePath,
                            messageType: messageType,
                          ),
                        );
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
    final initials = widget.sellerName.trim().isNotEmpty
        ? widget.sellerName
              .trim()
              .split(' ')
              .map((e) => e.isNotEmpty ? e[0] : '')
              .take(2)
              .join()
              .toUpperCase()
        : 'S';
    if (initials.isEmpty) {
      // Fallback
    }

    return AppBar(
      backgroundColor: AppColors.whiteColor,
      elevation: 0,
      leading: IconButton(
        icon: Image.asset(AppImages.arrowleft, height: 24.h, width: 24),
        onPressed: () {
          Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(
              builder: (_) => const MainNavigationScreen(initialIndex: 1),
            ),
            (route) => false,
          );
        },
      ),
      titleSpacing: 0,
      title: Row(
        children: [
          CircleAvatar(
            backgroundColor: AppColors.intigoColor,
            radius: 20.r,
            child: Text(
              initials.isNotEmpty ? initials : 'S',
              style: AppTextStyles.title4.copyWith(color: AppColors.whiteColor),
            ),
          ),
          SizedBox(width: 10.w),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(widget.sellerName, style: AppTextStyles.title8),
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

class _ConversationSkeleton extends StatelessWidget {
  const _ConversationSkeleton();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Fake product info card skeleton
        const _AdSkeleton(),
        // Fake chat messages
        Expanded(
          child: ListView(
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
            children: [
              _buildShimmerBubble(isMe: false, width: 200.w),
              SizedBox(height: 16.h),
              _buildShimmerBubble(isMe: true, width: 150.w),
              SizedBox(height: 16.h),
              _buildShimmerBubble(isMe: false, width: 220.w),
              SizedBox(height: 16.h),
              _buildShimmerBubble(isMe: true, width: 100.w),
              SizedBox(height: 16.h),
              _buildShimmerBubble(isMe: false, width: 180.w),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildShimmerBubble({required bool isMe, required double width}) {
    return Align(
      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: _Shimmer(width: width, height: 40.h, radius: 20.r),
    );
  }
}

class _Shimmer extends StatelessWidget {
  final double width;
  final double height;
  final double radius;

  const _Shimmer({required this.width, required this.height, this.radius = 8});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: AppColors.borderOutlineColor,
        borderRadius: BorderRadius.circular(radius),
      ),
    );
  }
}

class _AdSkeleton extends StatelessWidget {
  const _AdSkeleton();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 90.h,
      margin: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: AppColors.whiteColor.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(20.r),
      ),
      child: Row(
        children: [
          SizedBox(width: 16.w),
          _Shimmer(width: 60.r, height: 60.r, radius: 12.r),
          SizedBox(width: 16.w),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _Shimmer(width: 120.w, height: 16.h),
                SizedBox(height: 8.h),
                _Shimmer(width: 80.w, height: 14.h),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
