import 'dart:convert';
import 'dart:developer';

import 'package:intl/intl.dart';
import 'package:cell_it/core/constants/api_url.dart';
import 'package:cell_it/core/constants/local/shared_pref.dart';
import 'package:cell_it/configs/app_images/app_images.dart';
import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/core/utils/dismiss_keyboard.dart';
import 'package:cell_it/configs/styles/app_text_styles.dart';
import 'package:cell_it/core/widgets/dialogs/action_confirmation_dialog.dart';
import 'package:cell_it/features/chat/presentation/widgets/chat_message_widget.dart';
import 'package:cell_it/features/chat/presentation/widgets/product_info_card.dart';
import 'package:cell_it/features/chat/presentation/widgets/chat_input_area.dart';
import 'package:cell_it/features/chat/presentation/bloc/room_bloc/room_bloc.dart';
import 'package:cell_it/features/chat/presentation/bloc/room_bloc/room_event.dart';
import 'package:cell_it/features/chat/presentation/bloc/room_bloc/room_state.dart';
import 'package:cell_it/features/home/presentation/bloc/feed_ad_bloc.dart';
import 'package:cell_it/features/home/presentation/bloc/feed_ad_event.dart';
import 'package:cell_it/features/home/presentation/bloc/feed_ad_state.dart';
import 'package:cell_it/features/chat/presentation/bloc/inbox_bloc/inbox_bloc.dart';
import 'package:cell_it/features/chat/presentation/bloc/inbox_bloc/inbox_event.dart';
import 'package:cell_it/features/navigation/presentation/pages/main_navigation_screen.dart';
import 'package:cell_it/features/report/presentation/bloc/report_bloc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:cell_it/core/utils/responsive.dart';
import 'package:cell_it/core/localization/app_locale.dart';

class ConversationScreen extends StatelessWidget {
  final String adId;
  final String sellerName;
  final String? roomId;
  final String? otherUserId;
  final bool isEmbedded;

  const ConversationScreen({
    super.key,
    required this.adId,
    this.sellerName = 'Seller',
    this.roomId,
    this.otherUserId,
    this.isEmbedded = false,
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => FeedAdBloc(),
      child: ConversationView(
        adId: adId,
        sellerName: sellerName,
        roomId: roomId,
        otherUserId: otherUserId,
        isEmbedded: isEmbedded,
      ),
    );
  }
}

class ConversationView extends StatefulWidget {
  final String adId;
  final String sellerName;
  final String? roomId;
  final String? otherUserId;
  final bool isEmbedded;

  const ConversationView({
    super.key,
    required this.adId,
    this.sellerName = 'Seller',
    this.roomId,
    this.otherUserId,
    this.isEmbedded = false,
  });

  @override
  State<ConversationView> createState() => _ConversationViewState();
}

class _ConversationViewState extends State<ConversationView> {
  final ScrollController _scrollController = ScrollController();
  final TextEditingController _amountController = TextEditingController();

  bool _isFetchingLocation = false;
  String _currentUserId = '';

  @override
  void initState() {
    super.initState();
    _loadUser();
    context.read<RoomBloc>().add(
      InitRoomRequested(
        adId: widget.adId,
        roomId: widget.roomId,
        otherUserId: widget.otherUserId,
      ),
    );
    // Only fetch ad details if we have a valid adId
    if (widget.adId.isNotEmpty) {
      context.read<FeedAdBloc>().add(FeedAdFetchRequested(widget.adId));
    }
  }

