import 'dart:async';
import 'package:cell_it/configs/app_images/app_images.dart';
import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/configs/components/button_component.dart';
import 'package:cell_it/configs/styles/app_text_styles.dart';
import 'package:cell_it/features/chat/presentation/widgets/chat_message_widget.dart';
import 'package:cell_it/features/profile/presentation/widgets/address_card.dart';
import 'package:cell_it/features/home/presentation/widgets/custom_search_text_field.dart';
import 'package:cell_it/features/profile/presentation/screens/add_address_screen.dart';
import 'package:cell_it/features/profile/presentation/screens/edit_address_screen.dart';
import 'package:cell_it/features/profile/presentation/bloc/address/address_bloc.dart';
import 'package:cell_it/features/profile/presentation/bloc/address/address_event.dart';
import 'package:cell_it/features/profile/presentation/bloc/address/address_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class MyAddressesScreen extends StatefulWidget {
  const MyAddressesScreen({super.key});

  @override
  State<MyAddressesScreen> createState() => _MyAddressesScreenState();
}

class _MyAddressesScreenState extends State<MyAddressesScreen> {
  final searchController = TextEditingController();
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    searchController.addListener(_onSearchChanged);
  }

  void _onSearchChanged() {
    if (_debounce?.isActive ?? false) _debounce!.cancel();
    _debounce = Timer(const Duration(milliseconds: 500), () {
      context.read<AddressBloc>().add(
        LoadAddresses(query: searchController.text),
      );
    });
  }

  @override
  void dispose() {
    _debounce?.cancel();
    searchController.dispose();
    super.dispose();
  }

  void _showDeleteDialog(BuildContext context, String addressId) {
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgColor,
      appBar: AppBar(
        titleSpacing: 0,
        backgroundColor: AppColors.whiteColor,
        elevation: 0,
        leading: IconButton(
          icon: Image.asset(AppImages.arrowleft, width: 24.w, height: 24.w),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'My Addresses',
          style: AppTextStyles.labelText1.copyWith(
            color: AppColors.blackTextColor,
            fontWeight: FontWeight.w500,
          ),
        ),
        centerTitle: false,
      ),
      body: Padding(
        padding: EdgeInsets.symmetric(horizontal: 16.w),
        child: Column(
          children: [
            SizedBox(height: 8.h),
            CustomSearchTextField(
              imagePath: AppImages.searchIcon,
              searchController: searchController,
              hintText: 'Search Address',
            ),
            SizedBox(height: 10.h),
            Expanded(
              child: BlocConsumer<AddressBloc, AddressState>(
                listener: (context, state) {
                  if (state.status == AddressStatus.error) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          state.errorMessage ?? 'An error occurred',
                        ),
                      ),
                    );
                  }
                },
                builder: (context, state) {
                  if (state.status == AddressStatus.loading) {
                    return ListView.builder(
                      itemCount: 4,
                      itemBuilder: (context, index) => const _AddressSkeleton(),
                    );
                  }

                  if (state.addresses.isEmpty) {
                    return const Center(
                      child: Text('No addresses found. Add a new one!'),
                    );
                  }

                  int defaultIndex = state.addresses.lastIndexWhere(
                    (a) => a.isDefault,
                  );
                  if (defaultIndex == -1 && state.addresses.isNotEmpty) {
                    defaultIndex = state.addresses.length - 1;
                  }

                  return ListView.builder(
                    itemCount: state.addresses.length,
                    itemBuilder: (context, index) {
                      final address = state.addresses[index];
                      return AddressCard(
                        title: address
                            .name, // using name as title, or "Home" if needed
                        phone: address.phone,
                        address:
                            '${address.streetAddress}\n${address.cityArea}',
                        isDefault: index == defaultIndex,
                        onEdit: () {
                          Navigator.of(context, rootNavigator: true).push(
                            MaterialPageRoute(
                              builder: (context) =>
                                  EditAddressScreen(address: address),
                            ),
                          );
                        },
                        onDelete: () => _showDeleteDialog(context, address.id),
                      );
                    },
                  );
                },
              ),
            ),
            SafeArea(
              child: Padding(
                padding: EdgeInsets.only(bottom: 100.h, top: 8.h),
                child: ButtonComponent(
                  text: 'Add New Address',
                  showIconLeft: false,
                  showIcon: false,
                  borderRadius: 12.r,
                  height: 52.h,
                  onPressed: () {
                    Navigator.of(context, rootNavigator: true).push(
                      MaterialPageRoute(
                        builder: (context) => const AddAddressScreen(),
                      ),
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AddressSkeleton extends StatelessWidget {
  const _AddressSkeleton();

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(bottom: 16.h),
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: AppColors.whiteColor,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: AppColors.borderOutlineColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                width: 100.w,
                height: 20.h,
                decoration: BoxDecoration(
                  color: AppColors.borderOutlineColor,
                  borderRadius: BorderRadius.circular(8.r),
                ),
              ),
              Container(
                width: 24.w,
                height: 24.w,
                decoration: BoxDecoration(
                  color: AppColors.borderOutlineColor,
                  shape: BoxShape.circle,
                ),
              ),
            ],
          ),
          SizedBox(height: 12.h),
          Container(
            width: double.infinity,
            height: 16.h,
            decoration: BoxDecoration(
              color: AppColors.borderOutlineColor,
              borderRadius: BorderRadius.circular(8.r),
            ),
          ),
          SizedBox(height: 8.h),
          Container(
            width: 200.w,
            height: 16.h,
            decoration: BoxDecoration(
              color: AppColors.borderOutlineColor,
              borderRadius: BorderRadius.circular(8.r),
            ),
          ),
          SizedBox(height: 12.h),
          Container(
            width: 120.w,
            height: 16.h,
            decoration: BoxDecoration(
              color: AppColors.borderOutlineColor,
              borderRadius: BorderRadius.circular(8.r),
            ),
          ),
        ],
      ),
    );
  }
}
