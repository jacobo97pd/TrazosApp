import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';

import '../core/theme.dart';

/// Genera el PNG (bytes) de un marcador circular con la foto de perfil del
/// corredor y un anillo del color de su territorio. Si no hay foto o falla la
/// descarga, dibuja las iniciales sobre un círculo del color.
///
/// El resultado se usa como icono de marcador en AdaptiveMap (Google/Apple).
Future<Uint8List> buildAvatarMarker({
  String? photoUrl,
  required String initials,
  required Color ringColor,
  double size = 132,
}) async {
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder);
  final center = Offset(size / 2, size / 2);
  final radius = size / 2;
  const ring = 7.0;
  final innerR = radius - ring;

  // Anillo de color + borde de tinta.
  canvas.drawCircle(center, radius, Paint()..color = ringColor);
  canvas.drawCircle(center, radius - 5, Paint()..color = AppColors.background);

  ui.Image? photo;
  if (photoUrl != null && photoUrl.trim().isNotEmpty) {
    try {
      final file = await DefaultCacheManager().getSingleFile(photoUrl.trim());
      photo = await decodeImageFromList(await file.readAsBytes());
    } catch (_) {/* sin foto: caemos a iniciales */}
  }

  if (photo != null) {
    canvas.save();
    canvas.clipPath(
      Path()..addOval(Rect.fromCircle(center: center, radius: innerR)),
    );
    paintImage(
      canvas: canvas,
      rect: Rect.fromCircle(center: center, radius: innerR),
      image: photo,
      fit: BoxFit.cover,
    );
    canvas.restore();
  } else {
    canvas.drawCircle(center, innerR, Paint()..color = ringColor);
    final tp = TextPainter(
      textDirection: TextDirection.ltr,
      text: TextSpan(
        text: initials,
        style: AppTextStyles.cifra(size * 0.42, color: AppColors.onAccent),
      ),
    )..layout();
    tp.paint(canvas, center - Offset(tp.width / 2, tp.height / 2));
  }

  final image =
      await recorder.endRecording().toImage(size.toInt(), size.toInt());
  final data = await image.toByteData(format: ui.ImageByteFormat.png);
  return data!.buffer.asUint8List();
}

/// Nodo de salida del trazo: punto de hueso con aro rojo.
Future<Uint8List> buildNodeMarker({double size = 64}) async {
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder);
  final c = Offset(size / 2, size / 2);
  canvas
    ..drawCircle(c, size / 2, Paint()..color = AppColors.background)
    ..drawCircle(c, size * 0.43, Paint()..color = AppColors.trazo)
    ..drawCircle(c, size * 0.2, Paint()..color = AppColors.textPrimary);
  final image =
      await recorder.endRecording().toImage(size.toInt(), size.toInt());
  final data = await image.toByteData(format: ui.ImageByteFormat.png);
  return data!.buffer.asUint8List();
}

/// Corredor en el mapa: disco de tinta con aro rojo. [haz] añade una luz hacia
/// arriba, que es hacia donde se corre cuando la cámara gira con el corredor.
Future<Uint8List> buildRunnerMarker({
  required bool haz,
  double size = 264,
}) async {
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder);
  final c = Offset(size / 2, size / 2);
  if (haz) {
    final luz = Rect.fromCircle(center: c, radius: size / 2);
    canvas.drawArc(
      luz,
      -math.pi / 2 - 0.42,
      0.84,
      true,
      Paint()
        ..shader = RadialGradient(colors: [
          AppColors.textPrimary.withValues(alpha: 0.6),
          AppColors.textPrimary.withValues(alpha: 0),
        ]).createShader(luz),
    );
  }
  canvas
    ..drawCircle(
        c, size * 0.29, Paint()..color = AppColors.trazo.withValues(alpha: 0.3))
    ..drawCircle(c, size * 0.225, Paint()..color = AppColors.trazo)
    ..drawCircle(c, size * 0.19, Paint()..color = AppColors.background);
  const icono = Icons.directions_run_rounded;
  final tp = TextPainter(
    textDirection: TextDirection.ltr,
    text: TextSpan(
      text: String.fromCharCode(icono.codePoint),
      style: TextStyle(
        fontSize: size * 0.25,
        fontFamily: icono.fontFamily,
        package: icono.fontPackage,
        color: AppColors.textPrimary,
      ),
    ),
  )..layout();
  tp.paint(canvas, c - Offset(tp.width / 2, tp.height / 2));
  final image =
      await recorder.endRecording().toImage(size.toInt(), size.toInt());
  final data = await image.toByteData(format: ui.ImageByteFormat.png);
  return data!.buffer.asUint8List();
}

/// Iniciales (máx 2) a partir de un nombre.
String initialsOf(String name) {
  final words =
      name.trim().split(RegExp(r'\s+')).where((w) => w.isNotEmpty).toList();
  if (words.isEmpty) return '?';
  if (words.length == 1) {
    return words.first.substring(0, 1).toUpperCase();
  }
  return (words.first.substring(0, 1) + words[1].substring(0, 1)).toUpperCase();
}
