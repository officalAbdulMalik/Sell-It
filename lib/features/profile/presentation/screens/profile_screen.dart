import 'dart:io';

import 'package:cell_it/features/profile/presentation/widgets/profile_barrel.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

export 'package:cell_it/features/profile/presentation/widgets/tablet/profile_tablet_section.dart';

class ProfileScreen extends StatefulWidget {
  final void Function(int)? onNavigateTab;

  const ProfileScreen({super.key, this.onNavigateTab});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final TextEditingController _tabletSearchController = TextEditingController();
  ProfileTabletSection _selectedSection = ProfileTabletSection.editProfile;
  AddressModel? _editingAddress;
  File? _pickedImage;
  int _supportSubMode = 0;

  @override
  void dispose() {
    _tabletSearchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Responsive.isTablet(context)
        ? _buildTabletLayout(context)
        : MobileProfileView(onLogout: () => LogoutBottomSheet.show(context));
  }

  Widget _buildTabletLayout(BuildContext context) {
    final bool isChatbotActive =
        _selectedSection == ProfileTabletSection.helpAndSupport &&
        _supportSubMode == 2;

    return Scaffold(
      backgroundColor: AppColors.bgColor,
      appBar: HomeTopBar(
        onAvatarTap: () {
          widget.onNavigateTab?.call(4);
        },
      ),
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.fromLTRB(20.sp, 12.sp, 20.sp, 16.sp),
          child: Column(
            children: [
              TabletProfileHeader(
                searchController: _tabletSearchController,
                onNavigateTab: widget.onNavigateTab,
              ),
              // Pinned 2-Column Row with independent right scrolling
              Expanded(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Left Column: Profile Summary & Navigation Menu
                    TabletProfileSidebar(
                      selectedSection: _selectedSection,
                      pickedImage: _pickedImage,
                      onSectionSelected: (section) {
                        setState(() {
                          _selectedSection = section;
                        });
                      },
                      onLogoutTap: () => LogoutBottomSheet.show(context),
                    ),
                    SizedBox(width: 20.sp),
                    // Right Column: Independently scrollable right card container
                    Expanded(
                      child: Container(
                        decoration: BoxDecoration(
                          color: AppColors.whiteColor,
                          borderRadius: BorderRadius.circular(16.r),
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: isChatbotActive
                            ? Padding(
                                padding: EdgeInsets.all(28.sp),
                                child: _buildRightAreaContent(context),
                              )
                            : SingleChildScrollView(
                                padding: EdgeInsets.all(28.sp),
                                physics: const AlwaysScrollableScrollPhysics(),
                                child: _buildRightAreaContent(context),
                              ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRightAreaContent(BuildContext context) {
    switch (_selectedSection) {
      case ProfileTabletSection.editProfile:
        return TabletEditProfileCard(
          onImageChanged: (image) {
            setState(() {
              _pickedImage = image;
            });
          },
        );
      case ProfileTabletSection.publicProfile:
        return TabletPublicProfileCard(
          onBackToEdit: () {
            setState(() {
              _selectedSection = ProfileTabletSection.editProfile;
            });
          },
        );
      case ProfileTabletSection.favourite:
        return const TabletFavoritesCard();
      case ProfileTabletSection.addresses:
        return TabletAddressesCard(
          onAddNew: () {
            setState(() {
              _selectedSection = ProfileTabletSection.addAddress;
            });
          },
          onEdit: (address) {
            setState(() {
              _editingAddress = address;
              _selectedSection = ProfileTabletSection.editAddress;
            });
          },
        );
      case ProfileTabletSection.addAddress:
        return TabletAddAddressCard(
          onBack: () {
            setState(() {
              _selectedSection = ProfileTabletSection.addresses;
            });
          },
          onAddressSaved: () {
            setState(() {
              _selectedSection = ProfileTabletSection.addresses;
            });
          },
        );
      case ProfileTabletSection.editAddress:
        if (_editingAddress != null) {
          return TabletEditAddressCard(
            address: _editingAddress!,
            onBack: () {
              setState(() {
                _selectedSection = ProfileTabletSection.addresses;
              });
            },
            onAddressUpdated: () {
              setState(() {
                _selectedSection = ProfileTabletSection.addresses;
              });
            },
          );
        }
        return const SizedBox.shrink();
      case ProfileTabletSection.settings:
        return const TabletSettingsCard();
      case ProfileTabletSection.notificationSettings:
        return TabletNotificationSettingsCard(
          onBack: () {
            setState(() {
              _selectedSection = ProfileTabletSection.settings;
            });
          },
        );
      case ProfileTabletSection.manageAccount:
        return TabletManageAccountCard(
          onBack: () {
            setState(() {
              _selectedSection = ProfileTabletSection.settings;
            });
          },
          onNavigateToChangePassword: () {
            setState(() {
              _selectedSection = ProfileTabletSection.changePassword;
            });
          },
        );
      case ProfileTabletSection.changePassword:
        return TabletChangePasswordCard(
          onBack: () {
            setState(() {
              _selectedSection = ProfileTabletSection.manageAccount;
            });
          },
        );
      case ProfileTabletSection.feedback:
        return const TabletFeedbackCard();
      case ProfileTabletSection.helpAndSupport:
        return TabletHelpSupportCard(
          onSubModeChanged: (mode) {
            setState(() {
              _supportSubMode = mode;
            });
          },
        );
    }
  }
}
