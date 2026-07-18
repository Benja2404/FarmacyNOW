import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../entities/pharmacy.dart';
import '../repositories/pharmacy_repository.dart';

class GetNearbyPharmaciesUseCase {
  final PharmacyRepository repository;

  GetNearbyPharmaciesUseCase(this.repository);

  Future<Either<Failure, List<PharmacyEntity>>> call({
    required double latitude,
    required double longitude,
    required double radiusKm,
  }) async {
    return await repository.getNearbyPharmacies(
      latitude: latitude,
      longitude: longitude,
      radiusKm: radiusKm,
    );
  }
}

class GetPharmaciesOnDutyUseCase {
  final PharmacyRepository repository;

  GetPharmaciesOnDutyUseCase(this.repository);

  Future<Either<Failure, List<PharmacyEntity>>> call({
    required double latitude,
    required double longitude,
  }) async {
    return await repository.getPharmaciesOnDuty(
      latitude: latitude,
      longitude: longitude,
    );
  }
}

class GetPharmacyDetailsUseCase {
  final PharmacyRepository repository;

  GetPharmacyDetailsUseCase(this.repository);

  Future<Either<Failure, PharmacyEntity>> call(String pharmacyId) async {
    return await repository.getPharmacyDetails(pharmacyId);
  }
}
