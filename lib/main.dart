import 'package:cell_it/features/auth/presentation/pages/signup_page/signup_screen.dart';
import 'package:cell_it/features/home/presentation/pages/home_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'configs/routes/routes.dart';
import 'core/di/injection_container.dart' as di;
import 'features/auth/presentation/bloc/signup_bloc.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await di.init();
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
        return MaterialApp(
          title: 'Sell it',
          debugShowCheckedModeBanner: false,
          theme: ThemeData(
            colorScheme: ColorScheme.fromSeed(
              seedColor: const Color(0xFF007BFF),
            ),
            useMaterial3: true,
          ),
          home: BlocProvider<SignupBloc>(
            create: (context) => di.sl<SignupBloc>(),
            child: const SignupScreen(),
          ),
          onGenerateRoute: Routes.generateRoute,
        );
      },
    );
  }
}
