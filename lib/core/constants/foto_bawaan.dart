// Foto bawaan stand dan menu (disimpan di assets, bukan di Cloudinary).
//
// Kuncinya adalah id dokumen Firestore (sama dengan id di mock_data.dart).
// Kalau admin mengunggah foto lewat Kelola Stand (field fotoUrl), foto
// unggahan itu yang dipakai dan foto bawaan di sini diabaikan.

const Map<String, String> fotoStandBawaan = {
  'bu-sri': 'assets/images/stand/bu-sri.jpg',
  'mas-joko': 'assets/images/stand/mas-joko.jpg',
  'pojok-minuman': 'assets/images/stand/pojok-minuman.jpg',
  'pak-darmo': 'assets/images/stand/pak-darmo.jpg',
};

const Map<String, String> fotoMenuBawaan = {
  'ayam-geprek': 'assets/images/menu/ayam-geprek.jpg',
  'ayam-kremes': 'assets/images/menu/ayam-kremes.jpg',
  'nasi-telur-balado': 'assets/images/menu/nasi-telur-balado.jpg',
  'nasi-rendang': 'assets/images/menu/nasi-rendang.jpg',
  'tahu-tempe-penyet': 'assets/images/menu/tahu-tempe-penyet.jpg',
  'mie-goreng': 'assets/images/menu/mie-goreng.jpg',
  'nasi-goreng-kampung': 'assets/images/menu/nasi-goreng-kampung.jpg',
  'cireng-rujak': 'assets/images/menu/cireng-rujak.jpg',
  'pisang-bakar': 'assets/images/menu/pisang-bakar.jpg',
  'es-teh': 'assets/images/menu/es-teh.jpg',
  'es-jeruk': 'assets/images/menu/es-jeruk.jpg',
  'kopi-gula-aren': 'assets/images/menu/kopi-gula-aren.jpg',
  'soto-ayam': 'assets/images/menu/soto-ayam.jpg',
};