  void _loadUser() {
    _currentUserId = _getCurrentUserId();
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

  void _handleBackNavigation(BuildContext ctx) {
    final roomState = context.read<RoomBloc>().state;
    final bool hasMessages =
        roomState is RoomLoaded && roomState.messages.isNotEmpty;

    if (hasMessages) {
      if (widget.isEmbedded) {
        return;
      }
      Navigator.pushAndRemoveUntil(
        ctx,
        MaterialPageRoute(
          builder: (_) => const MainNavigationScreen(initialIndex: 1),
        ),
        (route) => false,
      );
    } else {
      if (Navigator.canPop(ctx)) {
        Navigator.pop(ctx);
      } else {
        Navigator.pushAndRemoveUntil(
          ctx,
          MaterialPageRoute(
            builder: (_) => const MainNavigationScreen(initialIndex: 1),
          ),
          (route) => false,
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return DismissKeyboard(
      child: PopScope(
        canPop: false,
        onPopInvokedWithResult: (didPop, result) {
          if (didPop) return;
          _handleBackNavigation(context);
        },
        child: Scaffold(
          resizeToAvoidBottomInset: true,
          backgroundColor: AppColors.bgColor,
          appBar: _buildAppBar(context),
          bottomNavigationBar: BlocBuilder<RoomBloc, RoomState>(
            builder: (context, state) {
              if (state is! RoomLoaded) return const SizedBox.shrink();
              Widget bottomWidget;
              if (state.isBlocked || state.isBlockedByOtherUser) {
                bottomWidget = Container(
                  width: double.infinity,
                  padding: EdgeInsets.symmetric(vertical: 20, horizontal: 16),
                  color: AppColors.whiteColor,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        state.isBlockedByOtherUser
                            ? context.l10n.cannotReplyConversation
                            : context.l10n.youBlockedUser,
                        style: AppTextStyles.title4.copyWith(
                          color: state.isBlockedByOtherUser
                              ? AppColors.subtitleTextColor
                              : AppColors.primaryColor,
                        ),
                      ),
                      if (!state.isBlockedByOtherUser) ...[
                        SizedBox(height: 10),
                        ElevatedButton(
                          onPressed: () {
                            if (widget.otherUserId != null) {
                              context.read<RoomBloc>().add(
                                UnblockUserRequested(
                                  userIdToUnblock: widget.otherUserId!,
                                  onComplete: (success) {},
                                ),
                              );
                            }
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.buttonColor,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                          child: Text(
                            context.l10n.unblock,
                            style: AppTextStyles.buttonText,
                          ),
                        ),
                      ],
                    ],
                  ),
                );
              } else {
                bottomWidget = BlocBuilder<FeedAdBloc, FeedAdState>(
                  builder: (context, feedState) {
                    bool isSeller = false;
                    if (feedState is FeedAdLoaded) {
                      isSeller = feedState.seller.sellerId == _currentUserId;
                    }
                    return ChatInputArea(
                      showOfferButton: !isSeller,
                      isSending: state.isSending,
                      isChatEmpty: state.messages.isEmpty,
                      adPrice: feedState is FeedAdLoaded
                          ? feedState.ad.aiAnalysis.estimatedMarketPrice.toInt()
                          : 0,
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
                      onSendLocation: (lat, lng) {
                        context.read<RoomBloc>().add(
                          SendLocationRequested(latitude: lat, longitude: lng),
                        );
                      },
                      onLocationFetchStart: () {
                        setState(() {
                          _isFetchingLocation = true;
                        });
                        _scrollToBottom();
                      },
                      onLocationFetchEnd: () {
                        setState(() {
                          _isFetchingLocation = false;
                        });
                      },
                    );
                  },
                );
              }
              return bottomWidget;
            },
          ),
          body: BlocConsumer<RoomBloc, RoomState>(
            listener: (context, state) {
              if (state is RoomLoaded) {
                if (state.toastMessage != null) {
                  ScaffoldMessenger.of(
                    context,
                  ).showSnackBar(SnackBar(content: Text(state.toastMessage!)));
                  context.read<RoomBloc>().add(ClearToastMessage());
                }
                _scrollToBottom();
              }
            },
            builder: (context, state) {
              if (state is RoomInitial || state is RoomLoading) {
                return const _ConversationSkeleton();
              } else if (state is RoomFailure) {
                return Center(child: Text(state.message));
              } else if (state is RoomLoaded) {
                return BlocBuilder<FeedAdBloc, FeedAdState>(
                  builder: (context, feedState) {
                    final messages = state.messages.where((msg) {
                      final isStructuredOffer = msg.message.startsWith(
                        '[Offer:',
                      );
                      if (isStructuredOffer) return true;

                      final textLower = msg.message.toLowerCase();
                      final isBackendOfferText =
                          msg.messageType == 'offer' ||
                          textLower.startsWith('sent an offer:') ||
                          textLower.startsWith('received an offer:');

                      if (isBackendOfferText) {
                        // Extract the numeric amount from this backend text message
                        final amountMatch = RegExp(
                          r'[\d,]+',
                        ).firstMatch(msg.message);
                        final backendAmount = amountMatch
                            ?.group(0)
                            ?.replaceAll(',', '');

                        // Only suppress if a structured [Offer:] bubble with the same amount already exists
                        if (backendAmount != null && backendAmount.isNotEmpty) {
                          final hasPairedStructured = state.messages.any((m) {
                            if (!m.message.startsWith('[Offer:')) return false;
                            final structuredAmountMatch = RegExp(
                              r'[\d,]+',
                            ).firstMatch(m.message);
                            final structuredAmount = structuredAmountMatch
                                ?.group(0)
                                ?.replaceAll(',', '');
                            return structuredAmount == backendAmount;
                          });
                          if (hasPairedStructured) return false;
                        }
                      }
                      return true;
                    }).toList();

                    return Stack(
                      children: [
                        Column(
                          children: [
                            if (MediaQuery.of(context).viewInsets.bottom == 0 &&
                                MediaQuery.of(context).orientation ==
                                    Orientation.portrait)
                              if (feedState is FeedAdLoaded)
                                ProductInfoCard(ad: feedState.ad)
                              else if (feedState is FeedAdLoading)
                                const _AdSkeleton()
                              else
                                const SizedBox.shrink(),
                            Expanded(
                              child: ListView.builder(
                                controller: _scrollController,
                                physics: const AlwaysScrollableScrollPhysics(),
                                padding: EdgeInsets.only(
                                  top: 8.sp,
                                  bottom: 20.sp,
                                ),
                                itemCount:
                                    messages.length +
                                    (_isFetchingLocation ? 1 : 0),
                                itemBuilder: (context, index) {
                                  if (index == messages.length) {
                                    return Padding(
                                      padding: EdgeInsets.only(
                                        right: 16.sp,
                                        bottom: 16.sp,
                                      ),
                                      child: Align(
                                        alignment: Alignment.centerRight,
                                        child: _Shimmer(
                                          width: 240.sp,
                                          height: 110.sp,
                                          radius: 22,
                                        ),
                                      ),
                                    );
                                  }
                                  final msg = messages[index];
                                  final currentId = _getCurrentUserId();
                                  final isMe =
                                      msg.senderId == currentId &&
                                      currentId.isNotEmpty;
                                  final isAudio =
                                      msg.messageType == 'audio' ||
                                      msg.message.startsWith('[Audio:');
                                  final isImage = msg.messageType == 'image';
                                  final isLocation =
                                      msg.messageType == 'location';
                                  final textLower = msg.message.toLowerCase();
                                  final isOffer =
                                      msg.message.startsWith('[Offer:') ||
                                      msg.messageType == 'offer' ||
                                      textLower.startsWith('sent an offer:') ||
                                      textLower.startsWith(
                                        'received an offer:',
                                      );

                                  String? audioDuration;
                                  String? audioPath;
                                  String? imageUrl;
                                  String? offerAmount;
                                  String? originalPrice;
                                  String? percentage;

                                  if (msg.messageType == 'audio') {
                                    if (msg.mediaUrl != null &&
                                        msg.mediaUrl!.startsWith('local:')) {
                                      audioPath = msg.mediaUrl!.replaceFirst(
                                        'local:',
                                        '',
                                      );
                                    } else {
                                      audioPath = ApiUrl.resolveUrl(
                                        msg.mediaUrl,
                                      );
                                    }
                                  } else if (msg.message.startsWith(
                                    '[Audio:',
                                  )) {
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
                                    // Preserve local: prefix so the widget can display
                                    // it instantly from disk before the API responds.
                                    imageUrl =
                                        (msg.mediaUrl != null &&
                                            msg.mediaUrl!.startsWith('local:'))
                                        ? msg.mediaUrl!
                                        : ApiUrl.resolveUrl(msg.mediaUrl);
                                  } else if (isOffer) {
                                    if (msg.message.startsWith('[Offer:')) {
                                      final content = msg.message.substring(
                                        7,
                                        msg.message.length - 1,
                                      );
                                      final parts = content.split(':');
                                      if (parts.isNotEmpty) {
                                        offerAmount = parts[0].replaceFirst(
                                          RegExp(r'^Rs\s*'),
                                          '',
                                        );
                                      }
                                      if (parts.length > 1) {
                                        originalPrice = parts[1];
                                      }
                                      if (parts.length > 2) {
                                        percentage = parts[2];
                                      }
                                    } else {
                                      final match = RegExp(
                                        r'[\d,]+',
                                      ).firstMatch(msg.message);
                                      offerAmount =
                                          (match != null
                                                  ? match.group(0)
                                                  : msg.message)
                                              ?.replaceFirst(
                                                RegExp(r'^Rs\s*'),
                                                '',
                                              );
                                      if (feedState is FeedAdLoaded) {
                                        final askingPrice = feedState
                                            .ad
                                            .aiAnalysis
                                            .estimatedMarketPrice;
                                        if (askingPrice > 0) {
                                          originalPrice ??=
                                              'Rs ${feedState.ad.displayPrice}';
                                          final cleanOffer = num.tryParse(
                                            offerAmount?.replaceAll(',', '') ??
                                                '',
                                          );
                                          if (cleanOffer != null &&
                                              cleanOffer > 0) {
                                            final pct =
                                                ((cleanOffer / askingPrice) *
                                                        100)
                                                    .round();
                                            percentage ??= '$pct%';
                                          }
                                        }
                                      }
                                    }
                                  }

                                  final chatMsgData = ChatMessageData(
                                    text: (isAudio || isOffer || isImage)
                                        ? ''
                                        : msg.message,
                                    time: _formatTime(msg.createdAt),
                                    isMe: isMe,
                                    isAudio: isAudio,
                                    isImage: isImage,
                                    isLocation: isLocation,
                                    isOffer: isOffer,
                                    audioDuration: audioDuration,
                                    audioPath: audioPath,
                                    imageUrl: imageUrl,
                                    offerAmount: offerAmount,
                                    originalPrice: originalPrice,
                                    percentage: percentage,
                                    hasError: msg.hasError,
                                    latitude: msg.latitude,
                                    longitude: msg.longitude,
                                  );
                                  return ChatMessageWidget(
                                    message: chatMsgData,
                                    otherUserId: widget.otherUserId ?? '',
                                    isDeleting: state.deletingMessageIds
                                        .contains(msg.id),
                                    onDelete: () {
                                      context.read<RoomBloc>().add(
                                        DeleteSingleMessageRequested(
                                          messageId: msg.id,
                                          onComplete: (success) {
                                            if (!success && context.mounted) {
                                              ScaffoldMessenger.of(
                                                context,
                                              ).showSnackBar(
                                                SnackBar(
                                                  content: Text(
                                                    context
                                                        .l10n
                                                        .failedToDeleteMessage,
                                                  ),
                                                ),
                                              );
                                            }
                                          },
                                        ),
                                      );
                                    },
                                    onDeleteChat: () {
                                      context.read<RoomBloc>().add(
                                        DeleteRoomRequested(
                                          roomId: state.roomId,
                                          onComplete: (success) {
                                            if (!success && context.mounted) {
                                              ScaffoldMessenger.of(
                                                context,
                                              ).showSnackBar(
                                                SnackBar(
                                                  content: Text(
                                                    context
                                                        .l10n
                                                        .failedToDeleteChat,
                                                  ),
                                                ),
                                              );
                                            }
                                          },
                                        ),
                                      );
                                    },
                                    onBlockUser: (userId) {
                                      context.read<RoomBloc>().add(
                                        BlockUserRequested(
                                          userIdToBlock: userId,
                                          onComplete: (success) {},
                                        ),
                                      );
                                    },
                                  );
                                },
                              ),
                            ),
                          ],
                        ),
                        // Loading shimmer overlay during block/delete
                        if (state.isActionLoading)
                          Positioned.fill(
                            child: Container(
                              color: AppColors.bgColor,
                              child: const _ConversationSkeleton(),
                            ),
                          ),
                      ],
                    );
                  },
                );
              }
              return const SizedBox();
            },
          ), // End BlocConsumer
        ), // End Scaffold
      ), // End PopScope
    ); // End DismissKeyboard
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
    String finalSellerName = widget.sellerName;
    final state = context.watch<RoomBloc>().state;

    // Dynamically get the other user's name from the loaded messages
    if (state is RoomLoaded && state.messages.isNotEmpty) {
      final currentId = _getCurrentUserId();
      final otherMsg = state.messages.firstWhere(
        (msg) =>
            msg.senderId != currentId &&
            msg.senderName != null &&
            msg.senderName!.isNotEmpty,
        orElse: () => state.messages.first,
      );
      if (otherMsg.senderId != currentId &&
          otherMsg.senderName != null &&
          otherMsg.senderName!.isNotEmpty) {
        finalSellerName = otherMsg.senderName!;
      }
    }

    final isTablet = Responsive.isTablet(context);
    String initials = '';
    final parts = finalSellerName.trim().split(RegExp(r'\s+'));
    if (parts.isNotEmpty && parts[0].isNotEmpty) {
      initials += parts[0][0].toUpperCase();
    }
    if (parts.length > 1 && parts[1].isNotEmpty) {
      initials += parts[1][0].toUpperCase();
    }
    final isLandscape =
        MediaQuery.of(context).orientation == Orientation.landscape;

    return AppBar(
      backgroundColor: AppColors.whiteColor,
      elevation: 0,
      automaticallyImplyLeading: !widget.isEmbedded,
      toolbarHeight: isLandscape ? 72 : (isTablet ? 56.sp : kToolbarHeight),
      leading: widget.isEmbedded
          ? null
          : IconButton(
              icon: Image.asset(
                AppImages.arrowleft,
                matchTextDirection: true,
                height: isTablet ? 24.sp : 24.sp,
                width: isTablet ? 24.sp : 24,
              ),
              onPressed: () {
                _handleBackNavigation(context);
              },
            ),
      titleSpacing: widget.isEmbedded ? 16.sp : 0,
      title: Row(
        children: [
          CircleAvatar(
            backgroundColor: AppColors.intigoColor,
            radius: isTablet ? 20.r : 20.r,
            child: Text(
              initials.isNotEmpty ? initials : 'S',
              style: AppTextStyles.title8.copyWith(
                color: AppColors.whiteColor,
                fontSize: isTablet ? 14.sp : 14.sp,
              ),
            ),
          ),
          SizedBox(width: isTablet ? 10.sp : 10.sp),
          Flexible(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  finalSellerName,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.title8.copyWith(
                    fontSize: isTablet ? 15.sp : null,
                  ),
                ),
                BlocBuilder<RoomBloc, RoomState>(
                  builder: (context, state) {
                    bool isOnline = false;
                    String? lastSeen;
                    if (state is RoomLoaded) {
                      isOnline = state.isOnline;
                      lastSeen = state.lastSeen;
                    }
                    if (isOnline) {
                      return Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: isTablet ? 8.sp : 8.sp,
                            height: isTablet ? 8.sp : 8.sp,
                            decoration: const BoxDecoration(
                              color: AppColors.liveColor,
                              shape: BoxShape.circle,
                            ),
                          ),
                          SizedBox(width: 4.sp),
                          Text(
                            context.l10n.onlineNow,
                            style: AppTextStyles.descriptions.copyWith(
                              fontWeight: FontWeight.w400,
                              fontSize: isTablet ? 12.sp : null,
                              color: AppColors.liveColor,
                            ),
                          ),
                        ],
                      );
                    } else {
                      String formattedLastSeen = context.l10n.offline;
                      if (lastSeen != null) {
                        try {
                          final date = DateTime.parse(lastSeen).toLocal();
                          formattedLastSeen = context.l10n.lastSeenAt(
                            DateFormat.jm().format(date),
                          );
                        } catch (_) {
                          formattedLastSeen = context.l10n.lastSeenRaw(
                            lastSeen,
                          );
                        }
                      }

                      return Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: isTablet ? 8.sp : 8.sp,
                            height: isTablet ? 8.sp : 8.sp,
                            decoration: const BoxDecoration(
                              color: Colors.grey,
                              shape: BoxShape.circle,
                            ),
                          ),
                          SizedBox(width: 4.sp),
                          Text(
                            formattedLastSeen,
                            style: AppTextStyles.descriptions.copyWith(
                              fontWeight: FontWeight.w400,
                              fontSize: isTablet ? 12.sp : null,
                              color: Colors.grey,
                            ),
                          ),
                        ],
                      );
                    }
                  },
                ),
              ],
            ),
          ),
        ],
      ),
      actions: [
        IconButton(
          icon: const Icon(Icons.more_vert, color: AppColors.dotsColor),
          onPressed: () {
            final bloc = context.read<RoomBloc>();
            final roomState = bloc.state;
            final roomId = roomState is RoomLoaded ? roomState.roomId : '';

            final reportBloc = context.read<ReportBloc>();
            showModalBottomSheet(
              context: context,
              isScrollControlled: true,
              backgroundColor: Colors.transparent,
              builder: (sheetCtx) => BlocProvider.value(
                value: reportBloc,
                child: MessageOptionsBottomSheet(
                  otherUserId: widget.otherUserId ?? '',
                  onDeleteChat: () {
                    if (roomId.isEmpty) return;
                    try {
                      context.read<InboxBloc>().add(
                        DeleteInboxRoomRequested(roomId: roomId),
                      );
                    } catch (_) {}
                    bloc.add(
                      DeleteRoomRequested(
                        roomId: roomId,
                        onComplete: (success) {
                          if (success && context.mounted) {
                            Navigator.pushAndRemoveUntil(
                              context,
                              MaterialPageRoute(
                                builder: (_) =>
                                    const MainNavigationScreen(initialIndex: 1),
                              ),
                              (route) => false,
                            );
                          } else if (!success && context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(context.l10n.failedToDeleteChat),
                              ),
                            );
                          }
                        },
                      ),
                    );
                  },
                  onBlockUser: (userId) {
                    bloc.add(
                      BlockUserRequested(
                        userIdToBlock: userId,
                        onComplete: (success) {},
                      ),
                    );
                  },
                ),
              ), // closes BlocProvider.value
            ); // closes showModalBottomSheet
          },
        ),
      ],
    );
  }

  Widget _buildTabletPopupMenu(BuildContext context) {
    return PopupMenuButton<int>(
      icon: const Icon(Icons.more_vert, color: AppColors.dotsColor),
      color: AppColors.whiteColor,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      offset: const Offset(0, 48),
      onSelected: (value) {
        final bloc = context.read<RoomBloc>();
        final roomState = bloc.state;
        final roomId = roomState is RoomLoaded ? roomState.roomId : '';
        final reportBloc = context.read<ReportBloc>();

        if (value == 0) {
          showDialog(
            context: context,
            builder: (context) => ActionConfirmationDialog(
              title: context.l10n.deleteChat,
              subtitle: context.l10n.deleteChatConfirm,
              isDestructive: true,
              onYes: () {
                if (roomId.isEmpty) return;
                try {
                  context.read<InboxBloc>().add(
                    DeleteInboxRoomRequested(roomId: roomId),
                  );
                } catch (_) {}
                bloc.add(
                  DeleteRoomRequested(
                    roomId: roomId,
                    onComplete: (success) {
                      if (success && context.mounted) {
                        Navigator.pushAndRemoveUntil(
                          context,
                          MaterialPageRoute(
                            builder: (_) =>
                                const MainNavigationScreen(initialIndex: 1),
                          ),
                          (route) => false,
                        );
                      } else if (!success && context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(context.l10n.failedToDeleteChat),
                          ),
                        );
                      }
                    },
                  ),
                );
              },
            ),
          );
        } else if (value == 1) {
          showModalBottomSheet(
            context: context,
            isScrollControlled: true,
            backgroundColor: Colors.transparent,
            builder: (context) => BlocProvider.value(
              value: reportBloc,
              child: ReportUserBottomSheet(
                otherUserId: widget.otherUserId ?? '',
              ),
            ),
          );
        } else if (value == 2) {
          showDialog(
            context: context,
            builder: (context) => ActionConfirmationDialog(
              title: context.l10n.blockUser,
              subtitle: context.l10n.blockUserConfirm,
              isDestructive: true,
              onYes: () {
                if (widget.otherUserId != null &&
                    widget.otherUserId!.isNotEmpty) {
                  bloc.add(
                    BlockUserRequested(
                      userIdToBlock: widget.otherUserId!,
                      onComplete: (success) {},
                    ),
                  );
                }
              },
            ),
          );
        }
      },
      itemBuilder: (context) => [
        PopupMenuItem(
          value: 0,
          child: Row(
            children: [
              Container(
                padding: EdgeInsets.all(8.sp),
                decoration: BoxDecoration(
                  color: AppColors.redColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(10.r),
                ),
                child: Image.asset(
                  AppImages.delete,
                  height: 16.sp,
                  width: 16.sp,
                  color: AppColors.redColor,
                ),
              ),
              SizedBox(width: 12.sp),
              Text(
                context.l10n.deleteChat,
                style: AppTextStyles.bodyMedium19.copyWith(
                  color: AppColors.redColor,
                  fontSize: 12.sp,
                ),
              ),
            ],
          ),
        ),
        PopupMenuItem(
          value: 1,
          child: Row(
            children: [
              Container(
                padding: EdgeInsets.all(8.sp),
                decoration: BoxDecoration(
                  color: AppColors.blackTextColor.withValues(alpha: 0.05),
                  borderRadius: BorderRadius.circular(10.r),
                ),
                child: Image.asset(
                  AppImages.reportuser,
                  height: 16.sp,
                  width: 16.sp,
                ),
              ),
              SizedBox(width: 12.sp),
              Text(
                context.l10n.reportUser,
                style: AppTextStyles.bodyMedium19.copyWith(
                  color: AppColors.blackTextColor,
                  fontSize: 12.sp,
                ),
              ),
            ],
          ),
        ),
        PopupMenuItem(
          value: 2,
          child: Row(
            children: [
              Container(
                padding: EdgeInsets.all(8.sp),
                decoration: BoxDecoration(
                  color: AppColors.blackTextColor.withValues(alpha: 0.05),
                  borderRadius: BorderRadius.circular(10.r),
                ),
                child: Image.asset(
                  AppImages.blockuser,
                  height: 16.sp,
                  width: 16.sp,
                ),
              ),
              SizedBox(width: 12.sp),
              Text(
                context.l10n.blockUser,
                style: AppTextStyles.bodyMedium19.copyWith(
                  color: AppColors.blackTextColor,
                  fontSize: 12.sp,
                ),
              ),
            ],
          ),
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
            padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            children: [
              _buildShimmerBubble(isMe: false, width: 200),
              SizedBox(height: 16),
              _buildShimmerBubble(isMe: true, width: 150),
              SizedBox(height: 16),
              _buildShimmerBubble(isMe: false, width: 220),
              SizedBox(height: 16),
              _buildShimmerBubble(isMe: true, width: 100),
              SizedBox(height: 16),
              _buildShimmerBubble(isMe: false, width: 180),
            ],
          ),
        ),
        // Fake input area
        Container(
          padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: const BoxDecoration(
            color: AppColors.whiteColor,
            border: Border(top: BorderSide(color: Color(0xFFE5E7EB))),
          ),
          child: Row(
            children: [
              _Shimmer(width: 40, height: 40, radius: 20),
              SizedBox(width: 12),
              Expanded(
                child: _Shimmer(width: double.infinity, height: 40, radius: 20),
              ),
              SizedBox(width: 12),
              _Shimmer(width: 40, height: 40, radius: 20),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildShimmerBubble({required bool isMe, required double width}) {
    return Align(
      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: _Shimmer(width: width, height: 40, radius: 20),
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
      height: 90,
      margin: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.whiteColor.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          SizedBox(width: 16),
          _Shimmer(width: 60, height: 60, radius: 12),
          SizedBox(width: 16),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _Shimmer(width: 120, height: 16),
                SizedBox(height: 8),
                _Shimmer(width: 80, height: 14),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
