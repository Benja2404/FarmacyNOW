import 'package:get_it/get_it.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../network/api_client.dart';
import '../../features/auth/data/datasources/auth_local_datasource.dart';
import '../../features/auth/data/datasources/auth_remote_datasource.dart';
import '../../features/auth/data/repositories/auth_repository_impl.dart';
import '../../features/auth/domain/repositories/auth_repository.dart';
import '../../features/auth/domain/usecases/auth_usecases.dart';
import '../../features/location/data/datasources/location_datasource.dart';
import '../../features/location/data/repositories/location_repository_impl.dart';
import '../../features/location/domain/repositories/location_repository.dart';
import '../../features/location/domain/usecases/location_usecases.dart';
import '../../features/pharmacies/data/datasources/pharmacy_remote_datasource.dart';
import '../../features/pharmacies/data/repositories/pharmacy_repository_impl.dart';
import '../../features/pharmacies/domain/repositories/pharmacy_repository.dart';
import '../../features/pharmacies/domain/usecases/pharmacy_usecases.dart';
import '../../features/weather/data/datasources/weather_remote_datasource.dart';
import '../../features/weather/data/repositories/weather_repository_impl.dart';
import '../../features/weather/domain/repositories/weather_repository.dart';
import '../../features/weather/domain/usecases/weather_usecases.dart';

final getIt = GetIt.instance;

Future<void> setupServiceLocator() async {
  // Network
  getIt.registerSingleton<ApiClient>(ApiClient());

  // External dependencies
  final sharedPreferences = await SharedPreferences.getInstance();
  getIt.registerSingleton<SharedPreferences>(sharedPreferences);
  getIt.registerLazySingleton<GoogleSignIn>(
    () => GoogleSignIn(
      scopes: ['email'],
      serverClientId: '897356889685-2hc8neqtr89rt9qgib1q0o4rglsriok8.apps.googleusercontent.com',
    ),
  );

  // Auth data sources
  getIt.registerLazySingleton<AuthRemoteDataSource>(
    () => AuthRemoteDataSource(googleSignIn: getIt()),
  );
  getIt.registerLazySingleton<AuthLocalDataSource>(
    () => AuthLocalDataSource(sharedPreferences: getIt()),
  );

  final storedToken = getIt<AuthLocalDataSource>().getCurrentIdToken();
  if (storedToken != null && storedToken.isNotEmpty) {
    getIt<ApiClient>().setBearerToken(storedToken);
  }

  // Auth repository
  getIt.registerLazySingleton<AuthRepository>(
    () => AuthRepositoryImpl(
      remoteDataSource: getIt(),
      localDataSource: getIt(),
      apiClient: getIt(),
    ),
  );

  // Auth use cases
  getIt.registerLazySingleton<SignInWithGoogleUseCase>(
    () => SignInWithGoogleUseCase(getIt()),
  );
  getIt.registerLazySingleton<SignOutUseCase>(
    () => SignOutUseCase(getIt()),
  );
  getIt.registerLazySingleton<IsUserLoggedInUseCase>(
    () => IsUserLoggedInUseCase(getIt()),
  );
  getIt.registerLazySingleton<GetCurrentUserIdUseCase>(
    () => GetCurrentUserIdUseCase(getIt()),
  );

  // Location data source
  getIt.registerLazySingleton<LocationDataSource>(
    () => LocationDataSource(),
  );

  // Location repository
  getIt.registerLazySingleton<LocationRepository>(
    () => LocationRepositoryImpl(dataSource: getIt()),
  );

  // Location use cases
  getIt.registerLazySingleton<GetCurrentLocationUseCase>(
    () => GetCurrentLocationUseCase(getIt()),
  );
  getIt.registerLazySingleton<GetLocationStreamUseCase>(
    () => GetLocationStreamUseCase(getIt()),
  );
  getIt.registerLazySingleton<RequestLocationPermissionUseCase>(
    () => RequestLocationPermissionUseCase(getIt()),
  );
  getIt.registerLazySingleton<CheckLocationPermissionUseCase>(
    () => CheckLocationPermissionUseCase(getIt()),
  );

  // Pharmacies data source
  getIt.registerLazySingleton<PharmacyRemoteDataSource>(
    () => PharmacyRemoteDataSource(apiClient: getIt()),
  );

  // Pharmacies repository
  getIt.registerLazySingleton<PharmacyRepository>(
    () => PharmacyRepositoryImpl(remoteDataSource: getIt()),
  );

  // Pharmacies use cases
  getIt.registerLazySingleton<GetNearbyPharmaciesUseCase>(
    () => GetNearbyPharmaciesUseCase(getIt()),
  );
  getIt.registerLazySingleton<GetPharmaciesOnDutyUseCase>(
    () => GetPharmaciesOnDutyUseCase(getIt()),
  );
  getIt.registerLazySingleton<GetPharmacyDetailsUseCase>(
    () => GetPharmacyDetailsUseCase(getIt()),
  );

  // Weather data source
  getIt.registerLazySingleton<WeatherRemoteDataSource>(
    () => WeatherRemoteDataSource(apiClient: getIt()),
  );

  // Weather repository
  getIt.registerLazySingleton<WeatherRepository>(
    () => WeatherRepositoryImpl(remoteDataSource: getIt()),
  );

  // Weather use cases
  getIt.registerLazySingleton<GetWeatherByCoordinatesUseCase>(
    () => GetWeatherByCoordinatesUseCase(getIt()),
  );
  getIt.registerLazySingleton<GetWeatherForecastUseCase>(
    () => GetWeatherForecastUseCase(getIt()),
  );

  // TODO: Registrar repositorios
  // TODO: Registrar casos de uso
  // TODO: Registrar BLoCs
  // TODO: Registrar servicios
}
