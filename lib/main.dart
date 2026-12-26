import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'app/app_dependencies.dart';
import 'app/session_gate.dart';
import 'core/theme/app_colors.dart';
import 'features/auth/presentation/auth_cubit.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: AppColors.pageOutside,
      statusBarIconBrightness: Brightness.dark,
      statusBarBrightness: Brightness.light,
      systemNavigationBarColor: AppColors.pageOutside,
      systemNavigationBarIconBrightness: Brightness.dark,
    ),
  );
  runApp(HormannApp(dependencies: AppDependencies()));
}

class HormannApp extends StatelessWidget {
  const HormannApp({super.key, required this.dependencies});

  final AppDependencies dependencies;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => AuthCubit(dependencies.auth)..restore(),
      child: MaterialApp(
        title: 'Hörmann HR',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          useMaterial3: false,
          fontFamily: 'Manrope',
          scaffoldBackgroundColor: AppColors.pageOutside,
          splashFactory: NoSplash.splashFactory,
          highlightColor: Colors.transparent,
          colorScheme: ColorScheme.fromSeed(seedColor: AppColors.navy),
          textTheme: ThemeData(useMaterial3: false).textTheme.apply(
                fontFamily: 'Manrope',
              ),
          primaryTextTheme:
              ThemeData(useMaterial3: false).primaryTextTheme.apply(
                    fontFamily: 'Manrope',
                  ),
        ),
        builder: (context, child) {
          final media = MediaQuery.of(context);
          return MediaQuery(
            data: media.copyWith(textScaler: TextScaler.noScaling),
            child: child!,
          );
        },
        home: SessionGate(dependencies: dependencies),
      ),
    );
  }
}
