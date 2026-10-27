import 'package:cell_it/configs/styles/app_text_styles.dart';
import 'package:flutter/material.dart';

class AuthFooterLink extends StatelessWidget {
  final String leadingText;
  final String linkText;
  final VoidCallback onTap;

  const AuthFooterLink({
    super.key,
    required this.leadingText,
    required this.linkText,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    // Wrap so a longer translation moves the link to the next line instead
    // of overflowing.
    return Wrap(
      alignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text(leadingText, style: AppTextStyles.buttonText1),
        GestureDetector(
          onTap: onTap,
          child: Text(linkText, style: AppTextStyles.buttonText2),
        ),
      ],
    );
  }
}
