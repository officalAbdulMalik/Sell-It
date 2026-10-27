import 'package:cell_it/configs/components/custom_text_field.dart';
import 'package:cell_it/configs/components/phone_field.dart';
import 'package:cell_it/features/profile/data/models/address_model.dart';
import 'package:cell_it/features/profile/presentation/bloc/address/address_bloc.dart';
import 'package:cell_it/features/profile/presentation/bloc/address/address_event.dart';
import 'package:cell_it/features/profile/presentation/bloc/profile_bloc.dart';
import 'package:cell_it/features/profile/presentation/bloc/profile_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:cell_it/core/localization/app_locale.dart';

// -----------------------------------------------------------------------------
// 1. Delete Confirmation Dialog (Matching Screenshot Dialogs)
// -----------------------------------------------------------------------------
class DeleteConfirmationCustomDialog extends StatelessWidget {
  final String title;
  final String subtitle;
  final VoidCallback onYes;

  const DeleteConfirmationCustomDialog({
    super.key,
    required this.title,
    required this.subtitle,
    required this.onYes,
  });

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24.r)),
      insetPadding: EdgeInsets.symmetric(horizontal: 24.sp),
      child: Container(
        width: 320.sp,
        padding: EdgeInsets.symmetric(horizontal: 24.sp, vertical: 28.sp),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Big red circle with exclamation mark
            Container(
              width: 80.sp,
              height: 80.sp,
              decoration: const BoxDecoration(
                color: Color(0xFFEF4444),
                shape: BoxShape.circle,
              ),
              alignment: Alignment.center,
              child: Text(
                '!',
                style: TextStyle(
                  fontSize: 44.sp,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                  height: 1.0,
                ),
              ),
            ),
            SizedBox(height: 20.sp),
            Text(
              title,
              style: TextStyle(
                fontFamily: 'PlusJakartaSans',
                fontSize: 20.sp,
                fontWeight: FontWeight.w700,
                color: const Color(0xFF1E293B),
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 8.sp),
            Text(
              subtitle,
              style: TextStyle(
                fontFamily: 'PlusJakartaSans',
                fontSize: 14.sp,
                fontWeight: FontWeight.w400,
                color: const Color(0xFF64748B),
                height: 1.4,
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 24.sp),
            // Yes Button
            SizedBox(
              width: double.infinity,
              height: 48.sp,
              child: ElevatedButton(
                onPressed: onYes,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFEF4444),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                  elevation: 0,
                ),
                child: Text(
                  context.l10n.yes,
                  style: TextStyle(
                    fontFamily: 'PlusJakartaSans',
                    fontSize: 15.sp,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
            SizedBox(height: 12.sp),
            // No Button
            SizedBox(
              width: double.infinity,
              height: 48.sp,
              child: ElevatedButton(
                onPressed: () => Navigator.pop(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFFEE2E2),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                  elevation: 0,
                ),
                child: Text(
                  context.l10n.noBtn,
                  style: TextStyle(
                    fontFamily: 'PlusJakartaSans',
                    fontSize: 15.sp,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFFEF4444),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class DeleteAddressConfirmationDialog extends StatelessWidget {
  final VoidCallback onYes;

  const DeleteAddressConfirmationDialog({super.key, required this.onYes});

  @override
  Widget build(BuildContext context) {
    return DeleteConfirmationCustomDialog(
      title: context.l10n.deleteAddressTitle,
      subtitle: context.l10n.deleteAddressBlockConfirm,
      onYes: onYes,
    );
  }
}

// -----------------------------------------------------------------------------
// 2. Add / Edit Address Form Modal Dialog (Matching Screenshot 1 & 2)
// -----------------------------------------------------------------------------
class AddressFormModalDialog extends StatefulWidget {
  final AddressModel? address;

  const AddressFormModalDialog({super.key, this.address});

  @override
  State<AddressFormModalDialog> createState() => _AddressFormModalDialogState();
}

class _AddressFormModalDialogState extends State<AddressFormModalDialog> {
  late final TextEditingController _nameController;
  late final TextEditingController _phoneController;
  late final TextEditingController _streetController;
  late final TextEditingController _cityController;
  late bool _isDefault;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.address?.name ?? '');
    _phoneController = TextEditingController(text: widget.address?.phone ?? '');
    _streetController = TextEditingController(
      text: widget.address?.streetAddress ?? '',
    );
    _cityController = TextEditingController(
      text: widget.address?.cityArea ?? '',
    );
    _isDefault = widget.address?.isDefault ?? false;

    if (widget.address == null) {
      final profileState = context.read<ProfileBloc>().state;
      if (profileState is ProfileLoaded &&
          profileState.profileData.name != null &&
          profileState.profileData.name!.isNotEmpty) {
        _nameController.text = profileState.profileData.name!;
      }
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _streetController.dispose();
    _cityController.dispose();
    super.dispose();
  }

  void _openCitySelector() {
    showDialog(
      context: context,
      builder: (dialogCtx) => CityAreaCustomDialog(
        onCitySelected: (selectedCity) {
          setState(() {
            _cityController.text = selectedCity;
          });
        },
      ),
    );
  }

  void _onSave() {
    if (_nameController.text.trim().isEmpty ||
        _phoneController.text.trim().isEmpty ||
        _streetController.text.trim().isEmpty ||
        _cityController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(context.l10n.fillAllFieldsError),
          backgroundColor: Color(0xFFEF4444),
        ),
      );
      return;
    }

    final newModel = AddressModel(
      id: widget.address?.id ?? '',
      name: _nameController.text.trim(),
      phone: _phoneController.text.trim(),
      streetAddress: _streetController.text.trim(),
      cityArea: _cityController.text.trim(),
      isDefault: _isDefault,
    );

    if (widget.address != null) {
      context.read<AddressBloc>().add(UpdateAddress(newModel));
    } else {
      context.read<AddressBloc>().add(CreateAddress(newModel));
    }
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.address != null;

    return Dialog(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20.r)),
      insetPadding: EdgeInsets.symmetric(horizontal: 24.sp, vertical: 24.sp),
      child: Container(
        width: 440.sp,
        padding: EdgeInsets.all(24.sp),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header with Title & Close (X)
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    isEditing
                        ? context.l10n.editAddressTitle
                        : context.l10n.addNewAddress,
                    style: TextStyle(
                      fontFamily: 'PlusJakartaSans',
                      fontSize: 16.sp,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF1E293B),
                    ),
                  ),
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Container(
                      width: 28.sp,
                      height: 28.sp,
                      decoration: const BoxDecoration(
                        color: Color(0xFFF1F5F9),
                        shape: BoxShape.circle,
                      ),
                      alignment: Alignment.center,
                      child: Icon(
                        Icons.close,
                        size: 16.sp,
                        color: const Color(0xFF64748B),
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 18.sp),
              // Name
              Text(
                context.l10n.nameLabel,
                style: TextStyle(
                  fontFamily: 'PlusJakartaSans',
                  fontSize: 13.sp,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF1E293B),
                ),
              ),
              SizedBox(height: 8.sp),
              CustomTextField(
                controller: _nameController,
                hintText: context.l10n.enterNameHint,
              ),
              SizedBox(height: 16.sp),
              // Phone No.
              Text(
                context.l10n.phoneNoLabel,
                style: TextStyle(
                  fontFamily: 'PlusJakartaSans',
                  fontSize: 13.sp,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF1E293B),
                ),
              ),
              SizedBox(height: 8.sp),
              PhoneField(
                phoneController: _phoneController,
                initialCountryCode: 'PK',
              ),
              SizedBox(height: 16.sp),
              // Address
              Text(
                context.l10n.addressLabel,
                style: TextStyle(
                  fontFamily: 'PlusJakartaSans',
                  fontSize: 13.sp,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF1E293B),
                ),
              ),
              SizedBox(height: 8.sp),
              CustomTextField(
                controller: _streetController,
                hintText: context.l10n.enterAddressHint,
              ),
              SizedBox(height: 16.sp),
              // City/Area
              Text(
                context.l10n.cityAreaLabel,
                style: TextStyle(
                  fontFamily: 'PlusJakartaSans',
                  fontSize: 13.sp,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF1E293B),
                ),
              ),
              SizedBox(height: 8.sp),
              GestureDetector(
                onTap: _openCitySelector,
                behavior: HitTestBehavior.opaque,
                child: Container(
                  width: double.infinity,
                  padding: EdgeInsets.symmetric(
                    horizontal: 14.sp,
                    vertical: 14.sp,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12.r),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        _cityController.text.isNotEmpty
                            ? _cityController.text
                            : context.l10n.selectCityAreaHint,
                        style: TextStyle(
                          fontFamily: 'PlusJakartaSans',
                          fontSize: 13.sp,
                          color: _cityController.text.isNotEmpty
                              ? const Color(0xFF1E293B)
                              : const Color(0xFF94A3B8),
                        ),
                      ),
                      Icon(
                        Icons.keyboard_arrow_down,
                        color: const Color(0xFF3B82F6),
                        size: 20.sp,
                      ),
                    ],
                  ),
                ),
              ),
              SizedBox(height: 16.sp),
              // Set as default address checkbox
              GestureDetector(
                onTap: () {
                  setState(() {
                    _isDefault = !_isDefault;
                  });
                },
                behavior: HitTestBehavior.opaque,
                child: Row(
                  children: [
                    Container(
                      width: 18.sp,
                      height: 18.sp,
                      decoration: BoxDecoration(
                        color: _isDefault
                            ? const Color(0xFF4C6FFF)
                            : Colors.white,
                        borderRadius: BorderRadius.circular(4.r),
                        border: Border.all(
                          color: _isDefault
                              ? const Color(0xFF4C6FFF)
                              : const Color(0xFFCBD5E1),
                          width: 1.5,
                        ),
                      ),
                      alignment: Alignment.center,
                      child: _isDefault
                          ? Icon(Icons.check, size: 13.sp, color: Colors.white)
                          : null,
                    ),
                    SizedBox(width: 8.sp),
                    Text(
                      context.l10n.setAsDefaultAddress,
                      style: TextStyle(
                        fontFamily: 'PlusJakartaSans',
                        fontSize: 13.sp,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFF1E293B),
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 28.sp),
              // Save Button (Centered with fixed width and bottom space)
              Center(
                child: SizedBox(
                  width: 175.sp,
                  height: 44.sp,
                  child: ElevatedButton(
                    onPressed: _onSave,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF4C6FFF),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10.r),
                      ),
                      elevation: 0,
                    ),
                    child: Text(
                      context.l10n.saveButton,
                      style: TextStyle(
                        fontFamily: 'PlusJakartaSans',
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ),
              SizedBox(height: 24.sp),
            ],
          ),
        ),
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// 3. City / Area Selection Custom Dialog (Matching Screenshot 2 Left)
// -----------------------------------------------------------------------------
class CityAreaCustomDialog extends StatefulWidget {
  final ValueChanged<String> onCitySelected;

