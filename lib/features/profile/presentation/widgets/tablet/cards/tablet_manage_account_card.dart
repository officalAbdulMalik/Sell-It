import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/core/constants/local/shared_pref.dart';
import 'package:cell_it/core/constants/local/token_manager.dart';
import 'package:cell_it/features/auth/presentation/pages/login_page/login_page.dart';
import 'package:cell_it/features/profile/presentation/bloc/profile_bloc.dart';
import 'package:cell_it/features/profile/presentation/bloc/profile_event.dart';
import 'package:cell_it/features/profile/presentation/widgets/address_dialogs.dart';
import 'package:cell_it/features/profile/presentation/widgets/tablet/tablet_right_header.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:cell_it/core/localization/app_locale.dart';

class TabletManageAccountCard extends StatefulWidget {
  final VoidCallback? onBack;
  final VoidCallback onNavigateToChangePassword;

  const TabletManageAccountCard({
    super.key,
    this.onBack,
    required this.onNavigateToChangePassword,
  });

  @override
  State<TabletManageAccountCard> createState() =>
      _TabletManageAccountCardState();
}

class _TabletManageAccountCardState extends State<TabletManageAccountCard> {
  bool _showPhoneInAds = true;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TabletRightHeader(
          title: context.l10n.manageAccount,
          subtitle: context.l10n.takeActionSecurity,
          onBack: widget.onBack,
        ),
        SizedBox(height: 24.sp),
        Container(
          decoration: BoxDecoration(
            color: AppColors.whiteColor,
            borderRadius: BorderRadius.circular(12.r),
            border: Border.all(color: AppColors.borderOutlineColor),
          ),
          child: Column(
            children: [
              ListTile(
                title: Text(
                  context.l10n.showPhoneInAds,
                  style: TextStyle(
                    fontFamily: 'PlusJakartaSans',
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF1E293B),
                  ),
                ),
                subtitle: Text(
                  context.l10n.showPhoneInAdsSubtitle,
                  style: TextStyle(
                    fontFamily: 'PlusJakartaSans',
                    fontSize: 12.sp,
                    color: const Color(0xFF64748B),
                  ),
                ),
                trailing: CupertinoSwitch(
                  value: _showPhoneInAds,
                  activeTrackColor: AppColors.primaryColor,
                  onChanged: (val) {
                    setState(() {
                      _showPhoneInAds = val;
                    });
                  },
                ),
              ),
              const Divider(height: 1, color: AppColors.borderOutlineColor),
              ListTile(
                title: Text(
                  context.l10n.changePasswordTitle,
                  style: TextStyle(
                    fontFamily: 'PlusJakartaSans',
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF1E293B),
                  ),
                ),
                subtitle: Text(
                  context.l10n.changeAccountPassword,
                  style: TextStyle(
                    fontFamily: 'PlusJakartaSans',
                    fontSize: 12.sp,
                    color: const Color(0xFF64748B),
                  ),
                ),
                trailing: const Icon(
                  Icons.chevron_right,
                  color: Color(0xFF64748B),
                ),
                onTap: widget.onNavigateToChangePassword,
              ),
              const Divider(height: 1, color: AppColors.borderOutlineColor),
              ListTile(
                title: Text(
                  context.l10n.deleteAccount,
                  style: TextStyle(
                    fontFamily: 'PlusJakartaSans',
                    fontSize: 14.sp,
                    fontWeight: FontWeight.w600,
                    color: AppColors.redColor1,
                  ),
                ),
                subtitle: Text(
                  context.l10n.deleteAccountPermanently,
                  style: TextStyle(
                    fontFamily: 'PlusJakartaSans',
                    fontSize: 12.sp,
                    color: const Color(0xFF64748B),
                  ),
                ),
                trailing: const Icon(
                  Icons.chevron_right,
                  color: Color(0xFF64748B),
                ),
                onTap: () {
                  showDialog(
                    context: context,
                    builder: (dialogContext) {
                      return DeleteConfirmationCustomDialog(
                        title: context.l10n.deleteAccount,
                        subtitle: context.l10n.deleteAccountUndone,
                        onYes: () async {
                          final nav = Navigator.of(
                            context,
                            rootNavigator: true,
                          );
                          context.read<ProfileBloc>().add(DeleteAccountEvent());
                          await TokenManager.instance.clearToken();
                          await SharedPref.instance.clearAuth();
                          nav.pushAndRemoveUntil(
                            MaterialPageRoute(
                              builder: (context) => const LoginScreen(),
                            ),
                            (route) => false,
                          );
                        },
                      );
                    },
                  );
                },
              ),
            ],
          ),
        ),
      ],
    );
  }
}
