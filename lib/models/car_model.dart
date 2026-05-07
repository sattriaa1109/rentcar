class Car {
  final int id;
  final String name;
  final String brand;
  final double pricePerDay;
  final bool isAvailable;
  final String? imageUrl;
  final String? description;
  final String transmission;
  final int seats;
  final int? year;
  final String? licensePlate;
  final String createdAt;

  Car({
    required this.id,
    required this.name,
    required this.brand,
    required this.pricePerDay,
    required this.isAvailable,
    this.imageUrl,
    this.description,
    required this.transmission,
    required this.seats,
    this.year,
    this.licensePlate,
    required this.createdAt,
  });

  factory Car.fromJson(Map<String, dynamic> json) {
    return Car(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      brand: json['brand'] ?? '',
      pricePerDay: (json['price_per_day'] ?? 0).toDouble(),
      isAvailable: json['is_available'] ?? true,
      imageUrl: json['image_url'],
      description: json['description'],
      transmission: json['transmission'] ?? 'Manual',
      seats: json['seats'] ?? 5,
      year: json['year'],
      licensePlate: json['license_plate'],
      createdAt: json['created_at'] ?? '',
    );
  }

  String get fullImageUrl {
    if (imageUrl == null || imageUrl!.isEmpty) return '';
    if (imageUrl!.startsWith('http')) return imageUrl!;
    final base = 'http://10.0.2.2:8080';
    return '$base$imageUrl';
  }
}
