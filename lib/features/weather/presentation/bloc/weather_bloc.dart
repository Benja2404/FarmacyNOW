import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/weather.dart';
import '../../domain/usecases/weather_usecases.dart';

// Events
abstract class WeatherEvent extends Equatable {
  const WeatherEvent();

  @override
  List<Object?> get props => [];
}

class GetWeatherEvent extends WeatherEvent {
  final double latitude;
  final double longitude;

  const GetWeatherEvent({
    required this.latitude,
    required this.longitude,
  });

  @override
  List<Object?> get props => [latitude, longitude];
}

class GetWeatherForecastEvent extends WeatherEvent {
  final double latitude;
  final double longitude;

  const GetWeatherForecastEvent({
    required this.latitude,
    required this.longitude,
  });

  @override
  List<Object?> get props => [latitude, longitude];
}

// States
abstract class WeatherState extends Equatable {
  const WeatherState();

  @override
  List<Object?> get props => [];
}

class WeatherInitial extends WeatherState {
  const WeatherInitial();
}

class WeatherLoading extends WeatherState {
  const WeatherLoading();
}

class WeatherLoaded extends WeatherState {
  final WeatherEntity weather;

  const WeatherLoaded(this.weather);

  @override
  List<Object?> get props => [weather];
}

class WeatherForecastLoaded extends WeatherState {
  final List<WeatherEntity> forecast;

  const WeatherForecastLoaded(this.forecast);

  @override
  List<Object?> get props => [forecast];
}

class WeatherError extends WeatherState {
  final String message;

  const WeatherError(this.message);

  @override
  List<Object?> get props => [message];
}

// BLoC
class WeatherBloc extends Bloc<WeatherEvent, WeatherState> {
  final GetWeatherByCoordinatesUseCase getWeatherByCoordinatesUseCase;
  final GetWeatherForecastUseCase getWeatherForecastUseCase;

  WeatherBloc({
    required this.getWeatherByCoordinatesUseCase,
    required this.getWeatherForecastUseCase,
  }) : super(const WeatherInitial()) {
    on<GetWeatherEvent>(_onGetWeather);
    on<GetWeatherForecastEvent>(_onGetWeatherForecast);
  }

  Future<void> _onGetWeather(
    GetWeatherEvent event,
    Emitter<WeatherState> emit,
  ) async {
    emit(const WeatherLoading());

    final result = await getWeatherByCoordinatesUseCase.call(
      latitude: event.latitude,
      longitude: event.longitude,
    );

    result.fold(
      (failure) => emit(WeatherError(failure.message)),
      (weather) => emit(WeatherLoaded(weather)),
    );
  }

  Future<void> _onGetWeatherForecast(
    GetWeatherForecastEvent event,
    Emitter<WeatherState> emit,
  ) async {
    emit(const WeatherLoading());

    final result = await getWeatherForecastUseCase.call(
      latitude: event.latitude,
      longitude: event.longitude,
    );

    result.fold(
      (failure) => emit(WeatherError(failure.message)),
      (forecast) => emit(WeatherForecastLoaded(forecast)),
    );
  }
}
