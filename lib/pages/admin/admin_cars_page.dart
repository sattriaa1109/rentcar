import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:file_picker/file_picker.dart';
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
      _showSnack(result['success'] == true ? 'Mobil berhasil dihapus' : (result['message'] ?? 'Gagal'), result['success'] == true);
      if (result['success'] == true) _load();
    }
  }

  void _showSnack(String msg, bool success) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(msg, style: GoogleFonts.urbanist(fontWeight: FontWeight.w700)),
      backgroundColor: success ? AppTheme.success : AppTheme.error,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ));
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
      builder: (_) => CarFormSheet(car: car, onSaved: _load),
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
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 3))],
      ),
      child: Row(
        children: [
          // Thumbnail
          ClipRRect(
            borderRadius: const BorderRadius.horizontal(left: Radius.circular(18)),
            child: CachedNetworkImage(
              imageUrl: car.fullImageUrl,
              width: 90,
              height: 90,
              fit: BoxFit.cover,
              errorWidget: (_, __, ___) => Container(
                width: 90,
                height: 90,
                color: const Color(0xFFF1F5F9),
                child: const Icon(Icons.directions_car, color: AppTheme.textSecondary, size: 32),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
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
          ),
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: Column(
              children: [
                _iconBtn(Icons.edit_outlined, AppTheme.accent, onEdit),
                const SizedBox(height: 8),
                _iconBtn(Icons.delete_outline, AppTheme.error, onDelete),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _iconBtn(IconData icon, Color color, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(7),
        decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(8)),
        child: Icon(icon, size: 18, color: color),
      ),
    );
  }
}

// ─── Form Sheet (dipakai juga dari home_page) ────────────────────────────────
class CarFormSheet extends StatefulWidget {
  final Car? car;
  final VoidCallback onSaved;

  const CarFormSheet({super.key, this.car, required this.onSaved});

  @override
  State<CarFormSheet> createState() => _CarFormSheetState();
}

class _CarFormSheetState extends State<CarFormSheet> {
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
  bool _uploadingPhoto = false;
  String? _currentImageUrl;
  String? _pickedFilePath;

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
      _currentImageUrl = c.fullImageUrl;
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

  Future<void> _pickPhoto() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.image,
      allowMultiple: false,
    );
    if (result != null && result.files.single.path != null) {
      setState(() => _pickedFilePath = result.files.single.path);
    }
  }

  Future<void> _save() async {
    if (_nameCtrl.text.isEmpty || _brandCtrl.text.isEmpty || _priceCtrl.text.isEmpty || _plateCtrl.text.isEmpty) {
      _showSnack('Nama, merek, harga, dan plat wajib diisi', false);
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
    int? savedCarId;

    if (widget.car != null) {
      result = await CarService.updateCar(widget.car!.id, data);
      savedCarId = widget.car!.id;
    } else {
      result = await CarService.createCar(data);
      if (result['success'] == true) {
        savedCarId = (result['car'] as dynamic)?.id;
      }
    }

    if (!mounted) return;

    if (result['success'] == true) {
      // Upload foto jika ada yang dipilih
      if (_pickedFilePath != null && savedCarId != null) {
        setState(() { _loading = false; _uploadingPhoto = true; });
        final uploadResult = await CarService.uploadCarImage(savedCarId, _pickedFilePath!);
        if (!mounted) return;
        setState(() => _uploadingPhoto = false);
        if (uploadResult['success'] != true) {
          _showSnack('Data tersimpan, tapi foto gagal diupload: ${uploadResult['message']}', false);
          Navigator.pop(context);
          widget.onSaved();
          return;
        }
      }
      Navigator.pop(context);
      widget.onSaved();
      _showSnack(widget.car != null ? 'Mobil berhasil diupdate' : 'Mobil berhasil ditambahkan', true);
    } else {
      setState(() => _loading = false);
      _showSnack(result['message'] ?? 'Gagal menyimpan', false);
    }
  }

  void _showSnack(String msg, bool success) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(msg, style: GoogleFonts.urbanist(fontWeight: FontWeight.w700)),
      backgroundColor: success ? AppTheme.success : AppTheme.error,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ));
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.92,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: Column(
        children: [
          // Handle bar
          Container(
            margin: const EdgeInsets.only(top: 12),
            width: 40, height: 4,
            decoration: BoxDecoration(color: AppTheme.border, borderRadius: BorderRadius.circular(2)),
          ),
          // Header
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 12, 0),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(color: AppTheme.primary.withOpacity(0.08), borderRadius: BorderRadius.circular(10)),
                  child: Icon(widget.car != null ? Icons.edit_outlined : Icons.add_circle_outline, color: AppTheme.primary, size: 18),
                ),
                const SizedBox(width: 10),
                Text(
                  widget.car != null ? 'Edit Mobil' : 'Tambah Mobil',
                  style: GoogleFonts.urbanist(fontSize: 18, fontWeight: FontWeight.w900, color: AppTheme.primary),
                ),
                const Spacer(),
                IconButton(icon: const Icon(Icons.close, color: AppTheme.textSecondary), onPressed: () => Navigator.pop(context)),
              ],
            ),
          ),
          const Divider(height: 20),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ── Foto Mobil ──────────────────────────────────────────
                  _sectionLabel('Foto Mobil'),
                  const SizedBox(height: 10),
                  GestureDetector(
                    onTap: _pickPhoto,
                    child: Container(
                      height: 160,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: const Color(0xFFF1F5F9),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: _pickedFilePath != null ? AppTheme.accent : AppTheme.border,
                          width: _pickedFilePath != null ? 2 : 1,
                        ),
                      ),
                      child: _pickedFilePath != null
                          ? Stack(
                              children: [
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(15),
                                  child: Image.network(
                                    Uri.file(_pickedFilePath!).toString(),
                                    width: double.infinity,
                                    height: 160,
                                    fit: BoxFit.cover,
                                    errorBuilder: (_, __, ___) => _photoPlaceholder(picked: true),
                                  ),
                                ),
                                Positioned(
                                  top: 8, right: 8,
                                  child: GestureDetector(
                                    onTap: () => setState(() => _pickedFilePath = null),
                                    child: Container(
                                      padding: const EdgeInsets.all(4),
                                      decoration: BoxDecoration(color: AppTheme.error, borderRadius: BorderRadius.circular(8)),
                                      child: const Icon(Icons.close, color: Colors.white, size: 14),
                                    ),
                                  ),
                                ),
                                Positioned(
                                  bottom: 8, left: 8,
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                    decoration: BoxDecoration(color: AppTheme.success.withOpacity(0.9), borderRadius: BorderRadius.circular(8)),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        const Icon(Icons.check, color: Colors.white, size: 12),
                                        const SizedBox(width: 4),
                                        Text('Foto dipilih', style: GoogleFonts.urbanist(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w700)),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            )
                          : _currentImageUrl != null && _currentImageUrl!.isNotEmpty
                              ? Stack(
                                  children: [
                                    ClipRRect(
                                      borderRadius: BorderRadius.circular(15),
                                      child: CachedNetworkImage(
                                        imageUrl: _currentImageUrl!,
                                        width: double.infinity,
                                        height: 160,
                                        fit: BoxFit.cover,
                                        errorWidget: (_, __, ___) => _photoPlaceholder(),
                                      ),
                                    ),
                                    Positioned.fill(
                                      child: Container(
                                        decoration: BoxDecoration(
                                          color: Colors.black.withOpacity(0.35),
                                          borderRadius: BorderRadius.circular(15),
                                        ),
                                        child: Column(
                                          mainAxisAlignment: MainAxisAlignment.center,
                                          children: [
                                            const Icon(Icons.camera_alt_outlined, color: Colors.white, size: 28),
                                            const SizedBox(height: 6),
                                            Text('Tap untuk ganti foto', style: GoogleFonts.urbanist(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 13)),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ],
                                )
                              : _photoPlaceholder(),
                    ),
                  ),
                  const SizedBox(height: 20),

                  // ── Data Mobil ──────────────────────────────────────────
                  _sectionLabel('Data Mobil'),
                  const SizedBox(height: 10),
                  _field('Nama Mobil *', _nameCtrl, 'Contoh: Avanza'),
                  _field('Merek *', _brandCtrl, 'Contoh: Toyota'),
                  Row(
                    children: [
                      Expanded(child: _field('Harga/Hari (Rp) *', _priceCtrl, '150000', type: TextInputType.number)),
                      const SizedBox(width: 12),
                      Expanded(child: _field('Plat Nomor *', _plateCtrl, 'B 1234 ABC')),
                    ],
                  ),
                  Row(
                    children: [
                      Expanded(child: _field('Kursi', _seatsCtrl, '5', type: TextInputType.number)),
                      const SizedBox(width: 12),
                      Expanded(child: _field('Tahun', _yearCtrl, '2022', type: TextInputType.number)),
                    ],
                  ),

                  // Transmisi
                  _sectionLabel('Transmisi'),
                  const SizedBox(height: 8),
                  Row(
                    children: ['Manual', 'Automatic'].map((t) {
                      final sel = _transmission == t;
                      return GestureDetector(
                        onTap: () => setState(() => _transmission = t),
                        child: Container(
                          margin: const EdgeInsets.only(right: 10),
                          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                          decoration: BoxDecoration(
                            color: sel ? AppTheme.primary : const Color(0xFFF1F5F9),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: sel ? AppTheme.primary : AppTheme.border),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(sel ? Icons.radio_button_checked : Icons.radio_button_off,
                                  size: 14, color: sel ? Colors.white : AppTheme.textSecondary),
                              const SizedBox(width: 6),
                              Text(t, style: GoogleFonts.urbanist(color: sel ? Colors.white : AppTheme.textSecondary, fontWeight: FontWeight.w700, fontSize: 13)),
                            ],
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 16),

                  // Ketersediaan
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    decoration: BoxDecoration(
                      color: _available ? AppTheme.success.withOpacity(0.05) : AppTheme.error.withOpacity(0.05),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: _available ? AppTheme.success.withOpacity(0.3) : AppTheme.error.withOpacity(0.3)),
                    ),
                    child: Row(
                      children: [
                        Icon(_available ? Icons.check_circle_outline : Icons.cancel_outlined,
                            color: _available ? AppTheme.success : AppTheme.error, size: 20),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Ketersediaan', style: GoogleFonts.urbanist(fontWeight: FontWeight.w800, color: AppTheme.primary, fontSize: 13)),
                              Text(_available ? 'Mobil tersedia untuk disewa' : 'Mobil tidak tersedia',
                                  style: GoogleFonts.urbanist(fontSize: 11, color: AppTheme.textSecondary, fontWeight: FontWeight.w500)),
                            ],
                          ),
                        ),
                        Switch(value: _available, onChanged: (v) => setState(() => _available = v), activeColor: AppTheme.success),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  _field('Deskripsi', _descCtrl, 'Deskripsi singkat tentang mobil...', maxLines: 3),
                  const SizedBox(height: 24),

                  // Tombol simpan
                  AppButton(
                    label: _uploadingPhoto
                        ? 'Mengupload foto...'
                        : widget.car != null
                            ? 'Simpan Perubahan'
                            : 'Tambah Mobil',
                    onPressed: _save,
                    isLoading: _loading || _uploadingPhoto,
                    icon: widget.car != null ? Icons.save_outlined : Icons.add_circle_outline,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _photoPlaceholder({bool picked = false}) {
    return Container(
      height: 160,
      decoration: BoxDecoration(
        color: const Color(0xFFF1F5F9),
        borderRadius: BorderRadius.circular(15),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.add_photo_alternate_outlined, size: 40, color: AppTheme.textSecondary.withOpacity(0.5)),
          const SizedBox(height: 8),
          Text(
            picked ? 'Foto dipilih' : 'Tap untuk pilih foto',
            style: GoogleFonts.urbanist(color: AppTheme.textSecondary, fontWeight: FontWeight.w600, fontSize: 13),
          ),
          const SizedBox(height: 4),
          Text('JPG, PNG, WEBP • Maks 5MB', style: GoogleFonts.urbanist(color: AppTheme.textSecondary.withOpacity(0.6), fontSize: 11, fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }

  Widget _sectionLabel(String label) {
    return Text(label, style: GoogleFonts.urbanist(fontWeight: FontWeight.w900, color: AppTheme.primary, fontSize: 14));
  }

  Widget _field(String label, TextEditingController ctrl, String hint, {TextInputType? type, int maxLines = 1}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: GoogleFonts.urbanist(fontWeight: FontWeight.w700, color: AppTheme.textSecondary, fontSize: 12)),
          const SizedBox(height: 6),
          TextField(
            controller: ctrl,
            keyboardType: type,
            maxLines: maxLines,
            style: GoogleFonts.urbanist(fontWeight: FontWeight.w600, fontSize: 14),
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: GoogleFonts.urbanist(color: AppTheme.textSecondary.withOpacity(0.6)),
              filled: true,
              fillColor: const Color(0xFFF8FAFC),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: AppTheme.border)),
              enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: AppTheme.border)),
              focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppTheme.accent, width: 2)),
              contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            ),
          ),
        ],
      ),
    );
  }
}
