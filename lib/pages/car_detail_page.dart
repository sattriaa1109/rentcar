import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../core/theme.dart';
import '../models/car_model.dart';
import '../models/user_model.dart';
import '../services/auth_service.dart';
import '../utils/formatter.dart';
import '../widgets/app_button.dart';
import 'booking_page.dart';
import 'login_page.dart';

class CarDetailPage extends StatefulWidget {
  final Car car;
  const CarDetailPage({super.key, required this.car});

  @override
  State<CarDetailPage> createState() => _CarDetailPageState();
}

class _CarDetailPageState extends State<CarDetailPage> {
  User? _user;

  @override
  void initState() {
    super.initState();
    AuthService.getStoredUser().then((u) => setState(() => _user = u));
  }

  @override
  Widget build(BuildContext context) {
    final car = widget.car;
    return Scaffold(
      backgroundColor: AppTheme.bg,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 280,
            pinned: true,
            backgroundColor: AppTheme.primary,
            leading: IconButton(
              icon: Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.3),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.arrow_back_ios_new, color: Colors.white, size: 16),
              ),
              onPressed: () => Navigator.pop(context),
            ),
            flexibleSpace: FlexibleSpaceBar(
              background: _buildHeroImage(car),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              car.name,
                              style: GoogleFonts.urbanist(
                                fontSize: 26,
                                fontWeight: FontWeight.w900,
                                color: AppTheme.primary,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              car.brand,
                              style: GoogleFonts.urbanist(
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                                color: AppTheme.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: car.isAvailable ? AppTheme.success.withOpacity(0.1) : AppTheme.error.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: car.isAvailable ? AppTheme.success : AppTheme.error,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              car.isAvailable ? Icons.check_circle_outline : Icons.cancel_outlined,
                              size: 14,
                              color: car.isAvailable ? AppTheme.success : AppTheme.error,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              car.isAvailable ? 'Tersedia' : 'Tidak Tersedia',
                              style: GoogleFonts.urbanist(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: car.isAvailable ? AppTheme.success : AppTheme.error,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),

                  // Price card
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF0F172A), Color(0xFF1E3A5F)],
                      ),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Harga Sewa',
                                style: GoogleFonts.urbanist(color: Colors.white60, fontSize: 13, fontWeight: FontWeight.w600),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                Formatter.currency(car.pricePerDay),
                                style: GoogleFonts.urbanist(
                                  color: Colors.white,
                                  fontSize: 24,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                              Text(
                                'per hari',
                                style: GoogleFonts.urbanist(color: Colors.white60, fontSize: 12, fontWeight: FontWeight.w500),
                              ),
                            ],
                          ),
                        ),
                        if (car.licensePlate != null)
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.15),
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: Colors.white30),
                            ),
                            child: Column(
                              children: [
                                Text('Plat', style: GoogleFonts.urbanist(color: Colors.white60, fontSize: 11, fontWeight: FontWeight.w600)),
                                Text(
                                  car.licensePlate!,
                                  style: GoogleFonts.urbanist(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w900),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Specs
                  Text(
                    'Spesifikasi',
                    style: GoogleFonts.urbanist(fontSize: 18, fontWeight: FontWeight.w900, color: AppTheme.primary),
                  ),
                  const SizedBox(height: 12),
                  GridView.count(
                    crossAxisCount: 2,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: 2.5,
                    children: [
                      _specCard(Icons.settings_outlined, 'Transmisi', car.transmission),
                      _specCard(Icons.people_outline, 'Kapasitas', '${car.seats} Orang'),
                      if (car.year != null)
                        _specCard(Icons.calendar_today_outlined, 'Tahun', '${car.year}'),
                      _specCard(
                        Icons.local_gas_station_outlined,
                        'Tipe',
                        car.transmission == 'Automatic' ? 'Matic' : 'Manual',
                      ),
                    ],
                  ),

                  if (car.description != null && car.description!.isNotEmpty) ...[
                    const SizedBox(height: 20),
                    Text(
                      'Deskripsi',
                      style: GoogleFonts.urbanist(fontSize: 18, fontWeight: FontWeight.w900, color: AppTheme.primary),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      car.description!,
                      style: GoogleFonts.urbanist(
                        fontSize: 14,
                        color: AppTheme.textSecondary,
                        fontWeight: FontWeight.w500,
                        height: 1.6,
                      ),
                    ),
                  ],
                  const SizedBox(height: 100),
                ],
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: _buildBottomBar(car),
    );
  }

  Widget _buildHeroImage(Car car) {
    if (car.fullImageUrl.isNotEmpty) {
      return CachedNetworkImage(
        imageUrl: car.fullImageUrl,
        fit: BoxFit.cover,
        placeholder: (_, __) => Container(
          color: const Color(0xFFF1F5F9),
          child: const Center(child: CircularProgressIndicator()),
        ),
        errorWidget: (_, __, ___) => _placeholderHero(car),
      );
    }
    return _placeholderHero(car);
  }

  Widget _placeholderHero(Car car) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF0F172A), Color(0xFF1E3A5F)],
        ),
      ),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.directions_car, size: 80, color: Colors.white.withOpacity(0.3)),
            const SizedBox(height: 12),
            Text(
              car.brand,
              style: GoogleFonts.urbanist(color: Colors.white60, fontSize: 18, fontWeight: FontWeight.w700),
            ),
          ],
        ),
      ),
    );
  }

  Widget _specCard(IconData icon, String label, String value) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppTheme.border),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: AppTheme.primary.withOpacity(0.08),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, size: 16, color: AppTheme.primary),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(label, style: GoogleFonts.urbanist(fontSize: 10, color: AppTheme.textSecondary, fontWeight: FontWeight.w600)),
                Text(value, style: GoogleFonts.urbanist(fontSize: 13, fontWeight: FontWeight.w800, color: AppTheme.primary)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomBar(Car car) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.08), blurRadius: 20, offset: const Offset(0, -4))],
      ),
      child: car.isAvailable
          ? AppButton(
              label: 'Pesan Sekarang',
              icon: Icons.calendar_today_outlined,
              onPressed: () {
                if (_user == null) {
                  Navigator.push(context, MaterialPageRoute(builder: (_) => const LoginPage()));
                } else {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => BookingPage(car: car)),
                  );
                }
              },
            )
          : AppButton(
              label: 'Tidak Tersedia',
              color: AppTheme.textSecondary,
              onPressed: null,
            ),
    );
  }
}
