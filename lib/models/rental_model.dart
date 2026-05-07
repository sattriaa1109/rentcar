import 'car_model.dart';
import 'user_model.dart';

class Rental {
  final int id;
  final int userId;
  final int carId;
  final String startDate;
  final String endDate;
  final int totalDays;
  final double totalPrice;
  final String status;
  final String? notes;
  final String createdAt;
  final Car? car;
  final User? user;

  Rental({
    required this.id,
    required this.userId,
    required this.carId,
    required this.startDate,
    required this.endDate,
    required this.totalDays,
    required this.totalPrice,
    required this.status,
    this.notes,
    required this.createdAt,
    this.car,
    this.user,
  });

  factory Rental.fromJson(Map<String, dynamic> json) {
    return Rental(
      id: json['id'] ?? 0,
      userId: json['user_id'] ?? 0,
      carId: json['car_id'] ?? 0,
      startDate: json['start_date'] ?? '',
      endDate: json['end_date'] ?? '',
      totalDays: json['total_days'] ?? 0,
      totalPrice: (json['total_price'] ?? 0).toDouble(),
      status: json['status'] ?? 'pending',
      notes: json['notes'],
      createdAt: json['created_at'] ?? '',
      car: json['car'] != null ? Car.fromJson(json['car']) : null,
      user: json['user'] != null ? User.fromJson(json['user']) : null,
    );
  }

  String get statusLabel {
    switch (status) {
      case 'pending': return 'Menunggu';
      case 'confirmed': return 'Dikonfirmasi';
      case 'ongoing': return 'Berlangsung';
      case 'completed': return 'Selesai';
      case 'cancelled': return 'Dibatalkan';
      default: return status;
    }
  }

  bool get canCancel => status == 'pending' || status == 'confirmed';
}

class DashboardStats {
  final int totalUsers;
  final int totalCars;
  final int totalRentals;
  final double totalRevenue;
  final int availableCars;
  final int pendingRentals;

  DashboardStats({
    required this.totalUsers,
    required this.totalCars,
    required this.totalRentals,
    required this.totalRevenue,
    required this.availableCars,
    required this.pendingRentals,
  });

  factory DashboardStats.fromJson(Map<String, dynamic> json) {
    return DashboardStats(
      totalUsers: json['total_users'] ?? 0,
      totalCars: json['total_cars'] ?? 0,
      totalRentals: json['total_rentals'] ?? 0,
      totalRevenue: (json['total_revenue'] ?? 0).toDouble(),
      availableCars: json['available_cars'] ?? 0,
      pendingRentals: json['pending_rentals'] ?? 0,
    );
  }
}
