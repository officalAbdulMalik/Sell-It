import 'package:cell_it/core/constants/local/shared_pref.dart';
import 'package:cell_it/core/constants/local/token_manager.dart';
import 'package:cell_it/features/auth/presentation/pages/splash_page/splash_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:cell_it/features/favorites/presentation/bloc/favorite_bloc.dart';
import 'package:cell_it/features/favorites/presentation/bloc/favorite_event.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'configs/routes/routes.dart';
import 'core/di/injection_container.dart' as di;
import 'package:cell_it/features/profile/presentation/bloc/profile_bloc.dart';
import 'package:cell_it/features/profile/presentation/bloc/profile_event.dart';
import 'package:cell_it/features/profile/presentation/bloc/address/address_bloc.dart';
import 'package:cell_it/features/profile/presentation/bloc/address/address_event.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  await di.init();

  // try {
  //   final messaging = FirebaseMessaging.instance;
  //   await messaging.requestPermission();
  //   final fcmToken = await messaging.getToken();
  //   print('====================================');
  //   print('FCM Token: $fcmToken');
  //   print('====================================');

  //   final authUser = FirebaseAuth.instance.currentUser;

  //   if (authUser != null) {
  //     final idToken = await authUser.getIdToken();
  //     print('====================================');
  //     print('Firebase Auth Token: $idToken');
  //     print('====================================');
  //   } else {
  //     print('====================================');
  //     print('Firebase Auth: User is not logged in');
  //     print('====================================');
  //   }
  // } catch (e) {
  //   print('Error getting tokens: $e');
  // }

  await SharedPref.instance.init();
  await TokenManager.instance.init();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ScreenUtilInit(
      designSize: const Size(
        375,
        812,
      ), // Standard responsive mobile design baseline
      minTextAdapt: true,
      splitScreenMode: true,
      builder: (context, child) {
        return MultiBlocProvider(
          providers: [
            BlocProvider(
              create: (_) => di.sl<FavoriteBloc>()..add(const LoadFavorites()),
            ),
            BlocProvider(
              create: (_) => di.sl<ProfileBloc>()..add(FetchUserProfileEvent()),
            ),
            BlocProvider(
              create: (_) => di.sl<AddressBloc>()..add(LoadAddresses()),
            ),
          ],
          child: MaterialApp(
            title: 'Sell it',
            debugShowCheckedModeBanner: false,
            theme: ThemeData(
              colorScheme: ColorScheme.fromSeed(
                seedColor: const Color(0xFF007BFF),
              ),
              useMaterial3: true,
            ),
            home: const SplashScreen(),
            onGenerateRoute: Routes.generateRoute,
          ),
        );
      },
    );
  }
}
