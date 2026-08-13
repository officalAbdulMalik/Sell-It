import 'package:cell_it/configs/app_images/app_images.dart';
import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/configs/components/button_component.dart';
import 'package:cell_it/configs/components/custom_text_field.dart';
import 'package:cell_it/configs/components/phone_field.dart';
import 'package:cell_it/configs/styles/app_text_styles.dart';
import 'package:cell_it/features/profile/presentation/bloc/profile_event.dart';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:cell_it/core/constants/api_url.dart';
import 'package:cell_it/core/services/image_upload_service.dart';
import 'package:cell_it/core/widgets/bottom_sheets/date_picker_bottom_sheet.dart';
import 'package:cell_it/core/widgets/bottom_sheets/gender_bottom_sheet.dart';
import 'package:cell_it/core/widgets/bottom_sheets/image_source_bottom_sheet.dart';
import 'package:cell_it/features/profile/presentation/bloc/profile_bloc.dart';
import 'package:cell_it/features/profile/presentation/bloc/profile_state.dart';
import 'package:cell_it/features/profile/presentation/widgets/field_label_widget.dart';
import 'package:cell_it/features/profile/presentation/widgets/linked_account_card.dart';
import 'package:cell_it/l10n/app_localizations.dart';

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
  String? _authProvider;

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
      _authProvider = data.authProvider;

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
    ImageSourceBottomSheet.show(
      context: context,
      onImageSourceSelected: (source) {
        _pickImage(source);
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
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            '${AppLocalizations.of(context)!.errorPrefix}${e.toString()}',
          ),
        ),
      );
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

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      backgroundColor: AppColors.bgColor,
      appBar: AppBar(
        titleSpacing: 0,
        backgroundColor: AppColors.whiteColor,
        elevation: 0,
        leading: IconButton(
          icon: Image.asset(AppImages.arrowleft, height: 24.h, width: 24.w),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          l10n.editProfile,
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
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(SnackBar(content: Text(l10n.profileUpdated)));
            Navigator.pop(context, true);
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
                        FieldLabelWidget(label: l10n.fullNameLabel),
                        CustomTextField(
                          controller: _fullNameController,
                          hintText: l10n.enterFullNameHint,
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return l10n.fullNameRequired;
                            }
                            return null;
                          },
                        ),

                        // About
                        FieldLabelWidget(label: l10n.aboutLabel),
                        CustomTextField(
                          controller: _aboutController,
                          hintText: l10n.tellAboutYourselfHint,
                          maxLines: 4,
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return l10n.aboutEmpty;
                            }
                            return null;
                          },
                        ),

                        // Gender
                        FieldLabelWidget(label: l10n.genderLabel),
                        CustomTextField(
                          controller: _genderController,
                          hintText: l10n.selectGenderHint,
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
                              return l10n.genderRequired;
                            }
                            return null;
                          },
                        ),

                        // Date of birth
                        FieldLabelWidget(label: l10n.dobLabel),
                        CustomTextField(
                          controller: _dobController,
                          hintText: l10n.dobHint,
                          readOnly: true,
                          onTap: () {
                            _showDatePickerBottomSheet();
                          },
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return l10n.dobRequired;
                            }
                            return null;
                          },
                        ),

                        // Phone No.
                        FieldLabelWidget(label: l10n.phoneLabel),
                        PhoneField(
                          phoneController: _phoneController,
                          initialCountryCode: 'PK',
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return l10n.phoneRequired;
                            }
                            return null;
                          },
                        ),

                        // Email
                        FieldLabelWidget(label: l10n.emailLabel),
                        CustomTextField(
                          controller: _emailController,
                          hintText: l10n.enterEmailAddressHint,
                          readOnly: true,
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return l10n.emailRequired;
                            }
                            final emailRegex = RegExp(
                              r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$',
                            );
                            if (!emailRegex.hasMatch(value)) {
                              return l10n.emailInvalid;
                            }
                            return null;
                          },
                        ),

                        // Linked Accounts — only show when signed in via social provider
                        if (_authProvider == 'google' ||
                            _authProvider == 'apple') ...[
                          FieldLabelWidget(label: l10n.linkedAccountsLabel),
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
                                if (_authProvider == 'google')
                                  LinkedAccountCard(
                                    iconPath: AppImages.googleIcon,
                                    title: 'Google',
                                    subtitle: _emailController.text.isNotEmpty
                                        ? _emailController.text
                                        : l10n.notConnected,
                                    buttonText: l10n.disconnect,
                                    onButtonTap: () {},
                                  ),
                                if (_authProvider == 'apple' &&
                                    (Platform.isIOS || !Platform.isAndroid))
                                  LinkedAccountCard(
                                    iconPath: AppImages.appleIcon,
                                    title: 'Apple',
                                    subtitle: l10n.appleConnectSubtitle,
                                    buttonText: l10n.disconnect,
                                    onButtonTap: () {},
                                  ),
                              ],
                            ),
                          ),
                        ],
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
                  text: l10n.saveButton,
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
