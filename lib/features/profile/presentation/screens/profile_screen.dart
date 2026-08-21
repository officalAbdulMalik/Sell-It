import 'dart:async';
import 'dart:io';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:cell_it/configs/app_images/app_images.dart';
import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/configs/components/button_component.dart';
import 'package:cell_it/configs/components/custom_text_field.dart';
import 'package:cell_it/configs/components/phone_field.dart';
import 'package:cell_it/configs/routes/routes_name.dart';
import 'package:cell_it/configs/styles/app_text_styles.dart';
import 'package:cell_it/core/constants/api_url.dart';
import 'package:cell_it/core/constants/local/shared_pref.dart';
import 'package:cell_it/core/constants/local/token_manager.dart';
import 'package:cell_it/core/di/injection_container.dart' as di;
import 'package:cell_it/core/services/image_upload_service.dart';
import 'package:cell_it/core/utils/app_bottom_sheet.dart';
import 'package:cell_it/core/utils/auth_gate.dart';
import 'package:cell_it/core/utils/responsive.dart';
import 'package:cell_it/core/widgets/bottom_sheets/city_search_bottom_sheet.dart';
import 'package:cell_it/core/widgets/bottom_sheets/date_picker_bottom_sheet.dart';
import 'package:cell_it/core/widgets/bottom_sheets/gender_bottom_sheet.dart';
import 'package:cell_it/core/widgets/bottom_sheets/help_center_bottom_sheet.dart';
import 'package:cell_it/core/widgets/bottom_sheets/image_source_bottom_sheet.dart';
import 'package:cell_it/core/widgets/dialogs/action_confirmation_dialog.dart';
import 'package:cell_it/features/auth/presentation/pages/login_page/login_page.dart';
import 'package:cell_it/features/create_ad/presentation/pages/create_listing_screen.dart';
import 'package:cell_it/features/favorites/presentation/bloc/favorite_bloc.dart';
import 'package:cell_it/features/favorites/presentation/bloc/favorite_event.dart';
import 'package:cell_it/features/favorites/presentation/bloc/favorite_state.dart';
import 'package:cell_it/features/favorites/presentation/screens/favorite_screen.dart';
import 'package:cell_it/features/favorites/presentation/widgets/favorite_ad_card.dart';
import 'package:cell_it/features/home/presentation/widgets/custom_search_text_field.dart';
import 'package:cell_it/features/home/presentation/widgets/home_top_bar.dart';
import 'package:cell_it/features/home/presentation/widgets/tablet_navigation_bar.dart';
import 'package:cell_it/features/profile/data/models/address_model.dart';
import 'package:cell_it/features/profile/data/models/profile_model.dart';
import 'package:cell_it/features/profile/data/repository/profile_repository.dart';
import 'package:cell_it/features/profile/presentation/bloc/address/address_bloc.dart';
import 'package:cell_it/features/profile/presentation/bloc/address/address_event.dart';
import 'package:cell_it/features/profile/presentation/bloc/address/address_state.dart';
import 'package:cell_it/features/profile/presentation/bloc/profile_bloc.dart';
import 'package:cell_it/features/profile/presentation/bloc/profile_event.dart';
import 'package:cell_it/features/profile/presentation/bloc/profile_state.dart';
import 'package:cell_it/features/profile/presentation/bloc/public_profile_bloc/public_profile_bloc.dart';
import 'package:cell_it/features/profile/presentation/bloc/public_profile_bloc/public_profile_event.dart';
import 'package:cell_it/features/profile/presentation/bloc/public_profile_bloc/public_profile_state.dart';
import 'package:cell_it/features/profile/presentation/screens/help_and_support_screen.dart';
import 'package:cell_it/features/profile/presentation/screens/increase_ad_limit_screen.dart';
import 'package:cell_it/features/profile/presentation/screens/my_addresses_screen.dart';
import 'package:cell_it/features/profile/presentation/screens/settings_screen.dart';
import 'package:cell_it/features/profile/presentation/screens/user_profile_screen.dart';
import 'package:cell_it/features/profile/presentation/widgets/address_card.dart';
import 'package:cell_it/features/profile/presentation/widgets/feedback_bottom_sheet.dart';
import 'package:cell_it/features/profile/presentation/widgets/linked_account_card.dart';
import 'package:cell_it/features/profile/presentation/widgets/profile_item_widget.dart';
import 'package:cell_it/features/profile/presentation/widgets/public_profile_widgets.dart';
import 'package:cell_it/features/search/presentation/pages/search_screen.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:image_picker/image_picker.dart';
import 'package:persistent_bottom_nav_bar/persistent_bottom_nav_bar.dart';
import 'package:share_plus/share_plus.dart';

enum ProfileTabletSection {
  editProfile,
  publicProfile,
  favourite,
  addresses,
  addAddress,
  editAddress,
  settings,
  notificationSettings,
  manageAccount,
  changePassword,
  feedback,
  helpAndSupport,
}

class ProfileScreen extends StatefulWidget {
  final void Function(int)? onNavigateTab;

  const ProfileScreen({super.key, this.onNavigateTab});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _tabletSearchController = TextEditingController();
  final TextEditingController _favoriteSearchController = TextEditingController();
  final TextEditingController _addressSearchController = TextEditingController();
  final TextEditingController _feedbackController = TextEditingController();

  // Edit Profile Form Controllers
  late final TextEditingController _fullNameController;
  late final TextEditingController _aboutController;
  late final TextEditingController _genderController;
  late final TextEditingController _dobController;
  late final TextEditingController _phoneController;
  late final TextEditingController _emailController;

  // Add / Edit Address Form Controllers
  final TextEditingController _addressNameController = TextEditingController();
  final TextEditingController _addressPhoneController = TextEditingController();
  final TextEditingController _addressStreetController = TextEditingController();
  final TextEditingController _addressCityController = TextEditingController();
  bool _addressIsDefault = false;
  AddressModel? _editingAddress;

  // Change Password Form Controllers
  final TextEditingController _oldPasswordController = TextEditingController();
  final TextEditingController _newPasswordController = TextEditingController();
  final TextEditingController _confirmPasswordController = TextEditingController();

  // Notification Settings Map
  final Map<String, bool> _notificationSettings = {
    'Push Notifications': true,
    'My Ads': true,
    'Messages': true,
    'Payments': true,
    'Promotions & Offers': false,
    'Activity': false,
    'Security Alerts': false,
  };

  File? _pickedImage;
  String? _existingImageUrl;
  bool _isUploading = false;
  int _feedbackRating = 0;
  bool _isSubmittingFeedback = false;
  bool _showPhoneInAds = true;

  ProfileTabletSection _selectedSection = ProfileTabletSection.editProfile;
  Timer? _favoriteDebounce;
  Timer? _addressDebounce;

