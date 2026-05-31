class MenuItem {
  final String name;
  final int price;

  MenuItem({required this.name, required this.price});
}

class PlaceSuggestion {
  final String id;
  final String name;
  final String address;
  final double rating;
  final int priceLevel;
  final String photoUrl;
  final double latitude;
  final double longitude;
  final List<MenuItem> menu;

  PlaceSuggestion({
    required this.id,
    required this.name,
    required this.address,
    required this.rating,
    required this.priceLevel,
    required this.photoUrl,
    required this.latitude,
    required this.longitude,
    required this.menu,
  });

  factory PlaceSuggestion.fromMap(Map<String, dynamic> json) {
    final photos = json['photos'] as List<dynamic>?;
    final photoReference = photos != null && photos.isNotEmpty ? photos.first['photo_reference'] as String? : null;
    final photoUrl = photoReference != null && photoReference.isNotEmpty
        ? 'https://maps.googleapis.com/maps/api/place/photo?maxwidth=800&photoreference=$photoReference&key=${json['apiKey']}'
        : 'https://images.unsplash.com/photo-1532634726-8b9fb99825b8?auto=format&fit=crop&w=800&q=80';

    final location = json['geometry']?['location'];
    return PlaceSuggestion(
      id: json['place_id'] as String? ?? json['id'] as String? ?? 'unknown',
      name: json['name'] as String? ?? 'Tempat Nongkrong',
      address: json['formatted_address'] as String? ?? json['vicinity'] as String? ?? '',
      rating: (json['rating'] != null) ? (json['rating'] as num).toDouble() : 4.4,
      priceLevel: json['price_level'] as int? ?? 2,
      photoUrl: photoUrl,
      latitude: location != null ? (location['lat'] as num).toDouble() : 0.0,
      longitude: location != null ? (location['lng'] as num).toDouble() : 0.0,
      menu: _buildMenu(json['name'] as String? ?? 'Tempat Nongkrong'),
    );
  }

  static List<MenuItem> _buildMenu(String placeName) {
    if (placeName.toLowerCase().contains('coffee') || placeName.toLowerCase().contains('kopi')) {
      return [
        MenuItem(name: 'Espresso', price: 25000),
        MenuItem(name: 'Cappuccino', price: 35000),
        MenuItem(name: 'Latte', price: 32000),
        MenuItem(name: 'Pisang Goreng', price: 22000),
      ];
    }
    return [
      MenuItem(name: 'Nasi Goreng Spesial', price: 42000),
      MenuItem(name: 'Ayam Geprek', price: 38000),
      MenuItem(name: 'Es Teh Manis', price: 12000),
      MenuItem(name: 'Sate Taichan', price: 28000),
    ];
  }
}
