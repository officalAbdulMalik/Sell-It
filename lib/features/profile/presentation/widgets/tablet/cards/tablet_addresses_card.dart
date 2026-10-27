import 'dart:async';

import 'package:cell_it/configs/app_images/app_images.dart';
import 'package:cell_it/configs/styles/app_text_styles.dart';
import 'package:cell_it/features/home/presentation/widgets/custom_search_text_field.dart';
import 'package:cell_it/features/profile/data/models/address_model.dart';
import 'package:cell_it/features/profile/presentation/bloc/address/address_bloc.dart';
import 'package:cell_it/features/profile/presentation/bloc/address/address_event.dart';
import 'package:cell_it/features/profile/presentation/bloc/address/address_state.dart';
import 'package:cell_it/features/profile/presentation/widgets/address_card.dart';
import 'package:cell_it/features/profile/presentation/widgets/address_dialogs.dart';
import 'package:cell_it/features/profile/presentation/widgets/tablet/tablet_right_header.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:cell_it/core/localization/app_locale.dart';

class TabletAddressesCard extends StatefulWidget {
  final VoidCallback onAddNew;
  final ValueChanged<AddressModel> onEdit;

  const TabletAddressesCard({
    super.key,
    required this.onAddNew,
    required this.onEdit,
  });

  @override
  State<TabletAddressesCard> createState() => _TabletAddressesCardState();
}

class _TabletAddressesCardState extends State<TabletAddressesCard> {
  final TextEditingController _addressSearchController =
      TextEditingController();
  Timer? _addressDebounce;

  @override
  void initState() {
    super.initState();
    _addressSearchController.addListener(_onAddressSearchChanged);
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
    _addressDebounce?.cancel();
    _addressSearchController.dispose();
    super.dispose();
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

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TabletRightHeader(
          title: context.l10n.addresses,
          subtitle: context.l10n.addressesSubtitle,
        ),
        SizedBox(height: 18.sp),
        CustomSearchTextField(
          imagePath: AppImages.searchIcon,
          searchController: _addressSearchController,
          hintText: context.l10n.searchAddress,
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
                        ? context.l10n.noAddressesMatch(query)
                        : context.l10n.noAddressesFoundShort,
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
                  onEdit: () => widget.onEdit(address),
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
              onPressed: widget.onAddNew,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF4C6FFF),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12.r),
                ),
                elevation: 0,
              ),
              child: Text(
                context.l10n.addNewAddress,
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
}
