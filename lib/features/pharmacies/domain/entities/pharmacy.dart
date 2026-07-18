import 'package:equatable/equatable.dart';

class PharmacyEntity extends Equatable {
  final String id;
  final String name;
  final String address;
  final double latitude;
  final double longitude;
  final double distance; // en km
  final String phone;
  final String? website;
  final bool isOnDuty;
  final String schedule;
  final DateTime? dutyStartTime;
  final DateTime? dutyEndTime;

  const PharmacyEntity({
    required this.id,
    required this.name,
    required this.address,
    required this.latitude,
    required this.longitude,
    required this.distance,
    required this.phone,
    this.website,
    required this.isOnDuty,
    required this.schedule,
    this.dutyStartTime,
    this.dutyEndTime,
  });

  @override
  List<Object?> get props => [
        id,
        name,
        address,
        latitude,
        longitude,
        distance,
        phone,
        website,
        isOnDuty,
        schedule,
        dutyStartTime,
        dutyEndTime,
      ];
}
