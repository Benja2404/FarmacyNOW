import 'package:flutter/material.dart';
import 'package:pharmacies_app/features/auth/presentation/pages/login_screen.dart';
import 'package:pharmacies_app/features/auth/presentation/pages/profile_screen.dart';
import 'package:pharmacies_app/features/location/presentation/pages/map_screen.dart';
import 'package:pharmacies_app/features/pharmacies/domain/entities/pharmacy.dart';
import 'package:pharmacies_app/features/pharmacies/presentation/pages/pharmacies_list_screen.dart';
import 'package:pharmacies_app/features/pharmacies/presentation/pages/pharmacy_detail_screen.dart';

class AppRoutes {
  static const String splash = '/';
  static const String login = '/login';
  static const String home = '/home';
  static const String pharmacies = '/pharmacies';
  static const String pharmacyDetails = '/pharmacy-details';
  static const String map = '/map';
  static const String profile = '/profile';

  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case login:
        return MaterialPageRoute(builder: (_) => const LoginScreen());
      case home:
      case pharmacies:
        return MaterialPageRoute(builder: (_) => const HomeScreen());
      case map:
        return MaterialPageRoute(builder: (_) => const MapScreen());
      case profile:
        return MaterialPageRoute(builder: (_) => const ProfileScreen());
      case pharmacyDetails:
        final pharmacy = settings.arguments as PharmacyEntity;
        return MaterialPageRoute(
          builder: (_) => PharmacyDetailScreen(pharmacy: pharmacy),
        );
      default:
        return MaterialPageRoute(
          builder: (_) => Scaffold(
            body: Center(
              child: Text('No route defined for ${settings.name}'),
            ),
          ),
        );
    }
  }
}
