// Profil stand milik penjual: ringkasan, status buka/tutup, dan info stand.

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/hap_logic.dart';
import '../../models/stand_model.dart';
import '../../providers/app_store.dart';
import '../../services/auth_service.dart';
import '../../widgets/common.dart';

class StandProfileScreen extends StatefulWidget {
  const StandProfileScreen({super.key});

  @override
  State<StandProfileScreen> createState() => _StandProfileScreenState();
}

class _StandProfileScreenState extends State<StandProfileScreen> {
  late final TextEditingController _name;
  late final TextEditingController _foodTypes;
  late final TextEditingController _openHours;
  bool _saved = false;

  /// Id stand yang datanya sudah dimasukkan ke form. Null = belum.
  String? _standTerisi;

  @override
  void initState() {
    super.initState();
    _name = TextEditingController();
    _foodTypes = TextEditingController();
    _openHours = TextEditingController();
    final store = context.read<AppStore>();
    final stand = store.sellerStand;
    if (store.standById(stand.id) != null) _isiForm(stand);
  }

  /// Mengisi form dengan data stand dari Firestore.
  void _isiForm(StandModel stand) {
    _standTerisi = stand.id;
    _name.text = stand.name;
    _foodTypes.text = stand.foodTypes;
    _openHours.text = stand.openHours;
  }

