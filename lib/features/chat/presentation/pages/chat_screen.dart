import 'package:cell_it/configs/app_images/app_images.dart';
import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/configs/styles/app_text_styles.dart';
import 'package:cell_it/features/chat/presentation/widgets/chat_item_widget.dart';
import 'package:cell_it/features/chat/presentation/widgets/chat_tab_widget.dart';
import 'package:cell_it/features/chat/presentation/widgets/grouped_chat_item_widget.dart';
import 'package:cell_it/features/home/presentation/widgets/custom_search_text_field.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  int _selectedTabIndex = 1; // Default to Buying based on image
  final TextEditingController _searchController = TextEditingController();

  final List<ChatItemData> _chatItems = [
    const ChatItemData(
      imageUrl: AppImages
          .gradientCar, // Dummy image since specific ones aren't available
      title: 'iPhone 14 Pro 256GB',
      price: 'Rs 850',
      category: 'Electronics',
      userName: 'Sarah K.',
      userInitials: 'SK',
      avatarColor: Color(0xFF8B5CF6), // Purple
      isOnline: true,
      time: '2m',
      unreadCount: 2,
    ),
    const ChatItemData(
      imageUrl: AppImages.gradientCar,
      title: 'Nike Air Jordan 1 Retro',
      price: 'Rs 180',
      category: 'Fashion',
      userName: 'Mike R.',
      userInitials: 'MR',
      avatarColor: Color(0xFF3B82F6), // Blue
      isOnline: false,
      time: '1h',
      unreadCount: 0,
    ),
    const ChatItemData(
      imageUrl: AppImages.gradientCar,
      title: 'IKEA Sofa 3-seat',
      price: 'Rs 320',
      category: 'Furniture',
      userName: 'Emma T.',
      userInitials: 'ET',
      avatarColor: Color(0xFF10B981), // Green
      isOnline: true,
      time: '3h',
      unreadCount: 0,
    ),
    const ChatItemData(
      imageUrl: AppImages.gradientCar,
      title: 'MacBook Air M2 2023',
      price: 'Rs 1,100',
      category: 'Electronics',
      userName: 'James L.',
      userInitials: 'JL',
      avatarColor: Color(0xFFF97316), // Orange
      isOnline: false,
      time: 'Yesterday',
      unreadCount: 0,
    ),
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgColor,
      body: Column(
        children: [
          // Header Section
          Container(
            color: AppColors.whiteColor,
            padding: EdgeInsets.only(
              top: MediaQuery.of(context).padding.top + 24.h,
              left: 16.w,
              right: 16.w,
              bottom: 20.h,
            ),
            width: double.infinity,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Chats',
                  style: AppTextStyles.title.copyWith(fontSize: 20.sp),
                ),
                SizedBox(height: 4.h),
                Text('Good afternoon 👋', style: AppTextStyles.descriptions),
              ],
            ),
          ),

          // Body Section
          Expanded(
            child: ListView(
              padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 120.h),
              children: [
                // Custom Tab Bar
                Container(
                  height: 48.h,
                  decoration: BoxDecoration(
                    color: AppColors.whiteColor,
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                  child: Row(
                    children: [
                      ChatTabWidget(
                        title: 'All',
                        isSelected: _selectedTabIndex == 0,
                        onTap: () => setState(() => _selectedTabIndex = 0),
                      ),
                      ChatTabWidget(
                        title: 'Buying',
                        isSelected: _selectedTabIndex == 1,
                        onTap: () => setState(() => _selectedTabIndex = 1),
                      ),
                      ChatTabWidget(
                        title: 'Selling',
                        isSelected: _selectedTabIndex == 2,
                        onTap: () => setState(() => _selectedTabIndex = 2),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 18.h),

                // Search Bar
                CustomSearchTextField(
                  imagePath: AppImages.searchIcon,
                  searchController: _searchController,
                  hintText: 'Search Conversations',
                ),
                SizedBox(height: 10.h),

                // Content based on selected tab
                if (_selectedTabIndex == 0) ...[
                  ChatItemWidget(data: _chatItems[0]),
                  const GroupedChatItemWidget(
                    data: GroupedChatItemData(
                      imageUrl: AppImages.gradientCar,
                      title: 'Trek FX3 Mountain Bike',
                      priceAndCategory: 'Rs 450 • Sports',
                      chatCount: 3,
                      threads: [
                        ThreadItemData(
                          userName: 'Chris P.',
                          userInitials: 'CP',
                          avatarColor: Color(0xFF3B82F6),
                          isOnline: true,
                          lastMessage: 'Is this still available?',
                          time: '5m',
                          unreadCount: 1,
                        ),
                        ThreadItemData(
                          userName: 'Sarah M.',
                          userInitials: 'SM',
                          avatarColor: Color(0xFFEC4899),
                          isOnline: false,
                          lastMessage: 'Can you do \$380?',
                          time: '45m',
                          unreadCount: 0,
                        ),
                        ThreadItemData(
                          userName: 'Tom W.',
                          userInitials: 'TW',
                          avatarColor: Color(0xFF14B8A6),
                          isOnline: false,
                          lastMessage: 'I can pick up today!',
                          time: '2h',
                          unreadCount: 0,
                        ),
                      ],
                    ),
                  ),
                  ChatItemWidget(data: _chatItems[1]),
                ] else if (_selectedTabIndex == 1)
                  ..._chatItems.map((item) => ChatItemWidget(data: item))
                else if (_selectedTabIndex == 2) ...[
                  const GroupedChatItemWidget(
                    data: GroupedChatItemData(
                      imageUrl: AppImages.gradientCar,
                      title: 'Trek FX3 Mountain Bike',
                      priceAndCategory: 'Rs 450 • Sports',
                      chatCount: 3,
                      threads: [
                        ThreadItemData(
                          userName: 'Chris P.',
                          userInitials: 'CP',
                          avatarColor: Color(0xFF3B82F6),
                          isOnline: true,
                          lastMessage: 'Is this still available?',
                          time: '5m',
                          unreadCount: 1,
                        ),
                        ThreadItemData(
                          userName: 'Sarah M.',
                          userInitials: 'SM',
                          avatarColor: Color(0xFFEC4899),
                          isOnline: false,
                          lastMessage: 'Can you do \$380?',
                          time: '45m',
                          unreadCount: 0,
                        ),
                        ThreadItemData(
                          userName: 'Tom W.',
                          userInitials: 'TW',
                          avatarColor: Color(0xFF14B8A6),
                          isOnline: false,
                          lastMessage: 'I can pick up today!',
                          time: '2h',
                          unreadCount: 0,
                        ),
                      ],
                    ),
                  ),
                  const GroupedChatItemWidget(
                    data: GroupedChatItemData(
                      imageUrl: AppImages.gradientCar,
                      title: 'Sony WH-1000XM5 Headphones',
                      priceAndCategory: '\$220 • Electronics',
                      chatCount: 2,
                      threads: [
                        ThreadItemData(
                          userName: 'Lucy A.',
                          userInitials: 'LA',
                          avatarColor: Color(0xFFF97316),
                          isOnline: true,
                          lastMessage: "I'll take it! Can we meet tonight?",
                          time: '1h',
                          unreadCount: 2,
                        ),
                        ThreadItemData(
                          userName: 'Kevin B.',
                          userInitials: 'KB',
                          avatarColor: Color(0xFF8B5CF6),
                          isOnline: false,
                          lastMessage: 'Still available?',
                          time: '3h',
                          unreadCount: 0,
                        ),
                      ],
                    ),
                  ),
                ],
              
              
              
              ],
            ),
          ),
        ],
      ),
    );
  }
}
