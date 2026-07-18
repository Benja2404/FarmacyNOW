import '../../domain/entities/weather.dart';

class WeatherModel extends WeatherEntity {
  const WeatherModel({
    required super.description,
    required super.temperature,
    required super.feelsLike,
    required super.humidity,
    required super.windSpeed,
    required super.pressure,
    required super.weatherIcon,
    required super.condition,
    required super.timestamp,
  });

  factory WeatherModel.fromJson(Map<String, dynamic> json) {
    return WeatherModel(
      description: _buildDescription(json),
      temperature: _toDouble(json['temperatura'] ?? json['temperature'] ?? json['temp']),
      feelsLike: _toDouble(json['punto_rocio'] ?? json['feelsLike'] ?? json['feels_like']),
      humidity: _toInt(json['humedad'] ?? json['humidity']),
      windSpeed: _toDouble(json['velocidad_viento'] ?? json['windSpeed'] ?? json['wind_speed']),
      pressure: _toInt(json['presion'] ?? json['presion_absoluta'] ?? json['pressure']),
      weatherIcon: _buildIcon(json),
      condition: _buildCondition(json),
      timestamp: _toDateTime(json['fecha_hora'] ?? json['timestamp']) ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'description': description,
      'temperature': temperature,
      'feelsLike': feelsLike,
      'humidity': humidity,
      'windSpeed': windSpeed,
      'pressure': pressure,
      'weatherIcon': weatherIcon,
      'condition': condition,
      'timestamp': timestamp.toIso8601String(),
    };
  }

  static double _toDouble(dynamic value) {
    if (value is num) {
      return value.toDouble();
    }
    if (value is String) {
      return double.tryParse(value) ?? 0;
    }
    return 0;
  }

  static int _toInt(dynamic value) {
    if (value is int) {
      return value;
    }
    if (value is num) {
      return value.toInt();
    }
    if (value is String) {
      return int.tryParse(value) ?? 0;
    }
    return 0;
  }

  static String _buildDescription(Map<String, dynamic> json) {
    final description = (json['descripcion'] ?? json['description'] ?? '').toString().trim();
    if (description.isNotEmpty) {
      return description;
    }

    final condition = (json['condition'] ?? json['estado'] ?? json['main'] ?? '').toString().trim();
    return condition.isEmpty ? 'Clima actual' : condition;
  }

  static String _buildCondition(Map<String, dynamic> json) {
    final condition = (json['condition'] ?? json['estado'] ?? json['main'] ?? '').toString().trim();
    if (condition.isNotEmpty) {
      return condition;
    }

    final description = (json['descripcion'] ?? json['description'] ?? '').toString().trim();
    return description.isEmpty ? 'unknown' : description;
  }

  static String _buildIcon(Map<String, dynamic> json) {
    final icon = (json['weatherIcon'] ?? json['icon'] ?? json['codigo'] ?? '').toString().trim();
    if (icon.isNotEmpty) {
      return icon;
    }

    return _buildCondition(json);
  }

  static DateTime? _toDateTime(dynamic value) {
    if (value == null) {
      return null;
    }
    if (value is DateTime) {
      return value;
    }
    if (value is String && value.isNotEmpty) {
      return DateTime.tryParse(value);
    }
    return null;
  }
}
