import 'dart:io';

void main() {
  final file = File('lib/features/chat/presentation/pages/conversation_screen.dart');
  String content = file.readAsStringSync();

  if (!content.contains("import 'package:cell_it/core/utils/responsive.dart';")) {
    content = content.replaceFirst(
      "import 'package:cell_it/core/utils/app_bottom_sheet.dart';",
      "import 'package:cell_it/core/utils/app_bottom_sheet.dart';\nimport 'package:cell_it/core/utils/responsive.dart';"
    );
  }
  
  if (content.contains('_buildTabletPopupMenu')) {
    print('Already applied.');
    return;
  }

  // Find the actions list inside _buildAppBar
  // The block starts with "      actions: [" and ends with "      ]," before "    );"
  
  final startStr = '      actions: [';
  final endStr = '      ],';
  
  final startIndex = content.indexOf(startStr, content.indexOf('_buildAppBar'));
  if (startIndex == -1) {
    print('Could not find actions: [');
    return;
  }
  
  // Find the first '      ],' after startIndex
  final endIndex = content.indexOf(endStr, startIndex) + endStr.length;
  
  final newActions = '''
      actions: [
        Responsive.isTablet(context)
            ? _buildTabletPopupMenu(context)
            : IconButton(
                icon: const Icon(Icons.more_vert, color: AppColors.dotsColor),
                onPressed: () {
                  final bloc = context.read<RoomBloc>();
                  final roomState = bloc.state;
                  final roomId = roomState is RoomLoaded ? roomState.roomId : '';

                  final reportBloc = context.read<ReportBloc>();
                  AppBottomSheet.show( // Fallback for mobile if needed, or showModalBottomSheet
                    context: context,
                    isScrollControlled: true,
                    backgroundColor: Colors.transparent,
                    builder: (sheetCtx) => BlocProvider.value(
                      value: reportBloc,
                      child: MessageOptionsBottomSheet(
                        otherUserId: widget.otherUserId ?? '',
                        onDeleteChat: () {
                          if (roomId.isEmpty) return;
                          bloc.add(
                            DeleteRoomRequested(
                              roomId: roomId,
                              onComplete: (success) {
                                if (context.mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(
                                        success
                                            ? 'Chat deleted.'
                                            : 'Failed to delete chat.',
                                      ),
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
                              onComplete: (success) {
                                if (context.mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(
                                        success
                                            ? 'User blocked successfully.'
                                            : 'Failed to block user.',
                                      ),
                                    ),
                                  );
                                }
                              },
                            ),
                          );
                        },
                      ),
                    ),
                  );
                },
              ),
      ],''';

  content = content.replaceRange(startIndex, endIndex, newActions);

  final tabletMenuMethod = '''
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
              title: 'Delete Chat',
              subtitle: 'Are you sure you want to delete this\\nChat?',
              isDestructive: true,
              onYes: () {
                if (roomId.isEmpty) return;
                bloc.add(
                  DeleteRoomRequested(
                    roomId: roomId,
                    onComplete: (success) {
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(success ? 'Chat deleted.' : 'Failed to delete chat.'),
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
              child: ReportUserBottomSheet(otherUserId: widget.otherUserId ?? ''),
            ),
          );
        } else if (value == 2) {
          showDialog(
            context: context,
            builder: (context) => ActionConfirmationDialog(
              title: 'Block User',
              subtitle: 'Are you sure you want to block this\\nUser?',
              isDestructive: true,
              onYes: () {
                if (widget.otherUserId != null && widget.otherUserId!.isNotEmpty) {
                  bloc.add(
                    BlockUserRequested(
                      userIdToBlock: widget.otherUserId!,
                      onComplete: (success) {
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(success ? 'User blocked successfully.' : 'Failed to block user.'),
                            ),
                          );
                        }
                      },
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
                padding: EdgeInsets.all(8.w),
                decoration: BoxDecoration(
                  color: AppColors.redColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(10.r),
                ),
                child: Image.asset(AppImages.delete, height: 16.h, width: 16.w, color: AppColors.redColor),
              ),
              SizedBox(width: 12.w),
              Text(
                'Delete Chat',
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
                padding: EdgeInsets.all(8.w),
                decoration: BoxDecoration(
                  color: AppColors.blackTextColor.withValues(alpha: 0.05),
                  borderRadius: BorderRadius.circular(10.r),
                ),
                child: Image.asset(AppImages.reportuser, height: 16.h, width: 16.w),
              ),
              SizedBox(width: 12.w),
              Text(
                'Report User',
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
                padding: EdgeInsets.all(8.w),
                decoration: BoxDecoration(
                  color: AppColors.blackTextColor.withValues(alpha: 0.05),
                  borderRadius: BorderRadius.circular(10.r),
                ),
                child: Image.asset(AppImages.blockuser, height: 16.h, width: 16.w),
              ),
              SizedBox(width: 12.w),
              Text(
                'Block User',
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
''';

  final target = '  }\n}\n\nclass _ConversationSkeleton';
  content = content.replaceFirst(target, '\n\$tabletMenuMethod\n  }\n}\n\nclass _ConversationSkeleton');

  file.writeAsStringSync(content);
}
