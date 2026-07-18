import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../entities/pharmacy.dart';

abstract class PharmacyRepository {
  Future<Either<Failure, List<PharmacyEntity>>> getNearbyPharmacies({
    required double latitude,
    required double longitude,
    required double radiusKm,
  });

  Future<Either<Failure, List<PharmacyEntity>>> getPharmaciesOnDuty({
    required double latitude,
    required double longitude,
  });

  Future<Either<Failure, PharmacyEntity>> getPharmacyDetails(String pharmacyId);
}
