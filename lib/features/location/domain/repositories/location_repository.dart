import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../entities/location.dart';

abstract class LocationRepository {
  Future<Either<Failure, LocationEntity>> getCurrentLocation();
  Future<Either<Failure, Stream<LocationEntity>>> getLocationStream();
  Future<Either<Failure, bool>> requestLocationPermission();
  Future<Either<Failure, bool>> checkLocationPermission();
}
