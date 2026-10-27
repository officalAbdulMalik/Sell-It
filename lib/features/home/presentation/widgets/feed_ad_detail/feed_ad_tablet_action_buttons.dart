import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/configs/styles/app_text_styles.dart';
import 'package:cell_it/features/ad_details/presentation/widgets/ad_details_bottom_bar.dart';
import 'package:cell_it/features/chat/presentation/bloc/create_room_bloc/create_room_bloc.dart';
import 'package:cell_it/features/chat/presentation/bloc/create_room_bloc/create_room_state.dart';
import 'package:cell_it/core/localization/app_locale.dart';

class FeedAdTabletActionButtons extends StatelessWidget {
  final VoidCallback onCallTapped;
  final VoidCallback onChatTapped;

  const FeedAdTabletActionButtons({
    super.key,
    required this.onCallTapped,
    required this.onChatTapped,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SizedBox(
          width: double.infinity,
          height: 48.sp,
          child: ElevatedButton.icon(
            onPressed: onCallTapped,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.blackTextColor,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12.r),
              ),
            ),
            icon: Icon(Icons.phone_outlined, color: Colors.white, size: 18.sp),
            label: Text(
              context.l10n.showPhoneNumber,
              style: AppTextStyles.buttonText4.copyWith(
                color: Colors.white,
                fontSize: 14.sp,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
        SizedBox(height: 12.sp),
        SizedBox(
          width: double.infinity,
          height: 48.sp,
          child: BlocBuilder<CreateRoomBloc, CreateRoomState>(
            builder: (context, chatState) {
              final isChatLoading = chatState is CreateRoomLoading;
              return ElevatedButton.icon(
                onPressed: isChatLoading ? null : onChatTapped,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryColor,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                ),
                icon: isChatLoading
                    ? const ThreeDotLoading()
                    : Icon(
                        Icons.chat_bubble_outline,
                        color: Colors.white,
                        size: 18.sp,
                      ),
                label: Text(
                  context.l10n.chat,
                  style: AppTextStyles.buttonText4.copyWith(
                    color: Colors.white,
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
