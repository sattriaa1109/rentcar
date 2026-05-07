import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/theme.dart';
import '../../models/car_model.dart';
import '../../services/car_service.dart';
import '../../utils/formatter.dart';
import '../../widgets/app_button.dart';

class AdminCarsPage extends StatefulWidget {
  const AdminCarsPage({super.key});

  @override
  State<AdminCarsPage> createState() => _AdminCarsPageState();
}

class _AdminCarsPageState extends State<AdminCarsPage> {
  List<Car> _cars = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final result = await CarService.getCars(limit: 100);
    if (!mounted) return;
    if (result['success'] == true) {
      setState(() { _cars = result['cars']; _loading = false; });
    } else {
      setState(() => _loading = false);
    }
  }

  Future<void> _deleteCar(Car car) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text('Hapus Mobil', style: GoogleFonts.urbanist(fontWeight: FontWeight.w900)),
        content: Text('Hapus "${car.name}"? Tindakan ini tidak dapat dibatalkan.', style: GoogleFonts.urbanist()),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: Text('Batal', style: GoogleFonts.urbanist(fontWeight: FontWeight.w700))),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.error, foregroundColor: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
            child: Text('Hapus', style: GoogleFonts.urbanist(fontWeight: FontWeight.w800)),
          ),
        ],
      ),
    );

    if (confirm == true) {
      final result = await CarService.deleteCar(car.id);
      if (!mounted) return;
      if (result['success'] == true) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Mobil berhasil dihapus', style: GoogleFonts.urbanist(fontWeight: FontWeight.w700)), backgroundColor: AppTheme.success, behavior: SnackBarBehavior.floating, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
        );
        _load();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(result['message'] ?? 'Gagal menghapus', style: GoogleFonts.urbanist(fontWeight: FontWeight.w700)), backgroundColor: AppTheme.error, behavior: SnackBarBehavior.floating, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.bg,
      appBar: AppBar(
        title: const Text('Kelola Mobil'),
        backgroundColor: AppTheme.primary,
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.add_circle_outline),
            onPressed: () => _showCarForm(context),
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _load,
              color: AppTheme.primary,
              child: _cars.isEmpty
                  ? Center(child: Text('Belum ada mobil', style: GoogleFonts.urbanist(color: AppTheme.textSecondary, fontWeight: FontWeight.w600)))
                  : ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: _cars.length,
                      itemBuilder: (_, i) => _AdminCarCard(
                        car: _cars[i],
                        onEdit: () => _showCarForm(context, car: _cars[i]),
                        onDelete: () => _deleteCar(_cars[i]),
                      ),
                    ),
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showCarForm(context),
        backgroundColor: AppTheme.primary,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: Text('Tambah Mobil', style: GoogleFonts.urbanist(fontWeight: FontWeight.w800)),
      ),
    );
  }

  void _showCarForm(BuildContext context, {Car? car}) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _CarFormSheet(car: car, onSaved: _load),
    );
  }
}

