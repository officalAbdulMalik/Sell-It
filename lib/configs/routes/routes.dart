import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../core/di/injection_container.dart';
import 'routes_name.dart';
import '../../features/auth/presentation/pages/login_page/login_page.dart';
import '../../features/auth/presentation/pages/signup_page/signup_screen.dart';
import '../../features/auth/presentation/pages/forgot_password_pages/reset_password_screen.dart';
import '../../features/auth/presentation/pages/forgot_password_pages/verification_code_screen.dart';
import '../../features/auth/presentation/pages/forgot_password_pages/new_password_screen.dart';
import '../../features/auth/presentation/pages/splash_page/splash_screen.dart';
import '../../features/auth/presentation/bloc/login_bloc.dart';
import '../../features/auth/presentation/bloc/signup_bloc.dart';
import '../../features/navigation/presentation/pages/main_navigation_screen.dart';
import '../../features/search/presentation/pages/search_screen.dart';
import '../../features/search/presentation/pages/filter_screen.dart';

class Routes {
  static Route<dynamic> generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case RoutesName.splash:
        return MaterialPageRoute(
          builder: (context) => const SplashScreen(),
          settings: settings,
        );
      case RoutesName.login:
        return MaterialPageRoute(
          builder: (context) => BlocProvider<LoginBloc>(
            create: (context) => sl<LoginBloc>(),
            child: const LoginScreen(),
          ),
          settings: settings,
        );
      case RoutesName.signUp:
      case RoutesName.register:
        return MaterialPageRoute(
          builder: (context) => BlocProvider<SignupBloc>(
            create: (context) => sl<SignupBloc>(),
            child: const SignupScreen(),
          ),
          settings: settings,
        );
      case RoutesName.resetPassword:
        return MaterialPageRoute(
          builder: (context) => BlocProvider<LoginBloc>(
            create: (context) => sl<LoginBloc>(),
            child: const ResetPasswordScreen(),
          ),
          settings: settings,
        );
      case RoutesName.verificationCode:
        final args = settings.arguments as Map<String, dynamic>? ?? {};
        final email = args['email'] as String? ?? '';
        final isForgotPassword = args['isForgotPassword'] as bool? ?? false;
        return MaterialPageRoute(
          builder: (context) => BlocProvider<LoginBloc>(
            create: (context) => sl<LoginBloc>(),
            child: VerificationCodeScreen(
              email: email,
              isForgotPassword: isForgotPassword,
            ),
          ),
          settings: settings,
        );
      case RoutesName.newPassword:
        final args = settings.arguments as Map<String, dynamic>? ?? {};
        final email = args['email'] as String? ?? '';
        final otp = args['otp'] as String? ?? '';
        return MaterialPageRoute(
          builder: (context) => BlocProvider<LoginBloc>(
            create: (context) => sl<LoginBloc>(),
            child: NewPasswordScreen(email: email, otp: otp),
          ),
          settings: settings,
        );
      case RoutesName.home:
        final homeArgs = settings.arguments as Map<String, dynamic>? ?? {};
        final initialIndex = homeArgs['initialIndex'] as int? ?? 0;
        return MaterialPageRoute(
          builder: (context) => MainNavigationScreen(initialIndex: initialIndex),
          settings: settings,
        );
      case RoutesName.onboarding:
        return MaterialPageRoute(
          builder: (context) => const Scaffold(
            body: Center(
              child: Text(
                'Onboarding Screen (Coming Soon)',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ),
          ),
          settings: settings,
        );
      case RoutesName.profile:
        return MaterialPageRoute(
          builder: (context) => const Scaffold(
            body: Center(
              child: Text(
                'Profile Screen (Coming Soon)',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ),
          ),
          settings: settings,
        );
      case RoutesName.search:
        return MaterialPageRoute(
          builder: (context) => const SearchScreen(),
          settings: settings,
        );
      case RoutesName.filters:
        return MaterialPageRoute(
          builder: (context) => const FilterScreen(),
          settings: settings,
        );
      default:
        // If the route is unrecognized (e.g. Flutter natively passing the deep link path like /category/mobile),
        // fallback to SplashScreen. It will initialize the app and route to Home.
        // Our DeepLinkService will push the actual deep link screen on top, creating a perfect back-stack!
        return MaterialPageRoute(
          builder: (context) => const SplashScreen(),
          settings: settings,
        );
    }
  }
}
