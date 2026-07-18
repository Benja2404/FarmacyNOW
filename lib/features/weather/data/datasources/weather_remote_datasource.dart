import '../../../../core/network/api_client.dart';

class WeatherRemoteDataSource {
  final ApiClient apiClient;

  WeatherRemoteDataSource({required this.apiClient});

  Future<Map<String, dynamic>> getWeatherByCoordinates({
    required double latitude,
    required double longitude,
  }) async {
    final lat = latitude.toStringAsFixed(5);
    final lon = longitude.toStringAsFixed(5);
    final response = await apiClient.get(
      '/v1/clima/$lat/$lon',
    );

    final data = response.data;
    if (data is Map<String, dynamic>) {
      Map<String, dynamic> result;
      if (data['data'] is Map<String, dynamic>) {
        result = Map<String, dynamic>.from(data['data']);
      } else {
        result = Map<String, dynamic>.from(data);
      }

      return result;
    }

    throw Exception('Formato de respuesta inválido para clima actual');
  }

  Future<List<dynamic>> getWeatherForecast({
    required double latitude,
    required double longitude,
  }) async {
    final response = await apiClient.get(
      '/v1/clima/$latitude/$longitude',
    );

    final data = response.data;
    if (data is List) {
      return data;
    }
    if (data is Map<String, dynamic> && data['data'] is List) {
      return data['data'] as List<dynamic>;
    }

    throw Exception('Formato de respuesta inválido para pronóstico');
  }
}
