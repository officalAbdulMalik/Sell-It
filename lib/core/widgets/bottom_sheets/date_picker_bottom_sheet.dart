import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:cell_it/core/utils/app_bottom_sheet.dart';
import 'package:cell_it/core/localization/app_locale.dart';

class DatePickerBottomSheet {
  static void show({
    required BuildContext context,
    required DateTime initialDate,
    required Function(DateTime) onDateSelected,
  }) {
    DateTime tempPickedDate = initialDate;

    AppBottomSheet.show(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          height: 300.sp,
          color: const Color(0xFF2B2B2B),
          child: Column(
            children: [
              // Header
              Container(
                height: 50.sp,
                color: const Color(0xFF333333),
                padding: EdgeInsets.symmetric(horizontal: 16.sp),
                alignment: Alignment.centerRight,
                child: GestureDetector(
                  onTap: () {
                    onDateSelected(tempPickedDate);
                    Navigator.pop(context);
                  },
                  child: Text(
                    context.l10n.done,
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
}
