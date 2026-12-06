# Pengujian Aplikasi Hap!

Penanggung jawab: Herlina Dwi Septiana (Testing dan Dokumentasi)

Pengujian dilakukan dalam tiga tahap dengan metode **black box**: setiap skenario dijalankan dari sisi pengguna, lalu hasilnya dicek langsung di Cloud Firestore.

- Aplikasi dijalankan dari build web Flutter di Chrome berukuran layar HP (393×852).
- Pembeli, penjual, dan admin dibuka di sesi terpisah, seolah memakai tiga HP berbeda.
- Backend yang dipakai adalah project Firebase asli kelompok.
- Build APK release juga diuji.

## Ringkasan hasil

| Tahap | Tanggal | Lulus | Lulus dengan catatan | Gagal | Total |
|---|---|---|---|---|---|
| 1 (sebelum perbaikan) | 28 Nov 2026 | 12 | 1 | 7 | 20 |
| 2 (sesudah perbaikan) | 29 Nov 2026 | 20 | 0 | 0 | 20 |
| 3 (uji akhir) | 7 Des 2026 | **25** | 0 | 0 | **25** |

Bug yang ditemukan selama pengujian dicatat sebagai GitHub Issues **#1–#25**, dengan nomor issue sama dengan nomor bug. Setiap issue berisi langkah, hasil yang diharapkan, hasil aktual, dan commit perbaikannya.

## Skenario uji

| ID | Skenario | Hasil akhir |
|---|---|---|
| UJ-01 | Daftar akun pembeli (langsung aktif) | Lulus |
| UJ-02 | Daftar akun penjual (menunggu verifikasi admin) | Lulus |
| UJ-03 | Login diarahkan sesuai peran | Lulus |
| UJ-04 | Login gagal dengan pesan yang jelas | Lulus |
| UJ-05 | Logout | Lulus |
| UJ-06 | Cari stand/menu dan filter kategori | Lulus |
| UJ-07 | Halaman stand dan detail menu, sisa stok sesuai Firestore | Lulus |
| UJ-08 | Jumlah pesanan dibatasi stok | Lulus |
| UJ-09 | Keranjang hanya untuk satu stand | Lulus |
| UJ-10 | Ubah jumlah dan catatan di keranjang | Lulus |
| UJ-11 | Checkout: nomor antrean, pesanan tersimpan, stok berkurang | Lulus |
| UJ-12 | Checkout ditolak bila stok berubah dan tidak cukup | Lulus |
| UJ-13 | Pesanan masuk ke penjual secara real-time | Lulus |
| UJ-14 | Status Menunggu → Diproses → Siap → Selesai terlihat di HP pembeli | Lulus |
| UJ-15 | Pembeli membatalkan pesanan, stok kembali | Lulus |
| UJ-16 | Penjual menolak pesanan dengan alasan | Lulus |
| UJ-17 | Tandai "tidak diambil" setelah lewat 30 menit dari jam ambil | Lulus |
| UJ-18 | Riwayat pesanan tetap ada setelah aplikasi dibuka ulang | Lulus |
| UJ-19 | Rating dan ulasan setelah pesanan selesai | Lulus |
| UJ-20 | Admin menyetujui/menolak penjual dan menonaktifkan akun | Lulus |
| UJ-21 | Splash screen ke login | Lulus |
| UJ-22 | Foto bawaan stand dan menu | Lulus |
| UJ-23 | Upload foto menu ke Cloudinary | Lulus |
| UJ-24 | Admin menghapus stand (ditolak bila ada pesanan aktif) | Lulus |
| UJ-25 | Build APK release | Lulus |

## Uji Security Rules

Sebelum di-publish, `firestore.rules` diuji di Firebase Emulator dengan 56 skenario:

- **31 akses yang memang boleh:** 30 diizinkan, dan satu yang ditolak adalah bug 5 (sudah diperbaiki).
- **21 percobaan yang harus ditolak:** semuanya ditolak, misalnya:
  - daftar langsung sebagai admin
  - membaca pesanan orang lain
  - mengubah status pesanan sendiri
  - memberi rating dua kali
  - mengubah harga menu stand lain

Setelah di-publish, rules diuji lagi langsung ke Firebase, dan semua alur aplikasi tetap berjalan.

## Uji otomatis

```
flutter test      # 19 tes: aturan keranjang dan stok, jam ambil, batas 30 menit,
                  # ringkasan stand, pesan galat, format tanggal/rupiah, splash
flutter analyze   # 0 error, 0 warning
```

## Keterbatasan yang diketahui

Celah berikut tidak bisa ditutup hanya dengan Security Rules. Menutupnya butuh Cloud Functions, yang memerlukan paket Firebase berbayar.

- Pembeli yang login secara teknis bisa mengubah angka stok menu di luar proses checkout.
- Total harga pesanan tidak dihitung ulang di server. Pembayarannya tunai di tempat, dan penjual melihat rincian menunya.
- Penjual bisa menambah catatan "tidak diambil" pembeli.
- Penghitung nomor antrean harian bisa diubah oleh pengguna yang login.

Selain itu, nomor antrean (A-001, A-002, …) dihitung per hari untuk semua stand, bukan per stand.
