import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/utils/distance_calculator.dart';
import '../../domain/entities/pharmacy.dart';
import '../../domain/repositories/pharmacy_repository.dart';
import '../datasources/pharmacy_remote_datasource.dart';
import '../models/pharmacy_model.dart';

class PharmacyRepositoryImpl implements PharmacyRepository {
  final PharmacyRemoteDataSource remoteDataSource;

  PharmacyRepositoryImpl({required this.remoteDataSource});

  @override
  Future<Either<Failure, List<PharmacyEntity>>> getNearbyPharmacies({
    required double latitude,
    required double longitude,
    required double radiusKm,
  }) async {
    try {
      final raw = await remoteDataSource.getNearbyPharmacy(
        latitude: latitude,
        longitude: longitude,
      );

      final pharmacy = _mapPharmacy(
        raw,
        latitude: latitude,
        longitude: longitude,
      );

      return Right([pharmacy]);
    } on DioException catch (e) {
      return Left(ServerFailure(e.message ?? 'Error al obtener farmacias cercanas'));
    } on Exception catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, PharmacyEntity>> getPharmacyDetails(String pharmacyId) async {
    try {
      final raw = await remoteDataSource.getPharmacyDetails(pharmacyId);
      final pharmacy = PharmacyModel.fromJson(raw);
      return Right(pharmacy);
    } on DioException catch (e) {
      return Left(ServerFailure(e.message ?? 'Error al obtener detalle de farmacia'));
    } on Exception catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<PharmacyEntity>>> getPharmaciesOnDuty({
    required double latitude,
    required double longitude,
  }) async {
    try {
      final raw = await remoteDataSource.getNearbyPharmacy(
        latitude: latitude,
        longitude: longitude,
      );

      final pharmacy = _mapPharmacy(
        raw,
        latitude: latitude,
        longitude: longitude,
      );

      return Right([pharmacy]);
    } on DioException catch (e) {
      return Left(ServerFailure(e.message ?? 'Error al obtener farmacias de turno'));
    } on Exception catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  PharmacyModel _mapPharmacy(
    Map<String, dynamic> raw, {
    required double latitude,
    required double longitude,
  }) {
    final pharmacy = PharmacyModel.fromJson(raw);

    return PharmacyModel(
      id: pharmacy.id,
      name: pharmacy.name,
      address: pharmacy.address,
      latitude: pharmacy.latitude,
      longitude: pharmacy.longitude,
      distance: pharmacy.distance > 0
          ? pharmacy.distance
          : calculateDistance(
              lat1: latitude,
              lon1: longitude,
              lat2: pharmacy.latitude,
              lon2: pharmacy.longitude,
            ),
      phone: pharmacy.phone,
      website: pharmacy.website,
      isOnDuty: pharmacy.isOnDuty,
      schedule: pharmacy.schedule,
      dutyStartTime: pharmacy.dutyStartTime,
      dutyEndTime: pharmacy.dutyEndTime,
    );
  }
}
