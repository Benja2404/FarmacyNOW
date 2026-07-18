import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import '../../../pharmacies/presentation/bloc/pharmacy_bloc.dart';
import '../../domain/entities/location.dart';
import '../bloc/location_bloc.dart';

class MapScreen extends StatefulWidget {
  const MapScreen({Key? key}) : super(key: key);

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  final MapController _mapController = MapController();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<LocationBloc, LocationState>(
      builder: (context, locationState) {
        final location = _extractLocation(locationState);
        
        return Scaffold(
          appBar: AppBar(
            title: const Text('Mapa'),
          ),
          body: location == null
              ? const Center(child: CircularProgressIndicator())
              : BlocBuilder<PharmacyBloc, PharmacyState>(
                  builder: (context, pharmacyState) {
                    final markers = <Marker>[
                      Marker(
                        point: LatLng(location.latitude, location.longitude),
                        width: 40,
                        height: 40,
                        child: const Icon(
                          Icons.my_location,
                          color: Colors.blue,
                          size: 30,
                        ),
                      ),
                    ];

                    if (pharmacyState is PharmacyLoaded) {
                      for (final pharmacy in pharmacyState.pharmacies) {
                        markers.add(
                          Marker(
                            point: LatLng(pharmacy.latitude, pharmacy.longitude),
                            width: 40,
                            height: 40,
                            child: GestureDetector(
                              onTap: () {
                                _showPharmacyInfo(context, pharmacy.name, pharmacy.distance);
                              },
                              child: const Icon(
                                Icons.location_on,
                                color: Colors.red,
                                size: 30,
                              ),
                            ),
                          ),
                        );
                      }
                    }

                    return FlutterMap(
                      mapController: _mapController,
                      options: MapOptions(
                        initialCenter: LatLng(location.latitude, location.longitude),
                        initialZoom: 14,
                      ),
                      children: [
                        TileLayer(
                          urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                          userAgentPackageName: 'com.example.pharmacies_app',
                        ),
                        MarkerLayer(markers: markers),
                        RichAttributionWidget(
                          attributions: [
                            TextSourceAttribution(
                              'OpenStreetMap contributors',
                              onTap: () {},
                            ),
                          ],
                        ),
                      ],
                    );
                  },
                ),
          floatingActionButton: location == null
              ? null
              : FloatingActionButton(
                  onPressed: () {
                    _mapController.move(
                      LatLng(location.latitude, location.longitude),
                      14,
                    );
                  },
                  child: const Icon(Icons.my_location),
                ),
        );
      },
    );
  }

  void _showPharmacyInfo(BuildContext context, String name, double distance) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$name - ${distance.toStringAsFixed(2)} km'),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  LocationEntity? _extractLocation(LocationState state) {
    if (state is LocationLoaded) {
      return state.location;
    }
    if (state is LocationStreamUpdated) {
      return state.location;
    }
    return null;
  }
}
