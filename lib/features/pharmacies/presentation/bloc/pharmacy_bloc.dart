import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/pharmacy.dart';
import '../../domain/usecases/pharmacy_usecases.dart';

// Events
abstract class PharmacyEvent extends Equatable {
  const PharmacyEvent();

  @override
  List<Object?> get props => [];
}

class GetNearbyPharmaciesEvent extends PharmacyEvent {
  final double latitude;
  final double longitude;
  final double radiusKm;

  const GetNearbyPharmaciesEvent({
    required this.latitude,
    required this.longitude,
    required this.radiusKm,
  });

  @override
  List<Object?> get props => [latitude, longitude, radiusKm];
}

class GetPharmaciesOnDutyEvent extends PharmacyEvent {
  final double latitude;
  final double longitude;

  const GetPharmaciesOnDutyEvent({
    required this.latitude,
    required this.longitude,
  });

  @override
  List<Object?> get props => [latitude, longitude];
}

// States
abstract class PharmacyState extends Equatable {
  const PharmacyState();

  @override
  List<Object?> get props => [];
}

class PharmacyInitial extends PharmacyState {
  const PharmacyInitial();
}

class PharmacyLoading extends PharmacyState {
  const PharmacyLoading();
}

class PharmacyLoaded extends PharmacyState {
  final List<PharmacyEntity> pharmacies;

  const PharmacyLoaded(this.pharmacies);

  @override
  List<Object?> get props => [pharmacies];
}

class PharmacyError extends PharmacyState {
  final String message;

  const PharmacyError(this.message);

  @override
  List<Object?> get props => [message];
}

// BLoC
class PharmacyBloc extends Bloc<PharmacyEvent, PharmacyState> {
  final GetNearbyPharmaciesUseCase getNearbyPharmaciesUseCase;
  final GetPharmaciesOnDutyUseCase getPharmaciesOnDutyUseCase;

  PharmacyBloc({
    required this.getNearbyPharmaciesUseCase,
    required this.getPharmaciesOnDutyUseCase,
  }) : super(const PharmacyInitial()) {
    on<GetNearbyPharmaciesEvent>(_onGetNearbyPharmacies);
    on<GetPharmaciesOnDutyEvent>(_onGetPharmaciesOnDuty);
  }

  Future<void> _onGetNearbyPharmacies(
    GetNearbyPharmaciesEvent event,
    Emitter<PharmacyState> emit,
  ) async {
    emit(const PharmacyLoading());

    final result = await getNearbyPharmaciesUseCase.call(
      latitude: event.latitude,
      longitude: event.longitude,
      radiusKm: event.radiusKm,
    );

    result.fold(
      (failure) => emit(PharmacyError(failure.message)),
      (pharmacies) => emit(PharmacyLoaded(pharmacies)),
    );
  }

  Future<void> _onGetPharmaciesOnDuty(
    GetPharmaciesOnDutyEvent event,
    Emitter<PharmacyState> emit,
  ) async {
    emit(const PharmacyLoading());

    final result = await getPharmaciesOnDutyUseCase.call(
      latitude: event.latitude,
      longitude: event.longitude,
    );

    result.fold(
      (failure) => emit(PharmacyError(failure.message)),
      (pharmacies) => emit(PharmacyLoaded(pharmacies)),
    );
  }
}
