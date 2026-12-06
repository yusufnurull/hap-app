// Layanan unggah dan akses gambar Cloudinary.
//
// Memakai unsigned upload preset, jadi tidak ada API secret di dalam kode.
// Cloud name dan nama preset boleh di-commit karena bukan rahasia.
//
// Butuh paket: flutter pub add http image_picker

import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';

class CloudinaryService {
  CloudinaryService({http.Client? client}) : _client = client ?? http.Client();

  static const String cloudName = 'yrvxf2by';
  static const String uploadPreset = 'hap_unsigned';
  static const String folder = 'hap/menu';

  final http.Client _client;

  Uri get _uploadUri =>
      Uri.parse('https://api.cloudinary.com/v1_1/$cloudName/image/upload');

  /// Mengunggah foto dari [File] (Android/iOS) atau [XFile], lalu mengembalikan URL https-nya.
  Future<String> unggahFoto(Object file) async {
    if (file is File) {
      return _kirimUpload(await http.MultipartFile.fromPath('file', file.path));
    }
    if (file is XFile) {
      return unggahFotoBytes(await file.readAsBytes(), filename: file.name);
    }
    throw ArgumentError.value(file, 'file', 'Expected a File or XFile');
  }

  /// Mengunggah foto dari [Uint8List] (mendukung Web maupun Android/iOS).
  Future<String> unggahFotoBytes(
    Uint8List bytes, {
    String filename = 'foto.jpg',
  }) async {
    return _kirimUpload(
      http.MultipartFile.fromBytes('file', bytes, filename: filename),
    );
  }

  Future<String> _kirimUpload(http.MultipartFile filePart) async {
    final request = http.MultipartRequest('POST', _uploadUri)
      ..fields['upload_preset'] = uploadPreset
      ..fields['folder'] = folder
      ..files.add(filePart);

    final streamed = await _client.send(request);
    final body = await streamed.stream.bytesToString();

    if (streamed.statusCode != 200) {
      throw Exception('Gagal mengunggah foto (${streamed.statusCode}): $body');
    }

    final json = jsonDecode(body) as Map<String, dynamic>;
    return json['secure_url'] as String;
  }

  /// URL versi kecil untuk kartu menu, supaya hemat kuota dan cepat dimuat.
  /// Contoh: thumbnail(url, 300) -> .../upload/w_300,c_fill,q_auto,f_auto/...
  static String thumbnail(String url, int width) {
    if (url.isEmpty || !url.contains('/upload/')) return url;
    return url.replaceFirst(
      '/upload/',
      '/upload/w_$width,c_fill,q_auto,f_auto/',
    );
  }
}
