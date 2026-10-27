import 'package:cell_it/core/constants/local/shared_pref.dart';
import 'package:cell_it/core/constants/local/token_manager.dart';
import 'package:cell_it/features/auth/presentation/pages/splash_page/splash_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:cell_it/features/favorites/presentation/bloc/favorite_bloc.dart';
import 'package:cell_it/features/favorites/presentation/bloc/favorite_event.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'configs/routes/routes.dart';
import 'configs/routes/route_observer.dart';
import 'core/di/injection_container.dart' as di;
import 'package:cell_it/features/profile/presentation/bloc/profile_bloc.dart';
import 'package:cell_it/features/profile/presentation/bloc/profile_event.dart';
import 'package:cell_it/features/profile/presentation/bloc/address/address_bloc.dart';
import 'package:cell_it/features/profile/presentation/bloc/address/address_event.dart';
import 'package:cell_it/features/notifications/presentation/bloc/notification_bloc.dart';
import 'package:cell_it/features/notifications/presentation/bloc/notification_event.dart';
import 'package:cell_it/features/chat/presentation/bloc/room_bloc/room_bloc.dart';
import 'package:cell_it/features/chat/presentation/bloc/inbox_bloc/inbox_bloc.dart';
import 'package:cell_it/features/home/presentation/bloc/feed_ad_bloc.dart';
import 'package:cell_it/features/ad_details/presentation/bloc/recommended_ads_bloc/recommended_ads_bloc.dart';
import 'package:cell_it/features/chat/presentation/bloc/create_room_bloc/create_room_bloc.dart';
import 'package:cell_it/features/report/presentation/bloc/report_bloc.dart';
import 'package:cell_it/features/report/data/repository/report_repository.dart';
import 'package:cell_it/features/my_ads/data/repository/my_ads_repository.dart';
import 'package:cell_it/features/my_ads/presentation/bloc/my_ad_detail/my_ad_detail_bloc.dart';
import 'package:cell_it/features/my_ads/presentation/bloc/edit_ad/edit_ad_bloc.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:cell_it/l10n/app_localizations.dart';
import 'package:cell_it/core/localization/app_locale.dart';
import 'package:cell_it/features/localization/data/shared_pref_locale_storage.dart';
import 'package:cell_it/features/localization/presentation/bloc/locale_bloc.dart';
import 'package:cell_it/features/localization/presentation/bloc/locale_event.dart';
import 'package:cell_it/features/localization/presentation/bloc/locale_state.dart';

import 'package:cell_it/core/services/notification_service.dart';
import 'package:cell_it/core/services/deep_link_service.dart';
import 'package:cell_it/core/services/location_service.dart';
import 'package:cell_it/core/utils/responsive.dart';
import 'package:cell_it/core/utils/app_snack_bar.dart';
import 'package:cell_it/core/utils/logout_helper.dart';
import 'package:cell_it/data/network/network_api_services.dart';

final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Allow app to rotate freely in both portrait and landscape modes
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
    // DeviceOrientation.landscapeLeft,
    // DeviceOrientation.landscapeRight,
  ]);
  await Firebase.initializeApp(
    // options: DefaultFirebaseOptions.currentPlatform
  );
  await di.init();

  await NotificationService().init();

  await SharedPref.instance.init();
  await initializeDateFormatting();
  // Apply the saved language before the first frame so nothing flashes in
  // the wrong language.
  AppLocale.current = Locale(SharedPref.instance.getLanguageCode() ?? 'en');
  await TokenManager.instance.init();
  await LocationService.resetToDefaultLocation();

  // Initialize DeepLinkService so it starts listening for URIs
  DeepLinkService().init(navigatorKey);

  // Expired/revoked token on any authorized request -> log out to login.
  NetworkApiServices.onSessionExpired = () {
    final context = navigatorKey.currentContext;
    if (context == null) return;
    AppSnackBar.showError(context, AppLocale.tr.sessionExpired);
    LogoutHelper.logout(context);
  };

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final isTablet = Responsive.isTablet(context);
    return ScreenUtilInit(
      designSize: Size(
        isTablet ? 834 : 390,
        isTablet ? 900 : 844,
      ), // Standard responsive mobile design baseline
      minTextAdapt: true,
      splitScreenMode: true,
      builder: (context, child) {
        return MultiBlocProvider(
          providers: [
            BlocProvider(
              create: (_) =>
                  LocaleBloc(storage: SharedPrefLocaleStorage())
                    ..add(const LoadSavedLocale()),
            ),
            BlocProvider(
              create: (_) => di.sl<FavoriteBloc>()..add(const LoadFavorites()),
            ),
            BlocProvider(
              create: (_) => di.sl<ProfileBloc>()..add(FetchUserProfileEvent()),
            ),
            BlocProvider(
              create: (_) => di.sl<AddressBloc>()..add(LoadAddresses()),
            ),
            BlocProvider(
              create: (_) => NotificationBloc()..add(FetchNotifications()),
            ),
            BlocProvider(create: (_) => RoomBloc()),
            BlocProvider(create: (_) => InboxBloc()),
            BlocProvider(create: (_) => FeedAdBloc()),
            BlocProvider(create: (_) => RecommendedAdsBloc()),
            BlocProvider(create: (_) => CreateRoomBloc()),
            BlocProvider(
              create: (_) => ReportBloc(repository: ReportRepository()),
            ),
            BlocProvider(
              create: (_) => MyAdDetailBloc(repository: MyAdsRepository()),
            ),
            BlocProvider(
              create: (_) => EditAdBloc(repository: MyAdsRepository()),
            ),
          ],
          child: BlocBuilder<LocaleBloc, LocaleState>(
            builder: (context, localeState) => MaterialApp(
              navigatorKey: navigatorKey,
              navigatorObservers: [routeObserver],
              onGenerateTitle: (context) => context.l10n.appTitle,
              debugShowCheckedModeBanner: false,
              theme: ThemeData(
                colorScheme: ColorScheme.fromSeed(
                  seedColor: const Color(0xFF007BFF),
                ),
                useMaterial3: true,
              ),
              builder: (context, child) {
                return GestureDetector(
                  onTap: () {
                    FocusManager.instance.primaryFocus?.unfocus();
                  },
                  child: child!,
                );
              },
              localizationsDelegates: const [
                AppLocalizations.delegate,
                GlobalMaterialLocalizations.delegate,
                GlobalWidgetsLocalizations.delegate,
                GlobalCupertinoLocalizations.delegate,
              ],
              locale: localeState.locale,
              supportedLocales: AppLocalizations.supportedLocales,
              home: const SplashScreen(),
              onGenerateRoute: Routes.generateRoute,
            ),
          ),
        );
      },
    );
  }
}
