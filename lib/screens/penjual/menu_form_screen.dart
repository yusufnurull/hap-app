// Formulir tambah atau ubah menu.

import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_enums.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/icon_map.dart';
import '../../models/menu_model.dart';
import '../../providers/app_store.dart';
import '../../services/cloudinary_service.dart';
import '../../widgets/common.dart';

class MenuFormScreen extends StatefulWidget {
  const MenuFormScreen({super.key, this.initialItem});

  /// null = tambah menu baru.
  final MenuModel? initialItem;

  @override
  State<MenuFormScreen> createState() => _MenuFormScreenState();
}

class _MenuFormScreenState extends State<MenuFormScreen> {
  late final TextEditingController _name;
  late final TextEditingController _price;
  late final TextEditingController _stock;
  late final TextEditingController _description;
  late MenuCategory _category;
  late int _iconIndex;
  Uint8List? _fotoBytes;
  late String _fotoUrl;
  bool _menyimpan = false;
  bool _mengunggah = false;
  String _error = '';

  @override
  void initState() {
    super.initState();
    final item = widget.initialItem;
    _name = TextEditingController(text: item?.name ?? '');
    _price = TextEditingController(text: item == null ? '' : '${item.price}');
    _stock = TextEditingController(text: item == null ? '15' : '${item.stock}');
    _description = TextEditingController(text: item?.description ?? '');
    _category = item?.category ?? MenuCategory.makanan;
    final found = item == null ? -1 : foodIconOptions.indexOf(item.icon);
    _iconIndex = found >= 0 ? found : 0;
    _fotoUrl = item?.photoUrl ?? '';
  }

  @override
  void dispose() {
    _name.dispose();
    _price.dispose();
    _stock.dispose();
    _description.dispose();
    super.dispose();
  }

  /// Memilih foto menu dari galeri. Ukuran dikecilkan supaya unggah cepat.
  Future<void> _pilihFoto() async {
    try {
      final hasil = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        maxWidth: 1080,
        imageQuality: 80,
      );
      if (hasil == null) return;
      final bytes = await hasil.readAsBytes();
      if (!mounted) return;
      setState(() {
        _fotoBytes = bytes;
        _error = '';
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = 'Gagal membuka galeri: $e');
    }
  }

  void _hapusFoto() {
    setState(() {
      _fotoBytes = null;
      _fotoUrl = '';
    });
  }

