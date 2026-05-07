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
    if (imageUrl != null && imageUrl!.isNotEmpty) {
      if (imageUrl!.startsWith('http')) return imageUrl!;
      return 'http://localhost:8081$imageUrl';
    }
    // Fallback gambar per merek dari Unsplash
    return _brandImageUrl;
  }

  String get _brandImageUrl {
    switch (brand.toLowerCase()) {
      case 'toyota':
        return 'https://images.unsplash.com/photo-1621007947382-bb3c3994e3fb?w=600&q=80';
      case 'honda':
        return 'https://images.unsplash.com/photo-1606664515524-ed2f786a0bd6?w=600&q=80';
      case 'mitsubishi':
        return 'https://images.unsplash.com/photo-1533473359331-0135ef1b58bf?w=600&q=80';
      case 'suzuki':
        return 'https://images.unsplash.com/photo-1609521263047-f8f205293f24?w=600&q=80';
      case 'daihatsu':
        return 'https://images.unsplash.com/photo-1552519507-da3b142c6e3d?w=600&q=80';
      case 'nissan':
        return 'https://images.unsplash.com/photo-1580273916550-e323be2ae537?w=600&q=80';
      case 'bmw':
        return 'https://images.unsplash.com/photo-1555215695-3004980ad54e?w=600&q=80';
      case 'mercedes':
      case 'mercedes-benz':
        return 'https://images.unsplash.com/photo-1618843479313-40f8afb4b4d8?w=600&q=80';
      default:
        return 'https://images.unsplash.com/photo-1494976388531-d1058494cdd8?w=600&q=80';
    }
  }

  bool get hasRealImage => imageUrl != null && imageUrl!.isNotEmpty;
}
