import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../entities/location.dart';
import '../repositories/location_repository.dart';

class GetCurrentLocationUseCase {
  final LocationRepository repository;

  GetCurrentLocationUseCase(this.repository);

  Future<Either<Failure, LocationEntity>> call() async {
    return await repository.getCurrentLocation();
  }
}

class GetLocationStreamUseCase {
  final LocationRepository repository;

  GetLocationStreamUseCase(this.repository);

  Future<Either<Failure, Stream<LocationEntity>>> call() async {
    return await repository.getLocationStream();
  }
}

class RequestLocationPermissionUseCase {
  final LocationRepository repository;

  RequestLocationPermissionUseCase(this.repository);

  Future<Either<Failure, bool>> call() async {
    return await repository.requestLocationPermission();
  }
}

class CheckLocationPermissionUseCase {
  final LocationRepository repository;

  CheckLocationPermissionUseCase(this.repository);

  Future<Either<Failure, bool>> call() async {
    return await repository.checkLocationPermission();
  }
}
