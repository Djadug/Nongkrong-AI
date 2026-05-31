import 'package:dio/dio.dart';
import 'package:geolocator/geolocator.dart';

import '../../../core/constants/app_strings.dart';
import '../domain/place_suggestion.dart';

class PlaceService {
  final Dio _dio = Dio();

  Future<Position> getCurrentPosition() async {
    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied || permission == LocationPermission.deniedForever) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied || permission == LocationPermission.deniedForever) {
        throw Exception('Izin lokasi ditolak.');
      }
    }
    return await Geolocator.getCurrentPosition(locationSettings: const LocationSettings(accuracy: LocationAccuracy.best));
  }

  Future<List<PlaceSuggestion>> fetchNearbyPlaces(Position position) async {
    if (AppStrings.googleMapsApiKey.isEmpty) {
      return _fallbackSuggestions(position);
    }

    final response = await _dio.get('https://maps.googleapis.com/maps/api/place/textsearch/json', queryParameters: {
      'query': 'coffee shop near ${position.latitude},${position.longitude}',
      'language': 'id',
      'key': AppStrings.googleMapsApiKey,
    });

    if ((response.data['status'] as String?) != 'OK') {
      return _fallbackSuggestions(position);
    }

    final results = response.data['results'] as List<dynamic>;
    return results.map((place) {
      final map = Map<String, dynamic>.from(place as Map<String, dynamic>);
      map['apiKey'] = AppStrings.googleMapsApiKey;
      return PlaceSuggestion.fromMap(map);
    }).toList();
  }

  List<PlaceSuggestion> _fallbackSuggestions(Position position) {
    return [
      PlaceSuggestion(
        id: 'anomali-coffee',
        name: 'Anomali Coffee Menteng',
        address: 'Jl. HOS Cokroaminoto No. 77, Jakarta Pusat',
        rating: 4.5,
        priceLevel: 2,
        photoUrl: 'https://images.unsplash.com/photo-1511920170033-f8396924c348?auto=format&fit=crop&w=800&q=80',
        latitude: position.latitude + 0.0012,
        longitude: position.longitude + 0.0015,
        menu: [
          MenuItem(name: 'Signature Kopi Tubruk', price: 26000),
          MenuItem(name: 'Cold Brew', price: 34000),
          MenuItem(name: 'Blueberry Cheesecake', price: 42000),
        ],
      ),
      PlaceSuggestion(
        id: 'tanamera-coffee',
        name: 'Tanamera Coffee',
        address: 'Jl. Senopati No. 22, Jakarta Selatan',
        rating: 4.6,
        priceLevel: 3,
        photoUrl: 'https://images.unsplash.com/photo-1517248135467-4c7edcad34c4?auto=format&fit=crop&w=800&q=80',
        latitude: position.latitude + 0.0035,
        longitude: position.longitude - 0.0022,
        menu: [
          MenuItem(name: 'Americano', price: 28000),
          MenuItem(name: 'Iced Latte', price: 33000),
          MenuItem(name: 'Scrambled Egg Toast', price: 45000),
        ],
      ),
      PlaceSuggestion(
        id: 'sate-taichan',
        name: 'Sate Taichan Bang Jali',
        address: 'Jl. Blora No. 3, Jakarta Pusat',
        rating: 4.3,
        priceLevel: 1,
        photoUrl: 'https://images.unsplash.com/photo-1551782450-a2132b4ba21d?auto=format&fit=crop&w=800&q=80',
        latitude: position.latitude - 0.0025,
        longitude: position.longitude + 0.0030,
        menu: [
          MenuItem(name: 'Sate Taichan 10 tusuk', price: 28000),
          MenuItem(name: 'Es Jeruk', price: 14000),
          MenuItem(name: 'Nasi Uduk', price: 15000),
        ],
      ),
    ];
  }
}
