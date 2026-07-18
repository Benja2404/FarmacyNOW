import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:geocoding/geocoding.dart' as geo;
import '../../domain/entities/location.dart';
import '../../domain/usecases/location_usecases.dart';

// Events
abstract class LocationEvent extends Equatable {
  const LocationEvent();

  @override
  List<Object?> get props => [];
}

class GetCurrentLocationEvent extends LocationEvent {
  const GetCurrentLocationEvent();
}

class RequestLocationPermissionEvent extends LocationEvent {
  const RequestLocationPermissionEvent();
}

class StartLocationStreamEvent extends LocationEvent {
  const StartLocationStreamEvent();
}

// States
abstract class LocationState extends Equatable {
  const LocationState();

  @override
  List<Object?> get props => [];
}

class LocationInitial extends LocationState {
  const LocationInitial();
}

class LocationLoading extends LocationState {
  const LocationLoading();
}

class LocationLoaded extends LocationState {
  final LocationEntity location;
  final String? address;

  const LocationLoaded(this.location, {this.address});

  @override
  List<Object?> get props => [location, address];
}

class LocationStreamUpdated extends LocationState {
  final LocationEntity location;
  final String? address;

  const LocationStreamUpdated(this.location, {this.address});

  @override
  List<Object?> get props => [location, address];
}

class LocationPermissionDenied extends LocationState {
  const LocationPermissionDenied();
}

class LocationError extends LocationState {
  final String message;

  const LocationError(this.message);

  @override
  List<Object?> get props => [message];
}

// BLoC
class LocationBloc extends Bloc<LocationEvent, LocationState> {
  final GetCurrentLocationUseCase getCurrentLocationUseCase;
  final GetLocationStreamUseCase getLocationStreamUseCase;
  final RequestLocationPermissionUseCase requestLocationPermissionUseCase;
  final CheckLocationPermissionUseCase checkLocationPermissionUseCase;

  LocationBloc({
    required this.getCurrentLocationUseCase,
    required this.getLocationStreamUseCase,
    required this.requestLocationPermissionUseCase,
    required this.checkLocationPermissionUseCase,
  }) : super(const LocationInitial()) {
    on<GetCurrentLocationEvent>(_onGetCurrentLocation);
    on<RequestLocationPermissionEvent>(_onRequestLocationPermission);
    on<StartLocationStreamEvent>(_onStartLocationStream);
  }

  Future<void> _onGetCurrentLocation(
    GetCurrentLocationEvent event,
    Emitter<LocationState> emit,
  ) async {
    emit(const LocationLoading());

    final result = await getCurrentLocationUseCase.call();

    await result.fold(
      (failure) async => emit(LocationError(failure.message)),
      (location) async {
        debugPrint('LocationBloc: Raw coordinate from GPS -> Lat: ${location.latitude}, Lng: ${location.longitude}');
        final effectiveLocation = _getEffectiveLocation(location);
        final address = await _getAddressFromLocation(effectiveLocation);
        emit(LocationLoaded(effectiveLocation, address: address));
      },
    );
  }

  Future<String?> _getAddressFromLocation(LocationEntity location) async {
    try {
      final placemarks = await geo.placemarkFromCoordinates(
        location.latitude,
        location.longitude,
      );
      if (placemarks.isNotEmpty) {
        final place = placemarks.first;
        final street = place.street ?? '';
        final locality = place.locality ?? '';
        final subAdmin = place.subAdministrativeArea ?? '';
        return "$street, $locality, $subAdmin".replaceAll(', ,', ',');
      }
    } catch (e) {
      debugPrint('Geocoding error: $e');
    }
    return null;
  }

  LocationEntity _getEffectiveLocation(LocationEntity location) {
    return location;
  }

  Future<void> _onRequestLocationPermission(
    RequestLocationPermissionEvent event,
    Emitter<LocationState> emit,
  ) async {
    emit(const LocationLoading());

    final result = await requestLocationPermissionUseCase.call();

    result.fold(
      (failure) => emit(LocationError(failure.message)),
      (granted) {
        if (granted) {
          emit(const LocationInitial());
        } else {
          emit(const LocationPermissionDenied());
        }
      },
    );
  }

  Future<void> _onStartLocationStream(
    StartLocationStreamEvent event,
    Emitter<LocationState> emit,
  ) async {
    emit(const LocationLoading());

    final result = await getLocationStreamUseCase.call();

    if (isClosed) {
      return;
    }

    await result.fold(
      (failure) async {
        emit(LocationError(failure.message));
      },
      (locationStream) async {
        await emit.forEach<LocationEntity>(
          locationStream,
          onData: (location) => LocationStreamUpdated(_getEffectiveLocation(location)),
          onError: (_, __) => const LocationError('Error en stream de ubicación'),
        );
      },
    );
  }
}
