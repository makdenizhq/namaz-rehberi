import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geolocator/geolocator.dart';
import '../../core/theme/app_colors.dart';
import '../../logic/services/qibla_service.dart';

class MosqueFinderScreen extends StatefulWidget {
  const MosqueFinderScreen({super.key});

  @override
  State<MosqueFinderScreen> createState() => _MosqueFinderScreenState();
}

class _MosqueFinderScreenState extends State<MosqueFinderScreen> {
  GoogleMapController? _controller;
  Position? _currentPosition;
  final Set<Marker> _markers = {};

  @override
  void initState() {
    super.initState();
    _initMap();
  }

  Future<void> _initMap() async {
    final pos = await QiblaService.getCurrentLocation();
    setState(() {
      _currentPosition = pos;
      // Mock mosque data around current position
      _markers.add(
        Marker(
          markerId: const MarkerId('mosque_1'),
          position: LatLng(pos.latitude + 0.005, pos.longitude + 0.005),
          infoWindow: const InfoWindow(title: 'Merkez Camii', snippet: 'Uzaklık: 500m'),
          icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueGreen),
        ),
      );
      _markers.add(
        Marker(
          markerId: const MarkerId('mosque_2'),
          position: LatLng(pos.latitude - 0.003, pos.longitude - 0.002),
          infoWindow: const InfoWindow(title: 'Mahalle Mescidi', snippet: 'Uzaklık: 300m'),
          icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueGreen),
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('EN YAKIN CAMİLER')),
      body: _currentPosition == null
          ? const Center(child: CircularProgressIndicator(color: AppColors.primaryGold))
          : GoogleMap(
              initialCameraPosition: CameraPosition(
                target: LatLng(_currentPosition!.latitude, _currentPosition!.longitude),
                zoom: 15,
              ),
              markers: _markers,
              myLocationEnabled: true,
              onMapCreated: (controller) => _controller = controller,
            ),
    );
  }
}
