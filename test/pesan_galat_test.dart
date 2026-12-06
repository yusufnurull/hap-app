// Pengujian pesan galat yang tampil ke pengguna (SnackBar).
//
// Di versi web, galat Firestore dari transaction bisa berupa teks
// "Error: Dart exception: [cloud_firestore/...] ...", bukan FirebaseException.

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:hap/providers/app_store.dart';
import 'package:hap/services/order_service.dart';

void main() {
  test('pesan dari OrderFailure ditampilkan apa adanya', () {
    expect(
      AppStore.pesanGalat(const OrderFailure('Pesanan ini sudah diberi rating.')),
      'Pesanan ini sudah diberi rating.',
    );
  });

  test('FirebaseException diterjemahkan sesuai kodenya', () {
    expect(
      AppStore.pesanGalat(
        FirebaseException(plugin: 'cloud_firestore', code: 'permission-denied'),
      ),
      'Akunmu tidak punya izin untuk aksi ini.',
    );
  });

  test('galat Firestore versi web dibaca dari teksnya', () {
    expect(
      AppStore.pesanGalat(
        'Error: Dart exception: [cloud_firestore/unavailable] Connection failed.',
      ),
      'Koneksi internet terputus. Coba lagi.',
    );
    expect(
      AppStore.pesanGalat('[cloud_firestore/aborted] Too much contention.'),
      'Gagal menyimpan ke server (aborted). Coba lagi.',
    );
  });

  test('awalan teknis dibuang dari pesan lain', () {
    expect(
      AppStore.pesanGalat(Exception('Keranjang masih kosong.')),
      'Keranjang masih kosong.',
    );
    expect(
      AppStore.pesanGalat('Error: Dart exception: Stand tidak ditemukan.'),
      'Stand tidak ditemukan.',
    );
  });
}