  const CityAreaCustomDialog({super.key, required this.onCitySelected});

  @override
  State<CityAreaCustomDialog> createState() => _CityAreaCustomDialogState();
}

class _CityAreaCustomDialogState extends State<CityAreaCustomDialog> {
  final TextEditingController _searchController = TextEditingController();

  final List<Map<String, String>> _allCities = const [
    {'name': 'Brooklyn, New York', 'area': 'New York, USA'},
    {'name': 'Downtown Dubai', 'area': 'Dubai, UAE'},
    {'name': 'Austin, Texas', 'area': 'Texas, USA'},
    {'name': 'Austin, Texas', 'area': 'Texas, USA'},
    {'name': 'Austin, Texas', 'area': 'Texas, USA'},
    {'name': 'University Town', 'area': 'Peshawar, Pakistan'},
    {'name': 'Hayatabad', 'area': 'Peshawar, Pakistan'},
    {'name': 'Gulberg', 'area': 'Lahore, Pakistan'},
    {'name': 'DHA Phase 5', 'area': 'Karachi, Pakistan'},
    {'name': 'F-7 Markaz', 'area': 'Islamabad, Pakistan'},
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final query = _searchController.text.trim().toLowerCase();
    final filtered = query.isEmpty
        ? _allCities
        : _allCities.where((c) {
            return c['name']!.toLowerCase().contains(query) ||
                c['area']!.toLowerCase().contains(query);
          }).toList();

    return Dialog(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20.r)),
      insetPadding: EdgeInsets.symmetric(horizontal: 24.sp, vertical: 24.sp),
      child: Container(
        width: 440.sp,
        padding: EdgeInsets.all(20.sp),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header with Back Arrow & Title
              Row(
                children: [
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    behavior: HitTestBehavior.opaque,
                    child: Container(
                      padding: EdgeInsets.all(6.sp),
                      child: Icon(
                        Icons.arrow_back,
                        size: 20.sp,
                        color: const Color(0xFF1E293B),
                      ),
                    ),
                  ),
                  SizedBox(width: 8.sp),
                  Text(
                    context.l10n.cityAreaLabel,
                    style: TextStyle(
                      fontFamily: 'PlusJakartaSans',
                      fontSize: 16.sp,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF1E293B),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 16.sp),
              // Search Input
              Container(
                decoration: BoxDecoration(
                  color: const Color(0xFFF8FAFC),
                  borderRadius: BorderRadius.circular(12.r),
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                ),
                child: TextField(
                  controller: _searchController,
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
                    hintText: 'United States',
                    hintStyle: TextStyle(
                      fontFamily: 'PlusJakartaSans',
                      fontSize: 13.sp,
                      color: const Color(0xFF94A3B8),
                    ),
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 12.sp,
                      vertical: 12.sp,
                    ),
                  ),
                ),
              ),
              SizedBox(height: 16.sp),
              // Use my current location row
              GestureDetector(
                onTap: () {
                  widget.onCitySelected('Brooklyn, New York, USA');
                  Navigator.pop(context);
                },
                behavior: HitTestBehavior.opaque,
                child: Container(
                  padding: EdgeInsets.symmetric(vertical: 8.sp),
                  child: Row(
                    children: [
                      Container(
                        width: 36.sp,
                        height: 36.sp,
                        decoration: const BoxDecoration(
                          color: Color(0xFFDBEAFE),
                          shape: BoxShape.circle,
                        ),
                        alignment: Alignment.center,
                        child: Icon(
                          Icons.my_location,
                          size: 18.sp,
                          color: const Color(0xFF3B82F6),
                        ),
                      ),
                      SizedBox(width: 12.sp),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              context.l10n.useMyCurrentLocation,
                              style: TextStyle(
                                fontFamily: 'PlusJakartaSans',
                                fontSize: 13.sp,
                                fontWeight: FontWeight.w600,
                                color: const Color(0xFF1E293B),
                              ),
                            ),
                            SizedBox(height: 2.sp),
                            Text(
                              context.l10n.detectedBrooklyn,
                              style: TextStyle(
                                fontFamily: 'PlusJakartaSans',
                                fontSize: 11.sp,
                                color: const Color(0xFF94A3B8),
                              ),
                            ),
                          ],
                        ),
                      ),
                      Icon(
                        Icons.chevron_right,
                        size: 20.sp,
                        color: const Color(0xFF3B82F6),
                      ),
                    ],
                  ),
                ),
              ),
              SizedBox(height: 14.sp),
              // RESULTS Header
              Text(
                context.l10n.resultsHeader,
                style: TextStyle(
                  fontFamily: 'PlusJakartaSans',
                  fontSize: 11.sp,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF94A3B8),
                  letterSpacing: 0.8,
                ),
              ),
              SizedBox(height: 8.sp),
              // City items list
              ...filtered.map((item) {
                return GestureDetector(
                  onTap: () {
                    final selected = '${item['name']}, ${item['area']}';
                    widget.onCitySelected(selected);
                    Navigator.pop(context);
                  },
                  behavior: HitTestBehavior.opaque,
                  child: Container(
                    padding: EdgeInsets.symmetric(vertical: 10.sp),
                    decoration: const BoxDecoration(
                      border: Border(
                        bottom: BorderSide(color: Color(0xFFF1F5F9), width: 1),
                      ),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 32.sp,
                          height: 32.sp,
                          decoration: const BoxDecoration(
                            color: Color(0xFFF8FAFC),
                            shape: BoxShape.circle,
                          ),
                          alignment: Alignment.center,
                          child: Icon(
                            Icons.location_on_outlined,
                            size: 16.sp,
                            color: const Color(0xFF94A3B8),
                          ),
                        ),
                        SizedBox(width: 12.sp),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                item['name']!,
                                style: TextStyle(
                                  fontFamily: 'PlusJakartaSans',
                                  fontSize: 13.sp,
                                  fontWeight: FontWeight.w600,
                                  color: const Color(0xFF1E293B),
                                ),
                              ),
                              SizedBox(height: 2.sp),
                              Text(
                                item['area']!,
                                style: TextStyle(
                                  fontFamily: 'PlusJakartaSans',
                                  fontSize: 11.sp,
                                  color: const Color(0xFF94A3B8),
                                ),
                              ),
                            ],
                          ),
                        ),
                        Icon(
                          Icons.chevron_right,
                          size: 20.sp,
                          color: const Color(0xFF3B82F6),
                        ),
                      ],
                    ),
                  ),
                );
              }),
            ],
          ),
        ),
      ),
    );
  }
}
