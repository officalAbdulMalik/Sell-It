import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/configs/components/custom_text_field.dart';
import 'package:cell_it/configs/components/phone_field.dart';
import 'package:cell_it/core/widgets/bottom_sheets/city_search_bottom_sheet.dart';
import 'package:cell_it/features/profile/data/models/address_model.dart';
import 'package:cell_it/features/profile/presentation/bloc/address/address_bloc.dart';
import 'package:cell_it/features/profile/presentation/bloc/address/address_event.dart';
import 'package:cell_it/features/profile/presentation/widgets/tablet/tablet_right_header.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:cell_it/core/localization/app_locale.dart';

class TabletAddAddressCard extends StatefulWidget {
  final VoidCallback onBack;
  final VoidCallback onAddressSaved;

  const TabletAddAddressCard({
    super.key,
    required this.onBack,
    required this.onAddressSaved,
  });

  @override
  State<TabletAddAddressCard> createState() => _TabletAddAddressCardState();
}

class _TabletAddAddressCardState extends State<TabletAddAddressCard> {
  final TextEditingController _addressNameController = TextEditingController();
  final TextEditingController _addressPhoneController = TextEditingController();
  final TextEditingController _addressStreetController =
      TextEditingController();
  final TextEditingController _addressCityController = TextEditingController();
  bool _addressIsDefault = false;

  @override
  void dispose() {
    _addressNameController.dispose();
    _addressPhoneController.dispose();
    _addressStreetController.dispose();
    _addressCityController.dispose();
    super.dispose();
  }

  void _saveAddress() {
    if (_addressNameController.text.trim().isEmpty ||
        _addressPhoneController.text.trim().isEmpty ||
        _addressStreetController.text.trim().isEmpty ||
        _addressCityController.text.trim().isEmpty) {
      return;
    }

    final newModel = AddressModel(
      id: '',
      name: _addressNameController.text.trim(),
      phone: _addressPhoneController.text.trim(),
      streetAddress: _addressStreetController.text.trim(),
      cityArea: _addressCityController.text.trim(),
      isDefault: _addressIsDefault,
    );

    context.read<AddressBloc>().add(CreateAddress(newModel));
    widget.onAddressSaved();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TabletRightHeader(
          title: context.l10n.addNewAddress,
          subtitle: context.l10n.enterAddressDetails,
          onBack: widget.onBack,
        ),
        SizedBox(height: 24.sp),
        TabletFieldLabel(context.l10n.nameLabel),
        CustomTextField(
          controller: _addressNameController,
          hintText: context.l10n.enterNameHomeOffice,
        ),
        SizedBox(height: 16.sp),
        TabletFieldLabel(context.l10n.phoneNoLabel),
        PhoneField(
          phoneController: _addressPhoneController,
          initialCountryCode: 'PK',
        ),
        SizedBox(height: 16.sp),
        TabletFieldLabel(context.l10n.addressLabel),
        CustomTextField(
          controller: _addressStreetController,
          hintText: context.l10n.enterStreetAddress,
        ),
        SizedBox(height: 16.sp),
        TabletFieldLabel(context.l10n.cityAreaSpaced),
        CustomTextField(
          controller: _addressCityController,
          hintText: context.l10n.selectCityAreaSpaced,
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
              context.l10n.setAsDefaultAddress,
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
                context.l10n.saveAddress,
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
}
