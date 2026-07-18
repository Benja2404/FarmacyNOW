import '../../domain/entities/pharmacy.dart';

class PharmacyModel extends PharmacyEntity {
  const PharmacyModel({
    required super.id,
    required super.name,
    required super.address,
    required super.latitude,
    required super.longitude,
    required super.distance,
    required super.phone,
    super.website,
    required super.isOnDuty,
    required super.schedule,
    super.dutyStartTime,
    super.dutyEndTime,
  });

  factory PharmacyModel.fromJson(Map<String, dynamic> json) {
    return PharmacyModel(
      id: (json['tienda'] ?? json['id'] ?? '').toString(),
      name: (json['nombre'] ?? json['name'] ?? 'Farmacia').toString(),
      address: (json['direccion'] ?? json['address'] ?? '').toString(),
      latitude: _toDouble(json['latitude'] ?? json['latitud'] ?? json['lat']),
      longitude: _toDouble(json['longitude'] ?? json['longitud'] ?? json['lng'] ?? json['lon']),
      distance: _toDouble(json['distance'] ?? 0),
      phone: _toPhoneString(json['telefono'] ?? json['phone']),
      website: _toNullableString(json['website']),
      isOnDuty: _toBool(json['isOnDuty'] ?? json['is_on_duty'] ?? true),
      schedule: _buildSchedule(json),
      dutyStartTime: _toDateTime(json['dutyStartTime'] ?? json['duty_start_time']),
      dutyEndTime: _toDateTime(json['dutyEndTime'] ?? json['duty_end_time']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'address': address,
      'latitude': latitude,
      'longitude': longitude,
      'distance': distance,
      'phone': phone,
      'website': website,
      'isOnDuty': isOnDuty,
      'schedule': schedule,
      'dutyStartTime': dutyStartTime?.toIso8601String(),
      'dutyEndTime': dutyEndTime?.toIso8601String(),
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

  static bool _toBool(dynamic value) {
    if (value is bool) {
      return value;
    }
    if (value is num) {
      return value != 0;
    }
    if (value is String) {
      final normalized = value.toLowerCase();
      return normalized == 'true' || normalized == '1' || normalized == 'si';
    }
    return false;
  }

  static String? _toNullableString(dynamic value) {
    if (value == null) {
      return null;
    }

    final text = value.toString().trim();
    if (text.isEmpty) {
      return null;
    }

    return text;
  }

  static String _toPhoneString(dynamic value) {
    if (value == null) {
      return '';
    }
    if (value is int || value is num) {
      return value.toString();
    }
    return value.toString();
  }

  static String _buildSchedule(Map<String, dynamic> json) {
    final opening = (json['apertura_normal'] ?? '').toString().trim();
    final closing = (json['cierre_normal'] ?? '').toString().trim();

    if (opening.isEmpty && closing.isEmpty) {
      return (json['schedule'] ?? json['horario'] ?? '').toString();
    }

    if (opening.isEmpty || closing.isEmpty) {
      return opening.isEmpty ? closing : opening;
    }

    return '$opening - $closing';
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