  @override
  void initState() {
    super.initState();

    String initialName = '';
    String initialEmail = '';
    String initialPhone = '';
    String initialAbout = '';
    String initialGender = 'Male';
    String initialDob = '';

    final profileState = context.read<ProfileBloc>().state;
    if (profileState is ProfileLoaded) {
      final data = profileState.profileData;
      initialName = data.name ?? '';
      initialEmail = data.email ?? '';
      initialPhone = data.phone ?? '';
      initialAbout = data.about ?? '';
      initialGender = data.gender ?? 'Male';

      String dob = data.dateOfBirth ?? '';
      if (dob.contains('T')) {
        dob = dob.split('T').first;
      }
      initialDob = dob;

      _existingImageUrl = data.profileImage;
    }

    _fullNameController = TextEditingController(text: initialName);
    _aboutController = TextEditingController(text: initialAbout);
    _genderController = TextEditingController(text: initialGender);
    _dobController = TextEditingController(text: initialDob);
    _phoneController = TextEditingController(text: initialPhone);
    _emailController = TextEditingController(text: initialEmail);

    _favoriteSearchController.addListener(_onFavoriteSearchChanged);
    _addressSearchController.addListener(_onAddressSearchChanged);
  }

  void _syncProfileData(ProfileDataModel data) {
    if (_fullNameController.text != (data.name ?? '')) {
      _fullNameController.text = data.name ?? '';
    }
    if (_emailController.text != (data.email ?? '')) {
      _emailController.text = data.email ?? '';
    }
    if (_phoneController.text != (data.phone ?? '')) {
      _phoneController.text = data.phone ?? '';
    }
    if (_aboutController.text != (data.about ?? '')) {
      _aboutController.text = data.about ?? '';
    }
    if (data.gender != null && data.gender!.isNotEmpty) {
      _genderController.text = data.gender!;
    }
    if (data.dateOfBirth != null && data.dateOfBirth!.isNotEmpty) {
      String dob = data.dateOfBirth!;
      if (dob.contains('T')) {
        dob = dob.split('T').first;
      }
      _dobController.text = dob;
    }
    setState(() {
      _existingImageUrl = data.profileImage;
    });
  }

  void _onFavoriteSearchChanged() {
    if (_favoriteDebounce?.isActive ?? false) _favoriteDebounce!.cancel();
    _favoriteDebounce = Timer(const Duration(milliseconds: 500), () {
      context.read<FavoriteBloc>().add(
        LoadFavorites(query: _favoriteSearchController.text),
      );
    });
  }

  void _onAddressSearchChanged() {
    if (_addressDebounce?.isActive ?? false) _addressDebounce!.cancel();
    _addressDebounce = Timer(const Duration(milliseconds: 500), () {
      context.read<AddressBloc>().add(
        LoadAddresses(query: _addressSearchController.text),
      );
    });
  }

