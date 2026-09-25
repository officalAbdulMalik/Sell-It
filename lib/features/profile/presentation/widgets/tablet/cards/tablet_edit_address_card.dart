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

class TabletEditAddressCard extends StatefulWidget {
  final AddressModel address;
  final VoidCallback onBack;
  final VoidCallback onAddressUpdated;

  const TabletEditAddressCard({
    super.key,
    required this.address,
    required this.onBack,
    required this.onAddressUpdated,
  });

  @override
  State<TabletEditAddressCard> createState() => _TabletEditAddressCardState();
}

class _TabletEditAddressCardState extends State<TabletEditAddressCard> {
  late final TextEditingController _addressNameController;
  late final TextEditingController _addressPhoneController;
  late final TextEditingController _addressStreetController;
  late final TextEditingController _addressCityController;
  late bool _addressIsDefault;

  @override
  void initState() {
    super.initState();
    _addressNameController = TextEditingController(text: widget.address.name);
    _addressPhoneController = TextEditingController(text: widget.address.phone);
    _addressStreetController =
        TextEditingController(text: widget.address.streetAddress);
    _addressCityController =
        TextEditingController(text: widget.address.cityArea);
    _addressIsDefault = widget.address.isDefault;
  }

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

    final updatedModel = AddressModel(
      id: widget.address.id,
      name: _addressNameController.text.trim(),
      phone: _addressPhoneController.text.trim(),
      streetAddress: _addressStreetController.text.trim(),
      cityArea: _addressCityController.text.trim(),
      isDefault: _addressIsDefault,
    );

    context.read<AddressBloc>().add(UpdateAddress(updatedModel));
    widget.onAddressUpdated();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TabletRightHeader(
          title: 'Edit Address',
          subtitle: 'Update your address details',
          onBack: widget.onBack,
        ),
        SizedBox(height: 24.sp),
        const TabletFieldLabel('Name'),
        CustomTextField(
          controller: _addressNameController,
          hintText: 'Enter your name (e.g. Home, Office)',
        ),
        SizedBox(height: 16.sp),
        const TabletFieldLabel('Phone No.'),
        PhoneField(
          phoneController: _addressPhoneController,
          initialCountryCode: 'PK',
        ),
        SizedBox(height: 16.sp),
        const TabletFieldLabel('Address'),
        CustomTextField(
          controller: _addressStreetController,
          hintText: 'Enter street / building address',
        ),
        SizedBox(height: 16.sp),
        const TabletFieldLabel('City / Area'),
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
}
