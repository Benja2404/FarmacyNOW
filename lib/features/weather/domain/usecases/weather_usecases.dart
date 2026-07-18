import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../entities/weather.dart';
import '../repositories/weather_repository.dart';

class GetWeatherByCoordinatesUseCase {
  final WeatherRepository repository;

  GetWeatherByCoordinatesUseCase(this.repository);

  Future<Either<Failure, WeatherEntity>> call({
    required double latitude,
    required double longitude,
  }) async {
    return await repository.getWeatherByCoordinates(
      latitude: latitude,
      longitude: longitude,
    );
  }
}

class GetWeatherForecastUseCase {
  final WeatherRepository repository;

  GetWeatherForecastUseCase(this.repository);

  Future<Either<Failure, List<WeatherEntity>>> call({
    required double latitude,
    required double longitude,
  }) async {
    return await repository.getWeatherForecast(
      latitude: latitude,
      longitude: longitude,
    );
  }
}
