import 'package:flutter/material.dart';

class AuthErrorContainer extends StatelessWidget {
  final String? errorMessage;
  const AuthErrorContainer({super.key, this.errorMessage});

  @override
  Widget build(BuildContext context) {
    if (errorMessage == null) return const SizedBox.shrink();

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
      margin: const EdgeInsets.only(bottom: 24.0),
      decoration: BoxDecoration(
        color: const Color(0xffFEF2F2),
        borderRadius: BorderRadius.circular(12.0),
        border: Border.all(color: const Color(0xffFEE2E2)),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.error_outline,
            color: const Color(0xffEF4444),
            size: 20.0,
          ),
          const SizedBox(width: 8.0),
          Expanded(
            child: Text(
              errorMessage!,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: const Color(0xffB91C1C),
                fontSize: 14.0,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
