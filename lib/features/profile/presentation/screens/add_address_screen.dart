import 'package:cell_it/configs/app_images/app_images.dart';
import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/configs/components/button_component.dart';
import 'package:cell_it/configs/components/custom_text_field.dart';
import 'package:cell_it/configs/components/phone_field.dart';
import 'package:cell_it/configs/styles/app_text_styles.dart';
import 'package:cell_it/core/widgets/bottom_sheets/city_search_bottom_sheet.dart';
import 'package:cell_it/features/profile/data/models/address_model.dart';
import 'package:cell_it/features/profile/presentation/bloc/address/address_bloc.dart';
import 'package:cell_it/features/profile/presentation/bloc/address/address_event.dart';
import 'package:cell_it/features/profile/presentation/bloc/address/address_state.dart';
import 'package:cell_it/features/profile/presentation/bloc/profile_bloc.dart';
import 'package:cell_it/features/profile/presentation/bloc/profile_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:cell_it/core/localization/app_locale.dart';

class AddAddressScreen extends StatefulWidget {
  const AddAddressScreen({super.key});

  @override
  State<AddAddressScreen> createState() => _AddAddressScreenState();
}

class _AddAddressScreenState extends State<AddAddressScreen> {
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _addressController = TextEditingController();
  final _cityController = TextEditingController();
  bool _isDefault = false;

  @override
  void initState() {
    super.initState();
    // Pre-populate name if it exists in ProfileBloc
    final profileState = context.read<ProfileBloc>().state;
    if (profileState is ProfileLoaded &&
        profileState.profileData.name != null &&
        profileState.profileData.name!.isNotEmpty) {
      _nameController.text = profileState.profileData.name!;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgColor,
      appBar: AppBar(
        titleSpacing: 0,
        backgroundColor: AppColors.whiteColor,
        elevation: 0,
        leading: IconButton(
          icon: Image.asset(
            AppImages.arrowleft,
            matchTextDirection: true,
            width: 24.sp,
            height: 24.sp,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          context.l10n.addNewAddress,
          style: AppTextStyles.labelText1.copyWith(
            color: AppColors.blackTextColor,
            fontWeight: FontWeight.w500,
          ),
        ),
        centerTitle: false,
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.all(20.sp),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(context.l10n.nameLabel, style: AppTextStyles.labelText),
                  SizedBox(height: 8.sp),
                  CustomTextField(
                    controller: _nameController,
                    hintText: context.l10n.enterNameHint,
                  ),
                  SizedBox(height: 16.sp),

                  Text(
                    context.l10n.phoneNoLabel,
                    style: AppTextStyles.labelText,
                  ),
                  SizedBox(height: 8.sp),
                  PhoneField(
                    phoneController: _phoneController,
                    initialCountryCode: 'PK',
                  ),
                  SizedBox(height: 16.sp),

                  Text(
                    context.l10n.addressLabel,
                    style: AppTextStyles.labelText,
                  ),
                  SizedBox(height: 8.sp),
                  CustomTextField(
                    controller: _addressController,
                    hintText: context.l10n.enterAddressHint,
                  ),
                  SizedBox(height: 16.sp),

                  Text(
                    context.l10n.cityAreaLabel,
                    style: AppTextStyles.labelText,
                  ),
                  SizedBox(height: 8.sp),
                  CustomTextField(
                    controller: _cityController,
                    hintText: context.l10n.selectCityAreaHint,
                    readOnly: true,
                    onTap: () {
                      CitySearchBottomSheet.show(
                        context,
                        onCitySelected: (city) {
                          setState(() {
                            _cityController.text = city;
                          });
                        },
                      );
                    },
                    suffixIcon: Icon(
                      Icons.keyboard_arrow_down,
                      color: AppColors.stepperTextColor,
                    ),
                  ),
                  SizedBox(height: 16.sp),
                  Row(
                    children: [
                      SizedBox(
                        width: 24.sp,
                        height: 24.sp,
                        child: Checkbox(
                          value: _isDefault,
                          onChanged: (val) {
                            setState(() {
                              _isDefault = val ?? false;
                            });
                          },
                          activeColor: AppColors.stepperTextColor,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(4.r),
                          ),
                        ),
                      ),
                      SizedBox(width: 8.sp),
                      Text(
                        context.l10n.setAsDefaultAddress,
                        style: AppTextStyles.buttonText1.copyWith(
                          color: AppColors.blackTextColor,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: EdgeInsets.all(20.sp),
              child: BlocConsumer<AddressBloc, AddressState>(
                listener: (context, state) {
                  if (state.status == AddressStatus.error) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          state.errorMessage ??
                              context.l10n.failedToSaveAddress,
                        ),
                      ),
                    );
                  } else if (state.isActionSuccess) {
                    Navigator.pop(context);
                  }
                },
                builder: (context, state) {
                  return ButtonComponent(
                    text: context.l10n.saveButton,
                    showIconLeft: false,
                    showIcon: false,
                    borderRadius: 12.r,
                    height: 52.sp,
                    isLoading: state.status == AddressStatus.actionLoading,
                    onPressed: () {
                      if (_nameController.text.trim().isEmpty ||
                          _phoneController.text.trim().isEmpty ||
                          _addressController.text.trim().isEmpty ||
                          _cityController.text.trim().isEmpty) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(context.l10n.fillAllFieldsError),
                          ),
                        );
                        return;
                      }

                      final newAddress = AddressModel(
                        id: '',
                        name: _nameController.text.trim(),
                        phone: _phoneController.text.trim(),
                        streetAddress: _addressController.text.trim(),
                        cityArea: _cityController.text.trim(),
                        isDefault: _isDefault,
                      );

                      context.read<AddressBloc>().add(
                        CreateAddress(newAddress),
                      );
                    },
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}
