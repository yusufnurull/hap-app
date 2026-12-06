// Fungsi format untuk nilai yang ditampilkan kepada pengguna.

/// 12000 -> "Rp12.000"
String formatRupiah(num amount) {
  final rounded = amount.round();
  final formatted = rounded.toString().replaceAllMapped(
        RegExp(r'\B(?=(\d{3})+(?!\d))'),
        (_) => '.',
      );
  return 'Rp$formatted';
}


const List<String> _namaHari = [
  'Senin', 'Selasa', 'Rabu', 'Kamis', 'Jumat', 'Sabtu', 'Minggu',
];

const List<String> _namaBulan = [
  'Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni',
  'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember',
];

/// DateTime(2026, 11, 29) -> "Minggu, 29 November"
String formatTanggal(DateTime tanggal) {
  return '${_namaHari[tanggal.weekday - 1]}, '
      '${tanggal.day} ${_namaBulan[tanggal.month - 1]}';
}

/// DateTime(2026, 11, 29) -> "29 Nov"
String formatTanggalPendek(DateTime tanggal) {
  return '${tanggal.day} ${_namaBulan[tanggal.month - 1].substring(0, 3)}';
}