class _AdminCarCard extends StatelessWidget {
  final Car car;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const _AdminCarCard({required this.car, required this.onEdit, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.border),
      ),
      child: Row(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: const Color(0xFFF1F5F9),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.directions_car, color: AppTheme.textSecondary, size: 28),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(car.name, style: GoogleFonts.urbanist(fontSize: 14, fontWeight: FontWeight.w800, color: AppTheme.primary)),
                Text(car.brand, style: GoogleFonts.urbanist(fontSize: 12, color: AppTheme.textSecondary, fontWeight: FontWeight.w600)),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Text(Formatter.currency(car.pricePerDay), style: GoogleFonts.urbanist(fontSize: 13, fontWeight: FontWeight.w800, color: AppTheme.accent)),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: car.isAvailable ? AppTheme.success.withOpacity(0.1) : AppTheme.error.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        car.isAvailable ? 'Tersedia' : 'Tidak',
                        style: GoogleFonts.urbanist(fontSize: 10, fontWeight: FontWeight.w700, color: car.isAvailable ? AppTheme.success : AppTheme.error),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Column(
            children: [
              IconButton(
                icon: const Icon(Icons.edit_outlined, color: AppTheme.accent, size: 20),
                onPressed: onEdit,
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
              ),
              const SizedBox(height: 8),
              IconButton(
                icon: const Icon(Icons.delete_outline, color: AppTheme.error, size: 20),
                onPressed: onDelete,
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _CarFormSheet extends StatefulWidget {
  final Car? car;
  final VoidCallback onSaved;

  const _CarFormSheet({this.car, required this.onSaved});

  @override
  State<_CarFormSheet> createState() => _CarFormSheetState();
}

class _CarFormSheetState extends State<_CarFormSheet> {
  final _nameCtrl = TextEditingController();
  final _brandCtrl = TextEditingController();
  final _priceCtrl = TextEditingController();
  final _plateCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  final _seatsCtrl = TextEditingController();
  final _yearCtrl = TextEditingController();
  String _transmission = 'Manual';
  bool _available = true;
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    if (widget.car != null) {
      final c = widget.car!;
      _nameCtrl.text = c.name;
      _brandCtrl.text = c.brand;
      _priceCtrl.text = c.pricePerDay.toStringAsFixed(0);
      _plateCtrl.text = c.licensePlate ?? '';
      _descCtrl.text = c.description ?? '';
      _seatsCtrl.text = c.seats.toString();
      _yearCtrl.text = c.year?.toString() ?? '';
      _transmission = c.transmission;
      _available = c.isAvailable;
    } else {
      _seatsCtrl.text = '5';
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose(); _brandCtrl.dispose(); _priceCtrl.dispose();
    _plateCtrl.dispose(); _descCtrl.dispose(); _seatsCtrl.dispose(); _yearCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_nameCtrl.text.isEmpty || _brandCtrl.text.isEmpty || _priceCtrl.text.isEmpty || _plateCtrl.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Nama, merek, harga, dan plat wajib diisi', style: GoogleFonts.urbanist(fontWeight: FontWeight.w700)), backgroundColor: AppTheme.warning, behavior: SnackBarBehavior.floating, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
      );
      return;
    }

    setState(() => _loading = true);

    final data = {
      'name': _nameCtrl.text.trim(),
      'brand': _brandCtrl.text.trim(),
      'price_per_day': double.tryParse(_priceCtrl.text) ?? 0,
      'license_plate': _plateCtrl.text.trim(),
      'description': _descCtrl.text.trim(),
      'transmission': _transmission,
      'seats': int.tryParse(_seatsCtrl.text) ?? 5,
      'is_available': _available,
      if (_yearCtrl.text.isNotEmpty) 'year': int.tryParse(_yearCtrl.text),
    };

    Map<String, dynamic> result;
    if (widget.car != null) {
      result = await CarService.updateCar(widget.car!.id, data);
    } else {
      result = await CarService.createCar(data);
    }

    if (!mounted) return;
    setState(() => _loading = false);

    if (result['success'] == true) {
      Navigator.pop(context);
      widget.onSaved();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(widget.car != null ? 'Mobil berhasil diupdate' : 'Mobil berhasil ditambahkan', style: GoogleFonts.urbanist(fontWeight: FontWeight.w700)),
          backgroundColor: AppTheme.success,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(result['message'] ?? 'Gagal menyimpan', style: GoogleFonts.urbanist(fontWeight: FontWeight.w700)), backgroundColor: AppTheme.error, behavior: SnackBarBehavior.floating, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.9,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: Column(
        children: [
          Container(
            margin: const EdgeInsets.only(top: 12),
            width: 40,
            height: 4,
            decoration: BoxDecoration(color: AppTheme.border, borderRadius: BorderRadius.circular(2)),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
            child: Row(
              children: [
                Text(
                  widget.car != null ? 'Edit Mobil' : 'Tambah Mobil',
                  style: GoogleFonts.urbanist(fontSize: 20, fontWeight: FontWeight.w900, color: AppTheme.primary),
                ),
                const Spacer(),
                IconButton(icon: const Icon(Icons.close), onPressed: () => Navigator.pop(context)),
              ],
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _field('Nama Mobil *', _nameCtrl, 'Contoh: Avanza'),
                  _field('Merek *', _brandCtrl, 'Contoh: Toyota'),
                  _field('Harga per Hari (Rp) *', _priceCtrl, '150000', type: TextInputType.number),
                  _field('Plat Nomor *', _plateCtrl, 'B 1234 ABC'),
                  _field('Jumlah Kursi', _seatsCtrl, '5', type: TextInputType.number),
                  _field('Tahun', _yearCtrl, '2022', type: TextInputType.number),
                  const SizedBox(height: 4),
                  Text('Transmisi', style: GoogleFonts.urbanist(fontWeight: FontWeight.w800, color: AppTheme.primary, fontSize: 13)),
                  const SizedBox(height: 8),
                  Row(
                    children: ['Manual', 'Automatic'].map((t) {
                      final sel = _transmission == t;
                      return GestureDetector(
                        onTap: () => setState(() => _transmission = t),
                        child: Container(
                          margin: const EdgeInsets.only(right: 10),
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                          decoration: BoxDecoration(
                            color: sel ? AppTheme.primary : const Color(0xFFF1F5F9),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(t, style: GoogleFonts.urbanist(color: sel ? Colors.white : AppTheme.textSecondary, fontWeight: FontWeight.w700, fontSize: 13)),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Text('Tersedia', style: GoogleFonts.urbanist(fontWeight: FontWeight.w800, color: AppTheme.primary, fontSize: 13)),
                      const Spacer(),
                      Switch(value: _available, onChanged: (v) => setState(() => _available = v), activeColor: AppTheme.success),
                    ],
                  ),
                  _field('Deskripsi', _descCtrl, 'Deskripsi mobil...', maxLines: 3),
                  const SizedBox(height: 20),
                  AppButton(label: widget.car != null ? 'Simpan Perubahan' : 'Tambah Mobil', onPressed: _save, isLoading: _loading),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _field(String label, TextEditingController ctrl, String hint, {TextInputType? type, int maxLines = 1}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: GoogleFonts.urbanist(fontWeight: FontWeight.w800, color: AppTheme.primary, fontSize: 13)),
          const SizedBox(height: 6),
          TextField(
            controller: ctrl,
            keyboardType: type,
            maxLines: maxLines,
            style: GoogleFonts.urbanist(fontWeight: FontWeight.w600, fontSize: 14),
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: GoogleFonts.urbanist(color: AppTheme.textSecondary),
              filled: true,
              fillColor: const Color(0xFFF1F5F9),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
              contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            ),
          ),
        ],
      ),
    );
  }
}
