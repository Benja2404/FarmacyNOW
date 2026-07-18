import '../../../../core/network/api_client.dart';

class PharmacyRemoteDataSource {
  final ApiClient apiClient;

  PharmacyRemoteDataSource({required this.apiClient});

  Future<Map<String, dynamic>> getNearbyPharmacy({
    required double latitude,
    required double longitude,
  }) async {
    final lat = latitude.toStringAsFixed(5);
    final lon = longitude.toStringAsFixed(5);
    final response = await apiClient.get(
      '/v1/farmacias/$lat/$lon',
    );

    final data = response.data;
    if (data is Map<String, dynamic>) {
      if (data['data'] is Map<String, dynamic>) {
        return data['data'] as Map<String, dynamic>;
      }

      return data;
    }

    throw Exception('Formato de respuesta inválido para farmacia');
  }

  Future<Map<String, dynamic>> getPharmacyDetails(String pharmacyId) async {
    final response = await apiClient.get('/v1/farmacias/$pharmacyId');

    final data = response.data;
    if (data is Map<String, dynamic> && data['data'] is Map<String, dynamic>) {
      return data['data'] as Map<String, dynamic>;
    }
    if (data is Map<String, dynamic>) {
      return data;
    }

    throw Exception('Formato de respuesta inválido para detalle de farmacia');
  }
}
