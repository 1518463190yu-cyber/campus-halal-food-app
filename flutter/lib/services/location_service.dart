/// location_service.dart
/// Handles device location, geocoding, and Google Maps integration.
/// Provides campus detection, distance calculation, and map navigation.

import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../utils/constants.dart';

class LocationService {
  static final LocationService _instance = LocationService._();
  factory LocationService() => _instance;
  LocationService._();

  Position? _currentPosition;
  String _currentAddress = '';

  Position? get currentPosition => _currentPosition;
  String get currentAddress => _currentAddress;

  // Google Maps API Key (replace with your actual key)
  static const String googleMapsApiKey = 'AIzaSyYOUR_GOOGLE_MAPS_API_KEY';

  // ---------------------------------------------------------------------------
  // Check & Request Location Permission
  // ---------------------------------------------------------------------------
  Future<bool> checkPermission() async {
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      return false;
    }

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        return false;
      }
    }
    if (permission == LocationPermission.deniedForever) {
      return false;
    }
    return true;
  }

  // ---------------------------------------------------------------------------
  // Get Current Location
  // ---------------------------------------------------------------------------
  Future<Position?> getCurrentLocation() async {
    try {
      final hasPermission = await checkPermission();
      if (!hasPermission) return null;

      _currentPosition = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
        timeLimit: const Duration(seconds: 10),
      );

      await _updateAddress();
      return _currentPosition;
    } catch (e) {
      return null;
    }
  }

  // ---------------------------------------------------------------------------
  // Update Address from Coordinates
  // ---------------------------------------------------------------------------
  Future<void> _updateAddress() async {
    if (_currentPosition == null) return;

    try {
      final placemarks = await placemarkFromCoordinates(
        _currentPosition!.latitude,
        _currentPosition!.longitude,
      );

      if (placemarks.isNotEmpty) {
        final p = placemarks.first;
        _currentAddress = [
          p.name,
          p.subLocality,
          p.locality,
          p.administrativeArea,
          p.postalCode,
        ].where((e) => e != null && e.isNotEmpty).join(', ');
      }
    } catch (e) {
      _currentAddress = '';
    }
  }

  // ---------------------------------------------------------------------------
  // Get Address from Coordinates
  // ---------------------------------------------------------------------------
  Future<String> getAddressFromLatLng(double lat, double lng) async {
    try {
      final placemarks = await placemarkFromCoordinates(lat, lng);
      if (placemarks.isNotEmpty) {
        final p = placemarks.first;
        return [
          p.name,
          p.subLocality,
          p.locality,
          p.administrativeArea,
        ].where((e) => e != null && e.isNotEmpty).join(', ');
      }
    } catch (e) {
      return 'Address not available';
    }
    return 'Address not available';
  }

  // ---------------------------------------------------------------------------
  // Get Coordinates from Address
  // ---------------------------------------------------------------------------
  Future<LatLng?> getLatLngFromAddress(String address) async {
    try {
      final locations = await locationFromAddress(address);
      if (locations.isNotEmpty) {
        return LatLng(locations.first.latitude, locations.first.longitude);
      }
    } catch (e) {
      return null;
    }
    return null;
  }

  // ---------------------------------------------------------------------------
  // Calculate Distance (in meters)
  // ---------------------------------------------------------------------------
  double calculateDistance({
    required double startLat,
    required double startLng,
    required double endLat,
    required double endLng,
  }) {
    return Geolocator.distanceBetween(startLat, startLng, endLat, endLng);
  }

  /// Returns formatted distance string (e.g., "320 m" or "1.5 km")
  String formatDistance(double meters) {
    if (meters < 1000) {
      return '${meters.round()} m';
    } else {
      return '${(meters / 1000).toStringAsFixed(1)} km';
    }
  }

  // ---------------------------------------------------------------------------
  // Detect Nearest Campus
  // ---------------------------------------------------------------------------
  Map<String, dynamic>? detectNearestCampus() {
    if (_currentPosition == null) return null;

    double minDistance = double.infinity;
    Map<String, dynamic>? nearest;

    for (final campus in Campuses.campuses) {
      final distance = Geolocator.distanceBetween(
        _currentPosition!.latitude,
        _currentPosition!.longitude,
        campus['lat'] as double,
        campus['lng'] as double,
      );
      if (distance < minDistance) {
        minDistance = distance;
        nearest = campus;
        nearest!['distance'] = distance;
      }
    }
    return nearest;
  }

  // ---------------------------------------------------------------------------
  // Generate Google Maps URL for Navigation
  // ---------------------------------------------------------------------------
  String getNavigationUrl(double destLat, double destLng) {
    final origin = _currentPosition != null
        ? '${_currentPosition!.latitude},${_currentPosition!.longitude}'
        : '';
    if (origin.isNotEmpty) {
      return 'https://www.google.com/maps/dir/?api=1&origin=$origin&destination=$destLat,$destLng&travelmode=walking';
    }
    return 'https://www.google.com/maps/search/?api=1&query=$destLat,$destLng';
  }

  // ---------------------------------------------------------------------------
  // Generate Static Map URL
  // ---------------------------------------------------------------------------
  String getStaticMapUrl({
    required double lat,
    required double lng,
    int width = 400,
    int height = 200,
    int zoom = 15,
  }) {
    return 'https://maps.googleapis.com/maps/api/staticmap'
        '?center=$lat,$lng'
        '&zoom=$zoom'
        '&size=${width}x$height'
        '&markers=color:0x0B8457%7C$lat,$lng'
        '&key=$googleMapsApiKey';
  }

  // ---------------------------------------------------------------------------
  // Create Map Markers
  // ---------------------------------------------------------------------------
  Set<Marker> createMarkers({
    required List<Map<String, dynamic>> locations,
    Function(String)? onTap,
  }) {
    final markers = <Marker>{};
    for (final loc in locations) {
      final markerId = loc['id'] as String;
      markers.add(
        Marker(
          markerId: MarkerId(markerId),
          position: LatLng(loc['lat'] as double, loc['lng'] as double),
          infoWindow: InfoWindow(
            title: loc['name'] as String,
            snippet: loc['snippet'] as String?,
          ),
          onTap: onTap != null ? () => onTap(markerId) : null,
        ),
      );
    }
    return markers;
  }

  // ---------------------------------------------------------------------------
  // Create Camera Position
  // ---------------------------------------------------------------------------
  CameraPosition getCameraPosition({
    required double lat,
    required double lng,
    double zoom = 14,
  }) {
    return CameraPosition(
      target: LatLng(lat, lng),
      zoom: zoom,
    );
  }
}
