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
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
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
