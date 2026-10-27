import 'dart:async';
import 'dart:io';
import 'dart:math' as math;
import 'package:audioplayers/audioplayers.dart';
import 'package:cell_it/configs/app_images/app_images.dart';
import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/configs/styles/app_text_styles.dart';
import 'package:cell_it/core/widgets/dialogs/action_confirmation_dialog.dart';

import 'package:cell_it/features/report/presentation/bloc/report_bloc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:shimmer/shimmer.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:cell_it/core/utils/responsive.dart';
import 'package:cell_it/core/localization/app_locale.dart';

class ChatMessageData {
  final String text;
  final String time;
  final bool isMe;
  final bool isOffer;
  final bool isLocation;
  final bool isAudio;
  final bool isImage;
  final String? audioDuration;
  final String? audioPath;
  final String? imageUrl;
  final String? offerAmount;
  final String? originalPrice;
  final String? percentage;
  final bool hasError;
  final double? latitude;
  final double? longitude;

  const ChatMessageData({
    required this.text,
    required this.time,
    required this.isMe,
    this.isOffer = false,
    this.isLocation = false,
    this.isAudio = false,
    this.isImage = false,
    this.audioDuration,
    this.audioPath,
    this.imageUrl,
    this.offerAmount,
    this.originalPrice,
    this.percentage,
    this.hasError = false,
    this.latitude,
    this.longitude,
  });
}

class ChatMessageWidget extends StatelessWidget {
  final ChatMessageData message;
  final VoidCallback? onDeleteChat;
  final VoidCallback? onDelete;
  final void Function(String userId)? onBlockUser;
  final String otherUserId;
  final bool isDeleting;

  const ChatMessageWidget({
    super.key,
    required this.message,
    this.onDeleteChat,
    this.onDelete,
    this.onBlockUser,
    this.otherUserId = '',
    this.isDeleting = false,
  });

