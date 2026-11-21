import 'package:flutter/material.dart';
import 'package:qr/qr.dart';

import '../../core/theme.dart';
import '../../core/translations.dart';

class QrCodeWidget extends StatelessWidget {
  final String data;
  final double size;
  final Color foreground;
  final Color background;

  const QrCodeWidget({
    super.key,
    required this.data,
    this.size = 140,
    this.foreground = Colors.black,
    this.background = Colors.white,
  });

  @override
  Widget build(BuildContext context) {
    final qr = QrCode.fromData(data: data, errorCorrectLevel: QrErrorCorrectLevel.M);
    final image = QrImage(qr);
    return CustomPaint(
      size: Size.square(size),
      painter: _QrPainter(image: image, foreground: foreground, background: background),
    );
  }
}

class QrCodeCard extends StatelessWidget {
  final String title;
  final String data;
  final String? caption;

  const QrCodeCard({
    super.key,
    required this.title,
    required this.data,
    this.caption,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(children: [
          Row(children: [
            const Icon(Icons.qr_code_2, size: 18, color: AppColors.blue),
            const SizedBox(width: 8),
            Expanded(child: AppText(title, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800))),
          ]),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), border: Border.all(color: AppColors.border)),
            child: QrCodeWidget(data: data, size: 132),
          ),
          if (caption != null) ...[
            const SizedBox(height: 10),
            AppText(caption!, style: const TextStyle(fontSize: 10.5, color: AppColors.muted), textAlign: TextAlign.center),
          ],
        ]),
      ),
    );
  }
}

class _QrPainter extends CustomPainter {
  final QrImage image;
  final Color foreground;
  final Color background;

  const _QrPainter({required this.image, required this.foreground, required this.background});

  @override
  void paint(Canvas canvas, Size size) {
    const quiet = 4;
    final total = image.moduleCount + quiet * 2;
    final side = size.width < size.height ? size.width : size.height;
    final module = side / total;
    final left = (size.width - side) / 2;
    final top = (size.height - side) / 2;

    canvas.drawRect(Rect.fromLTWH(left, top, side, side), Paint()..color = background);
    final darkPaint = Paint()..color = foreground;
    for (var row = 0; row < image.moduleCount; row++) {
      for (var col = 0; col < image.moduleCount; col++) {
        if (!image.isDark(row, col)) continue;
        canvas.drawRect(
          Rect.fromLTWH(left + (col + quiet) * module, top + (row + quiet) * module, module + 0.6, module + 0.6),
          darkPaint,
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant _QrPainter oldDelegate) =>
      oldDelegate.image != image || oldDelegate.foreground != foreground || oldDelegate.background != background;
}
