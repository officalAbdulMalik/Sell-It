import 'package:country_picker/country_picker.dart';
import 'package:flutter/material.dart';

import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/configs/styles/app_text_styles.dart';
import 'package:circle_flags/circle_flags.dart';

class PhoneField extends StatefulWidget {
  final TextEditingController phoneController;
  final ValueChanged<Country>? onCountryChanged;
  final String? initialCountryCode;
  final FormFieldValidator<String>? validator;

  const PhoneField({
    super.key,
    required this.phoneController,
    this.onCountryChanged,
    this.initialCountryCode,
    this.validator,
  });

  @override
  State<PhoneField> createState() => _PhoneFieldState();
}

class _PhoneFieldState extends State<PhoneField> {
  final FocusNode _focusNode = FocusNode();

  Country _selectedCountry = Country(
    phoneCode: '1',
    countryCode: 'US',
    e164Sc: 0,
    geographic: true,
    level: 1,
    name: 'United States',
    example: 'United States',
    displayName: 'United States',
    displayNameNoCountryCode: 'United States',
    e164Key: '',
  );

  @override
  void initState() {
    super.initState();
    if (widget.initialCountryCode != null) {
      try {
        final parsedCountry = CountryParser.parseCountryCode(
          widget.initialCountryCode!,
        );
        _selectedCountry = parsedCountry;
      } catch (e) {
        debugPrint(e.toString());
      }
    } else if (widget.phoneController.text.isNotEmpty) {
      try {
        final text = widget.phoneController.text;
        final countries = CountryService().getAll();
        Country? matchedCountry;

        for (var country in countries) {
          if (text.startsWith('+${country.phoneCode}')) {
            if (matchedCountry == null ||
                country.phoneCode.length > matchedCountry.phoneCode.length) {
              matchedCountry = country;
            }
          }
        }

        if (matchedCountry != null) {
          _selectedCountry = matchedCountry;
        }
      } catch (e) {
        debugPrint(e.toString());
      }
    }

    _focusNode.addListener(() {
      setState(() {});
    });
  }

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.whiteColor,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(
          color: _focusNode.hasFocus
              ? AppColors.stepperTextColor
              : const Color(0xFFE6E6E6),
          width: _focusNode.hasFocus ? 1.5 : 1,
        ),
      ),
      child: IntrinsicHeight(
        child: Row(
          children: [
            // ── Country Picker Button ──────────────────────────────────────────
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () {
                showCountryPicker(
                  context: context,
                  showPhoneCode: true,
                  onSelect: (Country country) {
                    setState(() => _selectedCountry = country);
                    widget.onCountryChanged?.call(country);
                  },
                );
              },
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 16.sp, vertical: 14.sp),
                child: Row(
                  children: [
                    Container(
                      width: 24.r,
                      height: 24.r,
                      clipBehavior: Clip.antiAlias,
                      decoration: const BoxDecoration(shape: BoxShape.circle),
                      child: CircleFlag(
                        _selectedCountry.countryCode,
                        size: 24.r,
                      ),
                    ),
                    SizedBox(width: 8.sp),
                    Text(
                      _selectedCountry.countryCode,
                      style: AppTextStyles.labelText.copyWith(
                        color: AppColors.subtitleTextColor,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    SizedBox(width: 4.sp),
                    Icon(
                      Icons.keyboard_arrow_down,
                      size: 20.sp,
                      color: AppColors.subtitleTextColor,
                    ),
                  ],
                ),
              ),
            ),

            // ── Vertical Divider ───────────────────────────────────────────────
            Container(width: 1, color: const Color(0xFFE6E6E6)),

            // ── Phone Number Input ─────────────────────────────────────────────
            Expanded(
              child: TextFormField(
                controller: widget.phoneController,
                focusNode: _focusNode,
                keyboardType: TextInputType.phone,
                validator: widget.validator,
                style: AppTextStyles.labelText.copyWith(
                  color: AppColors.titleTextColor,
                  fontWeight: FontWeight.w500,
                ),
                decoration: InputDecoration(
                  hintText: '+${_selectedCountry.phoneCode} (000) 000-0000',
                  hintStyle: AppTextStyles.labelText.copyWith(
                    color: AppColors.TextFieldHintColor,
                    fontWeight: FontWeight.w400,
                  ),
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  contentPadding: EdgeInsets.symmetric(horizontal: 16.sp),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
