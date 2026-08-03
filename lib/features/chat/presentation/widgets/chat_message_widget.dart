import 'dart:async';
import 'dart:math' as math;
import 'package:audioplayers/audioplayers.dart';
import 'package:cell_it/configs/app_images/app_images.dart';
import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/configs/styles/app_text_styles.dart';
import 'package:cell_it/core/utils/responsive.dart';
import 'package:cell_it/features/report/presentation/bloc/report_bloc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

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
            onDeleteChat: onDeleteChat,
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
    if (isDeleting) {
      return Align(
        alignment: message.isMe ? Alignment.centerRight : Alignment.centerLeft,
        child: Container(
          margin: EdgeInsets.only(bottom: 12, left: 16, right: 16),
          width: 150,
          height: 60,
          decoration: BoxDecoration(
            color: AppColors.borderOutlineColor,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(18),
              topRight: Radius.circular(18),
              bottomLeft: Radius.circular(message.isMe ? 16 : 4),
              bottomRight: Radius.circular(message.isMe ? 4 : 16),
            ),
          ),
        ),
      );
    }

    if (message.isLocation) {
      return Align(
        alignment: message.isMe ? Alignment.centerRight : Alignment.centerLeft,
        child: Padding(
          padding: EdgeInsets.only(bottom: 12, left: 16, right: 16),
          child: _buildLocationContent(context),
        ),
      );
    }

    return Align(
      alignment: message.isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: GestureDetector(
        onLongPress: () => _showOptionsBottomSheet(context),
        child: Container(
          margin: EdgeInsets.only(bottom: 12.h, left: 15.w, right: 15.w),
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
          constraints: BoxConstraints(
            maxWidth: Responsive.isTablet(context)
                ? 452.w * 0.75
                : MediaQuery.of(context).size.width * 0.75,
          ),
          decoration: BoxDecoration(
            color: message.isOffer
                ? AppColors.whiteColor
                : (message.isMe
                      ? AppColors.stepperTextColor
                      : AppColors.whiteColor),
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(18.r),
              topRight: Radius.circular(18.r),
              bottomLeft: Radius.circular(
                (message.isMe && !message.isOffer) ? 18.r : 4.r,
              ),
              bottomRight: Radius.circular(
                (message.isMe && !message.isOffer) ? 4.r : 18.r,
              ),
            ),
          ),
          child: message.isAudio
              ? _AudioBubbleWidget(message: message)
              : message.isImage
              ? _buildImageContent(context)
              : message.isOffer
              ? _buildOfferContent()
              : Column(
                  crossAxisAlignment: message.isMe
                      ? CrossAxisAlignment.end
                      : CrossAxisAlignment.start,
                  children: [
                    Text(
                      message.text,
                      style: AppTextStyles.ChatTextStyle.copyWith(
                        color: message.isMe
                            ? AppColors.whiteColor
                            : AppColors.chatIconColor,
                      ),
                    ),
                    SizedBox(height: 6.h),
                    Text(
                      message.time,
                      style: AppTextStyles.descriptions.copyWith(
                        fontSize: 11,
                        color: message.isMe
                            ? AppColors.whiteColor.withValues(alpha: 0.7)
                            : AppColors.timeTextColor,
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
      imageWidget = ClipRRect(
        borderRadius: borderRadius,
        child: Image.network(
          message.imageUrl!,
          width: 240.w,
          height: 110.h,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) => Container(
            width: 240.w,
            height: 110.h,
            color: AppColors.stepperTextColor.withValues(alpha: 0.2),
            child: Icon(Icons.broken_image, color: AppColors.stepperTextColor),
          ),
          loadingBuilder: (context, child, loadingProgress) {
            if (loadingProgress == null) return child;
            return Container(
              width: 240.w,
              height: 110.h,
              color: AppColors.stepperTextColor.withValues(alpha: 0.1),
              child: Center(
                child: CircularProgressIndicator(
                  value: loadingProgress.expectedTotalBytes != null
                      ? loadingProgress.cumulativeBytesLoaded /
                            loadingProgress.expectedTotalBytes!
                      : null,
                  color: AppColors.stepperTextColor,
                ),
              ),
            );
          },
        ),
      );
    } else {
      imageWidget = Container(
        width: 240.w,
        height: 110.h,
        decoration: BoxDecoration(
          color: AppColors.stepperTextColor.withValues(alpha: 0.1),
          borderRadius: borderRadius,
        ),
        child: Icon(Icons.image, color: AppColors.stepperTextColor),
      );
    }

    return Stack(
      children: [
        imageWidget,
        Positioned(
          bottom: 4.h,
          right: 8.w,
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 2.h),
            decoration: BoxDecoration(
              color: AppColors.whiteColor.withValues(alpha: 0.8),
              borderRadius: BorderRadius.circular(12.r),
            ),
            child: Text(
              message.time,
              style: AppTextStyles.cardText.copyWith(
                fontSize: 10.sp,
                color: AppColors.blackColor,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildOfferContent() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          message.isMe ? 'Offer Sent' : 'Offer Received',
          style: AppTextStyles.title2.copyWith(
            color: AppColors.stepperTextColor,
            fontSize: 11.sp,
          ),
        ),
        SizedBox(height: 8.h),
        Text(
          '\Rs ${message.offerAmount}',
          style: AppTextStyles.title.copyWith(
            fontSize: 26.sp,
            color: AppColors.chatIconColor,
          ),
        ),
        SizedBox(height: 2.h),
        Text(
          'Listed at ${message.originalPrice ?? 'Rs 450'} · ${message.percentage} of asking',
          style: AppTextStyles.bodyMedium19.copyWith(
            color: AppColors.timeTextColor,
          ),
        ),
        SizedBox(height: 10.h),
        Text(
          message.time,
          style: AppTextStyles.cardText3.copyWith(
            color: AppColors.timeTextColor,
          ),
        ),
      ],
    );
  }

  Widget _buildLocationContent(BuildContext context) {
    return GestureDetector(
      onTap: () {
        showModalBottomSheet(
          context: context,
          isScrollControlled: true,
          backgroundColor: Colors.transparent,
          builder: (context) => const _LocationBottomSheet(),
        );
      },
      onLongPress: () => _showOptionsBottomSheet(context),
      child: Container(
        height: 150,
        width: 250,
        decoration: BoxDecoration(
          border: Border.all(color: AppColors.stepperTextColor, width: 2),
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(18),
            topRight: Radius.circular(18),
            bottomLeft: Radius.circular(message.isMe ? 16 : 4),
            bottomRight: Radius.circular(message.isMe ? 4 : 16),
          ),
          image: const DecorationImage(
            image: AssetImage(AppImages.mapImage),
            fit: BoxFit.cover,
          ),
        ),
        child: Stack(
          children: [
            Positioned(
              bottom: 8,
              right: 8,
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.whiteColor.withValues(alpha: 0.8),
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
        top: 12.h,
        bottom: MediaQuery.of(context).padding.bottom + 16.h,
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
              width: 40.w,
              height: 4.h,
              decoration: BoxDecoration(
                color: AppColors.ScrollColor,
                borderRadius: BorderRadius.circular(4.r),
              ),
            ),
          ),
          SizedBox(height: isLandscape ? 10.h : 24.h),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            child: Row(
              children: [
                GestureDetector(
                  onTap: () => Navigator.pop(context),
                  behavior: HitTestBehavior.opaque,
                  child: Image.asset(
                    AppImages.arrowleft,
                    height: isLandscape ? 18.h : 24.h,
                    width: isLandscape ? 18.w : 24.w,
                  ),
                ),
                SizedBox(width: 16.w),
                Text(
                  'Options',
                  style: AppTextStyles.headerText.copyWith(
                    fontSize: isLandscape ? 14.sp : 18.sp,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: isLandscape ? 6.h : 16.h),
          if (onDeleteMessage != null)
            _buildOptionItem(
              context: context,
              imagePath: AppImages.delete,
              label: 'Delete Message',
              color: AppColors.redColor,
              isLandscape: isLandscape,
              onTap: () {
                Navigator.pop(context);
                showDialog(
                  context: context,
                  builder: (context) => ActionConfirmationDialog(
                    title: 'Delete Message',
                    subtitle: 'Are you sure you want to delete this\nMessage?',
                    isDestructive: true,
                    onYes: () {
                      onDeleteMessage?.call();
                    },
                  ),
                );
              },
            ),
          _buildOptionItem(
            context: context,
            imagePath: AppImages.delete,
            label: 'Delete Chat',
            color: AppColors.redColor,
            isLandscape: isLandscape,
            onTap: () {
              Navigator.pop(context);
              showDialog(
                context: context,
                builder: (context) => ActionConfirmationDialog(
                  title: 'Delete Chat',
                  subtitle: 'Are you sure you want to delete this\nChat?',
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
            label: 'Report User',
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
            label: 'Block User',
            color: AppColors.blackTextColor,
            isLandscape: isLandscape,
            onTap: () {
              Navigator.pop(context);
              showDialog(
                context: context,
                builder: (context) => ActionConfirmationDialog(
                  title: 'Block User',
                  subtitle: 'Are you sure you want to block this\nUser?',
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
          SizedBox(height: isLandscape ? 4.h : 8.h),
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
          horizontal: 32.w,
          vertical: isLandscape ? 8.h : 16.h,
        ),
        child: Row(
          children: [
            Image.asset(
              imagePath,
              height: isLandscape ? 20.h : 24.h,
              width: isLandscape ? 20.w : 24.w,
            ),
            SizedBox(width: 28.w),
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

class ActionConfirmationDialog extends StatelessWidget {
  final String title;
  final String subtitle;
  final VoidCallback onYes;
  final bool isDestructive;
  final bool isLoading;
  final bool popOnYes;

  const ActionConfirmationDialog({
    super.key,
    required this.title,
    required this.subtitle,
    required this.onYes,
    this.isDestructive = false,
    this.isLoading = false,
    this.popOnYes = true,
  });

  @override
  Widget build(BuildContext context) {
    final isTablet = Responsive.isTablet(context);

    return Dialog(
      insetPadding: isTablet
          ? EdgeInsets.symmetric(horizontal: 167.w)
          : EdgeInsets.symmetric(horizontal: 40.0),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24.r)),
      backgroundColor: AppColors.whiteColor,
      child: SingleChildScrollView(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 26.w, vertical: 28.h),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (isDestructive)
                  Padding(
                    padding: EdgeInsets.only(bottom: 20.h),
                    child: Image.asset(
                      AppImages.danger,
                      width: 120.w,
                      height: 120.h,
                      fit: BoxFit.contain,
                    ),
                  ),
                Text(
                title,
                style: AppTextStyles.title.copyWith(
                  fontSize: 24.sp,
                  color: AppColors.deleteMessageTextColor,
                ),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 8.h),
              Text(
                subtitle,
                style: AppTextStyles.descriptions.copyWith(
                  color: AppColors.deletecontentTextColor,
                ),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 15.h),
              GestureDetector(
                onTap: isLoading
                    ? null
                    : () {
                        if (popOnYes) {
                          Navigator.pop(context);
                        }
                        onYes();
                      },
                child: Container(
                  height: 56.h,
                  width: double.infinity,

                  decoration: BoxDecoration(
                    color: isDestructive
                        ? AppColors.redColor1
                        : AppColors.stepperTextColor,
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                  alignment: Alignment.center,
                  child: isLoading
                      ? SizedBox(
                          height: 20.h,
                          width: 20.h,
                          child: const CircularProgressIndicator(
                            color: AppColors.whiteColor,
                            strokeWidth: 2.5,
                          ),
                        )
                      : Text(
                          'Yes',
                          style: AppTextStyles.buttonText.copyWith(
                            color: AppColors.whiteColor,
                            fontSize: 15.sp,
                          ),
                        ),
                ),
              ),
              SizedBox(height: 15.h),
              GestureDetector(
                onTap: isLoading ? null : () => Navigator.pop(context),
                child: Container(
                  width: double.infinity,
                  height: 56.h,
                  decoration: BoxDecoration(
                    color: isDestructive
                        ? AppColors.redColor1.withValues(alpha: 0.20)
                        : AppColors.colorWith10Opacity,
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    'No',
                    style: AppTextStyles.buttonText.copyWith(
                      color: isDestructive
                          ? AppColors.redColor1
                          : AppColors.stepperTextColor,
                      fontSize: 15.sp,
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
    'Other',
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
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Report submitted successfully.')),
          );
        } else if (reportState.status == ReportStatus.failure) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                reportState.errorMessage ?? 'Failed to submit report.',
              ),
            ),
          );
        }
      },
      builder: (context, reportState) {
        final isLoading = reportState.status == ReportStatus.loading;
        return Container(
          width: double.infinity,
          margin: Responsive.isTablet(context)
              ? EdgeInsets.only(left: 490.w, right: 176.w)
              : EdgeInsets.zero,
          padding: EdgeInsets.only(
            top: 12.h,
            bottom:
                MediaQuery.of(context).viewInsets.bottom +
                MediaQuery.of(context).padding.bottom +
                16.h,
          ),
          decoration: BoxDecoration(
            color: AppColors.whiteColor,
            borderRadius: Responsive.isTablet(context)
                ? BorderRadius.circular(32.r)
                : BorderRadius.vertical(top: Radius.circular(32.r)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 36.w,
                  height: 5.h,
                  decoration: BoxDecoration(
                    color: AppColors.ScrollColor,
                    borderRadius: BorderRadius.circular(100.r),
                  ),
                ),
              ),
              SizedBox(height: 18.h),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 16.w),
                child: Row(
                  children: [
                    GestureDetector(
                      onTap: () => Navigator.pop(context),
                      behavior: HitTestBehavior.opaque,
                      child: Image.asset(
                        AppImages.arrowleft,
                        height: 24.h,
                        width: 24.w,
                      ),
                    ),
                    SizedBox(width: 12.w),
                    Text('Report User', style: AppTextStyles.headerText),
                  ],
                ),
              ),
              SizedBox(height: 14.h),
              Flexible(
                child: SingleChildScrollView(
                  padding: EdgeInsets.symmetric(horizontal: 24.w),
                  child: Column(
                    children: [
                      ...List.generate(_options.length, (index) {
                        final isSelected = _selectedOptionIndex == index;
                        return GestureDetector(
                          onTap: () {
                            setState(() {
                              _selectedOptionIndex = index;
                            });
                          },
                          child: Container(
                            margin: EdgeInsets.only(bottom: 10.h),
                            padding: EdgeInsets.symmetric(
                              horizontal: 18.w,
                              vertical: 11.h,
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
                                        height: 18.h,
                                        width: 18.w,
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
                                          height: 7.h,
                                          width: 7.w,
                                          decoration: BoxDecoration(
                                            color: AppColors.whiteColor,
                                            shape: BoxShape.circle,
                                          ),
                                        ),
                                      )
                                    : Container(
                                        height: 18.h,
                                        width: 18.w,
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
                                SizedBox(width: 11.w),
                                Expanded(
                                  child: Text(
                                    _options[index],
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
                      SizedBox(height: 10.h),
                      Container(
                        height: 159.h,
                        padding: EdgeInsets.symmetric(
                          horizontal: 16.w,
                          vertical: 12.h,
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
                            hintText: 'Comment',
                            hintStyle: AppTextStyles.bodyMedium17.copyWith(
                              color: AppColors.titleTextColor,
                              fontSize: 14.sp,
                            ),
                            border: InputBorder.none,
                            isDense: true,
                            contentPadding: EdgeInsets.zero,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              SizedBox(height: 20.h),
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
                    height: 47.h,
                    //  padding: EdgeInsets.symmetric(vertical: 16.h),
                    decoration: BoxDecoration(
                      color: AppColors.reportColor,
                      borderRadius: BorderRadius.circular(8.r),
                    ),
                    alignment: Alignment.center,
                    child: isLoading
                        ? SizedBox(
                            height: 22.h,
                            width: 22.h,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.5,
                              color: AppColors.whiteColor,
                            ),
                          )
                        : Text(
                            'Submit Report',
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
  final List<String> _options = [
    'Open in Maps',
    'Open in Google Maps',
    'Cancel',
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.only(
        top: 12.h,
        bottom: MediaQuery.of(context).padding.bottom + 16.h,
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
              width: 40.w,
              height: 4.h,
              decoration: BoxDecoration(
                color: AppColors.ScrollColor,
                borderRadius: BorderRadius.circular(4.r),
              ),
            ),
          ),
          SizedBox(height: 24.h),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 24.w),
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
                SizedBox(width: 16.w),
                Text(
                  'Location',
                  style: AppTextStyles.headerText.copyWith(
                    fontSize: 20.sp,
                    fontWeight: FontWeight.w600,
                    color: AppColors.titleTextColor,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: 16.h),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 20.w),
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
                    margin: EdgeInsets.only(bottom: 8.h),
                    padding: EdgeInsets.symmetric(
                      horizontal: 16.w,
                      vertical: 14.h,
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
                        SizedBox(width: 16.w),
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
          SizedBox(height: 24.h),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 20.w),
            child: GestureDetector(
              onTap: () {
                Navigator.pop(context);
              },
              child: Container(
                width: double.infinity,
                padding: EdgeInsets.symmetric(vertical: 16.h),
                decoration: BoxDecoration(
                  color: AppColors.stepperTextColor,
                  borderRadius: BorderRadius.circular(12.r),
                ),
                alignment: Alignment.center,
                child: Text(
                  'Continue',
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
  bool _isPlaying = false;
  Timer? _playTimer;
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

  @override
  void initState() {
    super.initState();
    _currentHeights = List.from(_baseHeights);
    _audioPlayer = AudioPlayer();

    _audioPlayer.onPlayerComplete.listen((event) {
      if (mounted) _stopPlay();
    });

    _audioPlayer.onDurationChanged.listen((duration) {
      if (mounted && _totalDuration == null) {
        setState(() {
          _totalDuration = duration.inSeconds;
        });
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
    _playTimer?.cancel();
    _waveTimer?.cancel();
    _audioPlayer.dispose();
    super.dispose();
  }

  void _togglePlay() {
    if (_isPlaying) {
      _stopPlay();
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

    setState(() {
      _isPlaying = true;
      _playSeconds = 0;
    });

    final durationParts =
        widget.message.audioDuration?.split(':') ?? ['0', '0'];
    final maxSeconds =
        (int.tryParse(durationParts[0]) ?? 0) * 60 +
        (int.tryParse(durationParts.length > 1 ? durationParts[1] : '0') ?? 0);

    final source = path.startsWith('http')
        ? UrlSource(path)
        : DeviceFileSource(path);
    _audioPlayer.play(source).catchError((e) {
      debugPrint('Error playing audio: $e');
      _stopPlay();
    });

    _playTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (maxSeconds > 0 && _playSeconds >= maxSeconds) {
        _stopPlay();
      } else {
        setState(() {
          _playSeconds++;
        });
      }
    });

    _waveTimer = Timer.periodic(const Duration(milliseconds: 150), (timer) {
      setState(() {
        _currentHeights = _baseHeights.map((h) {
          final variation = _random.nextInt(10) - 5;
          final newH = h + variation;
          return newH > 3 ? newH : 3;
        }).toList();
      });
    });
  }

  void _stopPlay() {
    _audioPlayer.stop();
    _playTimer?.cancel();
    _waveTimer?.cancel();
    setState(() {
      _isPlaying = false;
      _currentHeights = List.from(_baseHeights);
      _playSeconds = 0;
    });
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
              _isPlaying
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
