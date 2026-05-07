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
  final String? paymentMethod;
  final String? paymentProof;
  final String? rejectionReason;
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
    this.paymentMethod,
    this.paymentProof,
    this.rejectionReason,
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
      paymentMethod: json['payment_method'],
      paymentProof: json['payment_proof'],
      rejectionReason: json['rejection_reason'],
      createdAt: json['created_at'] ?? '',
      car: json['car'] != null ? Car.fromJson(json['car']) : null,
      user: json['user'] != null ? User.fromJson(json['user']) : null,
    );
  }

  String get statusLabel {
    switch (status) {
      case 'pending': return 'Menunggu Pembayaran';
      case 'waiting_payment': return 'Verifikasi Admin';
      case 'confirmed': return 'Dikonfirmasi';
      case 'ongoing': return 'Berlangsung';
      case 'completed': return 'Selesai';
      case 'cancelled': return 'Dibatalkan';
      default: return status;
    }
  }

  String get paymentMethodLabel {
    switch (paymentMethod) {
      case 'qris': return 'QRIS';
      case 'transfer': return 'Transfer Bank';
      case 'cash': return 'Bayar Tunai';
      default: return paymentMethod ?? '-';
    }
  }

  bool get needsPayment => status == 'pending';
  bool get waitingReview => status == 'waiting_payment';
  bool get canCancel => status == 'pending' || status == 'waiting_payment';
}

class DashboardStats {
  final int totalUsers;
  final int totalCars;
  final int totalRentals;
  final double totalRevenue;
  final int availableCars;
  final int pendingRentals;
  final int activeRentals;
  final List<TopCar> topRentedCars;
  final List<StatusDist> rentalStatusDist;

  DashboardStats({
    required this.totalUsers,
    required this.totalCars,
    required this.totalRentals,
    required this.totalRevenue,
    required this.availableCars,
    required this.pendingRentals,
    required this.activeRentals,
    required this.topRentedCars,
    required this.rentalStatusDist,
  });

  factory DashboardStats.fromJson(Map<String, dynamic> json) {
    return DashboardStats(
      totalUsers: json['total_users'] ?? 0,
      totalCars: json['total_cars'] ?? 0,
      totalRentals: json['total_rentals'] ?? 0,
      totalRevenue: (json['total_revenue'] ?? 0).toDouble(),
      availableCars: json['available_cars'] ?? 0,
      pendingRentals: json['pending_rentals'] ?? 0,
      activeRentals: json['active_rentals'] ?? 0,
      topRentedCars: json['top_rented_cars'] != null
          ? (json['top_rented_cars'] as List).map((e) => TopCar.fromJson(e)).toList()
          : [],
      rentalStatusDist: json['rental_status_distribution'] != null
          ? (json['rental_status_distribution'] as List).map((e) => StatusDist.fromJson(e)).toList()
          : [],
    );
  }
}

class TopCar {
  final int carId;
  final String carName;
  final String brand;
  final int totalRented;
  final double totalRevenue;

  TopCar({
    required this.carId,
    required this.carName,
    required this.brand,
    required this.totalRented,
    required this.totalRevenue,
  });

  factory TopCar.fromJson(Map<String, dynamic> json) {
    return TopCar(
      carId: json['car_id'] ?? 0,
      carName: json['car_name'] ?? '',
      brand: json['brand'] ?? '',
      totalRented: json['total_rented'] ?? 0,
      totalRevenue: (json['total_revenue'] ?? 0).toDouble(),
    );
  }
}

class StatusDist {
  final String status;
  final int count;

  StatusDist({required this.status, required this.count});

  factory StatusDist.fromJson(Map<String, dynamic> json) {
    return StatusDist(
      status: json['status'] ?? '',
      count: json['count'] ?? 0,
    );
  }
}