  void _showOptionsBottomSheet(BuildContext context) {
    final reportBloc = context.read<ReportBloc>();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return BlocProvider.value(
          value: reportBloc,
          child: MessageOptionsBottomSheet(
            onDeleteMessage:
                onDelete, // Pass the single message delete callback
            onBlockUser: onBlockUser,
            otherUserId: otherUserId,
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final isTablet = Responsive.isTablet(context);

    if (isDeleting) {
      return Align(
        alignment: message.isMe ? Alignment.centerRight : Alignment.centerLeft,
        child: Container(
          margin: EdgeInsets.only(
            bottom: isTablet ? 8.sp : 12.sp,
            left: isTablet ? 12.sp : 16.sp,
            right: isTablet ? 12.sp : 16.sp,
          ),
          width: isTablet ? 140.sp : 150.sp,
          height: isTablet ? 50.sp : 60.sp,
          decoration: BoxDecoration(
            color: AppColors.borderOutlineColor,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(18.r),
              topRight: Radius.circular(18.r),
              bottomLeft: Radius.circular(message.isMe ? 16.r : 4.r),
              bottomRight: Radius.circular(message.isMe ? 4.r : 16.r),
            ),
          ),
        ),
      );
    }

    if (message.isLocation) {
      return Align(
        alignment: message.isMe ? Alignment.centerRight : Alignment.centerLeft,
        child: Padding(
          padding: EdgeInsets.only(
            bottom: isTablet ? 8.sp : 12.sp,
            left: isTablet ? 12.sp : 16.sp,
            right: isTablet ? 12.sp : 16.sp,
          ),
          child: _buildLocationContent(context),
        ),
      );
    }

    return Align(
      alignment: message.isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: GestureDetector(
        onLongPress: () => _showOptionsBottomSheet(context),
        child: Container(
          margin: EdgeInsets.only(
            bottom: isTablet ? 8.sp : 12.sp,
            left: isTablet ? 12.sp : 15.sp,
            right: isTablet ? 12.sp : 15.sp,
          ),
          padding: message.isImage
              ? EdgeInsets.zero
              : EdgeInsets.symmetric(
                  horizontal: isTablet ? 14.sp : 14.sp,
                  vertical: isTablet ? 10.sp : 10.sp,
                ),
          constraints: BoxConstraints(maxWidth: isTablet ? 340.sp : 260.sp),
          decoration: BoxDecoration(
            color: message.isImage
                ? Colors.transparent
                : (message.isMe
                      ? AppColors.stepperTextColor
                      : AppColors.whiteColor),
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(18.r),
              topRight: Radius.circular(18.r),
              bottomLeft: Radius.circular(message.isMe ? 18.r : 4.r),
              bottomRight: Radius.circular(message.isMe ? 4.r : 18.r),
            ),
          ),
          child: message.isAudio
              ? _AudioBubbleWidget(message: message)
              : message.isImage
              ? _buildImageContent(context)
              : message.isOffer
              ? _buildOfferContent()
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      message.text,
                      style: AppTextStyles.ChatTextStyle.copyWith(
                        fontSize: isTablet ? 14.sp : null,
                        color: message.isMe
                            ? AppColors.whiteColor
                            : AppColors.chatIconColor,
                      ),
                    ),
                    SizedBox(height: isTablet ? 4.sp : 6.sp),
                    Align(
                      alignment: Alignment.centerRight,
                      child: Text(
                        message.time,
                        style: AppTextStyles.descriptions.copyWith(
                          fontSize: isTablet ? 11.sp : 11,
                          color: message.isMe
                              ? AppColors.whiteColor.withValues(alpha: 0.7)
                              : AppColors.timeTextColor,
                        ),
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }

  Widget _buildImageContent(BuildContext context) {
    final borderRadius = BorderRadius.only(
      topLeft: Radius.circular(14.r),
      topRight: Radius.circular(14.r),
      bottomLeft: Radius.circular(
        (message.isMe && !message.isOffer) ? 14.r : 2.r,
      ),
      bottomRight: Radius.circular(
        (message.isMe && !message.isOffer) ? 2.r : 14.r,
      ),
    );

    Widget imageWidget;
    if (message.imageUrl != null && message.imageUrl!.isNotEmpty) {
      if (message.imageUrl!.startsWith('local:')) {
        //  import 'dart:io';
        imageWidget = ClipRRect(
          borderRadius: borderRadius,
          child: Image.file(
            File(message.imageUrl!.substring(6)),
            width: 240.sp,
            height: 140.sp,
            fit: BoxFit.cover,
          ),
        );
      } else {
        imageWidget = ClipRRect(
          borderRadius: borderRadius,
          child: CachedNetworkImage(
            imageUrl: message.imageUrl!,
            width: 240.sp,
            height: 140.sp,
            fit: BoxFit.cover,
            fadeInDuration: Duration.zero,
            fadeOutDuration: Duration.zero,
            placeholderFadeInDuration: Duration.zero,
            errorWidget: (context, url, error) => Container(
              width: 240.sp,
              height: 140.sp,
              color: AppColors.stepperTextColor.withValues(alpha: 0.2),
              child: Icon(
                Icons.broken_image,
                color: AppColors.stepperTextColor,
              ),
            ),
            placeholder: (context, url) => Shimmer.fromColors(
              baseColor: Colors.grey.withValues(alpha: 0.3),
              highlightColor: Colors.grey.withValues(alpha: 0.1),
              child: Container(
                width: 240.sp,
                height: 140.sp,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: borderRadius,
                ),
              ),
            ),
          ),
        );
      }
    } else {
      imageWidget = Container(
        width: 240.sp,
        height: 140.sp,
        decoration: BoxDecoration(
          color: AppColors.stepperTextColor.withValues(alpha: 0.1),
          borderRadius: borderRadius,
        ),
        child: Icon(Icons.image, color: AppColors.stepperTextColor),
      );
    }

    if (message.hasError) {
      return Stack(
        alignment: Alignment.center,
        children: [
          imageWidget,
          Container(
            width: 240.sp,
            height: 140.sp,
            color: Colors.black.withValues(alpha: 0.5),
            child: Icon(
              Icons.error_outline,
              color: AppColors.redColor,
              size: 40.sp,
            ),
          ),
        ],
      );
    }

    return imageWidget;
  }

  Widget _buildOfferContent() {
    final isMe = message.isMe;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          isMe ? AppLocale.tr.yourOffer : AppLocale.tr.offerReceived,
          style: AppTextStyles.title2.copyWith(
            color: isMe ? AppColors.whiteColor : AppColors.stepperTextColor,
            fontSize: 11.sp,
          ),
        ),
        SizedBox(height: 8.sp),
        Text(
          'Rs ${message.offerAmount}',
          style: AppTextStyles.title.copyWith(
            fontSize: 26.sp,
            color: isMe ? AppColors.whiteColor : AppColors.chatIconColor,
          ),
        ),
        SizedBox(height: 2.sp),
        Text(
          '${AppLocale.tr.listedAt(message.originalPrice ?? AppLocale.tr.askingPrice)}${message.percentage != null && message.percentage!.isNotEmpty ? AppLocale.tr.ofAsking(message.percentage!) : ''}',
          style: AppTextStyles.bodyMedium19.copyWith(
            color: isMe
                ? AppColors.whiteColor.withValues(alpha: 0.9)
                : AppColors.timeTextColor,
          ),
        ),
        SizedBox(height: 9.sp),
        Align(
          alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
          child: Text(
            message.time,
            style: AppTextStyles.cardText3.copyWith(
              color: isMe
                  ? AppColors.whiteColor.withValues(alpha: 0.7)
                  : AppColors.timeTextColor,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildLocationContent(BuildContext context) {
    return GestureDetector(
      onTap: () async {
        if (message.latitude == null || message.longitude == null) return;
        final url = Uri.parse(
          'https://www.google.com/maps/search/?api=1&query=${message.latitude},${message.longitude}',
        );
        if (await canLaunchUrl(url)) {
          await launchUrl(url, mode: LaunchMode.externalApplication);
        } else {
          if (context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(context.l10n.couldNotLaunchMapsShort)),
            );
          }
        }
      },
      onLongPress: () => _showOptionsBottomSheet(context),
      child: Container(
        height: 110.sp,
        width: 240.sp,
        decoration: BoxDecoration(
          border: Border.all(color: AppColors.stepperTextColor, width: 3),
          borderRadius: BorderRadius.circular(22),
          color: AppColors.whiteColor,
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(19),
          child: Stack(
            children: [
              if (message.latitude != null && message.longitude != null)
                AbsorbPointer(
                  child: FlutterMap(
                    options: MapOptions(
                      initialCenter: LatLng(
                        message.latitude!,
                        message.longitude!,
                      ),
                      initialZoom: 15.0,
                    ),
                    children: [
                      TileLayer(
                        urlTemplate:
                            'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                        userAgentPackageName: 'com.cell_it.app',
                      ),
                    ],
                  ),
                )
              else
                Container(
                  color: AppColors.stepperTextColor.withValues(alpha: 0.1),
                  child: Center(
                    child: Icon(
                      Icons.location_on,
                      color: AppColors.stepperTextColor,
                    ),
                  ),
                ),
              Center(
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 24.0),
                  child: Icon(
                    Icons.location_on,
                    size: 32,
                    color: AppColors.redColor,
                  ),
                ),
              ),
              Positioned(
                bottom: 8,
                right: 8,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.whiteColor.withValues(alpha: 0.9),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    message.time,
                    style: AppTextStyles.descriptions.copyWith(
                      fontSize: 11,
                      color: AppColors.titleTextColor,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class MessageOptionsBottomSheet extends StatelessWidget {
  final VoidCallback? onDeleteChat;
  final VoidCallback? onDeleteMessage;
  final void Function(String userId)? onBlockUser;
  final String otherUserId;

  const MessageOptionsBottomSheet({
    super.key,
    this.onDeleteChat,
    this.onDeleteMessage,
    this.onBlockUser,
    this.otherUserId = '',
  });

  @override
  Widget build(BuildContext context) {
    final isLandscape =
        MediaQuery.of(context).orientation == Orientation.landscape;
    return Container(
      padding: EdgeInsets.only(
        top: 12.sp,
        bottom: MediaQuery.of(context).padding.bottom + 16.sp,
      ),
      decoration: BoxDecoration(
        color: AppColors.whiteColor,
        borderRadius: BorderRadius.vertical(top: Radius.circular(32.r)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 40.sp,
              height: 4.sp,
              decoration: BoxDecoration(
                color: AppColors.ScrollColor,
                borderRadius: BorderRadius.circular(4.r),
              ),
            ),
          ),
          SizedBox(height: isLandscape ? 10.sp : 24.sp),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.sp),
            child: Row(
              children: [
                GestureDetector(
                  onTap: () => Navigator.pop(context),
                  behavior: HitTestBehavior.opaque,
                  child: Image.asset(
                    AppImages.arrowleft,
                    matchTextDirection: true,
                    height: isLandscape ? 18.sp : 24.sp,
                    width: isLandscape ? 18.sp : 24.sp,
                  ),
                ),
                SizedBox(width: 16.sp),
                Text(
                  context.l10n.options,
                  style: AppTextStyles.headerText.copyWith(
                    fontSize: isLandscape ? 14.sp : 18.sp,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: isLandscape ? 6.sp : 16.sp),
          if (onDeleteMessage != null)
            _buildOptionItem(
              context: context,
              imagePath: AppImages.delete,
              label: context.l10n.deleteMessage,
              color: AppColors.redColor,
              isLandscape: isLandscape,
              onTap: () {
                Navigator.pop(context);
                showDialog(
                  context: context,
                  builder: (context) => ActionConfirmationDialog(
                    title: context.l10n.deleteMessage,
                    subtitle: context.l10n.deleteMessageConfirm,
                    isDestructive: true,
                    onYes: () {
                      onDeleteMessage?.call();
                    },
                  ),
                );
              },
            ),
          if (onDeleteChat != null)
            _buildOptionItem(
              context: context,
              imagePath: AppImages.delete,
              label: context.l10n.deleteChat,
              color: AppColors.redColor,
              isLandscape: isLandscape,
              onTap: () {
                Navigator.pop(context);
                showDialog(
                  context: context,
                  builder: (context) => ActionConfirmationDialog(
                    title: context.l10n.deleteChat,
                    subtitle: context.l10n.deleteChatConfirm,
                    isDestructive: true,
                    onYes: () {
                      onDeleteChat?.call();
                    },
                  ),
                );
              },
            ),
          _buildOptionItem(
            context: context,
            imagePath: AppImages.reportuser,
            label: context.l10n.reportUser,
            color: AppColors.blackTextColor,
            isLandscape: isLandscape,
            onTap: () {
              final reportBloc = context.read<ReportBloc>();
              Navigator.pop(context);
              showModalBottomSheet(
                context: context,
                isScrollControlled: true,
                backgroundColor: Colors.transparent,
                builder: (context) => BlocProvider.value(
                  value: reportBloc,
                  child: ReportUserBottomSheet(otherUserId: otherUserId),
                ),
              );
            },
          ),
          _buildOptionItem(
            context: context,
            imagePath: AppImages.blockuser,
            label: context.l10n.blockUser,
            color: AppColors.blackTextColor,
            isLandscape: isLandscape,
            onTap: () {
              Navigator.pop(context);
              showDialog(
                context: context,
                builder: (context) => ActionConfirmationDialog(
                  title: context.l10n.blockUser,
                  subtitle: context.l10n.blockUserConfirm,
                  isDestructive: true,
                  onYes: () {
                    if (otherUserId.isNotEmpty) {
                      onBlockUser?.call(otherUserId);
                    }
                  },
                ),
              );
            },
          ),
          SizedBox(height: isLandscape ? 4.sp : 8.sp),
        ],
      ),
    );
  }

  Widget _buildOptionItem({
    required BuildContext context,
    required String imagePath,
    required String label,
    required Color color,
    required VoidCallback onTap,
    bool isLandscape = false,
  }) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: 32.sp,
          vertical: isLandscape ? 8.sp : 16.sp,
        ),
        child: Row(
          children: [
            Image.asset(
              imagePath,
              height: isLandscape ? 20.sp : 24.sp,
              width: isLandscape ? 20.sp : 24.sp,
            ),
            SizedBox(width: 28.sp),
            Text(
              label,
              style: AppTextStyles.bodyMedium19.copyWith(
                fontSize: isLandscape ? 11.sp : 12.sp,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class ReportUserBottomSheet extends StatefulWidget {
  final String otherUserId;
  const ReportUserBottomSheet({super.key, this.otherUserId = ''});

  @override
  State<ReportUserBottomSheet> createState() => ReportUserBottomSheetState();
}

class ReportUserBottomSheetState extends State<ReportUserBottomSheet> {
  int _selectedOptionIndex = 0;
  final TextEditingController _commentController = TextEditingController();
  final List<String> _options = [
    'Inappropriate profile picture',
    'This user is threatening me',
    'This user is insulting me',
    'Spam',
    'Fraud',
    'Possible scam',
    'Other',
  ];

  // Shown in place of [_options], which stay English for the API.
  List<String> _optionLabels(BuildContext context) => [
    context.l10n.reportInappropriatePicture,
    context.l10n.reportThreatening,
    context.l10n.reportInsulting,
    context.l10n.reportSpam,
    context.l10n.reportFraud,
    context.l10n.reportPossibleScam,
    context.l10n.reportOther,
  ];

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<ReportBloc, ReportState>(
      listener: (context, reportState) {
        if (reportState.status == ReportStatus.success) {
          Navigator.pop(context);
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(context.l10n.reportSubmitted)));
        } else if (reportState.status == ReportStatus.failure) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                reportState.errorMessage ?? context.l10n.failedToSubmitReport,
              ),
            ),
          );
        }
      },
      builder: (context, reportState) {
        final isLoading = reportState.status == ReportStatus.loading;
        return Container(
          width: double.infinity,
          margin: EdgeInsets.zero,
          padding: EdgeInsets.only(
            top: 12.sp,
            bottom:
                MediaQuery.of(context).viewInsets.bottom +
                MediaQuery.of(context).padding.bottom +
                16.sp,
          ),
          decoration: BoxDecoration(
            color: AppColors.whiteColor,
            borderRadius: BorderRadius.vertical(top: Radius.circular(32.r)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 36.sp,
                  height: 5.sp,
                  decoration: BoxDecoration(
                    color: AppColors.ScrollColor,
                    borderRadius: BorderRadius.circular(100.r),
                  ),
                ),
              ),
              SizedBox(height: 18.sp),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 24.sp),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      context.l10n.reportThisAd,
                      style: AppTextStyles.headerText,
                    ),
                    GestureDetector(
                      onTap: () => Navigator.pop(context),
                      behavior: HitTestBehavior.opaque,
                      child: Container(
                        padding: EdgeInsets.all(6.r),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: AppColors.cardLightTextColor.withValues(
                              alpha: 0.2,
                            ),
                          ),
                        ),
                        child: Icon(
                          Icons.close_rounded,
                          size: 18.sp,
                          color: AppColors.blackTextColor,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 14.sp),
              Flexible(
                child: SingleChildScrollView(
                  padding: EdgeInsets.symmetric(horizontal: 24.sp),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        context.l10n.messageLabel,
                        style: AppTextStyles.bodyMedium17.copyWith(
                          color: AppColors.blackTextColor,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      SizedBox(height: 8.sp),
                      Container(
                        height: 120.sp,
                        padding: EdgeInsets.symmetric(
                          horizontal: 16.sp,
                          vertical: 12.sp,
                        ),
                        decoration: BoxDecoration(
                          border: Border.all(
                            color: AppColors.borderDashedOutlineColor,
                          ),
                          borderRadius: BorderRadius.circular(8.r),
                        ),
                        child: TextField(
                          controller: _commentController,
                          maxLines: null,
                          style: AppTextStyles.bodyMedium17.copyWith(
                            color: AppColors.titleTextColor,
                            fontSize: 14.sp,
                            fontWeight: FontWeight.w400,
                          ),
                          decoration: InputDecoration(
                            hintText: context.l10n.issueDetailHint,
                            hintStyle: AppTextStyles.bodyMedium17.copyWith(
                              color: AppColors.cardLightTextColor.withValues(
                                alpha: 0.6,
                              ),
                              fontSize: 14.sp,
                            ),
                            border: InputBorder.none,
                            isDense: true,
                            contentPadding: EdgeInsets.zero,
                          ),
                        ),
                      ),
                      SizedBox(height: 16.sp),
                      ...List.generate(_options.length, (index) {
                        final isSelected = _selectedOptionIndex == index;
                        return GestureDetector(
                          onTap: () {
                            setState(() {
                              _selectedOptionIndex = index;
                            });
                          },
                          child: Container(
                            margin: EdgeInsets.only(bottom: 10.sp),
                            padding: EdgeInsets.symmetric(
                              horizontal: 18.sp,
                              vertical: 11.sp,
                            ),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? AppColors.stepperTextColor.withValues(
                                      alpha: 0.07,
                                    )
                                  : Colors.transparent,
                              borderRadius: BorderRadius.circular(10.r),
                            ),
                            child: Row(
                              children: [
                                isSelected
                                    ? Container(
                                        height: 18.sp,
                                        width: 18.sp,
                                        decoration: BoxDecoration(
                                          border: Border.all(
                                            color: AppColors.stepperTextColor,
                                            width: 2,
                                          ),
                                          color: AppColors.stepperTextColor,
                                          shape: BoxShape.circle,
                                        ),
                                        alignment: Alignment.center,
                                        child: Container(
                                          height: 7.sp,
                                          width: 7.sp,
                                          decoration: BoxDecoration(
                                            color: AppColors.whiteColor,
                                            shape: BoxShape.circle,
                                          ),
                                        ),
                                      )
                                    : Container(
                                        height: 18.sp,
                                        width: 18.sp,
                                        decoration: BoxDecoration(
                                          color: Colors.transparent,
                                          shape: BoxShape.circle,
                                          border: Border.all(
                                            color: AppColors.cardLightTextColor
                                                .withValues(alpha: 0.60),
                                            width: 2,
                                          ),
                                        ),
                                      ),
                                SizedBox(width: 11.sp),
                                Expanded(
                                  child: Text(
                                    _optionLabels(context)[index],
                                    style: AppTextStyles.bodyMedium19.copyWith(
                                      color: AppColors.blackTextColor,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      }),
                    ],
                  ),
                ),
              ),
              SizedBox(height: 20.sp),
              Padding(
                padding: EdgeInsets.all(16.sp),
                child: GestureDetector(
                  onTap: isLoading
                      ? null
                      : () {
                          if (widget.otherUserId.isEmpty) {
                            Navigator.pop(context);
                            return;
                          }
                          context.read<ReportBloc>().add(
                            SubmitReport(
                              reportedUserId: widget.otherUserId,
                              reason: _options[_selectedOptionIndex],
                              comment: _commentController.text.trim().isEmpty
                                  ? null
                                  : _commentController.text.trim(),
                            ),
                          );
                        },
                  child: Container(
                    width: double.infinity,
                    height: 47.sp,
                    //  padding: EdgeInsets.symmetric(vertical: 16.sp),
                    decoration: BoxDecoration(
                      color: AppColors.reportColor,
                      borderRadius: BorderRadius.circular(8.r),
                    ),
                    alignment: Alignment.center,
                    child: isLoading
                        ? SizedBox(
                            height: 22.sp,
                            width: 22.sp,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.5,
                              color: AppColors.whiteColor,
                            ),
                          )
                        : Text(
                            context.l10n.submitReport,
                            style: AppTextStyles.buttonText.copyWith(
                              color: AppColors.whiteColor,
                              fontSize: 15.sp,
                            ),
                          ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _LocationBottomSheet extends StatefulWidget {
  const _LocationBottomSheet({super.key});

  @override
  State<_LocationBottomSheet> createState() => _LocationBottomSheetState();
}

class _LocationBottomSheetState extends State<_LocationBottomSheet> {
  int _selectedOptionIndex = 0;
  List<String> get _options => [
    context.l10n.openInMaps,
    context.l10n.openInGoogleMaps,
    context.l10n.cancel,
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.only(
        top: 12.sp,
        bottom: MediaQuery.of(context).padding.bottom + 16.sp,
      ),
      decoration: BoxDecoration(
        color: AppColors.whiteColor,
        borderRadius: BorderRadius.vertical(top: Radius.circular(32.r)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 40.sp,
              height: 4.sp,
              decoration: BoxDecoration(
                color: AppColors.ScrollColor,
                borderRadius: BorderRadius.circular(4.r),
              ),
            ),
          ),
          SizedBox(height: 24.sp),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 24.sp),
            child: Row(
              children: [
                GestureDetector(
                  onTap: () => Navigator.pop(context),
                  behavior: HitTestBehavior.opaque,
                  child: Icon(
                    Icons.arrow_back,
                    color: AppColors.chatIconColor,
                    size: 24.sp,
                  ),
                ),
                SizedBox(width: 16.sp),
                Text(
                  context.l10n.location,
                  style: AppTextStyles.headerText.copyWith(
                    fontSize: 20.sp,
                    fontWeight: FontWeight.w600,
                    color: AppColors.titleTextColor,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: 16.sp),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 20.sp),
            child: Column(
              children: List.generate(_options.length, (index) {
                final isSelected = _selectedOptionIndex == index;
                return GestureDetector(
                  onTap: () {
                    setState(() {
                      _selectedOptionIndex = index;
                    });
                  },
                  child: Container(
                    margin: EdgeInsets.only(bottom: 8.sp),
                    padding: EdgeInsets.symmetric(
                      horizontal: 16.sp,
                      vertical: 14.sp,
                    ),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? AppColors.colorWith10Opacity
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                    child: Row(
                      children: [
                        isSelected
                            ? Container(
                                height: 22.sp,
                                width: 22.sp,
                                decoration: BoxDecoration(
                                  color: AppColors.stepperTextColor,
                                  shape: BoxShape.circle,
                                ),
                                alignment: Alignment.center,
                                child: Container(
                                  height: 8.sp,
                                  width: 8.sp,
                                  decoration: BoxDecoration(
                                    color: AppColors.whiteColor,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                              )
                            : Container(
                                height: 22.sp,
                                width: 22.sp,
                                decoration: BoxDecoration(
                                  color: Colors.transparent,
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: const Color(0xFFD1D5DB),
                                    width: 2,
                                  ),
                                ),
                              ),
                        SizedBox(width: 16.sp),
                        Expanded(
                          child: Text(
                            _options[index],
                            style: AppTextStyles.bodyMedium17.copyWith(
                              color: AppColors.titleTextColor,
                              fontSize: 14.sp,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }),
            ),
          ),
          SizedBox(height: 24.sp),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 20.sp),
            child: GestureDetector(
              onTap: () {
                Navigator.pop(context);
              },
              child: Container(
                width: double.infinity,
                padding: EdgeInsets.symmetric(vertical: 16.sp),
                decoration: BoxDecoration(
                  color: AppColors.stepperTextColor,
                  borderRadius: BorderRadius.circular(12.r),
                ),
                alignment: Alignment.center,
                child: Text(
                  context.l10n.continueButton,
                  style: AppTextStyles.buttonText.copyWith(
                    color: AppColors.whiteColor,
                    fontSize: 16.sp,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AudioBubbleWidget extends StatefulWidget {
  final ChatMessageData message;
  const _AudioBubbleWidget({required this.message});

  @override
  State<_AudioBubbleWidget> createState() => _AudioBubbleWidgetState();
}

class _AudioBubbleWidgetState extends State<_AudioBubbleWidget> {
  static _AudioBubbleWidgetState? _currentlyPlaying;

  bool _isPlaying = false;
  bool _isPaused = false;
  Timer? _waveTimer;
  int _playSeconds = 0;
  List<int> _currentHeights = [];
  final List<int> _baseHeights = [
    4,
    6,
    8,
    5,
    12,
    16,
    12,
    8,
    20,
    24,
    18,
    10,
    6,
    8,
    14,
    18,
    12,
    16,
    20,
    22,
    14,
    10,
    6,
    4,
  ];
  final _random = math.Random();
  late final AudioPlayer _audioPlayer;
  int? _totalDuration;

  StreamSubscription? _playerCompleteSub;
  StreamSubscription? _durationSub;
  StreamSubscription? _positionSub;
  StreamSubscription? _playerStateSub;

  @override
  void initState() {
    super.initState();
    _currentHeights = List.from(_baseHeights);
    _audioPlayer = AudioPlayer();

    _playerCompleteSub = _audioPlayer.onPlayerComplete.listen((event) {
      if (mounted) _stopPlay();
    });

    _durationSub = _audioPlayer.onDurationChanged.listen((duration) {
      if (mounted && _totalDuration == null) {
        setState(() {
          _totalDuration = duration.inSeconds;
        });
      }
    });

    _positionSub = _audioPlayer.onPositionChanged.listen((position) {
      if (mounted && _isPlaying) {
        setState(() {
          _playSeconds = position.inSeconds;
        });
      }
    });

    _playerStateSub = _audioPlayer.onPlayerStateChanged.listen((state) {
      if (!mounted) return;
      setState(() {
        _isPlaying = state == PlayerState.playing;
        _isPaused = state == PlayerState.paused;
      });
      if (_isPlaying) {
        _startWaveTimer();
      } else {
        _waveTimer?.cancel();
        if (state == PlayerState.completed || state == PlayerState.stopped) {
          _currentHeights = List.from(_baseHeights);
        }
      }
    });

    final path = widget.message.audioPath;
    if (path != null && path.isNotEmpty) {
      final source = path.startsWith('http')
          ? UrlSource(path)
          : DeviceFileSource(path);
      _audioPlayer.setSource(source);
    }
  }

  @override
  void dispose() {
    if (_currentlyPlaying == this) {
      _currentlyPlaying = null;
    }
    _playerCompleteSub?.cancel();
    _durationSub?.cancel();
    _positionSub?.cancel();
    _playerStateSub?.cancel();
    _waveTimer?.cancel();
    _audioPlayer.dispose();
    super.dispose();
  }

  void _stopOtherPlayers() {
    if (_currentlyPlaying != null && _currentlyPlaying != this) {
      _currentlyPlaying?._pausePlay();
    }
    _currentlyPlaying = this;
  }

  void _startWaveTimer() {
    _waveTimer?.cancel();
    _waveTimer = Timer.periodic(const Duration(milliseconds: 150), (timer) {
      if (!mounted || !_isPlaying) return;
      setState(() {
        _currentHeights = _baseHeights.map((h) {
          final variation = _random.nextInt(10) - 5;
          final newH = h + variation;
          return newH > 3 ? newH : 3;
        }).toList();
      });
    });
  }

  void _togglePlay() {
    if (_isPlaying) {
      _pausePlay();
    } else if (_isPaused) {
      _resumePlay();
    } else {
      _startPlay();
    }
  }

  void _startPlay() {
    final path = widget.message.audioPath;
    if (path == null || path.isEmpty) {
      debugPrint('Audio path is empty or null');
      return;
    }
    _stopOtherPlayers();

    final source = path.startsWith('http')
        ? UrlSource(path)
        : DeviceFileSource(path);
    _audioPlayer.play(source).catchError((e) {
      debugPrint('Error playing audio: $e');
      _stopPlay();
    });
  }

  void _pausePlay() async {
    try {
      await _audioPlayer.pause();
    } catch (e) {
      debugPrint('Error pausing audio: $e');
    }
  }

  void _resumePlay() async {
    _stopOtherPlayers();
    try {
      await _audioPlayer.resume();
    } catch (e) {
      debugPrint('Error resuming audio: $e');
      _startPlay();
    }
  }

  void _stopPlay() {
    _audioPlayer.stop();
    _waveTimer?.cancel();
    if (_currentlyPlaying == this) {
      _currentlyPlaying = null;
    }
    if (mounted) {
      setState(() {
        _isPlaying = false;
        _isPaused = false;
        _currentHeights = List.from(_baseHeights);
        _playSeconds = 0;
      });
    }
  }

  String _formatDuration(int seconds) {
    final m = seconds ~/ 60;
    final s = seconds % 60;
    return '$m:${s.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final color = widget.message.isMe
        ? AppColors.whiteColor
        : AppColors.titleTextColor;
    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            GestureDetector(
              onTap: _togglePlay,
              behavior: HitTestBehavior.opaque,
              child: Icon(
                _isPlaying ? Icons.pause : Icons.play_arrow,
                color: color,
                size: 28,
              ),
            ),
            SizedBox(height: 4),
            Text(
              (_isPlaying || _isPaused)
                  ? _formatDuration(_playSeconds)
                  : (_totalDuration != null
                        ? _formatDuration(_totalDuration!)
                        : (widget.message.audioDuration ?? '0:00')),
              style: AppTextStyles.descriptions.copyWith(
                fontSize: 11,
                color: widget.message.isMe
                    ? AppColors.whiteColor.withValues(alpha: 0.7)
                    : AppColors.timeTextColor,
              ),
            ),
          ],
        ),
        SizedBox(width: 8),
        Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: _currentHeights
                  .map(
                    (h) => Container(
                      width: 3,
                      height: h.toDouble().clamp(3.0, 24.0),
                      margin: EdgeInsets.symmetric(horizontal: 1),
                      decoration: BoxDecoration(
                        color: color,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  )
                  .toList(),
            ),
            SizedBox(height: 4),
            Text(
              widget.message.time,
              style: AppTextStyles.descriptions.copyWith(
                fontSize: 11,
                color: widget.message.isMe
                    ? AppColors.whiteColor.withValues(alpha: 0.7)
                    : AppColors.timeTextColor,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
