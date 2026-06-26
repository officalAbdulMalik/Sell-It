import 'package:cell_it/configs/app_images/app_images.dart';
import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/configs/components/button_component.dart';
import 'package:cell_it/configs/components/custom_text_field.dart';
import 'package:cell_it/configs/components/phone_field.dart';
import 'package:cell_it/configs/styles/app_text_styles.dart';
import 'package:cell_it/features/profile/presentation/bloc/profile_event.dart';
import 'dart:io';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:cell_it/core/constants/api_url.dart';
import 'package:cell_it/core/services/image_upload_service.dart';
import 'package:cell_it/features/profile/presentation/bloc/profile_bloc.dart';
import 'package:cell_it/features/profile/presentation/bloc/profile_state.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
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
      initialAbout = data.bio ?? '';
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

  Future<void> _pickImage(ImageSource source) async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: source);
    if (pickedFile != null) {
      setState(() {
        _pickedImage = File(pickedFile.path);
      });
    }
  }

  void _showImageSourceDialog() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (BuildContext ctx) {
        return Container(
          decoration: BoxDecoration(
            color: AppColors.whiteColor,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(24.r),
              topRight: Radius.circular(24.r),
            ),
          ),
          padding: EdgeInsets.symmetric(vertical: 24.h, horizontal: 16.w),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Select Image Source',
                style: AppTextStyles.title2.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              SizedBox(height: 20.h),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  GestureDetector(
                    onTap: () {
                      Navigator.pop(ctx);
                      _pickImage(ImageSource.camera);
                    },
                    child: Column(
                      children: [
                        Container(
                          padding: EdgeInsets.all(16.w),
                          decoration: BoxDecoration(
                            color: AppColors.stepperTextColor.withValues(
                              alpha: 0.1,
                            ),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.camera_alt,
                            color: AppColors.stepperTextColor,
                            size: 32.sp,
                          ),
                        ),
                        SizedBox(height: 8.h),
                        Text('Camera', style: AppTextStyles.profileTitle),
                      ],
                    ),
                  ),
                  GestureDetector(
                    onTap: () {
                      Navigator.pop(ctx);
                      _pickImage(ImageSource.gallery);
                    },
                    child: Column(
                      children: [
                        Container(
                          padding: EdgeInsets.all(16.w),
                          decoration: BoxDecoration(
                            color: AppColors.stepperTextColor.withValues(
                              alpha: 0.1,
                            ),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.photo_library,
                            color: AppColors.stepperTextColor,
                            size: 32.sp,
                          ),
                        ),
                        SizedBox(height: 8.h),
                        Text('Gallery', style: AppTextStyles.profileTitle),
                      ],
                    ),
                  ),
                ],
              ),
              SizedBox(height: 20.h),
            ],
          ),
        );
      },
    );
  }

  Future<void> _handleSave() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isUploading = true);

    String imageUrl = _existingImageUrl ?? '';

    try {
      if (_pickedImage != null) {
        // Upload the image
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
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error: ${e.toString()}')));
    }
  }

  @override
  void dispose() {
    _fullNameController.dispose();
    _aboutController.dispose();
    _genderController.dispose();
    _dobController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  Widget _buildFieldLabel(String label) {
    return Padding(
      padding: EdgeInsets.only(bottom: 8.h, top: 16.h),
      child: Text(
        label,
        style: AppTextStyles.profileTitle.copyWith(
          fontSize: 14.sp,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _buildLinkedAccountCard({
    required String iconPath,
    required String title,
    required String subtitle,
    required String buttonText,
    required VoidCallback onButtonTap,
  }) {
    return Container(
      margin: EdgeInsets.only(bottom: 16.h),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Image.asset(iconPath, width: 32.w, height: 32.w),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AppTextStyles.profileTitle.copyWith(
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(height: 2.h),
                Text(
                  subtitle,
                  style: AppTextStyles.profileSubtitle.copyWith(
                    fontSize: 12.sp,
                    color: AppColors.subtitleTextColor,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(width: 12.w),
          InkWell(
            onTap: onButtonTap,
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
              decoration: BoxDecoration(
                border: Border.all(color: AppColors.borderOutlineColor),
                borderRadius: BorderRadius.circular(20.r),
              ),
              child: Text(
                buttonText,
                style: AppTextStyles.profileTitle.copyWith(
                  fontSize: 12.sp,
                  fontWeight: FontWeight.w500,
                  color: AppColors.titleTextColor,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showGenderBottomSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            final List<String> genders = [
              'Male',
              'Female',
              'Prefer not to say',
            ];
            return Container(
              decoration: BoxDecoration(
                color: AppColors.whiteColor,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(24.r),
                  topRight: Radius.circular(24.r),
                ),
              ),
              padding: EdgeInsets.fromLTRB(24.w, 12.h, 24.w, 32.h),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Drag Handle
                  Center(
                    child: Container(
                      width: 40.w,
                      height: 4.h,
                      decoration: BoxDecoration(
                        color: const Color(0xFFE2E8F0),
                        borderRadius: BorderRadius.circular(4.r),
                      ),
                    ),
                  ),
                  SizedBox(height: 24.h),
                  // Header
                  Row(
                    children: [
                      GestureDetector(
                        onTap: () => Navigator.pop(context),
                        child: Icon(
                          Icons.arrow_back,
                          color: AppColors.titleTextColor,
                          size: 24.sp,
                        ),
                      ),
                      SizedBox(width: 16.w),
                      Text(
                        'Select Gender',
                        style: AppTextStyles.title.copyWith(
                          fontSize: 20.sp,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 24.h),
                  // List of Genders
                  ...genders.map((gender) {
                    final isSelected = _genderController.text == gender;
                    return GestureDetector(
                      onTap: () {
                        setModalState(() {
                          _genderController.text = gender;
                        });
                        setState(() {});
                        Future.delayed(const Duration(milliseconds: 200), () {
                          if (context.mounted) Navigator.pop(context);
                        });
                      },
                      child: Container(
                        margin: EdgeInsets.only(bottom: 12.h),
                        padding: EdgeInsets.symmetric(
                          horizontal: 16.w,
                          vertical: 16.h,
                        ),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? AppColors.stepperTextColor.withValues(
                                  alpha: 0.05,
                                )
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(12.r),
                        ),
                        child: Row(
                          children: [
                            // Custom Radio Button
                            Container(
                              width: 24.w,
                              height: 24.w,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: isSelected
                                      ? AppColors.stepperTextColor
                                      : const Color(0xFFCBD5E1), // Gray border
                                  width: isSelected ? 7.w : 2.w,
                                ),
                              ),
                            ),
                            SizedBox(width: 16.w),
                            Text(
                              gender,
                              style: AppTextStyles.profileTitle.copyWith(
                                fontSize: 16.sp,
                                fontWeight: FontWeight.w500,
                                color: AppColors.titleTextColor,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }),
                ],
              ),
            );
          },
        );
      },
    );
  }

  void _showDatePickerBottomSheet() {
    DateTime tempPickedDate = DateTime(2000, 4, 20);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          height: 300.h,
          color: const Color(0xFF2B2B2B),
          child: Column(
            children: [
              // Header
              Container(
                height: 50.h,
                color: const Color(0xFF333333),
                padding: EdgeInsets.symmetric(horizontal: 16.w),
                alignment: Alignment.centerRight,
                child: GestureDetector(
                  onTap: () {
                    setState(() {
                      _dobController.text =
                          '${tempPickedDate.year}-${tempPickedDate.month.toString().padLeft(2, '0')}-${tempPickedDate.day.toString().padLeft(2, '0')}';
                    });
                    Navigator.pop(context);
                  },
                  child: Text(
                    'Done',
                    style: TextStyle(
                      color: const Color(0xFF4C6FFF),
                      fontSize: 16.sp,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
              // Date Picker
              Expanded(
                child: CupertinoTheme(
                  data: const CupertinoThemeData(
                    textTheme: CupertinoTextThemeData(
                      dateTimePickerTextStyle: TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                      ),
                    ),
                  ),
                  child: CupertinoDatePicker(
                    mode: CupertinoDatePickerMode.date,
                    initialDateTime: tempPickedDate,
                    minimumDate: DateTime(1900),
                    maximumDate: DateTime.now(),
                    onDateTimeChanged: (DateTime newDateTime) {
                      tempPickedDate = newDateTime;
                    },
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgColor,
      appBar: AppBar(
        backgroundColor: AppColors.bgColor,
        elevation: 0,
        leading: IconButton(
          icon: Image.asset(AppImages.arrowleft, height: 24.h, width: 24.w),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Edit Profile',
          style: AppTextStyles.labelText1.copyWith(
            color: AppColors.blackTextColor,
            fontWeight: FontWeight.w500,
          ),
        ),
        centerTitle: false,
      ),
      body: BlocListener<ProfileBloc, ProfileState>(
        listener: (context, state) {
          if (state is ProfileUpdateSuccess) {
            setState(() => _isUploading = false);
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Profile updated successfully')),
            );
            Navigator.pop(context);
          } else if (state is ProfileError) {
            setState(() => _isUploading = false);
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(SnackBar(content: Text(state.message)));
          } else if (state is ProfileUpdating) {
            setState(() => _isUploading = true);
          }
        },
        child: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  padding: EdgeInsets.symmetric(
                    horizontal: 16.w,
                    vertical: 16.h,
                  ),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Avatar Section
                        Align(
                          alignment: Alignment.centerLeft,
                          child: Stack(
                            clipBehavior: Clip.none,
                            children: [
                              GestureDetector(
                                onTap: _showImageSourceDialog,
                                child: CircleAvatar(
                                  radius: 40.r,
                                  backgroundColor: AppColors.ScrollColor,
                                  backgroundImage: _pickedImage != null
                                      ? FileImage(_pickedImage!)
                                            as ImageProvider
                                      : (_existingImageUrl != null &&
                                                _existingImageUrl!.isNotEmpty
                                            ? CachedNetworkImageProvider(
                                                ApiUrl.resolveUrl(
                                                  _existingImageUrl!,
                                                ),
                                              )
                                            : const AssetImage(AppImages.Avatar)
                                                  as ImageProvider),
                                ),
                              ),
                              Positioned(
                                bottom: -4,
                                right: -4,
                                child: GestureDetector(
                                  onTap: _showImageSourceDialog,
                                  child: Container(
                                    padding: EdgeInsets.all(6.w),
                                    decoration: const BoxDecoration(
                                      color: Color(0xFF4C6FFF),
                                      shape: BoxShape.circle,
                                    ),
                                    child: Image.asset(
                                      AppImages.uploadprofile,
                                      height: 16.h,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),

                        SizedBox(height: 8.h),

                        // Full Name
                        _buildFieldLabel('Full Name'),
                        CustomTextField(
                          controller: _fullNameController,
                          hintText: 'Enter full name',
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'Full name is required';
                            }
                            return null;
                          },
                        ),

                        // About
                        _buildFieldLabel('About'),
                        CustomTextField(
                          controller: _aboutController,
                          hintText: 'Tell something about yourself',
                          maxLines: 4,
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'About section cannot be empty';
                            }
                            return null;
                          },
                        ),

                        // Gender
                        _buildFieldLabel('Gender'),
                        CustomTextField(
                          controller: _genderController,
                          hintText: 'Select gender',
                          readOnly: true,
                          suffixIcon: const Icon(
                            Icons.keyboard_arrow_down,
                            color: Color(0xFF4C6FFF),
                          ),
                          onTap: () {
                            _showGenderBottomSheet();
                          },
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'Please select a gender';
                            }
                            return null;
                          },
                        ),

                        // Date of birth
                        _buildFieldLabel('Date of birth'),
                        CustomTextField(
                          controller: _dobController,
                          hintText: 'DD/MM/YYYY',
                          readOnly: true,
                          onTap: () {
                            _showDatePickerBottomSheet();
                          },
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'Date of birth is required';
                            }
                            return null;
                          },
                        ),

                        // Phone No.
                        _buildFieldLabel('Phone No.'),
                        PhoneField(
                          phoneController: _phoneController,
                          initialCountryCode: 'PK',
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'Phone number is required';
                            }
                            return null;
                          },
                        ),

                        // Email
                        _buildFieldLabel('Email'),
                        CustomTextField(
                          controller: _emailController,
                          hintText: 'Enter email address',
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'Email is required';
                            }
                            final emailRegex = RegExp(
                              r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$',
                            );
                            if (!emailRegex.hasMatch(value)) {
                              return 'Please enter a valid email';
                            }
                            return null;
                          },
                        ),

                        // Linked Accounts
                        _buildFieldLabel('Linked Accounts'),
                        Container(
                          padding: EdgeInsets.all(16.w),
                          decoration: BoxDecoration(
                            color: AppColors.whiteColor,
                            borderRadius: BorderRadius.circular(12.r),
                            border: Border.all(
                              color: AppColors.borderOutlineColor,
                            ),
                          ),
                          child: Column(
                            children: [
                              _buildLinkedAccountCard(
                                iconPath: AppImages.googleIcon,
                                title: 'Google',
                                subtitle: 'huzaifashah5001@gmail.com',
                                buttonText: 'Disconnect',
                                onButtonTap: () {},
                              ),
                              _buildLinkedAccountCard(
                                iconPath: AppImages.appleIcon,
                                title: 'Apple',
                                subtitle:
                                    'Connect your account to your apple account for simplicity and ease',
                                buttonText: 'Connect',
                                onButtonTap: () {},
                              ),
                            ],
                          ),
                        ),
                        SizedBox(height: 24.h),
                      ],
                    ),
                  ),
                ),
              ),
              // Save Button
              Padding(
                padding: EdgeInsets.all(16.w),
                child: ButtonComponent(
                  text: 'Save',
                  showIconLeft: false,
                  showIcon: false,
                  isLoading: _isUploading,
                  onPressed: _handleSave,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
