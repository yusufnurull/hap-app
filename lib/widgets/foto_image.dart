// Menampilkan foto stand/menu dari assets (path berawalan `assets/`) atau
// dari URL internet (Cloudinary). Path kosong atau gagal dimuat = [fallback].

import 'package:flutter/material.dart';

import '../services/cloudinary_service.dart';

class FotoImage extends StatelessWidget {
  const FotoImage({
    super.key,
    required this.path,
    required this.fallback,
    this.width,
    this.height,
    this.radius = 12,
  });

  final String path;
  final Widget fallback;
  final double? width;
  final double? height;
  final double radius;

  @override
  Widget build(BuildContext context) {
    if (path.isEmpty) return fallback;

    final Widget gambar;
    if (path.startsWith('assets/')) {
      gambar = Image.asset(
        path,
        width: width,
        height: height,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) => fallback,
      );
    } else {
      final lebar = width != null && width!.isFinite ? width! : 400.0;
      gambar = Image.network(
        // Versi kecil dari Cloudinary supaya hemat kuota.
        CloudinaryService.thumbnail(path, (lebar * 2).round()),
        width: width,
        height: height,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) => fallback,
      );
    }
    return ClipRRect(borderRadius: BorderRadius.circular(radius), child: gambar);
  }
}
