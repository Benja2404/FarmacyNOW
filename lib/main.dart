import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:firebase_core/firebase_core.dart';
import 'core/services/service_locator.dart';
import 'config/theme/app_theme.dart';
import 'config/routes/app_routes.dart';
import 'features/auth/presentation/bloc/auth_bloc.dart';
import 'features/auth/presentation/pages/login_screen.dart';
import 'features/location/presentation/bloc/location_bloc.dart';
import 'features/pharmacies/presentation/bloc/pharmacy_bloc.dart';
import 'features/pharmacies/presentation/pages/pharmacies_list_screen.dart';
import 'features/weather/presentation/bloc/weather_bloc.dart';

class SimpleBlocObserver extends BlocObserver {
  @override
  void onTransition(Bloc bloc, Transition transition) {
    super.onTransition(bloc, transition);
    debugPrint('Bloc: ${bloc.runtimeType}, Transition: $transition');
  }

  @override
  void onError(BlocBase bloc, Object error, StackTrace stackTrace) {
    debugPrint('Bloc: ${bloc.runtimeType}, Error: $error');
    super.onError(bloc, error, stackTrace);
  }
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  Bloc.observer = SimpleBlocObserver();
  debugPrint('Initializing Firebase...');
  try {
    await Firebase.initializeApp();
    debugPrint('Firebase initialized successfully');
  } catch (e) {
    debugPrint('Firebase initialization error: $e');
  }
  debugPrint('Setting up Service Locator...');
  await setupServiceLocator();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<AuthBloc>(
          create: (context) => AuthBloc(
            signInWithGoogleUseCase: getIt(),
            signOutUseCase: getIt(),
            isUserLoggedInUseCase: getIt(),
            getCurrentUserIdUseCase: getIt(),
          )..add(const AuthCheckStatusEvent()),
        ),
        BlocProvider<LocationBloc>(
          create: (context) => LocationBloc(
            getCurrentLocationUseCase: getIt(),
            getLocationStreamUseCase: getIt(),
            requestLocationPermissionUseCase: getIt(),
            checkLocationPermissionUseCase: getIt(),
          ),
        ),
        BlocProvider<PharmacyBloc>(
          create: (context) => PharmacyBloc(
            getNearbyPharmaciesUseCase: getIt(),
            getPharmaciesOnDutyUseCase: getIt(),
          ),
        ),
        BlocProvider<WeatherBloc>(
          create: (context) => WeatherBloc(
            getWeatherByCoordinatesUseCase: getIt(),
            getWeatherForecastUseCase: getIt(),
          ),
        ),
      ],
      child: MaterialApp(
        title: 'Pharmacies App',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        darkTheme: AppTheme.darkTheme,
        themeMode: ThemeMode.system,
        onGenerateRoute: AppRoutes.onGenerateRoute,
        home: const AuthWrapper(),
      ),
    );
  }
}

class AuthWrapper extends StatelessWidget {
  const AuthWrapper({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AuthBloc, AuthState>(
      listener: (context, state) {
        if (state is AuthError) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.message),
              backgroundColor: Colors.red,
            ),
          );
        }
      },
      builder: (context, state) {
        if (state is AuthLoading || state is AuthInitial) {
          return const Scaffold(
            body: Center(
              child: CircularProgressIndicator(),
            ),
          );
        } else if (state is AuthAuthenticated) {
          return const HomeScreen();
        } else {
          return const LoginScreen();
        }
      },
    );
  }
}
