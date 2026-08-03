import 'dart:io';

void main() {
  final file = File('lib/features/chat/presentation/pages/chat_screen.dart');
  String content = file.readAsStringSync();

  if (!content.contains('package:cell_it/core/utils/responsive.dart')) {
    content = "import 'package:cell_it/core/utils/responsive.dart';\n" + content;
  }
  if (!content.contains('package:cell_it/features/chat/presentation/pages/conversation_screen.dart')) {
    content = "import 'package:cell_it/features/chat/presentation/pages/conversation_screen.dart';\n" + content;
  }

  content = content.replaceFirst('  late InboxBloc _inboxBloc;', '''  late InboxBloc _inboxBloc;
  String? _selectedAdId;
  String? _selectedSellerName;
  String? _selectedRoomId;
  String? _selectedOtherUserId;''');

  final originalBuild = '''  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        FocusScope.of(context).unfocus();
      },
      child: Scaffold(
        backgroundColor: AppColors.bgColor,
        body: SingleChildScrollView(
          child: Column(
            children: [
              const ChatHeader(),
              SizedBox(height: 15.h),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 16.w),
                child: ChatTabBar(
                  selectedIndex: _selectedTabIndex,
                  onTabChanged: _onTabChanged,
                ),
              ),
              SizedBox(height: 8.h),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 16.w),
                child: CustomSearchTextField(
                  imagePath: AppImages.searchIcon,
                  searchController: _searchController,
                  hintText: 'Search Conversations',
                ),
              ),
              SizedBox(height: 10.h),
              BlocProvider.value(
                value: _inboxBloc,
                child: BlocBuilder<InboxBloc, InboxState>(
                  builder: (context, state) {
                    if (state is InboxLoading || state is InboxInitial) {
                      return const _ChatSkeleton();
                    } else if (state is InboxFailure) {
                      return Center(child: Text(state.message));
                    } else if (state is InboxLoaded) {
                      final inboxes = state.inboxList;

                      if (inboxes.isEmpty) {
                        return Center(
                          child: Text(
                            'No conversations yet.',
                            style: AppTextStyles.bodyMedium17.copyWith(
                              color: AppColors.subtitleTextColor,
                            ),
                          ),
                        );
                      }

                      return ListView.builder(
                        padding: EdgeInsets.fromLTRB(16.w, 10.h, 16.w, 120.h),
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: inboxes.length,
                        itemBuilder: (context, index) {
                          final inbox = inboxes[index];

                          final userStr = SharedPref.instance.getUser();
                          String myUserId = '';
                          if (userStr != null && userStr.isNotEmpty) {
                            try {
                              myUserId = jsonDecode(userStr)['_id'] ?? '';
                            } catch (e) {}
                          }

                          final isSelling = inbox.sellerId == myUserId;
                          final otherName = isSelling
                              ? inbox.buyerName
                              : inbox.sellerName;
                          final initial = otherName.isNotEmpty
                              ? otherName[0].toUpperCase()
                              : 'U';

                          final chatItemData = ChatItemData(
                            imageUrl: inbox.adImage,
                            title: inbox.suggestedTitle,
                            price: inbox.price,
                            category: inbox.category,
                            userName: otherName.isEmpty ? 'User' : otherName,
                            userInitials: initial,
                            avatarColor: const Color(0xFF8B5CF6),
                            isOnline: false, // For now
                            time: _formatDate(inbox.lastMessageTime),
                            unreadCount: 0,
                          );

                          return ChatItemWidget(
                            data: chatItemData,
                            adId: inbox.adId,
                            roomId: inbox.id,
                            otherUserId: isSelling
                                ? inbox.buyerId
                                : inbox.sellerId,
                          );
                        },
                      );
                    }
                    return const SizedBox();
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }''';

  final newBuild = '''  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        FocusScope.of(context).unfocus();
      },
      child: Scaffold(
        backgroundColor: AppColors.bgColor,
        body: Responsive.isTablet(context)
            ? _buildTabletLayout(context)
            : _buildMobileLayout(context),
      ),
    );
  }

  Widget _buildMobileLayout(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        children: [
          const ChatHeader(),
          SizedBox(height: 15.h),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            child: ChatTabBar(
              selectedIndex: _selectedTabIndex,
              onTabChanged: _onTabChanged,
            ),
          ),
          SizedBox(height: 8.h),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w),
            child: CustomSearchTextField(
              imagePath: AppImages.searchIcon,
              searchController: _searchController,
              hintText: 'Search Conversations',
            ),
          ),
          SizedBox(height: 10.h),
          _buildInboxList(),
        ],
      ),
    );
  }

  Widget _buildTabletLayout(BuildContext context) {
    return Column(
      children: [
        const ChatHeader(),
        SizedBox(height: 15.h),
        Expanded(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: 300.w,
                child: Column(
                  children: [
                    CustomSearchTextField(
                      imagePath: AppImages.searchIcon,
                      searchController: _searchController,
                      hintText: 'Search Conversations',
                    ),
                    SizedBox(height: 8.h),
                    ChatTabBar(
                      selectedIndex: _selectedTabIndex,
                      onTabChanged: _onTabChanged,
                    ),
                    SizedBox(height: 10.h),
                    Expanded(
                      child: SingleChildScrollView(child: _buildInboxList(isTablet: true)),
                    ),
                  ],
                ),
              ),
              SizedBox(width: 15.w),
              SizedBox(
                width: 452.w,
                child: _selectedAdId == null
                    ? _buildPlaceholder()
                    : ClipRRect(
                        borderRadius: BorderRadius.circular(20.r),
                        child: ConversationScreen(
                          adId: _selectedAdId!,
                          sellerName: _selectedSellerName ?? '',
                          roomId: _selectedRoomId,
                          otherUserId: _selectedOtherUserId,
                          isEmbedded: true,
                        ),
                      ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildPlaceholder() {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.whiteColor,
        borderRadius: BorderRadius.circular(20.r),
      ),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image.asset(AppImages.chatIcon, height: 60.h, width: 60.w, color: AppColors.primaryColor),
            SizedBox(height: 16.h),
            Text(
              'Select a chat to view\\nconversation',
              textAlign: TextAlign.center,
              style: AppTextStyles.title2.copyWith(color: AppColors.dotsColor),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInboxList({bool isTablet = false}) {
    return BlocProvider.value(
      value: _inboxBloc,
      child: BlocBuilder<InboxBloc, InboxState>(
        builder: (context, state) {
          if (state is InboxLoading || state is InboxInitial) {
            return const _ChatSkeleton();
          } else if (state is InboxFailure) {
            return Center(child: Text(state.message));
          } else if (state is InboxLoaded) {
            final inboxes = state.inboxList;

            if (inboxes.isEmpty) {
              return Center(
                child: Text(
                  'No conversations yet.',
                  style: AppTextStyles.bodyMedium17.copyWith(
                    color: AppColors.subtitleTextColor,
                  ),
                ),
              );
            }

            return ListView.builder(
              padding: isTablet ? EdgeInsets.only(bottom: 20.h) : EdgeInsets.fromLTRB(16.w, 10.h, 16.w, 120.h),
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: inboxes.length,
              itemBuilder: (context, index) {
                final inbox = inboxes[index];

                final userStr = SharedPref.instance.getUser();
                String myUserId = '';
                if (userStr != null && userStr.isNotEmpty) {
                  try {
                    myUserId = jsonDecode(userStr)['_id'] ?? '';
                  } catch (e) {}
                }

                final isSelling = inbox.sellerId == myUserId;
                final otherName = isSelling
                    ? inbox.buyerName
                    : inbox.sellerName;
                final initial = otherName.isNotEmpty
                    ? otherName[0].toUpperCase()
                    : 'U';

                final chatItemData = ChatItemData(
                  imageUrl: inbox.adImage,
                  title: inbox.suggestedTitle,
                  price: inbox.price,
                  category: inbox.category,
                  userName: otherName.isEmpty ? 'User' : otherName,
                  userInitials: initial,
                  avatarColor: const Color(0xFF8B5CF6),
                  isOnline: false,
                  time: _formatDate(inbox.lastMessageTime),
                  unreadCount: 0,
                );

                return ChatItemWidget(
                  data: chatItemData,
                  adId: inbox.adId,
                  roomId: inbox.id,
                  otherUserId: isSelling
                      ? inbox.buyerId
                      : inbox.sellerId,
                  onChatSelected: isTablet ? (adId, sellerName, roomId, otherUserId) {
                    setState(() {
                      _selectedAdId = adId;
                      _selectedSellerName = sellerName;
                      _selectedRoomId = roomId;
                      _selectedOtherUserId = otherUserId;
                    });
                  } : null,
                );
              },
            );
          }
          return const SizedBox();
        },
      ),
    );
  }''';

  content = content.replaceFirst(originalBuild, newBuild);
  file.writeAsStringSync(content);
}
