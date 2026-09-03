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
import 'package:cell_it/core/utils/date_formatter.dart';
import 'package:cell_it/core/utils/responsive.dart';
import 'package:cell_it/core/widgets/bottom_sheets/city_search_bottom_sheet.dart';
import 'package:cell_it/core/widgets/bottom_sheets/date_picker_bottom_sheet.dart';
import 'package:cell_it/core/widgets/bottom_sheets/image_source_bottom_sheet.dart';
import 'package:cell_it/core/widgets/universal_product_card.dart';
import 'package:cell_it/features/auth/presentation/pages/login_page/login_page.dart';
import 'package:cell_it/features/chat_bot/data/repository/chat_bot_repository.dart';
import 'package:cell_it/features/chat_bot/presentation/bloc/chat_bot_bloc.dart';
import 'package:cell_it/features/chat_bot/presentation/bloc/chat_bot_event.dart';
import 'package:cell_it/features/chat_bot/presentation/bloc/chat_bot_state.dart';
import 'package:cell_it/features/create_ad/presentation/pages/create_listing_screen.dart';
import 'package:cell_it/features/favorites/presentation/bloc/favorite_bloc.dart';
import 'package:cell_it/features/favorites/presentation/bloc/favorite_event.dart';
import 'package:cell_it/features/favorites/presentation/bloc/favorite_state.dart';
import 'package:cell_it/features/favorites/presentation/screens/favorite_screen.dart';
import 'package:cell_it/features/home/presentation/pages/feed_ad_detail_screen.dart';
import 'package:cell_it/features/home/presentation/widgets/custom_search_text_field.dart';
import 'package:cell_it/features/home/presentation/widgets/home_top_bar.dart';
import 'package:cell_it/features/home/presentation/widgets/tablet_navigation_bar.dart';
import 'package:cell_it/features/navigation/presentation/pages/main_navigation_screen.dart';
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
import 'package:cell_it/features/profile/presentation/screens/public_profile_screen.dart';
import 'package:cell_it/features/profile/presentation/screens/settings_screen.dart';
import 'package:cell_it/features/profile/presentation/screens/user_profile_screen.dart';
import 'package:cell_it/features/profile/presentation/screens/video_feed_screen.dart';
import 'package:cell_it/features/profile/presentation/widgets/address_card.dart';
import 'package:cell_it/features/profile/presentation/widgets/address_dialogs.dart';
import 'package:cell_it/features/profile/presentation/widgets/feedback_bottom_sheet.dart';
import 'package:cell_it/features/profile/presentation/widgets/linked_account_card.dart';
import 'package:cell_it/features/profile/presentation/widgets/profile_item_widget.dart';
import 'package:cell_it/features/profile/presentation/widgets/public_profile_widgets.dart';
import 'package:cell_it/features/search/presentation/pages/search_screen.dart';
import 'package:cell_it/features/support/data/repository/contact_support_repository.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:image_picker/image_picker.dart';
import 'package:persistent_bottom_nav_bar/persistent_bottom_nav_bar.dart';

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

  void _navigateToTab(int index) {
    if (widget.onNavigateTab != null) {
      widget.onNavigateTab!(index);
    } else {
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(
          builder: (_) => MainNavigationScreen(initialIndex: index),
        ),
        (route) => false,
      );
    }
  }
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
  int _selectedSettingsTabIndex = 0;
  int _selectedHelpTabIndex = 0;
  final TextEditingController _supportSubjectController =
      TextEditingController();
  final TextEditingController _supportMessageController =
      TextEditingController();
  XFile? _supportAttachment;
  bool _isSubmittingSupport = false;
  final TextEditingController _helpSearchController = TextEditingController();
  int _supportSubMode = 0; // 0 = FAQ, 1 = Contact Support, 2 = Chatbot

  ProfileTabletSection _selectedSection = ProfileTabletSection.editProfile;
  Timer? _favoriteDebounce;
  Timer? _addressDebounce;

  final LayerLink _genderLayerLink = LayerLink();
  final GlobalKey _genderFieldKey = GlobalKey();
  OverlayEntry? _genderOverlayEntry;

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
    _closeGenderDropdown();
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
    _supportSubjectController.dispose();
    _supportMessageController.dispose();
    _helpSearchController.dispose();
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

  void _toggleGenderDropdown() {
    if (_genderOverlayEntry != null) {
      _closeGenderDropdown();
    } else {
      _openGenderDropdown();
    }
  }

  void _closeGenderDropdown() {
    _genderOverlayEntry?.remove();
    _genderOverlayEntry = null;
    if (mounted) setState(() {});
  }

  void _openGenderDropdown() {
    _closeGenderDropdown();
    final renderBox =
        _genderFieldKey.currentContext?.findRenderObject() as RenderBox?;
    if (renderBox == null) return;
    final size = renderBox.size;

    _genderOverlayEntry = OverlayEntry(
      builder: (context) {
        return Stack(
          children: [
            Positioned.fill(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: _closeGenderDropdown,
                child: const ColoredBox(color: Colors.transparent),
              ),
            ),
            Positioned(
              width: size.width,
              child: CompositedTransformFollower(
                link: _genderLayerLink,
                showWhenUnlinked: false,
                offset: Offset(0, size.height + 6.sp),
                child: Material(
                  elevation: 8,
                  shadowColor: Colors.black.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(10.r),
                  color: Colors.white,
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(10.r),
                      border: Border.all(
                        color: const Color(0xFFF1F5F9),
                        width: 1,
                      ),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x0D000000),
                          offset: Offset(0, 4),
                          blurRadius: 12,
                          spreadRadius: 0,
                        ),
                      ],
                    ),
                    padding: EdgeInsets.symmetric(vertical: 6.sp),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _buildGenderOption('Male'),
                        _buildGenderOption('Female'),
                        _buildGenderOption('Prefer not to say'),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );

    Overlay.of(context).insert(_genderOverlayEntry!);
    if (mounted) setState(() {});
  }

  Widget _buildGenderOption(String value) {
    return InkWell(
      onTap: () {
        setState(() {
          _genderController.text = value;
        });
        _closeGenderDropdown();
      },
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 16.sp, vertical: 12.sp),
        child: Text(
          value,
          style: TextStyle(
            fontFamily: 'PlusJakartaSans',
            fontSize: 14.sp,
            fontWeight: FontWeight.w500,
            color: const Color(0xFF1E293B),
          ),
        ),
      ),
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
    } catch (e) {
      if (!mounted) return;
      setState(() => _isUploading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: ${e.toString()}')),
      );
    }
  }

  Future<void> _submitFeedback() async {
    if (_feedbackController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter your feedback'),
          backgroundColor: Color(0xFFEF4444),
        ),
      );
      return;
    }
    setState(() => _isSubmittingFeedback = true);
    try {
      await ProfileRepository().submitAppReview(
        _feedbackRating == 0 ? 5 : _feedbackRating,
        _feedbackController.text.trim(),
      );
      if (!mounted) return;
      setState(() {
        _isSubmittingFeedback = false;
        _feedbackRating = 0;
        _feedbackController.clear();
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Thank you! Your feedback has been submitted.'),
          backgroundColor: Color(0xFF10B981),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _isSubmittingFeedback = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to submit feedback: $e'),
          backgroundColor: const Color(0xFFEF4444),
        ),
      );
    }
  }

  void _showDeleteAddressDialog(BuildContext context, String addressId) {
    showDialog(
      context: context,
      builder: (dialogContext) {
        return DeleteAddressConfirmationDialog(
          onYes: () {
            context.read<AddressBloc>().add(DeleteAddress(addressId));
            Navigator.pop(dialogContext);
          },
        );
      },
    );
  }

  void _openAddAddress() {
    showDialog(
      context: context,
      builder: (context) => const AddressFormModalDialog(),
    );
  }

  void _openEditAddress(AddressModel address) {
    showDialog(
      context: context,
      builder: (context) => AddressFormModalDialog(address: address),
    );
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
    if (_oldPasswordController.text.trim().isEmpty ||
        _newPasswordController.text.trim().isEmpty ||
        _confirmPasswordController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please fill all password fields'),
          backgroundColor: Color(0xFFEF4444),
        ),
      );
      return;
    }
    if (_newPasswordController.text != _confirmPasswordController.text) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('New password and confirm password do not match'),
          backgroundColor: Color(0xFFEF4444),
        ),
      );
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
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Password changed successfully'),
        backgroundColor: Color(0xFF10B981),
      ),
    );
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
        } else if (state is ProfileUpdating) {
          setState(() => _isUploading = true);
        } else if (state is ProfileUpdateSuccess) {
          setState(() => _isUploading = false);
        } else if (state is ProfileError) {
          setState(() => _isUploading = false);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(state.message)),
          );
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
                onHomeTap: () => _navigateToTab(0),
                onChatTap: () => _navigateToTab(1),
                onMyAdsTap: () => _navigateToTab(3),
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
                        child: (_selectedSection ==
                                    ProfileTabletSection.helpAndSupport &&
                                _selectedHelpTabIndex == 0 &&
                                _supportSubMode == 2)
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
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => BlocProvider(
                          create: (_) => di.sl<PublicProfileBloc>()
                            ..add(FetchPublicProfileEvent(
                                profileState.profileData.id!)),
                          child: const PublicProfileScreen(),
                        ),
                      ),
                    );
                  }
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
          // Form Fields (Single Column)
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
          SizedBox(height: 16.sp),
          _buildFieldLabel('Gender'),
          CompositedTransformTarget(
            link: _genderLayerLink,
            child: KeyedSubtree(
              key: _genderFieldKey,
              child: CustomTextField(
                controller: _genderController,
                hintText: 'Select gender',
                readOnly: true,
                suffixIcon: Icon(
                  _genderOverlayEntry != null
                      ? Icons.keyboard_arrow_up
                      : Icons.keyboard_arrow_down,
                  color: AppColors.primaryColor,
                ),
                onTap: _toggleGenderDropdown,
              ),
            ),
          ),
          SizedBox(height: 16.sp),
          _buildFieldLabel('Date of birth'),
          CustomTextField(
            controller: _dobController,
            hintText: 'DD/MM/YYYY',
            readOnly: true,
            onTap: _showDatePickerBottomSheet,
          ),
          SizedBox(height: 16.sp),
          _buildFieldLabel('Phone No.'),
          PhoneField(
            phoneController: _phoneController,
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
            maxLines: 4,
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
            child: ButtonComponent(
              text: 'Save',
              width: 320.sp,
              height: 52.sp,
              backgroundColor: AppColors.primaryColor,
              borderRadius: 12.r,
              fontSize: 16.sp,
              fontWeight: FontWeight.w700,
              showIconLeft: false,
              showIcon: false,
              isLoading: _isUploading,
              onPressed: _handleSave,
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
        SizedBox(height: 18.sp),
        CustomSearchTextField(
          imagePath: AppImages.searchIcon,
          searchController: _favoriteSearchController,
          hintText: 'Search Ad',
          onChanged: (val) {
            setState(() {});
          },
        ),
        SizedBox(height: 16.sp),
        BlocBuilder<FavoriteBloc, FavoriteState>(
          builder: (context, state) {
            if (state.status == FavoriteStatus.loading &&
                state.favorites.isEmpty) {
              return LayoutBuilder(
                builder: (context, constraints) {
                  final spacing = 16.sp;
                  final itemWidth = (constraints.maxWidth - spacing) / 2;
                  return Wrap(
                    spacing: spacing,
                    runSpacing: 16.sp,
                    children: List.generate(
                      4,
                      (index) => Container(
                        width: itemWidth,
                        height: 240.sp,
                        decoration: BoxDecoration(
                          color: const Color(0xFFF1F5F9),
                          borderRadius: BorderRadius.circular(22.r),
                        ),
                      ),
                    ),
                  );
                },
              );
            }

            final activeFavorites = state.favorites
                .where((item) => state.isFavorite(item.id))
                .toList();

            final query = _favoriteSearchController.text.trim().toLowerCase();
            final filteredFavorites = query.isEmpty
                ? activeFavorites
                : activeFavorites.where((item) {
                    final title = item.displayTitle.toLowerCase();
                    final location = item.location.toLowerCase();
                    final category = item.category.toLowerCase();
                    return title.contains(query) ||
                        location.contains(query) ||
                        category.contains(query);
                  }).toList();

            if (filteredFavorites.isEmpty) {
              return Padding(
                padding: EdgeInsets.symmetric(vertical: 40.sp),
                child: Center(
                  child: Text(
                    query.isNotEmpty
                        ? 'No results found for "$query"'
                        : 'No favorites yet',
                    style: AppTextStyles.descriptions2,
                  ),
                ),
              );
            }

            return LayoutBuilder(
              builder: (context, constraints) {
                final crossAxisCount = 2;
                final spacing = 16.sp;
                final itemWidth =
                    (constraints.maxWidth - spacing) / crossAxisCount;

                return Wrap(
                  spacing: spacing,
                  runSpacing: 16.sp,
                  children: filteredFavorites.map((item) {
                    final tag = item.aiAnalysis.detectedCondition.isNotEmpty
                        ? item.aiAnalysis.detectedCondition
                        : 'USED';
                    final imageUrl = item.firstImage.isNotEmpty
                        ? ApiUrl.resolveUrl(item.firstImage)
                        : AppImages.notfound;
                    final locationText = item.location.isNotEmpty
                        ? item.location
                        : 'Austin, TX';

                    return SizedBox(
                      width: itemWidth,
                      child: UniversalProductCard(
                        id: item.id,
                        title: item.displayTitle,
                        price: item.displayPrice,
                        location: locationText,
                        timeAgo: DateFormatter.formatTimeAgo(item.createdAt),
                        tag: tag,
                        imageUrl: imageUrl,
                        videoUrl: item.videoUrl,
                        rawItem: item,
                        onTap: () {
                          Navigator.of(context, rootNavigator: true).push(
                            MaterialPageRoute(
                              builder: (_) => FeedAdDetailScreen(id: item.id),
                            ),
                          );
                        },
                      ),
                    );
                  }).toList(),
                );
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
        _buildRightHeader(
          title: 'Addresses',
          subtitle: 'Address and billing info',
        ),
        SizedBox(height: 18.sp),
        CustomSearchTextField(
          imagePath: AppImages.searchIcon,
          searchController: _addressSearchController,
          hintText: 'Search Address',
          onChanged: (val) {
            setState(() {});
          },
        ),
        SizedBox(height: 16.sp),
        BlocBuilder<AddressBloc, AddressState>(
          builder: (context, state) {
            if (state.status == AddressStatus.loading &&
                state.addresses.isEmpty) {
              return const Center(child: CircularProgressIndicator());
            }

            final query = _addressSearchController.text.trim().toLowerCase();
            final filteredAddresses = query.isEmpty
                ? state.addresses
                : state.addresses.where((a) {
                    return a.name.toLowerCase().contains(query) ||
                        a.phone.toLowerCase().contains(query) ||
                        a.streetAddress.toLowerCase().contains(query) ||
                        a.cityArea.toLowerCase().contains(query);
                  }).toList();

            if (filteredAddresses.isEmpty) {
              return Padding(
                padding: EdgeInsets.symmetric(vertical: 40.sp),
                child: Center(
                  child: Text(
                    query.isNotEmpty
                        ? 'No addresses match "$query"'
                        : 'No addresses found',
                    style: AppTextStyles.descriptions2,
                  ),
                ),
              );
            }

            return ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: filteredAddresses.length,
              itemBuilder: (context, index) {
                final address = filteredAddresses[index];
                return AddressCard(
                  title: address.name,
                  phone: address.phone,
                  streetAddress: address.streetAddress,
                  cityArea: address.cityArea,
                  isDefault: address.isDefault,
                  onEdit: () => _openEditAddress(address),
                  onDelete: () => _showDeleteAddressDialog(context, address.id),
                );
              },
            );
          },
        ),
        SizedBox(height: 20.sp),
        Center(
          child: SizedBox(
            width: double.infinity,
            height: 48.sp,
            child: ElevatedButton(
              onPressed: _openAddAddress,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF4C6FFF),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12.r),
                ),
                elevation: 0,
              ),
              child: Text(
                'Add New Address',
                style: TextStyle(
                  fontFamily: 'PlusJakartaSans',
                  fontSize: 15.sp,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
            ),
          ),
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
    final isNotificationTab = _selectedSettingsTabIndex == 0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildRightHeader(
          title: isNotificationTab
              ? 'Notification Settings'
              : 'Account Settings',
          subtitle: isNotificationTab
              ? 'Recommendations and Special Communication.'
              : 'Take action on account security and privacy.',
        ),
        SizedBox(height: 18.sp),
        // Pill Tabs: Notification | Account
        Row(
          children: [
            GestureDetector(
              onTap: () {
                setState(() {
                  _selectedSettingsTabIndex = 0;
                });
              },
              child: Container(
                padding: EdgeInsets.symmetric(
                  horizontal: 20.sp,
                  vertical: 9.sp,
                ),
                decoration: BoxDecoration(
                  color: isNotificationTab
                      ? const Color(0xFF4C6FFF)
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(10.r),
                ),
                child: Text(
                  'Notification',
                  style: TextStyle(
                    fontFamily: 'PlusJakartaSans',
                    fontSize: 13.sp,
                    fontWeight: FontWeight.w600,
                    color: isNotificationTab
                        ? Colors.white
                        : const Color(0xFF64748B),
                  ),
                ),
              ),
            ),
            SizedBox(width: 8.sp),
            GestureDetector(
              onTap: () {
                setState(() {
                  _selectedSettingsTabIndex = 1;
                });
              },
              child: Container(
                padding: EdgeInsets.symmetric(
                  horizontal: 20.sp,
                  vertical: 9.sp,
                ),
                decoration: BoxDecoration(
                  color: !isNotificationTab
                      ? const Color(0xFF4C6FFF)
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(10.r),
                ),
                child: Text(
                  'Account',
                  style: TextStyle(
                    fontFamily: 'PlusJakartaSans',
                    fontSize: 13.sp,
                    fontWeight: FontWeight.w600,
                    color: !isNotificationTab
                        ? Colors.white
                        : const Color(0xFF64748B),
                  ),
                ),
              ),
            ),
          ],
        ),
        SizedBox(height: 20.sp),
        if (isNotificationTab)
          // Notification Toggles List
          Column(
            children: _notificationSettings.entries.map((entry) {
              return Padding(
                padding: EdgeInsets.symmetric(vertical: 10.sp),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      entry.key,
                      style: TextStyle(
                        fontFamily: 'PlusJakartaSans',
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFF1E293B),
                      ),
                    ),
                    CupertinoSwitch(
                      value: entry.value,
                      activeTrackColor: const Color(0xFF4C6FFF),
                      onChanged: (val) {
                        setState(() {
                          _notificationSettings[entry.key] = val;
                        });
                      },
                    ),
                  ],
                ),
              );
            }).toList(),
          )
        else
          // Account Settings Content
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Show phone number in ads row
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Show phone number in ads',
                        style: TextStyle(
                          fontFamily: 'PlusJakartaSans',
                          fontSize: 15.sp,
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFF1E293B),
                        ),
                      ),
                      SizedBox(height: 4.sp),
                      Text(
                        'Hide or show your phone number in ads',
                        style: TextStyle(
                          fontFamily: 'PlusJakartaSans',
                          fontSize: 13.sp,
                          color: const Color(0xFF64748B),
                        ),
                      ),
                    ],
                  ),
                  CupertinoSwitch(
                    value: _showPhoneInAds,
                    activeTrackColor: const Color(0xFF4C6FFF),
                    onChanged: (val) {
                      setState(() {
                        _showPhoneInAds = val;
                      });
                    },
                  ),
                ],
              ),
              SizedBox(height: 24.sp),
              // Change Password section header
              Text(
                'Change Password',
                style: TextStyle(
                  fontFamily: 'PlusJakartaSans',
                  fontSize: 16.sp,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF1E293B),
                ),
              ),
              SizedBox(height: 4.sp),
              Text(
                'Set new unique password',
                style: TextStyle(
                  fontFamily: 'PlusJakartaSans',
                  fontSize: 13.sp,
                  color: const Color(0xFF64748B),
                ),
              ),
              SizedBox(height: 18.sp),
              // Old Password
              Text(
                'Old Password',
                style: TextStyle(
                  fontFamily: 'PlusJakartaSans',
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF1E293B),
                ),
              ),
              SizedBox(height: 8.sp),
              CustomTextField(
                controller: _oldPasswordController,
                hintText: 'Enter old password',
                obscureText: true,
              ),
              SizedBox(height: 16.sp),
              // New Password
              Text(
                'New Password',
                style: TextStyle(
                  fontFamily: 'PlusJakartaSans',
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF1E293B),
                ),
              ),
              SizedBox(height: 8.sp),
              CustomTextField(
                controller: _newPasswordController,
                hintText: 'Enter new password',
                obscureText: true,
              ),
              SizedBox(height: 16.sp),
              // Confirm Password
              Text(
                'Confirm Password',
                style: TextStyle(
                  fontFamily: 'PlusJakartaSans',
                  fontSize: 14.sp,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF1E293B),
                ),
              ),
              SizedBox(height: 8.sp),
              CustomTextField(
                controller: _confirmPasswordController,
                hintText: 'Enter new password again',
                obscureText: true,
              ),
              SizedBox(height: 20.sp),
              // Change Password Button
              SizedBox(
                width: 210.sp,
                height: 46.sp,
                child: ElevatedButton(
                  onPressed: _changePassword,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF4C6FFF),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10.r),
                    ),
                    elevation: 0,
                  ),
                  child: Text(
                    'Change Password',
                    style: TextStyle(
                      fontFamily: 'PlusJakartaSans',
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
              SizedBox(height: 28.sp),
              // Delete Account Row
              GestureDetector(
                onTap: () {
                  showDialog(
                    context: context,
                    builder: (dialogContext) {
                      return DeleteConfirmationCustomDialog(
                        title: 'Delete Account',
                        subtitle:
                            'Are you sure you want to delete your\naccount permanently?',
                        onYes: () {
                          context
                              .read<ProfileBloc>()
                              .add(DeleteAccountEvent());
                          Navigator.pop(dialogContext);
                        },
                      );
                    },
                  );
                },
                behavior: HitTestBehavior.opaque,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 36.sp,
                      height: 36.sp,
                      decoration: const BoxDecoration(
                        color: Color(0xFFFEE2E2),
                        shape: BoxShape.circle,
                      ),
                      alignment: Alignment.center,
                      child: Icon(
                        Icons.delete_outline_rounded,
                        size: 18.sp,
                        color: const Color(0xFFEF4444),
                      ),
                    ),
                    SizedBox(width: 12.sp),
                    Text(
                      'Delete Account',
                      style: TextStyle(
                        fontFamily: 'PlusJakartaSans',
                        fontSize: 15.sp,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFFEF4444),
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 20.sp),
            ],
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
                      return DeleteConfirmationCustomDialog(
                        title: 'Delete Account',
                        subtitle:
                            'Are you sure you want to delete your account?\nThis action cannot be undone.',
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
          subtitle:
              'Your opinion matters. Share your feedback to help us improve',
        ),
        SizedBox(height: 16.sp),
        const Divider(height: 1, color: Color(0xFFF1F5F9)),
        SizedBox(height: 20.sp),
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12.r),
            border: Border.all(color: const Color(0xFFE2E8F0)),
          ),
          child: TextField(
            controller: _feedbackController,
            maxLines: 7,
            style: TextStyle(
              fontFamily: 'PlusJakartaSans',
              fontSize: 14.sp,
              color: const Color(0xFF1E293B),
            ),
            decoration: InputDecoration(
              hintText: 'Share your experience',
              hintStyle: TextStyle(
                fontFamily: 'PlusJakartaSans',
                fontSize: 14.sp,
                color: const Color(0xFFCBD5E1),
              ),
              border: InputBorder.none,
              contentPadding: EdgeInsets.all(16.sp),
            ),
          ),
        ),
        SizedBox(height: 24.sp),
        Center(
          child: SizedBox(
            width: 250.sp,
            height: 48.sp,
            child: ElevatedButton(
              onPressed: _isSubmittingFeedback ? null : _submitFeedback,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF4C6FFF),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10.r),
                ),
                elevation: 0,
              ),
              child: _isSubmittingFeedback
                  ? SizedBox(
                      height: 20.sp,
                      width: 20.sp,
                      child: const CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2,
                      ),
                    )
                  : Text(
                      'Submit',
                      style: TextStyle(
                        fontFamily: 'PlusJakartaSans',
                        color: Colors.white,
                        fontSize: 15.sp,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _pickSupportAttachment() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: ImageSource.gallery);
    if (picked != null) {
      final file = File(picked.path);
      final sizeInBytes = await file.length();
      if (sizeInBytes > 5 * 1024 * 1024) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Attachment must be under 5MB.'),
              backgroundColor: Color(0xFFEF4444),
            ),
          );
        }
        return;
      }
      setState(() => _supportAttachment = picked);
    }
  }

  Future<void> _submitSupportRequest() async {
    final subject = _supportSubjectController.text.trim();
    final message = _supportMessageController.text.trim();

    if (subject.isEmpty || message.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please fill in both subject and message.'),
          backgroundColor: Color(0xFFEF4444),
        ),
      );
      return;
    }

    setState(() => _isSubmittingSupport = true);

    try {
      String? attachmentUrl;
      if (_supportAttachment != null) {
        try {
          attachmentUrl = await ImageUploadService.upload(
            File(_supportAttachment!.path),
          );
        } catch (_) {
          attachmentUrl = _supportAttachment!.path;
        }
      }

      final repository = ContactSupportRepository();
      await repository.submitSupportRequest(
        subject: subject,
        message: message,
        attachmentUrl: attachmentUrl,
      ).timeout(
        const Duration(seconds: 15),
        onTimeout: () {
          throw Exception('Request timed out. Please try again.');
        },
      );

      if (!mounted) return;
      setState(() {
        _isSubmittingSupport = false;
        _supportSubjectController.clear();
        _supportMessageController.clear();
        _supportAttachment = null;
        _supportSubMode = 0; // Return to FAQs on success
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Support request submitted successfully!'),
          backgroundColor: Color(0xFF10B981),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _isSubmittingSupport = false);
      final errorText = e.toString().replaceAll('Exception: ', '');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            errorText.isNotEmpty
                ? errorText
                : 'Failed to submit support request. Please try again.',
          ),
          backgroundColor: const Color(0xFFEF4444),
        ),
      );
    }
  }

  static final List<Map<String, String>> _supportFaqs = [
    {
      'question': 'How fast can I start selling on the platform?',
      'answer':
          'Most sellers can set up their profile and list their first products within an hour. Custom setups or verification may take a little longer.',
    },
    {
      'question': 'What support do I get as a seller?',
      'answer':
          'We offer 24/7 dedicated support via chat and email for all sellers, along with a comprehensive knowledge base.',
    },
    {
      'question': 'Can I track my sales and customer activity?',
      'answer':
          'Yes, you have access to a complete dashboard with analytics covering sales, views, and customer interactions.',
    },
    {
      'question': 'What happens if my ad is not approved?',
      'answer':
          'You will receive detailed feedback on what needs to be changed. Once updated, you can resubmit for review.',
    },
    {
      'question': 'Do you support secure payments and delivery?',
      'answer':
          'Yes, we use industry-standard encryption for payments and automatically handle delivery and escrow securely.',
    },
  ];

  Widget _buildHelpAndSupportRightCard(BuildContext context) {
    final query = _helpSearchController.text.trim().toLowerCase();
    final isSearching = query.isNotEmpty;
    final filteredFaqs = isSearching
        ? _supportFaqs.where((f) {
            return f['question']!.toLowerCase().contains(query) ||
                f['answer']!.toLowerCase().contains(query);
          }).toList()
        : _supportFaqs;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildRightHeader(
          title: 'Help & Support',
          subtitle: 'Help center and legal terms',
        ),
        SizedBox(height: 16.sp),
        const Divider(height: 1, color: Color(0xFFF1F5F9)),
        SizedBox(height: 16.sp),
        // Pill Tabs: Support | Privacy Policy | Terms of Use | Disclaimer
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              _buildHelpTabItem(0, 'Support'),
              SizedBox(width: 8.sp),
              _buildHelpTabItem(1, 'Privacy Policy'),
              SizedBox(width: 8.sp),
              _buildHelpTabItem(2, 'Terms of Use'),
              SizedBox(width: 8.sp),
              _buildHelpTabItem(3, 'Disclaimer'),
            ],
          ),
        ),
        SizedBox(height: 20.sp),
        if (_selectedHelpTabIndex == 0) ...[
          if (_supportSubMode == 0) ...[
            // Search textfield (like in Help Center / Android)
            Container(
              decoration: BoxDecoration(
                color: const Color(0xFFF8FAFC),
                borderRadius: BorderRadius.circular(12.r),
                border: Border.all(color: const Color(0xFFE2E8F0)),
              ),
              child: TextField(
                controller: _helpSearchController,
                onChanged: (val) => setState(() {}),
                style: TextStyle(
                  fontFamily: 'PlusJakartaSans',
                  fontSize: 13.sp,
                  color: const Color(0xFF1E293B),
                ),
                decoration: InputDecoration(
                  prefixIcon: Icon(
                    Icons.search,
                    size: 20.sp,
                    color: const Color(0xFF94A3B8),
                  ),
                  suffixIcon: query.isNotEmpty
                      ? IconButton(
                          icon: Icon(
                            Icons.close,
                            size: 18.sp,
                            color: const Color(0xFF94A3B8),
                          ),
                          onPressed: () {
                            setState(() {
                              _helpSearchController.clear();
                            });
                          },
                        )
                      : null,
                  hintText: 'Search topics or FAQs...',
                  hintStyle: TextStyle(
                    fontFamily: 'PlusJakartaSans',
                    fontSize: 13.sp,
                    color: const Color(0xFF94A3B8),
                  ),
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.symmetric(
                    horizontal: 14.sp,
                    vertical: 12.sp,
                  ),
                ),
              ),
            ),
            SizedBox(height: 20.sp),
            if (isSearching)
              filteredFaqs.isEmpty
                  ? _buildNoResultFoundView(
                      context, _helpSearchController.text.trim())
                  : _buildFaqSearchResults(filteredFaqs)
            else
              _buildFaqDefaultList(context),
          ] else if (_supportSubMode == 1)
            _buildContactSupportContent(context)
          else
            Expanded(child: _buildChatbotContent(context)),
        ] else if (_selectedHelpTabIndex == 1)
          _buildLegalTextContent(
            title: 'Privacy Policy',
            lastUpdated: 'Last updated: January 2026',
            content:
                'We respect your privacy and are committed to protecting your personal data. This privacy policy explains how we look after your personal data when you visit our application and tell you about your privacy rights and how the law protects you.\n\n1. Information We Collect\nWe may collect, use, store and transfer different kinds of personal data including Identity Data, Contact Data, Financial Data, and Transaction Data.\n\n2. How We Use Your Data\nWe only use your personal data when the law allows us to, such as to perform the contract with you, comply with legal obligations, or pursue our legitimate interests.',
          )
        else if (_selectedHelpTabIndex == 2)
          _buildLegalTextContent(
            title: 'Terms of Use',
            lastUpdated: 'Last updated: January 2026',
            content:
                'By accessing or using Cell IT, you agree to be bound by these terms. If you disagree with any part of the terms, you may not access the service.\n\n1. Use License\nPermission is granted to temporarily use the materials for personal, non-commercial transitory viewing only.\n\n2. User Responsibilities\nYou are responsible for safeguarding your account details and for all activities that occur under your account.',
          )
        else
          _buildLegalTextContent(
            title: 'Disclaimer',
            lastUpdated: 'Last updated: January 2026',
            content:
                'The information provided by Cell IT is for general guidance and marketplace interaction only. While we endeavor to keep the platform secure and verified, all transactions and agreements between buyers and sellers are conducted at their own discretion.\n\nCell IT does not guarantee the quality, safety, or legality of items advertised.',
          ),
      ],
    );
  }

  Widget _buildFaqDefaultList(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'FAQs',
          style: TextStyle(
            fontFamily: 'PlusJakartaSans',
            fontSize: 16.sp,
            fontWeight: FontWeight.w700,
            color: const Color(0xFF1E293B),
          ),
        ),
        SizedBox(height: 14.sp),
        ..._supportFaqs.asMap().entries.map((entry) {
          final index = entry.key;
          final faq = entry.value;
          return _TabletFaqItem(
            question: faq['question']!,
            answer: faq['answer']!,
            initialExpanded: index == 0,
          );
        }),
      ],
    );
  }

  Widget _buildNoResultFoundView(BuildContext context, String searchQuery) {
    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: 24.sp, horizontal: 16.sp),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Circular badge with search & cross
            Container(
              width: 72.sp,
              height: 72.sp,
              decoration: const BoxDecoration(
                color: Color(0xFFF8FAFC),
                shape: BoxShape.circle,
              ),
              alignment: Alignment.center,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Icon(
                    Icons.search,
                    size: 34.sp,
                    color: const Color(0xFF1E293B),
                  ),
                  Positioned(
                    top: 10.sp,
                    left: 10.sp,
                    child: Container(
                      width: 14.sp,
                      height: 14.sp,
                      decoration: const BoxDecoration(
                        color: Color(0xFFF8FAFC),
                        shape: BoxShape.circle,
                      ),
                      alignment: Alignment.center,
                      child: Icon(
                        Icons.close,
                        size: 10.sp,
                        color: const Color(0xFF1E293B),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: 18.sp),
            Text(
              'No Result Found',
              style: TextStyle(
                fontFamily: 'PlusJakartaSans',
                fontSize: 18.sp,
                fontWeight: FontWeight.w700,
                color: const Color(0xFF1E293B),
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 8.sp),
            Text(
              'We couldn\'t find any articles matching "$searchQuery". Try a different term or get in touch with us.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: 'PlusJakartaSans',
                fontSize: 13.sp,
                color: const Color(0xFF64748B),
                height: 1.4,
              ),
            ),
            SizedBox(height: 28.sp),
            // Contact Support Button (Solid Blue)
            SizedBox(
              width: 320.sp,
              height: 46.sp,
              child: ElevatedButton.icon(
                onPressed: () {
                  setState(() {
                    _helpSearchController.clear();
                    _selectedHelpTabIndex = 0;
                    _supportSubMode = 1; // Switches to inline Contact Support form!
                  });
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF4C6FFF),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                  elevation: 0,
                ),
                icon: Icon(
                  Icons.support_agent_rounded,
                  size: 20.sp,
                  color: Colors.white,
                ),
                label: Text(
                  'Contact Support',
                  style: TextStyle(
                    fontFamily: 'PlusJakartaSans',
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
            SizedBox(height: 12.sp),
            // Chat with our Bot Button (White with border)
            SizedBox(
              width: 320.sp,
              height: 46.sp,
              child: OutlinedButton.icon(
                onPressed: () {
                  setState(() {
                    _helpSearchController.clear();
                    _selectedHelpTabIndex = 0;
                    _supportSubMode = 2; // Switches to inline Chatbot view!
                  });
                },
                style: OutlinedButton.styleFrom(
                  backgroundColor: Colors.white,
                  side: const BorderSide(color: Color(0xFFE2E8F0)),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                ),
                icon: Icon(
                  Icons.smart_toy_outlined,
                  size: 20.sp,
                  color: const Color(0xFF1E293B),
                ),
                label: Text(
                  'Chat with our Bot',
                  style: TextStyle(
                    fontFamily: 'PlusJakartaSans',
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF1E293B),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFaqSearchResults(List<Map<String, String>> faqs) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Search Results (${faqs.length})',
          style: TextStyle(
            fontFamily: 'PlusJakartaSans',
            fontSize: 15.sp,
            fontWeight: FontWeight.w700,
            color: const Color(0xFF1E293B),
          ),
        ),
        SizedBox(height: 12.sp),
        ...faqs.map((faq) {
          return _TabletFaqItem(
            question: faq['question']!,
            answer: faq['answer']!,
            initialExpanded: true,
          );
        }),
      ],
    );
  }

  Widget _buildHelpTabItem(int index, String title) {
    final isSelected = _selectedHelpTabIndex == index;
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedHelpTabIndex = index;
          if (index != 0) {
            _helpSearchController.clear();
          }
        });
      },
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 18.sp, vertical: 8.sp),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF4C6FFF) : Colors.transparent,
          borderRadius: BorderRadius.circular(10.r),
        ),
        child: Text(
          title,
          style: TextStyle(
            fontFamily: 'PlusJakartaSans',
            fontSize: 13.sp,
            fontWeight: FontWeight.w600,
            color: isSelected ? Colors.white : const Color(0xFF64748B),
          ),
        ),
      ),
    );
  }

  Widget _buildChatbotContent(BuildContext context) {
    return BlocProvider(
      create: (context) =>
          ChatBotBloc(repository: ChatBotRepository())
            ..add(FetchChatBotHistory()),
      child: _TabletChatBotView(
        onBackToFaqs: () => setState(() => _supportSubMode = 0),
        onSwitchToContactSupport: () => setState(() => _supportSubMode = 1),
      ),
    );
  }

  Widget _buildContactSupportContent(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Contact Support',
              style: TextStyle(
                fontFamily: 'PlusJakartaSans',
                fontSize: 16.sp,
                fontWeight: FontWeight.w700,
                color: const Color(0xFF1E293B),
              ),
            ),
            Row(
              children: [
                GestureDetector(
                  onTap: () => setState(() => _supportSubMode = 0),
                  child: Container(
                    padding:
                        EdgeInsets.symmetric(horizontal: 10.sp, vertical: 6.sp),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF1F5F9),
                      borderRadius: BorderRadius.circular(8.r),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.arrow_back_rounded,
                          size: 14.sp,
                          color: const Color(0xFF64748B),
                        ),
                        SizedBox(width: 4.sp),
                        Text(
                          'FAQs',
                          style: TextStyle(
                            fontFamily: 'PlusJakartaSans',
                            fontSize: 12.sp,
                            fontWeight: FontWeight.w600,
                            color: const Color(0xFF64748B),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                SizedBox(width: 8.sp),
                GestureDetector(
                  onTap: () => setState(() => _supportSubMode = 2),
                  child: Container(
                    padding:
                        EdgeInsets.symmetric(horizontal: 10.sp, vertical: 6.sp),
                    decoration: BoxDecoration(
                      color: const Color(0xFF4C6FFF),
                      borderRadius: BorderRadius.circular(8.r),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.smart_toy_outlined,
                          size: 14.sp,
                          color: Colors.white,
                        ),
                        SizedBox(width: 4.sp),
                        Text(
                          'Chatbot',
                          style: TextStyle(
                            fontFamily: 'PlusJakartaSans',
                            fontSize: 12.sp,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
        SizedBox(height: 16.sp),
        Text(
          'Subject',
          style: TextStyle(
            fontFamily: 'PlusJakartaSans',
            fontSize: 13.sp,
            fontWeight: FontWeight.w600,
            color: const Color(0xFF1E293B),
          ),
        ),
        SizedBox(height: 8.sp),
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(10.r),
            border: Border.all(color: const Color(0xFFE2E8F0)),
          ),
          child: TextField(
            controller: _supportSubjectController,
            style: TextStyle(
              fontFamily: 'PlusJakartaSans',
              fontSize: 13.sp,
              color: const Color(0xFF1E293B),
            ),
            decoration: InputDecoration(
              hintText: 'Describe your issue',
              hintStyle: TextStyle(
                fontFamily: 'PlusJakartaSans',
                fontSize: 13.sp,
                color: const Color(0xFFCBD5E1),
              ),
              border: InputBorder.none,
              contentPadding: EdgeInsets.symmetric(
                horizontal: 14.sp,
                vertical: 12.sp,
              ),
            ),
          ),
        ),
        SizedBox(height: 16.sp),
        Text(
          'Message',
          style: TextStyle(
            fontFamily: 'PlusJakartaSans',
            fontSize: 13.sp,
            fontWeight: FontWeight.w600,
            color: const Color(0xFF1E293B),
          ),
        ),
        SizedBox(height: 8.sp),
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(10.r),
            border: Border.all(color: const Color(0xFFE2E8F0)),
          ),
          child: TextField(
            controller: _supportMessageController,
            maxLines: 6,
            style: TextStyle(
              fontFamily: 'PlusJakartaSans',
              fontSize: 13.sp,
              color: const Color(0xFF1E293B),
            ),
            decoration: InputDecoration(
              hintText: 'Please describe your issue in detail...',
              hintStyle: TextStyle(
                fontFamily: 'PlusJakartaSans',
                fontSize: 13.sp,
                color: const Color(0xFFCBD5E1),
              ),
              border: InputBorder.none,
              contentPadding: EdgeInsets.all(14.sp),
            ),
          ),
        ),
        SizedBox(height: 16.sp),
        // Attachment Box
        GestureDetector(
          onTap: _pickSupportAttachment,
          behavior: HitTestBehavior.opaque,
          child: Container(
            width: 72.sp,
            height: 72.sp,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(8.r),
              border: Border.all(
                color: const Color(0xFFCBD5E1),
                width: 1,
              ),
            ),
            child: _supportAttachment != null
                ? Stack(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8.r),
                        child: Image.file(
                          File(_supportAttachment!.path),
                          width: 72.sp,
                          height: 72.sp,
                          fit: BoxFit.cover,
                        ),
                      ),
                      Positioned(
                        top: 2.sp,
                        right: 2.sp,
                        child: GestureDetector(
                          onTap: () {
                            setState(() {
                              _supportAttachment = null;
                            });
                          },
                          child: Container(
                            padding: EdgeInsets.all(2.sp),
                            decoration: const BoxDecoration(
                              color: Colors.black54,
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              Icons.close,
                              size: 12.sp,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ],
                  )
                : Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.attach_file,
                        size: 20.sp,
                        color: const Color(0xFF64748B),
                      ),
                      SizedBox(height: 4.sp),
                      Text(
                        'Add',
                        style: TextStyle(
                          fontFamily: 'PlusJakartaSans',
                          fontSize: 12.sp,
                          fontWeight: FontWeight.w500,
                          color: const Color(0xFF1E293B),
                        ),
                      ),
                    ],
                  ),
          ),
        ),
        SizedBox(height: 20.sp),
        // Submit Request Button
        SizedBox(
          width: 180.sp,
          height: 44.sp,
          child: ElevatedButton(
            onPressed: _isSubmittingSupport ? null : _submitSupportRequest,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF4C6FFF),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10.r),
              ),
              elevation: 0,
            ),
            child: _isSubmittingSupport
                ? SizedBox(
                    height: 18.sp,
                    width: 18.sp,
                    child: const CircularProgressIndicator(
                      color: Colors.white,
                      strokeWidth: 2,
                    ),
                  )
                : Text(
                    'Submit Request',
                    style: TextStyle(
                      fontFamily: 'PlusJakartaSans',
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
          ),
        ),
      ],
    );
  }

  Widget _buildLegalTextContent({
    required String title,
    required String lastUpdated,
    required String content,
  }) {
    return Container(
      padding: EdgeInsets.all(20.sp),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: const Color(0xFFF1F5F9)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontFamily: 'PlusJakartaSans',
              fontSize: 16.sp,
              fontWeight: FontWeight.w700,
              color: const Color(0xFF1E293B),
            ),
          ),
          SizedBox(height: 4.sp),
          Text(
            lastUpdated,
            style: TextStyle(
              fontFamily: 'PlusJakartaSans',
              fontSize: 12.sp,
              color: const Color(0xFF94A3B8),
            ),
          ),
          SizedBox(height: 14.sp),
          Text(
            content,
            style: TextStyle(
              fontFamily: 'PlusJakartaSans',
              fontSize: 13.sp,
              color: const Color(0xFF475569),
              height: 1.6,
            ),
          ),
        ],
      ),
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
                      iconData: Icons.smart_display_rounded,
                      iconColor: AppColors.blackColor,
                      iconSize: 18.sp,
                      title: 'Video Feed',
                      subtitle: 'Watch video ads in full-screen feed',
                      onTap: () {
                        PersistentNavBarNavigator.pushNewScreen(
                          context,
                          screen: const VideoFeedScreen(),
                          withNavBar: false,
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
                          color: AppColors.stepperTextColor,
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
                      showBottomBorder: false,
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

class _TabletFaqItem extends StatefulWidget {
  final String question;
  final String answer;
  final bool initialExpanded;

  const _TabletFaqItem({
    required this.question,
    required this.answer,
    this.initialExpanded = false,
  });

  @override
  State<_TabletFaqItem> createState() => _TabletFaqItemState();
}

class _TabletFaqItemState extends State<_TabletFaqItem> {
  late bool _isExpanded;

  @override
  void initState() {
    super.initState();
    _isExpanded = widget.initialExpanded;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(bottom: 10.sp),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: const Color(0xFFF1F5F9)),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(12.r),
          onTap: () {
            setState(() {
              _isExpanded = !_isExpanded;
            });
          },
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: 16.sp,
              vertical: 14.sp,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(
                      child: Text(
                        widget.question,
                        style: TextStyle(
                          fontFamily: 'PlusJakartaSans',
                          fontSize: 14.sp,
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFF1E293B),
                          height: 1.3,
                        ),
                      ),
                    ),
                    SizedBox(width: 8.sp),
                    Icon(
                      _isExpanded
                          ? Icons.keyboard_arrow_down_rounded
                          : Icons.keyboard_arrow_right_rounded,
                      size: 20.sp,
                      color: const Color(0xFF1E293B),
                    ),
                  ],
                ),
                if (_isExpanded) ...[
                  SizedBox(height: 8.sp),
                  Text(
                    widget.answer,
                    style: TextStyle(
                      fontFamily: 'PlusJakartaSans',
                      fontSize: 13.sp,
                      fontWeight: FontWeight.w400,
                      color: const Color(0xFF64748B),
                      height: 1.45,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _TabletChatBotView extends StatefulWidget {
  final VoidCallback onBackToFaqs;
  final VoidCallback onSwitchToContactSupport;

  const _TabletChatBotView({
    required this.onBackToFaqs,
    required this.onSwitchToContactSupport,
  });

  @override
  State<_TabletChatBotView> createState() => _TabletChatBotViewState();
}

class _TabletChatBotViewState extends State<_TabletChatBotView> {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _sendMessage(BuildContext context) {
    final text = _messageController.text.trim();
    if (text.isEmpty) return;
    context.read<ChatBotBloc>().add(SendChatBotMessage(text));
    _messageController.clear();
    _scrollToBottom();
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
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Chatbot',
              style: TextStyle(
                fontFamily: 'PlusJakartaSans',
                fontSize: 16.sp,
                fontWeight: FontWeight.w700,
                color: const Color(0xFF1E293B),
              ),
            ),
            Row(
              children: [
                GestureDetector(
                  onTap: widget.onBackToFaqs,
                  child: Container(
                    padding:
                        EdgeInsets.symmetric(horizontal: 10.sp, vertical: 6.sp),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF1F5F9),
                      borderRadius: BorderRadius.circular(8.r),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.arrow_back_rounded,
                          size: 14.sp,
                          color: const Color(0xFF64748B),
                        ),
                        SizedBox(width: 4.sp),
                        Text(
                          'FAQs',
                          style: TextStyle(
                            fontFamily: 'PlusJakartaSans',
                            fontSize: 12.sp,
                            fontWeight: FontWeight.w600,
                            color: const Color(0xFF64748B),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                SizedBox(width: 8.sp),
                GestureDetector(
                  onTap: widget.onSwitchToContactSupport,
                  child: Container(
                    padding:
                        EdgeInsets.symmetric(horizontal: 10.sp, vertical: 6.sp),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF1F5F9),
                      borderRadius: BorderRadius.circular(8.r),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.mail_outline_rounded,
                          size: 14.sp,
                          color: const Color(0xFF64748B),
                        ),
                        SizedBox(width: 4.sp),
                        Text(
                          'Contact Form',
                          style: TextStyle(
                            fontFamily: 'PlusJakartaSans',
                            fontSize: 12.sp,
                            fontWeight: FontWeight.w600,
                            color: const Color(0xFF64748B),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
        SizedBox(height: 14.sp),
        // Independent scrollable chat messages area
        Expanded(
          child: BlocConsumer<ChatBotBloc, ChatBotState>(
            listener: (context, state) {
              _scrollToBottom();
            },
            builder: (context, state) {
              if (state.status == ChatBotStatus.loading) {
                return const Center(
                  child: CircularProgressIndicator(
                    color: Color(0xFF4C6FFF),
                  ),
                );
              }

              final messages = state.messages;

              if (messages.isEmpty && !state.isSending) {
                return ListView(
                  controller: _scrollController,
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: EdgeInsets.symmetric(vertical: 8.sp),
                  children: [
                    _buildBubble(
                      context: context,
                      text: 'Welcome, how may i help you?',
                      isUser: false,
                    ),
                    SizedBox(height: 12.sp),
                    _buildBubble(
                      context: context,
                      text:
                          "Hello, I'm facing a problem in iPhone 17 Pro, I was wondering how much time would it take to fix",
                      isUser: true,
                    ),
                    SizedBox(height: 12.sp),
                    _buildBubble(
                      context: context,
                      text: 'Can you share more info about it?',
                      isUser: false,
                    ),
                  ],
                );
              }

              // Reverse messages to display top-to-bottom chronologically
              final displayMessages = messages.reversed.toList();

              return ListView.builder(
                controller: _scrollController,
                physics: const AlwaysScrollableScrollPhysics(),
                padding: EdgeInsets.symmetric(vertical: 8.sp),
                itemCount: displayMessages.length,
                itemBuilder: (context, index) {
                  final msg = displayMessages[index];
                  final isUser = msg.role == 'user';
                  return Padding(
                    padding: EdgeInsets.only(bottom: 12.sp),
                    child: _buildBubble(
                      context: context,
                      text: msg.content,
                      isUser: isUser,
                    ),
                  );
                },
              );
            },
          ),
        ),
        SizedBox(height: 14.sp),
        // Pinned Bottom Message Input Bar (Never scrolls off)
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12.r),
            border: Border.all(color: const Color(0xFFE2E8F0)),
          ),
          padding: EdgeInsets.symmetric(horizontal: 14.sp, vertical: 4.sp),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _messageController,
                  onSubmitted: (_) => _sendMessage(context),
                  style: TextStyle(
                    fontFamily: 'PlusJakartaSans',
                    fontSize: 13.5.sp,
                    color: const Color(0xFF1E293B),
                  ),
                  decoration: InputDecoration(
                    hintText: 'Write your message',
                    hintStyle: TextStyle(
                      fontFamily: 'PlusJakartaSans',
                      fontSize: 13.5.sp,
                      color: const Color(0xFF94A3B8),
                    ),
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.symmetric(vertical: 12.sp),
                  ),
                ),
              ),
              SizedBox(width: 8.sp),
              BlocBuilder<ChatBotBloc, ChatBotState>(
                builder: (context, state) {
                  final isSending = state.isSending;
                  return GestureDetector(
                    onTap: isSending ? null : () => _sendMessage(context),
                    child: Container(
                      width: 36.sp,
                      height: 36.sp,
                      decoration: BoxDecoration(
                        color: const Color(0xFF4C6FFF),
                        borderRadius: BorderRadius.circular(8.r),
                      ),
                      alignment: Alignment.center,
                      child: isSending
                          ? const _TabletThreeDotsLoading()
                          : Icon(
                              Icons.send_rounded,
                              color: Colors.white,
                              size: 18.sp,
                            ),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildBubble({
    required BuildContext context,
    required String text,
    required bool isUser,
  }) {
    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.46,
        ),
        padding: EdgeInsets.symmetric(
          horizontal: 16.sp,
          vertical: 12.sp,
        ),
        decoration: BoxDecoration(
          color: isUser ? const Color(0xFFE2E8F0) : Colors.white,
          borderRadius: BorderRadius.circular(12.r),
          border: isUser ? null : Border.all(color: const Color(0xFFF1F5F9)),
        ),
        child: Text(
          text,
          style: TextStyle(
            fontFamily: 'PlusJakartaSans',
            fontSize: 13.5.sp,
            fontWeight: FontWeight.w500,
            color: const Color(0xFF1E293B),
            height: 1.4,
          ),
        ),
      ),
    );
  }
}

class _TabletThreeDotsLoading extends StatefulWidget {
  const _TabletThreeDotsLoading();

  @override
  State<_TabletThreeDotsLoading> createState() =>
      _TabletThreeDotsLoadingState();
}

class _TabletThreeDotsLoadingState extends State<_TabletThreeDotsLoading>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      mainAxisSize: MainAxisSize.min,
      children: List.generate(3, (i) {
        return AnimatedBuilder(
          animation: _controller,
          builder: (_, __) {
            final offset = (_controller.value + i / 3) % 1.0;
            final dy = offset < 0.5 ? -3 * offset : -3 * (1 - offset);
            return Container(
              margin: const EdgeInsets.symmetric(horizontal: 1.5),
              transform: Matrix4.translationValues(0, dy * 4, 0),
              width: 4.5,
              height: 4.5,
              decoration: const BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
              ),
            );
          },
        );
      }),
    );
  }
}
