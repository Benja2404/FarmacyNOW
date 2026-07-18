import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/entities/weather.dart';
import '../../domain/repositories/weather_repository.dart';
import '../datasources/weather_remote_datasource.dart';
import '../models/weather_model.dart';

class WeatherRepositoryImpl implements WeatherRepository {
  final WeatherRemoteDataSource remoteDataSource;

  WeatherRepositoryImpl({required this.remoteDataSource});

  @override
  Future<Either<Failure, WeatherEntity>> getWeatherByCoordinates({
    required double latitude,
    required double longitude,
  }) async {
    try {
      final raw = await remoteDataSource.getWeatherByCoordinates(
        latitude: latitude,
        longitude: longitude,
      );
      final weather = WeatherModel.fromJson(raw);
      return Right(weather);
    } on DioException catch (e) {
      return Left(ServerFailure(e.message ?? 'Error al obtener clima actual'));
    } on Exception catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, List<WeatherEntity>>> getWeatherForecast({
    required double latitude,
    required double longitude,
  }) async {
    try {
      final rawList = await remoteDataSource.getWeatherForecast(
        latitude: latitude,
        longitude: longitude,
      );

        final forecast = rawList is List
          ? rawList
            .whereType<Map<String, dynamic>>()
            .map(WeatherModel.fromJson)
            .toList()
          : <WeatherEntity>[WeatherModel.fromJson(rawList as Map<String, dynamic>)];

      return Right(forecast);
    } on DioException catch (e) {
      return Left(ServerFailure(e.message ?? 'Error al obtener pronóstico'));
    } on Exception catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }
}
