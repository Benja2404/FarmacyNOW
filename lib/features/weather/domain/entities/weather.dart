import 'package:equatable/equatable.dart';

class WeatherEntity extends Equatable {
  final String description;
  final double temperature;
  final double feelsLike;
  final int humidity;
  final double windSpeed;
  final int pressure;
  final String weatherIcon;
  final String condition; // sunny, rainy, cloudy, etc.
  final DateTime timestamp;

  const WeatherEntity({
    required this.description,
    required this.temperature,
    required this.feelsLike,
    required this.humidity,
    required this.windSpeed,
    required this.pressure,
    required this.weatherIcon,
    required this.condition,
    required this.timestamp,
  });

  @override
  List<Object?> get props => [
        description,
        temperature,
        feelsLike,
        humidity,
        windSpeed,
        pressure,
        weatherIcon,
        condition,
        timestamp,
      ];
}
