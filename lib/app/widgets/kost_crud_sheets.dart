import 'package:flutter/material.dart';
import '../controllers/kost_controller.dart';
import '../models/kost_model.dart';
import '../theme/kostku_theme.dart';

/// Bottom sheet form Create & Update data Kost ke SQLite.
Future<void> showKostFormSheet(
  BuildContext context,
  KostController controller, {
  KostModel? existing,
}) async {
  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (ctx) => _KostFormSheet(
      controller: controller,
      existing: existing,
    ),
  );
}

/// Bottom sheet form Create & Update data Booking ke SQLite.
Future<void> showBookingFormSheet(
  BuildContext context,
  KostController controller, {
  KostModel? kost,
  KostBookingRecord? existing,
}) async {
  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (ctx) => _BookingFormSheet(
      controller: controller,
      kost: kost,
      existing: existing,
    ),
  );
}

class _KostFormSheet extends StatefulWidget {
  final KostController controller;
  final KostModel? existing;

  const _KostFormSheet({
    required this.controller,
    this.existing,
  });

  @override
  State<_KostFormSheet> createState() => _KostFormSheetState();
}

class _KostFormSheetState extends State<_KostFormSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameCtrl;
  late final TextEditingController _addressCtrl;
  late final TextEditingController _landmarkCtrl;
  late final TextEditingController _priceCtrl;
  late final TextEditingController _roomsCtrl;
  late final TextEditingController _descCtrl;

  late KostType _selectedType;
  late String _selectedArea;
  late String _selectedImage;

  static const _imageChoices = [
    'assets/images/kost_modern.jpg',
    'assets/images/kost_room.jpg',
    'assets/images/kost_lounge.jpg',
  ];

  bool get _isEdit => widget.existing != null;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _nameCtrl = TextEditingController(text: e?.name ?? '');
    _addressCtrl = TextEditingController(text: e?.address ?? '');
    _landmarkCtrl = TextEditingController(
      text: e?.landmarkNote ?? 'Dekat kampus & pusat kuliner',
    );
    _priceCtrl = TextEditingController(
      text: e != null ? '${e.pricePerMonth}' : '1350000',
    );
    _roomsCtrl = TextEditingController(
      text: e != null ? '${e.remainingRooms}' : '3',
    );
    _descCtrl = TextEditingController(
      text: e?.description ??
          'Kost nyaman dan bersih dengan akses mudah di area Surabaya.',
    );
    _selectedType =
        (e == null || e.type == KostType.semua) ? KostType.putri : e.type;
    _selectedArea = e != null && kSurabayaPopularAreas.contains(e.area)
        ? e.area
        : kSurabayaPopularAreas.first;
    _selectedImage = e?.imageAsset ?? _imageChoices.first;
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _addressCtrl.dispose();
    _landmarkCtrl.dispose();
    _priceCtrl.dispose();
    _roomsCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final price = int.tryParse(_priceCtrl.text.trim()) ?? 1200000;
    final rooms = int.tryParse(_roomsCtrl.text.trim()) ?? 1;
    final existing = widget.existing;

    final model = KostModel(
      id: existing?.id ?? 'k_${DateTime.now().millisecondsSinceEpoch}',
      name: _nameCtrl.text.trim(),
      type: _selectedType,
      area: _selectedArea,
      cityRegion: existing?.cityRegion ?? 'Surabaya',
      address: _addressCtrl.text.trim(),
      landmarkNote: _landmarkCtrl.text.trim(),
      latitude: existing?.latitude ?? widget.controller.currentLat.value,
      longitude: existing?.longitude ?? widget.controller.currentLng.value,
      pricePerMonth: price,
      rating: existing?.rating ?? 4.8,
      reviewCount: existing?.reviewCount ?? 1,
      remainingRooms: rooms < 1 ? 1 : rooms,
      facilities: existing?.facilities ?? const ['WiFi Cepat', 'AC'],
      imageAsset: _selectedImage,
      description: _descCtrl.text.trim(),
    );

    Navigator.of(context).pop();
    if (_isEdit) {
      await widget.controller.updateKost(model);
    } else {
      await widget.controller.createKost(model);
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    return Container(
      padding: EdgeInsets.only(bottom: bottomInset),
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.9,
      ),
      decoration: const BoxDecoration(
        color: KostkuColors.warmCream,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
            child: Row(
              children: [
                IconButton(
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.close_rounded),
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    _isEdit ? 'Edit Data Kost' : 'Tambah Kost Baru',
                    style: const TextStyle(
                      color: KostkuColors.espressoBrown,
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1, color: KostkuColors.cardBorder),
          Flexible(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _SheetTextField(
                      label: 'Nama Kost',
                      controller: _nameCtrl,
                      hint: 'Mis. Kost Harmoni Gubeng',
                      validator: (v) => (v == null || v.trim().isEmpty)
                          ? 'Nama kost wajib diisi'
                          : null,
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: _DropdownBox<KostType>(
                            label: 'Tipe Kost',
                            value: _selectedType,
                            items: KostType.values
                                .where((t) => t != KostType.semua)
                                .map(
                                  (t) => DropdownMenuItem(
                                    value: t,
                                    child: Text(t.label),
                                  ),
                                )
                                .toList(),
                            onChanged: (v) {
                              if (v != null) setState(() => _selectedType = v);
                            },
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _DropdownBox<String>(
                            label: 'Area Surabaya',
                            value: _selectedArea,
                            items: kSurabayaPopularAreas
                                .map(
                                  (a) => DropdownMenuItem(
                                    value: a,
                                    child: Text(a),
                                  ),
                                )
                                .toList(),
                            onChanged: (v) {
                              if (v != null) setState(() => _selectedArea = v);
                            },
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    _SheetTextField(
                      label: 'Alamat Lengkap',
                      controller: _addressCtrl,
                      hint: 'Jl. Airlangga No. 25, Surabaya',
                      validator: (v) => (v == null || v.trim().isEmpty)
                          ? 'Alamat wajib diisi'
                          : null,
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          flex: 2,
                          child: _SheetTextField(
                            label: 'Harga / Bulan (Rp)',
                            controller: _priceCtrl,
                            hint: '1350000',
                            keyboardType: TextInputType.number,
                            validator: (v) {
                              final parsed = int.tryParse((v ?? '').trim());
                              if (parsed == null || parsed < 100000) {
                                return 'Harga minimal Rp 100.000';
                              }
                              return null;
                            },
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _SheetTextField(
                            label: 'Sisa Kamar',
                            controller: _roomsCtrl,
                            hint: '3',
                            keyboardType: TextInputType.number,
                            validator: (v) {
                              final parsed = int.tryParse((v ?? '').trim());
                              if (parsed == null || parsed < 1) {
                                return 'Min 1';
                              }
                              return null;
                            },
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    _SheetTextField(
                      label: 'Catatan Lokasi Terdekat',
                      controller: _landmarkCtrl,
                      hint: '5 menit ke UNAIR / ITS',
                    ),
                    const SizedBox(height: 12),
                    _SheetTextField(
                      label: 'Deskripsi Singkat',
                      controller: _descCtrl,
                      hint: 'Deskripsi fasilitas & lingkungan',
                      maxLines: 2,
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Pilih Foto Sampul',
                      style: TextStyle(
                        color: KostkuColors.espressoBrown,
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: _imageChoices.map((path) {
                        final selected = path == _selectedImage;
                        return Expanded(
                          child: GestureDetector(
                            onTap: () => setState(() => _selectedImage = path),
                            child: Container(
                              margin: const EdgeInsets.only(right: 8),
                              height: 54,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: selected
                                      ? KostkuColors.espressoBrown
                                      : KostkuColors.cardBorder,
                                  width: selected ? 2.2 : 1,
                                ),
                              ),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(10),
                                child: Image.asset(path, fit: BoxFit.cover),
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 18),
                    SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: ElevatedButton(
                        onPressed: _submit,
                        child: Text(
                          _isEdit
                              ? 'Simpan Perubahan ke SQLite'
                              : 'Simpan Kost ke SQLite',
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _BookingFormSheet extends StatefulWidget {
  final KostController controller;
  final KostModel? kost;
  final KostBookingRecord? existing;

  const _BookingFormSheet({
    required this.controller,
    this.kost,
    this.existing,
  });

  @override
  State<_BookingFormSheet> createState() => _BookingFormSheetState();
}

class _BookingFormSheetState extends State<_BookingFormSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _checkInCtrl;
  late final TextEditingController _notesCtrl;
  late int _durationMonths;
  late String _status;

  static const _statusOptions = [
    'Menunggu Konfirmasi Admin',
    'Dikonfirmasi',
    'Selesai',
    'Dibatalkan',
  ];

  bool get _isEdit => widget.existing != null;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    final now = DateTime.now().add(const Duration(days: 1));
    final defaultDate =
        '${now.day.toString().padLeft(2, '0')}/${now.month.toString().padLeft(2, '0')}/${now.year}';

    _checkInCtrl = TextEditingController(
      text: e?.checkInDate ?? defaultDate,
    );
    _notesCtrl = TextEditingController(text: e?.notes ?? '');
    _durationMonths = e?.durationMonths ?? 1;
    _status = e?.status ?? _statusOptions.first;
  }

  @override
  void dispose() {
    _checkInCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    Navigator.of(context).pop();
    if (_isEdit) {
      final updated = widget.existing!.copyWith(
        checkInDate: _checkInCtrl.text.trim(),
        durationMonths: _durationMonths,
        notes: _notesCtrl.text.trim(),
        status: _status,
      );
      await widget.controller.updateBooking(updated);
    } else if (widget.kost != null) {
      await widget.controller.bookKost(
        widget.kost!,
        checkInDate: _checkInCtrl.text.trim(),
        durationMonths: _durationMonths,
        notes: _notesCtrl.text.trim(),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;
    final title = _isEdit
        ? 'Edit Pesanan (${widget.existing!.kostName})'
        : 'Booking ${widget.kost?.name ?? 'Kost'}';
    final pricePerMonth =
        widget.existing?.pricePerMonth ?? widget.kost?.pricePerMonth ?? 0;

    return Container(
      padding: EdgeInsets.only(bottom: bottomInset),
      decoration: const BoxDecoration(
        color: KostkuColors.warmCream,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      title,
                      style: const TextStyle(
                        color: KostkuColors.espressoBrown,
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close_rounded),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              _SheetTextField(
                label: 'Tanggal Masuk (Check-in)',
                controller: _checkInCtrl,
                hint: 'DD/MM/YYYY',
                validator: (v) => (v == null || v.trim().isEmpty)
                    ? 'Tanggal masuk wajib diisi'
                    : null,
              ),
              const SizedBox(height: 12),
              const Text(
                'Durasi Sewa',
                style: TextStyle(
                  color: KostkuColors.espressoBrown,
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: [1, 3, 6, 12].map((months) {
                  final selected = _durationMonths == months;
                  return ChoiceChip(
                    label: Text('$months Bulan'),
                    selected: selected,
                    selectedColor: KostkuColors.espressoBrown,
                    backgroundColor: KostkuColors.ivoryCard,
                    labelStyle: TextStyle(
                      color:
                          selected ? Colors.white : KostkuColors.espressoBrown,
                      fontWeight: FontWeight.w600,
                      fontSize: 12.5,
                    ),
                    onSelected: (_) => setState(() => _durationMonths = months),
                  );
                }).toList(),
              ),
              if (_isEdit) ...[
                const SizedBox(height: 12),
                _DropdownBox<String>(
                  label: 'Status Pemesanan',
                  value: _statusOptions.contains(_status)
                      ? _status
                      : _statusOptions.first,
                  items: _statusOptions
                      .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                      .toList(),
                  onChanged: (v) {
                    if (v != null) setState(() => _status = v);
                  },
                ),
              ],
              const SizedBox(height: 12),
              _SheetTextField(
                label: 'Catatan Tambahan (Opsional)',
                controller: _notesCtrl,
                hint: 'Mis. Bawa motor, masuk sore hari',
                maxLines: 2,
              ),
              const SizedBox(height: 14),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: KostkuColors.ivoryCard,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: KostkuColors.cardBorder),
                ),
                child: Row(
                  children: [
                    const Text(
                      'Estimasi Total:',
                      style: TextStyle(
                        color: KostkuColors.secondaryText,
                        fontSize: 13,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      KostController.formatRupiah(
                        pricePerMonth * _durationMonths,
                      ),
                      style: const TextStyle(
                        color: KostkuColors.espressoBrown,
                        fontSize: 15.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  onPressed: _submit,
                  child: Text(
                    _isEdit ? 'Update Pesanan' : 'Konfirmasi & Simpan Booking',
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SheetTextField extends StatelessWidget {
  final String label;
  final TextEditingController controller;
  final String hint;
  final TextInputType keyboardType;
  final int maxLines;
  final String? Function(String?)? validator;

  const _SheetTextField({
    required this.label,
    required this.controller,
    required this.hint,
    this.keyboardType = TextInputType.text,
    this.maxLines = 1,
    this.validator,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: KostkuColors.espressoBrown,
            fontSize: 12.5,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 6),
        TextFormField(
          controller: controller,
          keyboardType: keyboardType,
          maxLines: maxLines,
          validator: validator,
          style: const TextStyle(
            color: KostkuColors.espressoBrown,
            fontSize: 13.5,
          ),
          decoration: InputDecoration(
            hintText: hint,
            filled: true,
            fillColor: KostkuColors.softCreamInput,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 12,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: KostkuColors.cardBorder),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: KostkuColors.cardBorder),
            ),
          ),
        ),
      ],
    );
  }
}

class _DropdownBox<T> extends StatelessWidget {
  final String label;
  final T value;
  final List<DropdownMenuItem<T>> items;
  final ValueChanged<T?> onChanged;

  const _DropdownBox({
    required this.label,
    required this.value,
    required this.items,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: KostkuColors.espressoBrown,
            fontSize: 12.5,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 6),
        DropdownButtonFormField<T>(
          initialValue: value,
          items: items,
          onChanged: onChanged,
          isExpanded: true,
          decoration: InputDecoration(
            filled: true,
            fillColor: KostkuColors.softCreamInput,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 10,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: KostkuColors.cardBorder),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: KostkuColors.cardBorder),
            ),
          ),
        ),
      ],
    );
  }
}
