import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:geolocator/geolocator.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../location/domain/entities/location.dart';
import '../../../location/presentation/bloc/location_bloc.dart';
import '../../../weather/domain/entities/weather.dart';
import '../../../weather/presentation/bloc/weather_bloc.dart';
import '../bloc/pharmacy_bloc.dart';
import 'pharmacy_detail_screen.dart';
import '../../../location/presentation/pages/map_screen.dart';
import '../../../auth/presentation/pages/profile_screen.dart';
import 'package:pharmacies_app/config/routes/app_routes.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;
  bool _locationStreamStarted = false;
  LocationEntity? _lastFetchLocation;
  final MapController _mapController = MapController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<LocationBloc>().add(const RequestLocationPermissionEvent());
    });
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<LocationBloc, LocationState>(
      listener: (context, state) {
        if (state is LocationInitial) {
          context.read<LocationBloc>().add(const GetCurrentLocationEvent());
          return;
        }

        LocationEntity? location;
        if (state is LocationLoaded) {
          location = state.location;
        } else if (state is LocationStreamUpdated) {
          location = state.location;
        }

        if (location == null) {
          return;
        }

        if (!_locationStreamStarted) {
          _locationStreamStarted = true;
          context.read<LocationBloc>().add(const StartLocationStreamEvent());
        }

        final shouldUpdate = _lastFetchLocation == null ||
            Geolocator.distanceBetween(
                  _lastFetchLocation!.latitude,
                  _lastFetchLocation!.longitude,
                  location.latitude,
                  location.longitude,
                ) >
                500;

        if (shouldUpdate) {
          _lastFetchLocation = location;
          
          // Sync map center
          _mapController.move(LatLng(location.latitude, location.longitude), 15);

          context.read<PharmacyBloc>().add(
                GetPharmaciesOnDutyEvent(
                  latitude: location.latitude,
                  longitude: location.longitude,
                ),
              );

          context.read<WeatherBloc>().add(
                GetWeatherEvent(
                  latitude: location.latitude,
                  longitude: location.longitude,
                ),
              );
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Farmacias Cercanas'),
          centerTitle: true,
          actions: [
            IconButton(
              onPressed: () {
                context.read<AuthBloc>().add(const SignOutEvent());
              },
              icon: const Icon(Icons.logout),
            ),
          ],
        ),
        body: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: BlocBuilder<LocationBloc, LocationState>(
                      builder: (context, state) {
                        final location = _extractLocation(state);
                        String? address;
                        if (state is LocationLoaded) address = state.address;
                        if (state is LocationStreamUpdated) address = state.address;

                        final locationText = address ??
                            (location == null
                                ? _locationMessage(state)
                                : 'Lat: ${location.latitude.toStringAsFixed(5)}, '
                                    'Lng: ${location.longitude.toStringAsFixed(5)}');

                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Row(
                                  children: [
                                    const Icon(Icons.location_on, color: Colors.red),
                                    const SizedBox(width: 8),
                                    Text(
                                      'Mi Ubicación',
                                      style: Theme.of(context).textTheme.titleMedium,
                                    ),
                                  ],
                                ),
                                if (location != null)
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                    decoration: BoxDecoration(
                                      color: Colors.grey.shade200,
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Text(
                                      '${location.latitude.toStringAsFixed(4)}, ${location.longitude.toStringAsFixed(4)}',
                                      style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold),
                                    ),
                                  ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            if (location != null)
                              Container(
                                height: 150,
                                margin: const EdgeInsets.symmetric(vertical: 8),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(color: Colors.grey.shade300),
                                ),
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(12),
                                  child: FlutterMap(
                                    mapController: _mapController,
                                    options: MapOptions(
                                      initialCenter: LatLng(location.latitude, location.longitude),
                                      initialZoom: 15,
                                    ),
                                    children: [
                                      TileLayer(
                                        urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                                        userAgentPackageName: 'com.example.pharmacies_app',
                                      ),
                                      MarkerLayer(
                                        markers: [
                                          Marker(
                                            point: LatLng(location.latitude, location.longitude),
                                            width: 40,
                                            height: 40,
                                            child: const Icon(
                                              Icons.location_on,
                                              color: Colors.red,
                                              size: 30,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              )
                            else
                              Text(
                                locationText,
                                style: const TextStyle(fontSize: 14),
                              ),
                            const SizedBox(height: 8),
                            ElevatedButton.icon(
                              icon: const Icon(Icons.my_location),
                              label: const Text('Actualizar ubicación'),
                              onPressed: () {
                                context
                                    .read<LocationBloc>()
                                    .add(const GetCurrentLocationEvent());
                              },
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                Text(
                  'Clima Local',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 12),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: BlocBuilder<WeatherBloc, WeatherState>(
                      builder: (context, state) {
                        if (state is WeatherLoaded) {
                          return _WeatherCard(weather: state.weather);
                        }
                        if (state is WeatherError) {
                          return Text(state.message);
                        }
                        return const SizedBox(
                          height: 52,
                          child: Center(child: CircularProgressIndicator()),
                        );
                      },
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                Text(
                  'Farmacias de Turno',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 12),
                BlocBuilder<PharmacyBloc, PharmacyState>(
                  builder: (context, state) {
                    if (state is PharmacyLoading) {
                      return const Padding(
                        padding: EdgeInsets.symmetric(vertical: 24),
                        child: Center(child: CircularProgressIndicator()),
                      );
                    }

                    if (state is PharmacyError) {
                      return Text(state.message);
                    }

                    if (state is PharmacyLoaded) {
                      if (state.pharmacies.isEmpty) {
                        return const Text('No se encontraron farmacias de turno.');
                      }

                      return ListView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: state.pharmacies.length,
                        itemBuilder: (context, index) {
                          final pharmacy = state.pharmacies[index];
                          return Card(
                            margin: const EdgeInsets.only(bottom: 12),
                            child: ListTile(
                              leading: const Icon(Icons.local_pharmacy),
                              title: Text(pharmacy.name),
                              subtitle: Text(
                                '${pharmacy.distance.toStringAsFixed(2)} km • ${pharmacy.schedule}',
                              ),
                              trailing: const Icon(Icons.arrow_forward_ios),
                              onTap: () {
                                Navigator.pushNamed(
                                  context,
                                  AppRoutes.pharmacyDetails,
                                  arguments: pharmacy,
                                );
                              },
                            ),
                          );
                        },
                      );
                    }

                    return const SizedBox.shrink();
                  },
                ),
              ],
            ),
          ),
        ),
        bottomNavigationBar: BottomNavigationBar(
          currentIndex: _selectedIndex,
          onTap: (index) {
            setState(() => _selectedIndex = index);
            if (index == 0) {
              Navigator.pushNamed(context, AppRoutes.map);
            } else if (index == 2) {
              Navigator.pushNamed(context, AppRoutes.profile);
            }
          },
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.map),
              label: 'Mapa',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.list),
              label: 'Lista',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.person),
              label: 'Perfil',
            ),
          ],
        ),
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

  String _locationMessage(LocationState state) {
    if (state is LocationPermissionDenied) {
      return 'Permiso de ubicación denegado';
    }
    if (state is LocationError && state.message.isNotEmpty) {
      return state.message;
    }
    return 'Ubicación no disponible';
  }
}

class _WeatherCard extends StatelessWidget {
  final WeatherEntity weather;

  const _WeatherCard({required this.weather});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Icon(Icons.cloud, size: 40, color: Colors.blue),
        const SizedBox(width: 16),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(weather.description),
            Text(
              '${weather.temperature.toStringAsFixed(1)}°C',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
          ],
        ),
      ],
    );
  }
}
