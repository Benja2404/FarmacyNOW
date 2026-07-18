import 'package:dartz/dartz.dart';
import 'package:geolocator/geolocator.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/entities/location.dart';
import '../../domain/repositories/location_repository.dart';
import '../datasources/location_datasource.dart';
import '../models/location_model.dart';

class LocationRepositoryImpl implements LocationRepository {
  final LocationDataSource dataSource;

  LocationRepositoryImpl({required this.dataSource});

  @override
  Future<Either<Failure, bool>> checkLocationPermission() async {
    try {
      final granted = await dataSource.checkPermission();
      return Right(granted);
    } on Exception catch (e) {
      return Left(LocationFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, LocationEntity>> getCurrentLocation() async {
    try {
      final hasPermission = await dataSource.checkPermission();
      if (!hasPermission) {
        return const Left(LocationFailure('Permiso de ubicación no concedido'));
      }

      final position = await dataSource.getCurrentPosition();
      return Right(LocationModel.fromPosition(position));
    } on PermissionDeniedException {
      return const Left(LocationFailure('Permiso de ubicación denegado'));
    } on LocationServiceDisabledException {
      return const Left(LocationFailure('Servicio de ubicación desactivado'));
    } on Exception catch (e) {
      return Left(LocationFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, Stream<LocationEntity>>> getLocationStream() async {
    try {
      final hasPermission = await dataSource.checkPermission();
      if (!hasPermission) {
        return const Left(LocationFailure('Permiso de ubicación no concedido'));
      }

      final stream = dataSource
          .getPositionStream()
          .map<LocationEntity>(LocationModel.fromPosition);

      return Right(stream);
    } on PermissionDeniedException {
      return const Left(LocationFailure('Permiso de ubicación denegado'));
    } on LocationServiceDisabledException {
      return const Left(LocationFailure('Servicio de ubicación desactivado'));
    } on Exception catch (e) {
      return Left(LocationFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, bool>> requestLocationPermission() async {
    try {
      final granted = await dataSource.requestPermission();
      return Right(granted);
    } on Exception catch (e) {
      return Left(LocationFailure(e.toString()));
    }
  }
}