  Future<void> _submit() async {
    if (_menyimpan) return;
    final store = context.read<AppStore>();
    final price = int.tryParse(_price.text.replaceAll(RegExp(r'\D'), '')) ?? 0;
    final stockParsed = double.tryParse(_stock.text.trim()) ?? 0;
    final stock = stockParsed < 0 ? 0 : stockParsed.round();

    if (_name.text.trim().isEmpty || price == 0) {
      setState(() => _error = 'Isi nama menu dan harga yang valid.');
      return;
    }

    setState(() {
      _menyimpan = true;
      _error = '';
    });

    try {
      // Unggah foto baru ke Cloudinary terlebih dahulu sebelum simpan ke Firestore.
      if (_fotoBytes != null) {
        setState(() => _mengunggah = true);
        final url = await CloudinaryService().unggahFotoBytes(_fotoBytes!);
        if (!mounted) return;
        setState(() {
          _fotoUrl = url;
          _fotoBytes = null;
          _mengunggah = false;
        });
      }

      final description = _description.text.trim();
      final err = await store.saveSellerMenu(
        id: widget.initialItem?.id,
        name: _name.text.trim(),
        price: price,
        stock: stock,
        category: _category,
        description: description.isEmpty
            ? 'Menu pilihan dari ${store.sellerStand.name}.'
            : description,
        icon: foodIconOptions[_iconIndex],
        photoUrl: _fotoUrl,
      );
      if (!mounted) return;
      if (err != null) {
        setState(() {
          _menyimpan = false;
          _error = err;
        });
        return;
      }
      Navigator.of(context).pop();
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _menyimpan = false;
        _mengunggah = false;
        _error = 'Gagal menyimpan menu: $e';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final editing = widget.initialItem != null;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            ScreenHeader(title: editing ? 'Ubah Menu' : 'Tambah Menu'),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const FieldLabel('Foto menu'),
                    _buildKotakFoto(),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        if (_fotoBytes != null || _fotoUrl.isNotEmpty)
                          TextButton.icon(
                            onPressed: _menyimpan ? null : _hapusFoto,
                            icon: const Icon(Icons.delete_outline_rounded,
                                size: 18),
                            label: const Text('Hapus foto'),
                          )
                        else
                          TextButton.icon(
                            onPressed: _menyimpan
                                ? null
                                : () => setState(() => _iconIndex =
                                    (_iconIndex + 1) % foodIconOptions.length),
                            icon: const Icon(Icons.autorenew_rounded, size: 18),
                            label: const Text('Ganti ikon cadangan'),
                          ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    LabeledField(
                      label: 'Nama menu',
                      child: HapField(
                        controller: _name,
                        hint: 'Contoh: Nasi Ayam Geprek',
                      ),
                    ),
                    const SizedBox(height: 16),
                    LabeledField(
                      label: 'Harga (Rp)',
                      child: HapField(
                        controller: _price,
                        hint: '12000',
                        keyboardType: TextInputType.number,
                        tabular: true,
                      ),
                    ),
                    const SizedBox(height: 16),
                    LabeledField(
                      label: 'Stok hari ini',
                      child: HapField(
                        controller: _stock,
                        hint: '15',
                        keyboardType: TextInputType.number,
                        tabular: true,
                      ),
                    ),
                    const SizedBox(height: 16),
                    const FieldLabel('Kategori'),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final c in MenuCategory.values)
                          HapChip(
                            label: c.label,
                            selected: _category == c,
                            horizontal: 16,
                            vertical: 8,
                            fontSize: 13,
                            onTap: () => setState(() => _category = c),
                          ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    LabeledField(
                      label: 'Deskripsi singkat',
                      child: HapField(
                        controller: _description,
                        hint: 'Tulis bahan utama atau level pedas',
                        maxLines: 3,
                        vertical: 14,
                      ),
                    ),
                    if (_error.isNotEmpty) ...[
                      const SizedBox(height: 12),
                      ErrorText(_error),
                    ],
                    const SizedBox(height: 24),
                    PrimaryButton(
                      label: _mengunggah
                          ? 'Mengunggah foto...'
                          : (_menyimpan ? 'Menyimpan...' : 'Simpan'),
                      onPressed: _menyimpan ? null : _submit,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildKotakFoto() {
    final placeholder = Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(iconFor(foodIconOptions[_iconIndex]),
            size: 36, color: const Color(0xA6302B27)),
        const SizedBox(height: 8),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.add_a_photo_rounded,
                size: 16, color: AppColors.textSoft),
            const SizedBox(width: 6),
            Text(
              'Ketuk untuk unggah foto',
              style: hapText(12,
                  weight: FontWeight.w600, color: AppColors.textSoft),
            ),
          ],
        ),
      ],
    );

    Widget isi;
    if (_fotoBytes != null) {
      isi = Image.memory(_fotoBytes!, fit: BoxFit.cover);
    } else if (_fotoUrl.isNotEmpty) {
      isi = Image.network(
        CloudinaryService.thumbnail(_fotoUrl, 600),
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) => placeholder,
      );
    } else {
      isi = placeholder;
    }

    return Material(
      color: AppColors.surface,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: Color(0x26302B27)),
      ),
      child: InkWell(
        onTap: _menyimpan ? null : _pilihFoto,
        child: SizedBox(width: double.infinity, height: 144, child: isi),
      ),
    );
  }
}
