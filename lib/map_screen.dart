import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';

const String _mapTillerKey = String.fromEnvironment('MAPTILER_KEY');

// FCSIT UNIMAS Location
const LatLng _fcsit = LatLng(1.4686122401099126, 110.42891876311353);

class Hotel {
  const Hotel({required this.name, required this.position});
  final String name;
  final LatLng position;
}

class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  final _map = MapController();
  List<Hotel> _hotels = [];
  LatLng? _myPosition;
  bool _loadingHotels = true;

  @override
  void initState() {
    super.initState();
    _loadHotels();
  }

  Future<void> _loadHotels() async {
    try {
      final snap = await FirebaseFirestore.instance.collection('hotels').get();
      final list = <Hotel>[];
    for (final doc in snap.docs) {
      final data = doc.data();
      final lat = (data['latitude'] as num?)?.toDouble();
      final long = (data['longitude'] as num?)?.toDouble();
      if (lat == null || long == null) continue;
      list.add(Hotel(name: (data['name'] ?? 'Hotel') as String, 
      position: LatLng(lat, long),
      ));
    }  
    
    if (!mounted) return;
    setState(() {
      _hotels = list;
      _loadingHotels = false;
    });
    }
    catch (e) {
      if (!mounted) return;
      setState(() => _loadingHotels = false);
      _say('Could not load hotels: $e');
    }
  }

  void _say(String message) {
    ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _locateMe() async {
    final serviceOn = await Geolocator.isLocationServiceEnabled();
    if (!serviceOn) {
      _say('Location is turned off. Please try again.');
      return;
    }

    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.denied || permission == LocationPermission.deniedForever) {
      _say('Location permission denied. Please turn on allow location access in settings.');
      return;
    }

    try {
      final pos = await Geolocator.getCurrentPosition();
      final here = LatLng(pos.latitude, pos.longitude);
      if (!mounted) return;
      setState(() => _myPosition = here);
      _map.move(here,17);
      _showNearest(here);
    }
    catch(e) {
      _say('Could not get your location: $e');
    }
  }

  void _showNearest(LatLng here) {
    if (_hotels.isEmpty) {
      _say ('No hotels loaded.');
      return;
    }

    Hotel? nearest;
    double best = double.infinity;
    for(final a in _hotels) {
      final b = Geolocator.distanceBetween(
        here.latitude, here.longitude, a.position.latitude, a.position.longitude,);
        if (b < best) {
          best = b;
          nearest = a;
        }
    }

    final km = (best/1000).toStringAsFixed(1);
    _say('Nearest hotel: ${nearest!.name} ($km km away)');
  }

  @override
  Widget build(BuildContext context) {
    final tileURL = _mapTillerKey.isEmpty
    ? 'https://tile.openstreetmap.org/{z}/{x}/{y}.png'
    : 'https://api.maptiler.com/maps/streets-v2/{z}/{x}/{y}.png?key=$_mapTillerKey';

  return Scaffold(
    appBar: AppBar(title: const Text('Maps')),
    body: Stack(
      children: [
      FlutterMap(
        mapController: _map,
        options: const MapOptions(
          initialCenter: _fcsit,
          initialZoom: 17,
        ),
        children: [
          TileLayer(
          urlTemplate: tileURL,
          userAgentPackageName: 'com.example.hotel_reservation_app',
          ),
        MarkerLayer(
          markers: [
        for (final a in _hotels)
        Marker(
          point: a.position, 
          width: 44,
          height: 44,
          child: Tooltip(
          message: a.name,
          child: GestureDetector(
          onTap: () => _say(a.name),
          child: const Icon(Icons.hotel, color: Color.fromARGB(255, 235, 7, 193), size: 36),
          ),
        ),
      ),
        if (_myPosition != null)
        Marker(
          point: _myPosition!, 
          width: 48,
          height: 48,
          child: const Icon(Icons.my_location, color: Colors.blue, size: 32),
          ),
        ],
      ),
    ],
  ),
      if (_loadingHotels)
      const Positioned(
        top: 12,
        left: 0,
        right: 0,
        child: Center(child: CircularProgressIndicator()),
        ),
      ],
    ),
    floatingActionButton: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
      FloatingActionButton.small(
        heroTag: 'centre',
        tooltip: 'Centre on FCSIT',
        onPressed: () => _map.move(_fcsit,14),
        child: const Icon(Icons.school),
        ),
      const SizedBox(height: 12),
        FloatingActionButton.extended(
          heroTag: 'locate',
          tooltip: 'Locate me',
          onPressed: _locateMe,
          icon: const Icon(Icons.my_location),
          label: const Text('Locate me'),
          ),
        ],
      ),
    );  
  }
}
