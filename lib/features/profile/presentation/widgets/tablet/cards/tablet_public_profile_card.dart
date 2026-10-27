import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/core/di/injection_container.dart' as di;
import 'package:cell_it/features/profile/presentation/bloc/profile_bloc.dart';
import 'package:cell_it/features/profile/presentation/bloc/profile_state.dart';
import 'package:cell_it/features/profile/presentation/bloc/public_profile_bloc/public_profile_bloc.dart';
import 'package:cell_it/features/profile/presentation/bloc/public_profile_bloc/public_profile_event.dart';
import 'package:cell_it/features/profile/presentation/bloc/public_profile_bloc/public_profile_state.dart';
import 'package:cell_it/features/profile/presentation/widgets/public_profile_widgets.dart';
import 'package:cell_it/features/profile/presentation/widgets/tablet/tablet_right_header.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:cell_it/core/localization/app_locale.dart';

class TabletPublicProfileCard extends StatelessWidget {
  final VoidCallback onBackToEdit;

  const TabletPublicProfileCard({super.key, required this.onBackToEdit});

  @override
  Widget build(BuildContext context) {
    final profileState = context.read<ProfileBloc>().state;
    String? userId;
    if (profileState is ProfileLoaded) {
      userId = profileState.profileData.id;
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TabletRightHeader(
          title: context.l10n.publicProfile,
          subtitle: context.l10n.publicProfileSubtitle,
          onBack: onBackToEdit,
        ),
        SizedBox(height: 18.sp),
        // Pill Tabs
        Row(
          children: [
            Container(
              padding: EdgeInsets.symmetric(horizontal: 16.sp, vertical: 8.sp),
              decoration: BoxDecoration(
                color: AppColors.primaryColor,
                borderRadius: BorderRadius.circular(8.r),
              ),
              child: Text(
                context.l10n.publicProfile,
                style: TextStyle(
                  fontFamily: 'PlusJakartaSans',
                  fontSize: 13.sp,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
            ),
            SizedBox(width: 10.sp),
            GestureDetector(
              onTap: onBackToEdit,
              child: Container(
                padding: EdgeInsets.symmetric(
                  horizontal: 16.sp,
                  vertical: 8.sp,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFF1F5F9),
                  borderRadius: BorderRadius.circular(8.r),
                ),
                child: Text(
                  context.l10n.editProfile,
                  style: TextStyle(
                    fontFamily: 'PlusJakartaSans',
                    fontSize: 13.sp,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF64748B),
                  ),
                ),
              ),
            ),
          ],
        ),
        SizedBox(height: 24.sp),
        if (userId != null)
          BlocProvider(
            create: (context) =>
                di.sl<PublicProfileBloc>()
                  ..add(FetchPublicProfileEvent(userId!)),
            child: BlocBuilder<PublicProfileBloc, PublicProfileState>(
              builder: (context, state) {
                if (state is PublicProfileLoading) {
                  return const ProfileSkeleton();
                } else if (state is PublicProfileError) {
                  return Center(child: Text(state.message));
                } else if (state is PublicProfileLoaded) {
                  final data = state.profileData;
                  final profile = data.profile;
                  final performance = data.performance;
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      UserInfoCard(profile: profile),
                      SizedBox(height: 16.sp),
                      if (performance != null) ...[
                        PerformanceCard(performance: performance),
                        SizedBox(height: 16.sp),
                      ],
                      if (profile?.about != null &&
                          profile!.about!.isNotEmpty) ...[
                        AboutCard(about: profile.about!),
                        SizedBox(height: 16.sp),
                      ],
                    ],
                  );
                }
                return const SizedBox.shrink();
              },
            ),
          )
        else
          Center(child: Text(context.l10n.profileNotAvailable)),
      ],
    );
  }
}