  @override
  void dispose() {
    _favoriteDebounce?.cancel();
    _addressDebounce?.cancel();
    _tabletSearchController.dispose();
    _favoriteSearchController.dispose();
    _addressSearchController.dispose();
    _feedbackController.dispose();
    _fullNameController.dispose();
    _aboutController.dispose();
    _genderController.dispose();
    _dobController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _addressNameController.dispose();
    _addressPhoneController.dispose();
    _addressStreetController.dispose();
    _addressCityController.dispose();
    _oldPasswordController.dispose();
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _pickImage(ImageSource source) async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: source);
    if (pickedFile != null && mounted) {
      setState(() {
        _pickedImage = File(pickedFile.path);
      });
    }
  }

  void _showImageSourceDialog() {
    ImageSourceBottomSheet.show(
      context: context,
      onImageSourceSelected: (source) {
        _pickImage(source);
      },
    );
  }

  void _showGenderBottomSheet() {
    GenderBottomSheet.show(
      context: context,
      initialGender: _genderController.text,
      onGenderSelected: (gender) {
        setState(() {
          _genderController.text = gender;
        });
      },
    );
  }

  void _showDatePickerBottomSheet() {
    DateTime initialDate = DateTime(2000, 4, 20);
    try {
      if (_dobController.text.isNotEmpty) {
        final parts = _dobController.text.split('-');
        if (parts.length == 3) {
          initialDate = DateTime(
            int.parse(parts[0]),
            int.parse(parts[1]),
            int.parse(parts[2]),
          );
        }
      }
    } catch (_) {}

    DatePickerBottomSheet.show(
      context: context,
      initialDate: initialDate,
      onDateSelected: (date) {
        setState(() {
          _dobController.text =
              '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
        });
      },
    );
  }

  Future<void> _handleSave() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isUploading = true);

    String imageUrl = _existingImageUrl ?? '';

    try {
      if (_pickedImage != null) {
        imageUrl = await ImageUploadService.upload(_pickedImage!);
      }

      final updateData = {
        "name": _fullNameController.text,
        "about": _aboutController.text,
        "gender": _genderController.text,
        "dateOfBirth": _dobController.text,
        "phone": _phoneController.text,
        "email": _emailController.text,
        "profileImage": imageUrl,
      };

      if (!mounted) return;
      context.read<ProfileBloc>().add(UpdateUserProfileEvent(updateData));
      setState(() => _isUploading = false);
    } catch (e) {
      if (!mounted) return;
      setState(() => _isUploading = false);
    }
  }

  Future<void> _submitFeedback() async {
    if (_feedbackRating == 0) return;
    setState(() => _isSubmittingFeedback = true);
    try {
      await ProfileRepository().submitAppReview(
        _feedbackRating,
        _feedbackController.text.trim(),
      );
      if (!mounted) return;
      setState(() {
        _isSubmittingFeedback = false;
        _feedbackRating = 0;
        _feedbackController.clear();
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _isSubmittingFeedback = false);
    }
  }

  void _showDeleteAddressDialog(BuildContext context, String addressId) {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return ActionConfirmationDialog(
          title: 'Delete Address',
          subtitle: 'Are you sure you want to delete this\naddress?',
          isDestructive: true,
          onYes: () {
            context.read<AddressBloc>().add(DeleteAddress(addressId));
          },
        );
      },
    );
  }

  void _openAddAddress() {
    _addressNameController.clear();
    _addressPhoneController.clear();
    _addressStreetController.clear();
    _addressCityController.clear();
    _addressIsDefault = false;
    _editingAddress = null;
    setState(() {
      _selectedSection = ProfileTabletSection.addAddress;
    });
  }

  void _openEditAddress(AddressModel address) {
    _editingAddress = address;
    _addressNameController.text = address.name;
    _addressPhoneController.text = address.phone;
    _addressStreetController.text = address.streetAddress;
    _addressCityController.text = address.cityArea;
    _addressIsDefault = address.isDefault;
    setState(() {
      _selectedSection = ProfileTabletSection.editAddress;
    });
  }

  void _saveAddress() {
    if (_addressNameController.text.trim().isEmpty ||
        _addressPhoneController.text.trim().isEmpty ||
        _addressStreetController.text.trim().isEmpty ||
        _addressCityController.text.trim().isEmpty) {
      return;
    }

    final newModel = AddressModel(
      id: _editingAddress?.id ?? '',
      name: _addressNameController.text.trim(),
      phone: _addressPhoneController.text.trim(),
      streetAddress: _addressStreetController.text.trim(),
      cityArea: _addressCityController.text.trim(),
      isDefault: _addressIsDefault,
    );

    if (_editingAddress != null) {
      context.read<AddressBloc>().add(UpdateAddress(newModel));
    } else {
      context.read<AddressBloc>().add(CreateAddress(newModel));
    }

    setState(() {
      _selectedSection = ProfileTabletSection.addresses;
    });
  }

  void _changePassword() {
    if (_oldPasswordController.text.isEmpty ||
        _newPasswordController.text.isEmpty ||
        _confirmPasswordController.text.isEmpty) {
      return;
    }
    if (_newPasswordController.text != _confirmPasswordController.text) {
      return;
    }

    context.read<ProfileBloc>().add(
          ChangePasswordEvent(
            oldPassword: _oldPasswordController.text,
            newPassword: _newPasswordController.text,
          ),
        );
    _oldPasswordController.clear();
    _newPasswordController.clear();
    _confirmPasswordController.clear();
    setState(() {
      _selectedSection = ProfileTabletSection.manageAccount;
    });
  }

  Future<void> _logout(BuildContext context) async {
    context.read<ProfileBloc>().add(ClearProfileEvent());
    context.read<AddressBloc>().add(ClearAddresses());
    context.read<FavoriteBloc>().add(ClearFavorites());

    await TokenManager.instance.clearToken();
    await SharedPref.instance.clearAuth();
    if (context.mounted) {
      Navigator.of(
        context,
        rootNavigator: true,
      ).pushNamedAndRemoveUntil(RoutesName.login, (route) => false);
    }
  }

  void _showLogoutBottomSheet(BuildContext context) {
    AppBottomSheet.show(
      context: context,
      useRootNavigator: true,
      backgroundColor: AppColors.whiteColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
      ),
      builder: (BuildContext bottomSheetContext) {
        return Padding(
          padding: EdgeInsets.symmetric(horizontal: 24.sp, vertical: 20.sp),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40.sp,
                height: 4.sp,
                decoration: BoxDecoration(
                  color: AppColors.borderOutlineColor,
                  borderRadius: BorderRadius.circular(4.r),
                ),
              ),
              SizedBox(height: 24.sp),
              Text(
                'Confirm Logout',
                style: AppTextStyles.title2.copyWith(fontSize: 20.sp),
              ),
              SizedBox(height: 12.sp),
              Text(
                'You\'re about to log out of your\naccount',
                textAlign: TextAlign.center,
                style: AppTextStyles.description,
              ),
              SizedBox(height: 32.sp),
              Row(
                children: [
                  Expanded(
                    child: ButtonComponent(
                      text: 'Cancel',
                      backgroundColor: Colors.transparent,
                      textColor: AppColors.blackTextColor,
                      showIconLeft: false,
                      showIcon: false,
                      onPressed: () => Navigator.pop(bottomSheetContext),
                    ),
                  ),
                  SizedBox(width: 16.sp),
                  Expanded(
                    child: ButtonComponent(
                      text: 'Confirm',
                      showIconLeft: false,
                      showIcon: false,
                      backgroundColor: AppColors.primaryColor,
                      onPressed: () {
                        Navigator.pop(bottomSheetContext);
                        _logout(context);
                      },
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<ProfileBloc, ProfileState>(
      listener: (context, state) {
        if (state is ProfileLoaded) {
          _syncProfileData(state.profileData);
        }
      },
      child: Responsive.isTablet(context)
          ? _buildTabletLayout(context)
          : _buildMobileLayout(context),
    );
  }

  Widget _buildTabletLayout(BuildContext context) {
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
              CustomSearchTextField(
                imagePath: AppImages.searchIcon,
                searchController: _tabletSearchController,
                hintText: 'Search for products',
                readOnly: true,
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                        builder: (context) => const SearchScreen()),
                  );
                },
              ),
              SizedBox(height: 15.sp),
              TabletNavigationBar(
                activeIndex: -1,
                onHomeTap: () => widget.onNavigateTab?.call(0),
                onChatTap: () => widget.onNavigateTab?.call(1),
                onMyAdsTap: () => widget.onNavigateTab?.call(3),
                onSellTap: () {
                  AuthGate.check(context, () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const CreateListingScreen(),
                      ),
                    );
                  });
                },
              ),
              SizedBox(height: 20.sp),
              // Pinned 2-Column Row with independent right scrolling
              Expanded(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Left Column: Profile Summary & Navigation Menu
                    SizedBox(
                      width: 310.sp,
                      child: SingleChildScrollView(
                        child: Column(
                          children: [
                            // User Info Card
                            Container(
                              padding: EdgeInsets.all(16.sp),
                              decoration: BoxDecoration(
                                color: AppColors.whiteColor,
                                borderRadius: BorderRadius.circular(16.r),
                              ),
                              child: BlocBuilder<ProfileBloc, ProfileState>(
                                builder: (context, state) {
                                  String? imageUrl;
                                  String name = 'User';
                                  String email = 'user@example.com';
                                  if (state is ProfileLoaded) {
                                    imageUrl = state.profileData.profileImage;
                                    name = state.profileData.name ?? name;
                                    email = state.profileData.email ?? email;
                                  }
                                  return Row(
                                    children: [
                                      CircleAvatar(
                                        radius: 26.r,
                                        backgroundColor: AppColors.ScrollColor,
                                        backgroundImage: _pickedImage != null
                                            ? FileImage(_pickedImage!)
                                            : (imageUrl != null &&
                                                    imageUrl.isNotEmpty
                                                ? CachedNetworkImageProvider(
                                                    ApiUrl.resolveUrl(imageUrl),
                                                  )
                                                : const AssetImage(
                                                        AppImages.Avatar)
                                                    as ImageProvider),
                                      ),
                                      SizedBox(width: 14.sp),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              name,
                                              style: TextStyle(
                                                fontFamily: 'PlusJakartaSans',
                                                fontSize: 15.sp,
                                                fontWeight: FontWeight.w700,
                                                color: const Color(0xFF1E293B),
                                              ),
                                            ),
                                            SizedBox(height: 3.sp),
                                            Text(
                                              email,
                                              style: TextStyle(
                                                fontFamily: 'PlusJakartaSans',
                                                fontSize: 12.sp,
                                                color: const Color(0xFF64748B),
                                              ),
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  );
                                },
                              ),
                            ),
                            SizedBox(height: 16.sp),
                            // Menu List Card
                            Container(
                              decoration: BoxDecoration(
                                color: AppColors.whiteColor,
                                borderRadius: BorderRadius.circular(16.r),
                              ),
                              child: Column(
                                children: [
                                  ProfileItemWidget(
                                    iconPath: AppImages.usercircle,
                                    title: 'Profile',
                                    subtitle: 'See how others view your profile',
                                    isSelected: _selectedSection ==
                                            ProfileTabletSection.editProfile ||
                                        _selectedSection ==
                                            ProfileTabletSection.publicProfile,
                                    onTap: () {
                                      setState(() {
                                        _selectedSection =
                                            ProfileTabletSection.editProfile;
                                      });
                                    },
                                  ),
                                  ProfileItemWidget(
                                    iconPath: AppImages.favourite,
                                    title: 'Favourite',
                                    subtitle: 'Manage your favourite items',
                                    isSelected: _selectedSection ==
                                        ProfileTabletSection.favourite,
                                    onTap: () {
                                      context
                                          .read<FavoriteBloc>()
                                          .add(const LoadFavorites());
                                      setState(() {
                                        _selectedSection =
                                            ProfileTabletSection.favourite;
                                      });
                                    },
                                  ),
                                  ProfileItemWidget(
                                    iconPath: AppImages.mappin,
                                    title: 'Addresses',
                                    subtitle: 'Address and billing info',
                                    isSelected: _selectedSection ==
                                            ProfileTabletSection.addresses ||
                                        _selectedSection ==
                                            ProfileTabletSection.addAddress ||
                                        _selectedSection ==
                                            ProfileTabletSection.editAddress,
                                    onTap: () {
                                      context
                                          .read<AddressBloc>()
                                          .add(LoadAddresses());
                                      setState(() {
                                        _selectedSection =
                                            ProfileTabletSection.addresses;
                                      });
                                    },
                                  ),
                                  ProfileItemWidget(
                                    iconPath: AppImages.setting,
                                    title: 'Settings',
                                    subtitle: 'Privacy and manage account',
                                    isSelected: _selectedSection ==
                                            ProfileTabletSection.settings ||
                                        _selectedSection ==
                                            ProfileTabletSection
                                                .notificationSettings ||
                                        _selectedSection ==
                                            ProfileTabletSection
                                                .manageAccount ||
                                        _selectedSection ==
                                            ProfileTabletSection
                                                .changePassword,
                                    onTap: () {
                                      setState(() {
                                        _selectedSection =
                                            ProfileTabletSection.settings;
                                      });
                                    },
                                  ),
                                  ProfileItemWidget(
                                    iconPath: AppImages.userheart,
                                    title: 'Feedback',
                                    subtitle:
                                        'Take a moment to let us know how we\'re doing',
                                    isSelected: _selectedSection ==
                                        ProfileTabletSection.feedback,
                                    onTap: () {
                                      setState(() {
                                        _selectedSection =
                                            ProfileTabletSection.feedback;
                                      });
                                    },
                                  ),
                                  ProfileItemWidget(
                                    iconPath: AppImages.helpsupport,
                                    title: 'Help & Support',
                                    subtitle: 'Help center and legal terms',
                                    showBottomBorder: false,
                                    isSelected: _selectedSection ==
                                        ProfileTabletSection.helpAndSupport,
                                    onTap: () {
                                      setState(() {
                                        _selectedSection =
                                            ProfileTabletSection.helpAndSupport;
                                      });
                                    },
                                  ),
                                ],
                              ),
                            ),
                            SizedBox(height: 16.sp),
                            // Logout Card
                            InkWell(
                              onTap: () => _showLogoutBottomSheet(context),
                              borderRadius: BorderRadius.circular(16.r),
                              child: Container(
                                padding: EdgeInsets.symmetric(
                                  vertical: 16.sp,
                                  horizontal: 20.sp,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.whiteColor,
                                  borderRadius: BorderRadius.circular(16.r),
                                ),
                                child: Row(
                                  children: [
                                    Image.asset(
                                      AppImages.logout,
                                      width: 22.sp,
                                      height: 22.sp,
                                    ),
                                    SizedBox(width: 14.sp),
                                    Text(
                                      'Logout',
                                      style: TextStyle(
                                        fontFamily: 'PlusJakartaSans',
                                        color: AppColors.redColor1,
                                        fontWeight: FontWeight.w600,
                                        fontSize: 14.sp,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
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
                        child: SingleChildScrollView(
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
        return _buildEditProfileRightCard(context);
      case ProfileTabletSection.publicProfile:
        return _buildPublicProfileRightCard(context);
      case ProfileTabletSection.favourite:
        return _buildFavoritesRightCard(context);
      case ProfileTabletSection.addresses:
        return _buildAddressesRightCard(context);
      case ProfileTabletSection.addAddress:
        return _buildAddAddressRightCard(context);
      case ProfileTabletSection.editAddress:
        return _buildEditAddressRightCard(context);
      case ProfileTabletSection.settings:
        return _buildSettingsRightCard(context);
      case ProfileTabletSection.notificationSettings:
        return _buildNotificationSettingsRightCard(context);
      case ProfileTabletSection.manageAccount:
        return _buildManageAccountRightCard(context);
      case ProfileTabletSection.changePassword:
        return _buildChangePasswordRightCard(context);
      case ProfileTabletSection.feedback:
        return _buildFeedbackRightCard(context);
      case ProfileTabletSection.helpAndSupport:
        return _buildHelpAndSupportRightCard(context);
    }
  }

  Widget _buildEditProfileRightCard(BuildContext context) {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildRightHeader(
            title: 'Edit Profile',
            subtitle: 'Edit your profile & contact details',
          ),
          SizedBox(height: 18.sp),
          // Pill Tabs
          Row(
            children: [
              GestureDetector(
                onTap: () {
                  final profileState = context.read<ProfileBloc>().state;
                  if (profileState is ProfileLoaded &&
                      profileState.profileData.id != null) {
                    context.read<PublicProfileBloc>().add(
                          FetchPublicProfileEvent(profileState.profileData.id!),
                        );
                  }
                  setState(() {
                    _selectedSection = ProfileTabletSection.publicProfile;
                  });
                },
                child: Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: 16.sp,
                    vertical: 8.sp,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF1F5F9),
                    borderRadius: BorderRadius.circular(8.r),
                  ),
                  child: Text(
                    'Public Profile',
                    style: TextStyle(
                      fontFamily: 'PlusJakartaSans',
                      fontSize: 13.sp,
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF64748B),
                    ),
                  ),
                ),
              ),
              SizedBox(width: 10.sp),
              Container(
                padding: EdgeInsets.symmetric(
                  horizontal: 16.sp,
                  vertical: 8.sp,
                ),
                decoration: BoxDecoration(
                  color: AppColors.primaryColor,
                  borderRadius: BorderRadius.circular(8.r),
                ),
                child: Text(
                  'Edit Profile',
                  style: TextStyle(
                    fontFamily: 'PlusJakartaSans',
                    fontSize: 13.sp,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 24.sp),
          // Avatar with upload badge
          BlocBuilder<ProfileBloc, ProfileState>(
            builder: (context, state) {
              String? imageUrl = _existingImageUrl;
              if (state is ProfileLoaded) {
                imageUrl = state.profileData.profileImage ?? imageUrl;
              }
              return Stack(
                children: [
                  CircleAvatar(
                    radius: 46.r,
                    backgroundColor: AppColors.ScrollColor,
                    backgroundImage: _pickedImage != null
                        ? FileImage(_pickedImage!)
                        : (imageUrl != null && imageUrl.isNotEmpty
                            ? CachedNetworkImageProvider(
                                ApiUrl.resolveUrl(imageUrl),
                              )
                            : const AssetImage(AppImages.Avatar)
                                as ImageProvider),
                  ),
                  Positioned(
                    bottom: 0,
                    right: 0,
                    child: GestureDetector(
                      onTap: _showImageSourceDialog,
                      child: Container(
                        padding: EdgeInsets.all(6.sp),
                        decoration: const BoxDecoration(
                          color: AppColors.primaryColor,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.file_upload_outlined,
                          color: Colors.white,
                          size: 18.sp,
                        ),
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
          SizedBox(height: 24.sp),
          // Form Rows
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildFieldLabel('Full Name'),
                    CustomTextField(
                      controller: _fullNameController,
                      hintText: 'Enter full name',
                      validator: (val) {
                        if (val == null || val.trim().isEmpty) {
                          return 'Please enter full name';
                        }
                        return null;
                      },
                    ),
                  ],
                ),
              ),
              SizedBox(width: 16.sp),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildFieldLabel('Gender'),
                    CustomTextField(
                      controller: _genderController,
                      hintText: 'Select gender',
                      readOnly: true,
                      suffixIcon: const Icon(
                        Icons.keyboard_arrow_down,
                        color: AppColors.primaryColor,
                      ),
                      onTap: _showGenderBottomSheet,
                    ),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: 16.sp),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildFieldLabel('Date of birth'),
                    CustomTextField(
                      controller: _dobController,
                      hintText: 'DD/MM/YYYY',
                      readOnly: true,
                      onTap: _showDatePickerBottomSheet,
                    ),
                  ],
                ),
              ),
              SizedBox(width: 16.sp),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildFieldLabel('Phone No.'),
                    PhoneField(
                      phoneController: _phoneController,
                    ),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: 16.sp),
          _buildFieldLabel('Email'),
          CustomTextField(
            controller: _emailController,
            hintText: 'Enter email address',
            readOnly: true,
          ),
          SizedBox(height: 16.sp),
          _buildFieldLabel('About'),
          CustomTextField(
            controller: _aboutController,
            hintText: 'Tell something about yourself',
            maxLines: 3,
          ),
          SizedBox(height: 24.sp),
          Text(
            'Linked Accounts',
            style: TextStyle(
              fontFamily: 'PlusJakartaSans',
              fontSize: 14.sp,
              fontWeight: FontWeight.w700,
              color: const Color(0xFF1E293B),
            ),
          ),
          SizedBox(height: 14.sp),
          LinkedAccountCard(
            iconPath: AppImages.googleIcon,
            title: 'Google',
            subtitle: _emailController.text.isNotEmpty
                ? _emailController.text
                : 'Not connected',
            buttonText: 'Disconnect',
            onButtonTap: () {},
          ),
          LinkedAccountCard(
            iconPath: AppImages.appleIcon,
            title: 'Apple',
            subtitle:
                'Connect your Sell It account to your apple account for simplicity and ease',
            buttonText: 'Connect',
            onButtonTap: () {},
          ),
          SizedBox(height: 32.sp),
          Center(
            child: SizedBox(
              width: 320.sp,
              height: 52.sp,
              child: ElevatedButton(
                onPressed: _isUploading ? null : _handleSave,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryColor,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                  elevation: 0,
                ),
                child: _isUploading
                    ? const SizedBox(
                        height: 22,
                        width: 22,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      )
                    : Text(
                        'Save',
                        style: TextStyle(
                          fontFamily: 'PlusJakartaSans',
                          color: Colors.white,
                          fontSize: 16.sp,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPublicProfileRightCard(BuildContext context) {
    final profileState = context.read<ProfileBloc>().state;
    String? userId;
    if (profileState is ProfileLoaded) {
      userId = profileState.profileData.id;
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildRightHeader(
          title: 'Public Profile',
          subtitle: 'See how others view your profile',
          onBack: () => setState(
              () => _selectedSection = ProfileTabletSection.editProfile),
        ),
        SizedBox(height: 18.sp),
        // Pill Tabs
        Row(
          children: [
            Container(
              padding: EdgeInsets.symmetric(
                horizontal: 16.sp,
                vertical: 8.sp,
              ),
              decoration: BoxDecoration(
                color: AppColors.primaryColor,
                borderRadius: BorderRadius.circular(8.r),
              ),
              child: Text(
                'Public Profile',
                style: TextStyle(
                  fontFamily: 'PlusJakartaSans',
                  fontSize: 13.sp,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
            ),
            SizedBox(width: 10.sp),
            GestureDetector(
              onTap: () {
                setState(() {
                  _selectedSection = ProfileTabletSection.editProfile;
                });
              },
              child: Container(
                padding: EdgeInsets.symmetric(
                  horizontal: 16.sp,
                  vertical: 8.sp,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFF1F5F9),
                  borderRadius: BorderRadius.circular(8.r),
                ),
                child: Text(
                  'Edit Profile',
                  style: TextStyle(
                    fontFamily: 'PlusJakartaSans',
                    fontSize: 13.sp,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF64748B),
                  ),
                ),
              ),
            ),
          ],
        ),
        SizedBox(height: 24.sp),
        if (userId != null)
          BlocProvider(
            create: (context) => di.sl<PublicProfileBloc>()
              ..add(FetchPublicProfileEvent(userId!)),
            child: BlocBuilder<PublicProfileBloc, PublicProfileState>(
              builder: (context, state) {
                if (state is PublicProfileLoading) {
                  return const ProfileSkeleton();
                } else if (state is PublicProfileError) {
                  return Center(child: Text(state.message));
                } else if (state is PublicProfileLoaded) {
                  final data = state.profileData;
                  final profile = data.profile;
                  final performance = data.performance;
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      UserInfoCard(profile: profile),
                      SizedBox(height: 16.sp),
                      if (performance != null) ...[
                        PerformanceCard(performance: performance),
                        SizedBox(height: 16.sp),
                      ],
                      if (profile?.about != null &&
                          profile!.about!.isNotEmpty) ...[
                        AboutCard(about: profile.about!),
                        SizedBox(height: 16.sp),
                      ],
                    ],
                  );
                }
                return const SizedBox.shrink();
              },
            ),
          )
        else
          const Center(child: Text('Profile not available')),
      ],
    );
  }

  Widget _buildFavoritesRightCard(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildRightHeader(
          title: 'Favourite',
          subtitle: 'Manage your favourite items',
        ),
        SizedBox(height: 20.sp),
        CustomSearchTextField(
          imagePath: AppImages.searchIcon,
          searchController: _favoriteSearchController,
          hintText: 'Search Ad',
        ),
        SizedBox(height: 16.sp),
        BlocBuilder<FavoriteBloc, FavoriteState>(
          builder: (context, state) {
            if (state.status == FavoriteStatus.loading &&
                state.favorites.isEmpty) {
              return ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: 3,
                itemBuilder: (context, index) => Container(
                  height: 100.sp,
                  margin: EdgeInsets.only(bottom: 12.sp),
                  decoration: BoxDecoration(
                    color: AppColors.bgColor,
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                ),
              );
            }
            final activeFavorites = state.favorites
                .where((item) => state.isFavorite(item.id))
                .toList();

            if (activeFavorites.isEmpty) {
              return Padding(
                padding: EdgeInsets.symmetric(vertical: 40.sp),
                child: Center(
                  child: Text(
                    'No favorites yet',
                    style: AppTextStyles.descriptions2,
                  ),
                ),
              );
            }

            return ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: activeFavorites.length,
              itemBuilder: (context, index) {
                return FavoriteAdCard(item: activeFavorites[index]);
              },
            );
          },
        ),
      ],
    );
  }

  Widget _buildAddressesRightCard(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'My Addresses',
                  style: TextStyle(
                    fontFamily: 'PlusJakartaSans',
                    fontSize: 20.sp,
                    fontWeight: FontWeight.w800,
                    color: const Color(0xFF1E293B),
                  ),
                ),
                SizedBox(height: 4.sp),
                Text(
                  'Address and billing info',
                  style: TextStyle(
                    fontFamily: 'PlusJakartaSans',
                    fontSize: 13.sp,
                    color: const Color(0xFF64748B),
                  ),
                ),
              ],
            ),
            ElevatedButton.icon(
              onPressed: _openAddAddress,
              icon: const Icon(Icons.add, color: Colors.white, size: 18),
              label: const Text(
                'Add Address',
                style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryColor,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10.r),
                ),
                elevation: 0,
              ),
            ),
          ],
        ),
        SizedBox(height: 20.sp),
        CustomSearchTextField(
          imagePath: AppImages.searchIcon,
          searchController: _addressSearchController,
          hintText: 'Search address',
        ),
        SizedBox(height: 16.sp),
        BlocBuilder<AddressBloc, AddressState>(
          builder: (context, state) {
            if (state.status == AddressStatus.loading && state.addresses.isEmpty) {
              return const Center(child: CircularProgressIndicator());
            }
            if (state.addresses.isEmpty) {
              return Padding(
                padding: EdgeInsets.symmetric(vertical: 40.sp),
                child: Center(
                  child: Text(
                    'No addresses found',
                    style: AppTextStyles.descriptions2,
                  ),
                ),
              );
            }
            return ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: state.addresses.length,
              itemBuilder: (context, index) {
                final address = state.addresses[index];
                return AddressCard(
                  title: address.name,
                  phone: address.phone,
                  address: '${address.streetAddress}\n${address.cityArea}',
                  isDefault: address.isDefault,
                  onEdit: () => _openEditAddress(address),
                  onDelete: () => _showDeleteAddressDialog(context, address.id),
                );
              },
            );
          },
        ),
      ],
    );
  }

  Widget _buildAddAddressRightCard(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildRightHeader(
          title: 'Add New Address',
          subtitle: 'Enter your address and contact details',
          onBack: () =>
              setState(() => _selectedSection = ProfileTabletSection.addresses),
        ),
        SizedBox(height: 24.sp),
        _buildFieldLabel('Name'),
        CustomTextField(
          controller: _addressNameController,
          hintText: 'Enter your name (e.g. Home, Office)',
        ),
        SizedBox(height: 16.sp),
        _buildFieldLabel('Phone No.'),
        PhoneField(
          phoneController: _addressPhoneController,
          initialCountryCode: 'PK',
        ),
        SizedBox(height: 16.sp),
        _buildFieldLabel('Address'),
        CustomTextField(
          controller: _addressStreetController,
          hintText: 'Enter street / building address',
        ),
        SizedBox(height: 16.sp),
        _buildFieldLabel('City / Area'),
        CustomTextField(
          controller: _addressCityController,
          hintText: 'Select city / area',
          readOnly: true,
          onTap: () {
            CitySearchBottomSheet.show(
              context,
              onCitySelected: (city) {
                setState(() {
                  _addressCityController.text = city;
                });
              },
            );
          },
          suffixIcon: const Icon(
            Icons.keyboard_arrow_down,
            color: AppColors.primaryColor,
          ),
        ),
        SizedBox(height: 16.sp),
        Row(
          children: [
            Checkbox(
              value: _addressIsDefault,
              onChanged: (val) {
                setState(() {
                  _addressIsDefault = val ?? false;
                });
              },
              activeColor: AppColors.primaryColor,
            ),
            Text(
              'Set as default address',
              style: TextStyle(
                fontFamily: 'PlusJakartaSans',
                fontSize: 13.sp,
                color: const Color(0xFF1E293B),
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
        SizedBox(height: 28.sp),
        Center(
          child: SizedBox(
            width: 320.sp,
            height: 50.sp,
            child: ElevatedButton(
              onPressed: _saveAddress,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryColor,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12.r),
                ),
                elevation: 0,
              ),
              child: Text(
                'Save Address',
                style: TextStyle(
                  fontFamily: 'PlusJakartaSans',
                  color: Colors.white,
                  fontSize: 16.sp,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildEditAddressRightCard(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildRightHeader(
          title: 'Edit Address',
          subtitle: 'Update your address details',
          onBack: () =>
              setState(() => _selectedSection = ProfileTabletSection.addresses),
        ),
        SizedBox(height: 24.sp),
        _buildFieldLabel('Name'),
        CustomTextField(
          controller: _addressNameController,
          hintText: 'Enter your name (e.g. Home, Office)',
        ),
        SizedBox(height: 16.sp),
        _buildFieldLabel('Phone No.'),
        PhoneField(
          phoneController: _addressPhoneController,
          initialCountryCode: 'PK',
        ),
        SizedBox(height: 16.sp),
        _buildFieldLabel('Address'),
        CustomTextField(
          controller: _addressStreetController,
          hintText: 'Enter street / building address',
        ),
        SizedBox(height: 16.sp),
        _buildFieldLabel('City / Area'),
        CustomTextField(
          controller: _addressCityController,
          hintText: 'Select city / area',
          readOnly: true,
          onTap: () {
            CitySearchBottomSheet.show(
              context,
              onCitySelected: (city) {
                setState(() {
                  _addressCityController.text = city;
                });
              },
            );
          },
          suffixIcon: const Icon(
            Icons.keyboard_arrow_down,
            color: AppColors.primaryColor,
          ),
        ),
        SizedBox(height: 16.sp),
        Row(
          children: [
            Checkbox(
              value: _addressIsDefault,
              onChanged: (val) {
                setState(() {
                  _addressIsDefault = val ?? false;
                });
              },
              activeColor: AppColors.primaryColor,
            ),
            Text(
              'Set as default address',
              style: TextStyle(
                fontFamily: 'PlusJakartaSans',
                fontSize: 13.sp,
                color: const Color(0xFF1E293B),
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
        SizedBox(height: 28.sp),
        Center(
          child: SizedBox(
            width: 320.sp,
            height: 50.sp,
            child: ElevatedButton(
              onPressed: _saveAddress,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryColor,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12.r),
                ),
                elevation: 0,
              ),
              child: Text(
                'Update Address',
                style: TextStyle(
                  fontFamily: 'PlusJakartaSans',
                  color: Colors.white,
                  fontSize: 16.sp,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSettingsRightCard(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildRightHeader(
          title: 'Settings',
          subtitle: 'Privacy and manage account',
        ),
        SizedBox(height: 24.sp),
        Container(
          decoration: BoxDecoration(
            color: AppColors.whiteColor,
            borderRadius: BorderRadius.circular(12.r),
            border: Border.all(color: AppColors.borderOutlineColor),
          ),
          child: Column(
            children: [
              ProfileItemWidget(
                iconPath: AppImages.managednotification,
                title: 'Notification Settings',
                subtitle: 'Recommendations and special communication',
                onTap: () {
                  setState(() {
                    _selectedSection =
                        ProfileTabletSection.notificationSettings;
                  });
                },
              ),
              ProfileItemWidget(
                iconPath: AppImages.manageaccount,
                title: 'Manage Account',
                subtitle: 'Take action on account',
                showBottomBorder: false,
                onTap: () {
                  setState(() {
                    _selectedSection = ProfileTabletSection.manageAccount;
                  });
                },
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildNotificationSettingsRightCard(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildRightHeader(
          title: 'Notifications Settings',
          subtitle: 'Manage what notifications you receive',
          onBack: () =>
              setState(() => _selectedSection = ProfileTabletSection.settings),
        ),
        SizedBox(height: 24.sp),
        Container(
          decoration: BoxDecoration(
            color: AppColors.whiteColor,
            borderRadius: BorderRadius.circular(12.r),
            border: Border.all(color: AppColors.borderOutlineColor),
          ),
          child: Column(
            children: _notificationSettings.entries.map((entry) {
              return ListTile(
                title: Text(
                  entry.key,
                  style: TextStyle(
                    fontFamily: 'PlusJakartaSans',
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF1E293B),
                  ),
                ),
                trailing: CupertinoSwitch(
                  value: entry.value,
                  activeTrackColor: AppColors.primaryColor,
                  onChanged: (val) {
                    setState(() {
                      _notificationSettings[entry.key] = val;
                    });
                  },
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }

  Widget _buildManageAccountRightCard(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildRightHeader(
          title: 'Manage Account',
          subtitle: 'Take action on account security and privacy',
          onBack: () =>
              setState(() => _selectedSection = ProfileTabletSection.settings),
        ),
        SizedBox(height: 24.sp),
        Container(
          decoration: BoxDecoration(
            color: AppColors.whiteColor,
            borderRadius: BorderRadius.circular(12.r),
            border: Border.all(color: AppColors.borderOutlineColor),
          ),
          child: Column(
            children: [
              ListTile(
                title: Text(
                  'Show phone number in ads',
                  style: TextStyle(
                    fontFamily: 'PlusJakartaSans',
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF1E293B),
                  ),
                ),
                subtitle: Text(
                  'Hide or show your phone number in ads',
                  style: TextStyle(
                    fontFamily: 'PlusJakartaSans',
                    fontSize: 12.sp,
                    color: const Color(0xFF64748B),
                  ),
                ),
                trailing: CupertinoSwitch(
                  value: _showPhoneInAds,
                  activeTrackColor: AppColors.primaryColor,
                  onChanged: (val) {
                    setState(() {
                      _showPhoneInAds = val;
                    });
                  },
                ),
              ),
              const Divider(height: 1, color: AppColors.borderOutlineColor),
              ListTile(
                title: Text(
                  'Change Password',
                  style: TextStyle(
                    fontFamily: 'PlusJakartaSans',
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF1E293B),
                  ),
                ),
                subtitle: Text(
                  'Change your account password',
                  style: TextStyle(
                    fontFamily: 'PlusJakartaSans',
                    fontSize: 12.sp,
                    color: const Color(0xFF64748B),
                  ),
                ),
                trailing: const Icon(Icons.chevron_right, color: Color(0xFF64748B)),
                onTap: () {
                  setState(() {
                    _selectedSection = ProfileTabletSection.changePassword;
                  });
                },
              ),
              const Divider(height: 1, color: AppColors.borderOutlineColor),
              ListTile(
                title: Text(
                  'Delete Account',
                  style: TextStyle(
                    fontFamily: 'PlusJakartaSans',
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w600,
                    color: AppColors.redColor1,
                  ),
                ),
                subtitle: Text(
                  'Delete your account permanently',
                  style: TextStyle(
                    fontFamily: 'PlusJakartaSans',
                    fontSize: 12.sp,
                    color: const Color(0xFF64748B),
                  ),
                ),
                trailing: const Icon(Icons.chevron_right, color: Color(0xFF64748B)),
                onTap: () {
                  showDialog(
                    context: context,
                    builder: (dialogContext) {
                      return ActionConfirmationDialog(
                        title: 'Delete Account',
                        subtitle:
                            'Are you sure you want to delete your account?\nThis action cannot be undone.',
                        isDestructive: true,
                        onYes: () async {
                          final nav =
                              Navigator.of(context, rootNavigator: true);
                          context
                              .read<ProfileBloc>()
                              .add(DeleteAccountEvent());
                          await TokenManager.instance.clearToken();
                          await SharedPref.instance.clearAuth();
                          nav.pushAndRemoveUntil(
                            MaterialPageRoute(
                                builder: (context) => const LoginScreen()),
                            (route) => false,
                          );
                        },
                      );
                    },
                  );
                },
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildChangePasswordRightCard(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildRightHeader(
          title: 'Change Password',
          subtitle: 'Set a new secure password for your account',
          onBack: () => setState(
              () => _selectedSection = ProfileTabletSection.manageAccount),
        ),
        SizedBox(height: 24.sp),
        _buildFieldLabel('Old Password'),
        CustomTextField(
          controller: _oldPasswordController,
          hintText: 'Enter old password',
          obscureText: true,
        ),
        SizedBox(height: 16.sp),
        _buildFieldLabel('New Password'),
        CustomTextField(
          controller: _newPasswordController,
          hintText: 'Enter new password',
          obscureText: true,
        ),
        SizedBox(height: 16.sp),
        _buildFieldLabel('Confirm Password'),
        CustomTextField(
          controller: _confirmPasswordController,
          hintText: 'Enter new password again',
          obscureText: true,
        ),
        SizedBox(height: 28.sp),
        Center(
          child: SizedBox(
            width: 320.sp,
            height: 50.sp,
            child: ElevatedButton(
              onPressed: _changePassword,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryColor,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12.r),
                ),
                elevation: 0,
              ),
              child: Text(
                'Save Password',
                style: TextStyle(
                  fontFamily: 'PlusJakartaSans',
                  color: Colors.white,
                  fontSize: 16.sp,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildFeedbackRightCard(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildRightHeader(
          title: 'Help Us Improve!',
          subtitle: 'Your opinion matters. Share your feedback to help us improve.',
        ),
        SizedBox(height: 24.sp),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(5, (index) {
            return GestureDetector(
              onTap: () {
                setState(() {
                  _feedbackRating = index + 1;
                });
              },
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 6.sp),
                child: Icon(
                  index < _feedbackRating ? Icons.star : Icons.star_border,
                  size: 38.sp,
                  color: index < _feedbackRating
                      ? Colors.amber
                      : const Color(0xFFCBD5E1),
                ),
              ),
            );
          }),
        ),
        SizedBox(height: 24.sp),
        _buildFieldLabel('Your feedback'),
        CustomTextField(
          controller: _feedbackController,
          hintText: 'Tell us how we can make your experience better...',
          maxLines: 4,
        ),
        SizedBox(height: 24.sp),
        Center(
          child: SizedBox(
            width: 320.sp,
            height: 50.sp,
            child: ElevatedButton(
              onPressed: _isSubmittingFeedback ? null : _submitFeedback,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryColor,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12.r),
                ),
                elevation: 0,
              ),
              child: _isSubmittingFeedback
                  ? const SizedBox(
                      height: 22,
                      width: 22,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2,
                      ),
                    )
                  : Text(
                      'Submit Feedback',
                      style: TextStyle(
                        fontFamily: 'PlusJakartaSans',
                        color: Colors.white,
                        fontSize: 15.sp,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildHelpAndSupportRightCard(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildRightHeader(
          title: 'Help & Support',
          subtitle: 'Help center and legal terms',
        ),
        SizedBox(height: 24.sp),
        Container(
          decoration: BoxDecoration(
            color: AppColors.whiteColor,
            borderRadius: BorderRadius.circular(12.r),
            border: Border.all(color: AppColors.borderOutlineColor),
          ),
          child: Column(
            children: [
              ProfileItemWidget(
                iconPath: AppImages.help,
                title: 'Help Center',
                subtitle: 'See FAQ and Contact Support',
                onTap: () {
                  AppBottomSheet.show(
                    context: context,
                    isScrollControlled: true,
                    backgroundColor: Colors.transparent,
                    builder: (context) => const HelpCenterBottomSheet(),
                  );
                },
              ),
              ProfileItemWidget(
                iconPath: AppImages.invitefriend,
                title: 'Invite friends',
                subtitle: 'Invite your friends to buy and sell',
                onTap: () {
                  SharePlus.instance.share(
                    ShareParams(
                      text:
                          'Check out Cell IT app! Invite your friends to buy and sell.\n\ncellit://category/mobile',
                    ),
                  );
                },
              ),
              ProfileItemWidget(
                iconPath: AppImages.version,
                title: 'Version',
                subtitle: '1.0.0+3',
                showBottomBorder: false,
                trailing: const SizedBox.shrink(),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildRightHeader({
    required String title,
    required String subtitle,
    VoidCallback? onBack,
  }) {
    return Row(
      children: [
        if (onBack != null) ...[
          GestureDetector(
            onTap: onBack,
            child: Container(
              margin: EdgeInsets.only(right: 14.sp),
              padding: EdgeInsets.all(8.sp),
              decoration: const BoxDecoration(
                color: Color(0xFFF1F5F9),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.arrow_back,
                size: 20.sp,
                color: const Color(0xFF1E293B),
              ),
            ),
          ),
        ],
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontFamily: 'PlusJakartaSans',
                  fontSize: 20.sp,
                  fontWeight: FontWeight.w800,
                  color: const Color(0xFF1E293B),
                ),
              ),
              SizedBox(height: 4.sp),
              Text(
                subtitle,
                style: TextStyle(
                  fontFamily: 'PlusJakartaSans',
                  fontSize: 13.sp,
                  color: const Color(0xFF64748B),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildFieldLabel(String label) {
    return Padding(
      padding: EdgeInsets.only(bottom: 6.sp),
      child: Text(
        label,
        style: TextStyle(
          fontFamily: 'PlusJakartaSans',
          fontSize: 13.sp,
          fontWeight: FontWeight.w600,
          color: const Color(0xFF1E293B),
        ),
      ),
    );
  }

  Widget _buildMobileLayout(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgColor,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(horizontal: 16.sp),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // User Header Card
              GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const UserProfileScreen(),
                    ),
                  );
                },
                child: Container(
                  padding: EdgeInsets.all(16.sp),
                  decoration: BoxDecoration(
                    color: AppColors.whiteColor,
                    borderRadius: BorderRadius.circular(16.r),
                  ),
                  child: Row(
                    children: [
                      BlocBuilder<ProfileBloc, ProfileState>(
                        buildWhen: (previous, current) =>
                            current is ProfileLoaded ||
                            current is ProfileInitial,
                        builder: (context, state) {
                          String? imageUrl;
                          if (state is ProfileLoaded) {
                            imageUrl = state.profileData.profileImage;
                          }
                          return CircleAvatar(
                            radius: 30.r,
                            backgroundColor: AppColors.ScrollColor,
                            backgroundImage:
                                imageUrl != null && imageUrl.isNotEmpty
                                ? CachedNetworkImageProvider(
                                    ApiUrl.resolveUrl(imageUrl),
                                  )
                                : const AssetImage(AppImages.Avatar)
                                      as ImageProvider,
                          );
                        },
                      ),
                      SizedBox(width: 16.sp),
                      Expanded(
                        child: BlocBuilder<ProfileBloc, ProfileState>(
                          buildWhen: (previous, current) =>
                              current is ProfileLoaded ||
                              current is ProfileInitial,
                          builder: (context, state) {
                            String name = 'User';
                            String email = 'user@example.com';
                            if (state is ProfileLoaded) {
                              name = state.profileData.name ?? name;
                              email = state.profileData.email ?? email;
                            }
                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  name,
                                  style: AppTextStyles.profileTitle.copyWith(
                                    fontSize: 16.sp,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                SizedBox(height: 6.sp),
                                Text(
                                  email,
                                  style: AppTextStyles.profileSubtitle.copyWith(
                                    fontSize: 16.sp,
                                  ),
                                ),
                              ],
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              SizedBox(height: 10.sp),

              // Menu List Card
              Container(
                decoration: BoxDecoration(
                  color: AppColors.whiteColor,
                  borderRadius: BorderRadius.circular(12.r),
                  border: Border.all(color: AppColors.borderOutlineColor),
                ),
                child: Column(
                  children: [
                    ProfileItemWidget(
                      iconPath: AppImages.usercircle,
                      title: 'Profile',
                      subtitle: 'See how others view your profile',
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const UserProfileScreen(),
                          ),
                        );
                      },
                    ),
                    ProfileItemWidget(
                      iconPath: AppImages.adsleft,
                      title: 'Ads Left',
                      subtitle: ' ',
                      trailing: Text(
                        '5',
                        style: TextStyle(
                          fontFamily: 'PlusJakartaSans',
                          fontSize: 14.sp,
                          fontWeight: FontWeight.w700,
                          color: AppColors.primaryColor,
                        ),
                      ),
                      onTap: () {},
                    ),
                    ProfileItemWidget(
                      iconPath: AppImages.adslimit,
                      title: 'Increase Ad Limit',
                      subtitle: 'Increase your ad limit to post more',
                      iconSize: 22.sp,
                      onTap: () {
                        PersistentNavBarNavigator.pushNewScreen(
                          context,
                          screen: const IncreaseAdLimitScreen(),
                          withNavBar: false,
                        );
                      },
                    ),
                    ProfileItemWidget(
                      iconPath: AppImages.favourite,
                      title: 'Favourite',
                      subtitle: 'Manage your favourite items',
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => FavoriteScreen(),
                          ),
                        );
                      },
                    ),
                    ProfileItemWidget(
                      iconPath: AppImages.mappin,
                      title: 'Addresses',
                      subtitle: 'Address and billing info',
                      onTap: () {
                        AuthGate.check(context, () {
                          PersistentNavBarNavigator.pushNewScreen(
                            context,
                            screen: MyAddressesScreen(),
                            withNavBar: false,
                          );
                        });
                      },
                    ),
                    ProfileItemWidget(
                      iconPath: AppImages.setting,
                      title: 'Settings',
                      subtitle: 'Privacy and manage account',
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const SettingsScreen(),
                          ),
                        );
                      },
                    ),
                    ProfileItemWidget(
                      iconPath: AppImages.userheart,
                      title: 'Feedback',
                      subtitle: 'Take a moment to let us know how we\'re doing',
                      onTap: () {
                        AppBottomSheet.show(
                          context: context,
                          isScrollControlled: true,
                          backgroundColor: Colors.transparent,
                          useRootNavigator: true,
                          builder: (context) => const FeedbackBottomSheet(),
                        );
                      },
                    ),
                    ProfileItemWidget(
                      iconPath: AppImages.helpsupport,
                      title: 'Help & Support',
                      subtitle: 'Help center and legal terms',
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const HelpAndSupportScreen(),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
              SizedBox(height: 16.sp),

              // Logout Card
              InkWell(
                onTap: () => _showLogoutBottomSheet(context),
                child: Container(
                  padding: EdgeInsets.symmetric(
                    vertical: 16.sp,
                    horizontal: 24.sp,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.whiteColor,
                    borderRadius: BorderRadius.circular(16.r),
                    border: Border.all(color: AppColors.borderOutlineColor),
                  ),
                  child: Row(
                    children: [
                      Image.asset(
                        AppImages.logout,
                        width: 24.sp,
                        height: 24.sp,
                      ),
                      SizedBox(width: 16.sp),
                      Text(
                        'Logout',
                        style: AppTextStyles.profileTitle.copyWith(
                          color: AppColors.redColor1,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              SizedBox(height: 100.sp),
            ],
          ),
        ),
      ),
    );
  }
}
