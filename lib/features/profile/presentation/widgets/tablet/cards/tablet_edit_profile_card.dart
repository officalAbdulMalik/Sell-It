import 'dart:io';

import 'package:cell_it/configs/app_images/app_images.dart';
import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/configs/components/button_component.dart';
import 'package:cell_it/configs/components/custom_text_field.dart';
import 'package:cell_it/configs/components/phone_field.dart';
import 'package:cell_it/core/widgets/user_avatar.dart';
import 'package:cell_it/core/di/injection_container.dart' as di;
import 'package:cell_it/core/services/image_upload_service.dart';
import 'package:cell_it/core/widgets/bottom_sheets/date_picker_bottom_sheet.dart';
import 'package:cell_it/core/widgets/bottom_sheets/image_source_bottom_sheet.dart';
import 'package:cell_it/features/profile/data/models/profile_model.dart';
import 'package:cell_it/features/profile/presentation/bloc/profile_bloc.dart';
import 'package:cell_it/features/profile/presentation/bloc/profile_event.dart';
import 'package:cell_it/features/profile/presentation/bloc/profile_state.dart';
import 'package:cell_it/features/profile/presentation/bloc/public_profile_bloc/public_profile_bloc.dart';
import 'package:cell_it/features/profile/presentation/bloc/public_profile_bloc/public_profile_event.dart';
import 'package:cell_it/features/profile/presentation/screens/public_profile_screen.dart';
import 'package:cell_it/features/profile/presentation/widgets/linked_account_card.dart';
import 'package:cell_it/features/profile/presentation/widgets/tablet/tablet_right_header.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:image_picker/image_picker.dart';

class TabletEditProfileCard extends StatefulWidget {
  final ValueChanged<File?>? onImageChanged;

  const TabletEditProfileCard({
    super.key,
    this.onImageChanged,
  });

  @override
  State<TabletEditProfileCard> createState() => _TabletEditProfileCardState();
}

class _TabletEditProfileCardState extends State<TabletEditProfileCard> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _fullNameController;
  late final TextEditingController _aboutController;
  late final TextEditingController _genderController;
  late final TextEditingController _dobController;
  late final TextEditingController _phoneController;
  late final TextEditingController _emailController;

  File? _pickedImage;
  String? _existingImageUrl;
  bool _isUploading = false;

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

  @override
  void dispose() {
    _fullNameController.dispose();
    _aboutController.dispose();
    _genderController.dispose();
    _closeGenderDropdown();
    _dobController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _pickImage(ImageSource source) async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: source);
    if (pickedFile != null && mounted) {
      setState(() {
        _pickedImage = File(pickedFile.path);
      });
      widget.onImageChanged?.call(_pickedImage);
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
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const TabletRightHeader(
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
                    UserAvatar(
                      radius: 46.r,
                      imageFile: _pickedImage,
                      imageUrl: imageUrl,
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
            const TabletFieldLabel('Full Name'),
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
            const TabletFieldLabel('Gender'),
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
            const TabletFieldLabel('Date of birth'),
            CustomTextField(
              controller: _dobController,
              hintText: 'DD/MM/YYYY',
              readOnly: true,
              onTap: _showDatePickerBottomSheet,
            ),
            SizedBox(height: 16.sp),
            const TabletFieldLabel('Phone No.'),
            PhoneField(
              phoneController: _phoneController,
            ),
            SizedBox(height: 16.sp),
            const TabletFieldLabel('Email'),
            CustomTextField(
              controller: _emailController,
              hintText: 'Enter email address',
              readOnly: true,
            ),
            SizedBox(height: 16.sp),
            const TabletFieldLabel('About'),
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
      ),
    );
  }
}
