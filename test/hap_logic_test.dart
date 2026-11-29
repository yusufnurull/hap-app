import 'package:flutter_test/flutter_test.dart';

import 'package:hap/core/utils/formatters.dart';
import 'package:hap/core/constants/order_status.dart';
import 'package:hap/core/utils/hap_logic.dart';
import 'package:hap/data/mock_data.dart';
import 'package:hap/models/order_model.dart';
import 'package:hap/providers/cart_provider.dart';

void main() {
  test('formatRupiah memakai titik ribuan', () {
    expect(formatRupiah(12000), 'Rp12.000');
    expect(formatRupiah(214000), 'Rp214.000');
  });

  test('keranjang hanya boleh satu stand', () {
    final cart = initialCart; // bu-sri
    expect(canAddDirectlyToCart(cart, 'bu-sri'), isTrue);
    expect(canAddDirectlyToCart(cart, 'mas-joko'), isFalse);
  });

  test('jumlah di keranjang dibatasi stok', () {
    final geprek = mockMenus.firstWhere((m) => m.id == 'ayam-geprek'); // stok 3
    final cart = addItemToCart(CartState.empty, geprek, qtyToAdd: 10);
    expect(cart.items['ayam-geprek'], 3);
  });

  test('adjustCartToStock membuang menu habis', () {
    final menus = setMenuStock(mockMenus, 'ayam-geprek', 0);
    final result = adjustCartToStock(initialCart, menus);
    expect(result.changed, isTrue);
    expect(result.cart.items.containsKey('ayam-geprek'), isFalse);
  });

  test('pesanan siap lewat 30 menit dianggap overdue', () {
    expect(isPickupOverdue('11.15', nowTime: '11.55'), isTrue);
    expect(isPickupOverdue('11.40', nowTime: '11.55'), isFalse);
  });

  test('jam ambil dimulai 15 menit dari sekarang sampai jam tutup', () {
    final slot = buatSlotJamAmbil(
      sekarang: DateTime(2026, 11, 29, 12, 54),
      jamBuka: '07.00',
      jamTutup: '15.00',
    );
    expect(slot, [
      '13.15', '13.30', '13.45', '14.00',
      '14.15', '14.30', '14.45', '15.00',
    ]);
  });

  test('jam ambil sebelum stand buka dimulai dari jam buka', () {
    final slot = buatSlotJamAmbil(
      sekarang: DateTime(2026, 11, 29, 6, 50),
      jamBuka: '07.30',
      jamTutup: '16.00',
    );
    expect(slot.first, '07.30');
  });

  test('jam ambil kosong kalau stand hampir tutup', () {
    final slot = buatSlotJamAmbil(
      sekarang: DateTime(2026, 11, 29, 14, 50),
      jamTutup: '15.00',
    );
    expect(slot, isEmpty);
  });

  test('jam ambil yang sudah lewat terdeteksi', () {
    final sekarang = DateTime(2026, 11, 29, 12, 54);
    expect(jamAmbilSudahLewat('11.30', sekarang), isTrue);
    expect(jamAmbilSudahLewat('13.15', sekarang), isFalse);
  });

  test('formatTanggal memakai nama hari dan bulan Indonesia', () {
    expect(formatTanggal(DateTime(2026, 11, 29)), 'Minggu, 29 November');
    expect(formatTanggal(DateTime(2026, 12, 1)), 'Selasa, 1 Desember');
  });

  test('ringkasan stand dihitung dari pesanan hari ini', () {
    SellerOrderModel pesanan(String kode, SellerOrderStatus status,
            List<OrderLineItem> items) =>
        SellerOrderModel(
          id: kode,
          orderCode: kode,
          buyerName: 'Uji',
          pickupTime: '12.00',
          createdAt: '11.00',
          status: status,
          items: items,
        );
    const cireng =
        OrderLineItem(menuId: 'c', name: 'Cireng', quantity: 2, price: 6000);
    const mie =
        OrderLineItem(menuId: 'm', name: 'Mie', quantity: 1, price: 10000);

    final r = hitungRingkasanStand([
      pesanan('A-001', SellerOrderStatus.selesai, [cireng, mie]),
      pesanan('A-002', SellerOrderStatus.selesai, [cireng]),
      pesanan('A-003', SellerOrderStatus.dibatalkan, [mie]),
      pesanan('A-004', SellerOrderStatus.baru, [mie, mie, mie]),
    ]);

    expect(r.selesai, 2);
    expect(r.pendapatan, 34000); // 12000 + 10000 + 12000
    expect(r.dibatalkan, 1);
    expect(r.menuTerlaris, 'Cireng');
    expect(r.porsiTerlaris, 4);
  });

  test('ringkasan stand kosong kalau belum ada pesanan', () {
    final r = hitungRingkasanStand(const []);
    expect(r.selesai, 0);
    expect(r.pendapatan, 0);
    expect(r.menuTerlaris, isNull);
  });

  test('pesanan hari sebelumnya yang belum selesai pindah ke riwayat', () {
    OrderModel pesanan(String kode, OrderStatus status, DateTime? dibuat) =>
        OrderModel(
          id: kode,
          orderCode: kode,
          buyerName: 'Uji',
          standId: 's',
          standName: 'Stand',
          pickupTime: '12.00',
          status: status,
          paymentMethod: 'Bayar di tempat',
          items: const [],
          timeline: const [],
          createdAt: dibuat,
        );
    final sekarang = DateTime(2026, 11, 29, 13, 0);
    final kemarin = DateTime(2026, 11, 27, 15, 7);
    final tadi = DateTime(2026, 11, 29, 12, 54);

    final basi = pesanan('A-001', OrderStatus.menunggu, kemarin);
    final hariIni = pesanan('A-002', OrderStatus.menunggu, tadi);
    final baruDikirim = pesanan('A-003', OrderStatus.menunggu, null);
    final selesaiKemarin = pesanan('A-004', OrderStatus.selesai, kemarin);

    expect(pesananKedaluwarsa(basi, sekarang), isTrue);
    expect(pesananKedaluwarsa(hariIni, sekarang), isFalse);
    expect(pesananKedaluwarsa(baruDikirim, sekarang), isFalse);
    expect(pesananKedaluwarsa(selesaiKemarin, sekarang), isFalse);

    final split = splitBuyerOrders(
      [basi, hariIni, baruDikirim, selesaiKemarin],
      sekarang: sekarang,
    );
    expect(split.active.map((o) => o.id), ['A-002', 'A-003']);
    expect(split.history.map((o) => o.id), ['A-001', 'A-004']);
  });

  test('formatTanggalPendek', () {
    expect(formatTanggalPendek(DateTime(2026, 11, 27)), '27 Nov');
  });
}