  @override
  void dispose() {
    _name.dispose();
    _foodTypes.dispose();
    _openHours.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final store = context.read<AppStore>();
    final stand = store.sellerStand;
    final messenger = ScaffoldMessenger.of(context);

    void pesan(String teks) {
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(teks)));
    }

    // Jangan simpan sebelum data stand asli termuat, supaya form yang masih
    // kosong tidak menimpa data di Firestore.
    if (store.standById(stand.id) == null || _standTerisi != stand.id) {
      pesan('Data stand belum termuat. Coba lagi sebentar.');
      return;
    }
    if (_name.text.trim().isEmpty) {
      pesan('Nama stand tidak boleh kosong.');
      return;
    }

    final galat = await store.updateStandInfo(
      stand.id,
      name: _name.text.trim(),
      foodTypes:
          _foodTypes.text.trim().isEmpty ? stand.foodTypes : _foodTypes.text.trim(),
      openHours:
          _openHours.text.trim().isEmpty ? stand.openHours : _openHours.text.trim(),
    );
    if (!mounted) return;
    if (galat != null) {
      pesan(galat);
      return;
    }
    setState(() => _saved = true);
  }

  void _showTodayOrders(RingkasanStand ringkasan) {
    final daftar = ringkasan.daftarSelesai;
    showHapSheet<void>(
      context,
      builder: (ctx) => ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(ctx).size.height * 0.82,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 8, 8),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Pesanan Selesai Hari Ini',
                            style: hapText(18, weight: FontWeight.w700)),
                        Text(
                            '${formatTanggal(DateTime.now())} · ${daftar.length} pesanan',
                            style: hapText(13, color: AppColors.textMuted)),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: 'Tutup daftar pesanan',
                    onPressed: () => Navigator.of(ctx).pop(),
                    icon: const Icon(Icons.close_rounded, size: 20),
                  ),
                ],
              ),
            ),
            Flexible(
              child: ListView.separated(
                shrinkWrap: true,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: daftar.length,
                separatorBuilder: (_, __) => const RowDivider(),
                itemBuilder: (_, i) {
                  final o = daftar[i];
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(o.orderCode,
                                style: hapText(15,
                                    weight: FontWeight.w700, tabular: true)),
                            Text('${o.buyerName} · ambil ${o.pickupTime}',
                                style: hapText(12,
                                    color: AppColors.textMuted, tabular: true)),
                          ],
                        ),
                        Text(formatRupiah(calculateOrderTotal(o.items)),
                            style: hapText(14,
                                weight: FontWeight.w700, tabular: true)),
                      ],
                    ),
                  );
                },
              ),
            ),
            Container(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
              decoration: const BoxDecoration(
                border: Border(top: BorderSide(color: AppColors.surface)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Total pendapatan',
                      style: hapText(14, weight: FontWeight.w600)),
                  Text(formatRupiah(ringkasan.pendapatan),
                      style: hapText(16,
                          weight: FontWeight.w800,
                          color: AppColors.primary,
                          tabular: true)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final store = context.watch<AppStore>();
    final stand = store.sellerStand;
    final ringkasan = hitungRingkasanStand(store.sellerOrders);

    // Data stand baru termuat (atau penjual ganti stand): isi form sekali.
    if (store.standById(stand.id) != null && _standTerisi != stand.id) {
      _standTerisi = stand.id;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) setState(() => _isiForm(store.sellerStand));
      });
    }

    Widget stat(String label, Widget value) => Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label,
                  style: hapText(12,
                      weight: FontWeight.w500, color: AppColors.textMuted)),
              const SizedBox(height: 2),
              value,
            ],
          ),
        );

    return Column(
      children: [
        RoleHeader(
          subtitle: stand.locationNote,
          badge: 'Hap! Penjual',
          title: 'Profil Stand',
        ),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.background,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.surface),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Ringkasan hari ini',
                          style: hapText(16, weight: FontWeight.w700)),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          stat(
                            'Pesanan selesai',
                            Text('${ringkasan.selesai}',
                                style: hapText(22,
                                    weight: FontWeight.w800, tabular: true)),
                          ),
                          stat(
                            'Pendapatan',
                            Text(formatRupiah(ringkasan.pendapatan),
                                style: hapText(18,
                                    weight: FontWeight.w800,
                                    color: AppColors.primary,
                                    tabular: true)),
                          ),
                          stat(
                            'Dibatalkan',
                            Text('${ringkasan.dibatalkan}',
                                style: hapText(22,
                                    weight: FontWeight.w800, tabular: true)),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text('Menu terlaris',
                          style: hapText(12,
                              weight: FontWeight.w500,
                              color: AppColors.textMuted)),
                      Text.rich(
                        TextSpan(
                          text: ringkasan.menuTerlaris == null
                              ? 'Belum ada pesanan selesai'
                              : '${ringkasan.menuTerlaris} ',
                          children: [
                            if (ringkasan.menuTerlaris != null)
                              TextSpan(
                                text: '(${ringkasan.porsiTerlaris} porsi)',
                                style: hapText(13, color: AppColors.textMuted),
                              ),
                          ],
                        ),
                        style: hapText(15, weight: FontWeight.w600),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Diperbarui otomatis dari pesanan hari ini · ${formatTanggal(DateTime.now())}',
                        style: hapText(11, color: AppColors.textMuted),
                      ),
                      TextButton(
                        onPressed: () => _showTodayOrders(ringkasan),
                        style: TextButton.styleFrom(
                          padding: EdgeInsets.zero,
                          minimumSize: const Size(0, 32),
                          alignment: Alignment.centerLeft,
                        ),
                        child: Text('Lihat pesanan hari ini',
                            style: hapText(13,
                                weight: FontWeight.w700,
                                color: AppColors.primary)),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.surface),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Status operasional',
                                style: hapText(12,
                                    weight: FontWeight.w500,
                                    color: AppColors.textMuted)),
                            const SizedBox(height: 2),
                            Text(
                              stand.isOpen ? 'Stand Buka' : 'Stand Tutup',
                              style: hapText(
                                18,
                                weight: FontWeight.w700,
                                color: stand.isOpen
                                    ? AppColors.success
                                    : const Color(0xA6302B27),
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              stand.isOpen
                                  ? 'Pembeli bisa memesan menu sekarang.'
                                  : 'Menu tetap terlihat, tapi tidak bisa dipesan.',
                              style: hapText(12, color: AppColors.textMuted),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      HapSwitch(
                        value: stand.isOpen,
                        width: 64,
                        height: 36,
                        activeColor: AppColors.success,
                        onChanged: (_) => store.toggleStandOpen(stand.id),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                LabeledField(
                  label: 'Nama stand',
                  child: HapField(
                    controller: _name,
                    onChanged: (_) => setState(() => _saved = false),
                  ),
                ),
                const SizedBox(height: 14),
                LabeledField(
                  label: 'Deskripsi / jenis makanan',
                  child: HapField(
                    controller: _foodTypes,
                    onChanged: (_) => setState(() => _saved = false),
                  ),
                ),
                const SizedBox(height: 14),
                LabeledField(
                  label: 'Jam buka–tutup',
                  child: HapField(
                    controller: _openHours,
                    tabular: true,
                    onChanged: (_) => setState(() => _saved = false),
                  ),
                ),
                if (_saved) ...[
                  const SizedBox(height: 12),
                  Text('Perubahan profil stand disimpan.',
                      style: hapText(13,
                          weight: FontWeight.w600, color: AppColors.success)),
                ],
                const SizedBox(height: 16),
                PrimaryButton(label: 'Simpan Profil Stand', onPressed: _save),
                const SizedBox(height: 12),
                OutlineAction(
                  label: 'Keluar',
                  height: 48,
                  fontSize: 14,
                  onPressed: () async {
                    try {
                      await AuthService().keluar();
                      if (!context.mounted) return;
                      Navigator.of(context).popUntil((route) => route.isFirst);
                    } catch (error) {
                      if (!context.mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Gagal keluar: $error')),
                      );
                    }
                  },
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
