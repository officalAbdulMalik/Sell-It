import 'package:cell_it/configs/color/colors.dart';
import 'package:cell_it/configs/styles/app_text_styles.dart';
import 'package:cell_it/features/my_ads/presentation/bloc/my_ads_bloc.dart';
import 'package:cell_it/features/my_ads/presentation/bloc/my_ads_event.dart';
import 'package:cell_it/features/my_ads/presentation/bloc/my_ads_state.dart';
import 'package:cell_it/features/my_ads/presentation/widgets/my_ad_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class MyAdsScreen extends StatelessWidget {
  const MyAdsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => MyAdsBloc()..add(GetMyAdsRequested()),
      child: Scaffold(
        backgroundColor: AppColors.bgColor,
        appBar: AppBar(
          backgroundColor: AppColors.bgColor,
          elevation: 0,
          title: Text(
            'My Ads',
            style: AppTextStyles.headerText.copyWith(
              color: AppColors.titleTextColor,
            ),
          ),
          centerTitle: true,
          automaticallyImplyLeading: false,
        ),
        body: BlocBuilder<MyAdsBloc, MyAdsState>(
          builder: (context, state) {
            if (state is MyAdsLoading || state is MyAdsInitial) {
              return Center(
                child: CircularProgressIndicator(
                  color: AppColors.stepperTextColor,
                ),
              );
            } else if (state is MyAdsFailure) {
              return Center(
                child: Padding(
                  padding: EdgeInsets.all(20.w),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.error_outline,
                        color: AppColors.redColor,
                        size: 48.sp,
                      ),
                      SizedBox(height: 16.h),
                      Text(
                        state.message,
                        textAlign: TextAlign.center,
                        style: AppTextStyles.bodyMedium17.copyWith(
                          color: AppColors.titleTextColor,
                        ),
                      ),
                      SizedBox(height: 16.h),
                      ElevatedButton(
                        onPressed: () {
                          context.read<MyAdsBloc>().add(GetMyAdsRequested());
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.stepperTextColor,
                        ),
                        child: Text(
                          'Retry',
                          style: AppTextStyles.buttonText.copyWith(
                            color: AppColors.whiteColor,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            } else if (state is MyAdsLoaded) {
              final ads = state.ads;

              if (ads.isEmpty) {
                return Center(
                  child: Text(
                    'No ads found',
                    style: AppTextStyles.bodyMedium17.copyWith(
                      color: AppColors.subtitleTextColor,
                    ),
                  ),
                );
              }

              return ListView.builder(
                padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 16.h),
                itemCount: ads.length,
                itemBuilder: (context, index) {
                  final ad = ads[index];
                  return MyAdCard(ad: ad);
                },
              );
            }

            return const SizedBox();
          },
        ),
      ),
    );
  }
}
