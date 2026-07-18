import 'package:dartz/dartz.dart';
import '../../../../core/errors/failures.dart';
import '../entities/weather.dart';

abstract class WeatherRepository {
  Future<Either<Failure, WeatherEntity>> getWeatherByCoordinates({
    required double latitude,
    required double longitude,
  });

  Future<Either<Failure, List<WeatherEntity>>> getWeatherForecast({
    required double latitude,
    required double longitude,
  });
}
