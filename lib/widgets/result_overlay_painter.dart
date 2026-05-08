import 'package:flutter/material.dart';
import '../models/text_block.dart';

class ResultOverlayPainter extends CustomPainter {
  final List<TextBlock> blocks;
  final bool showTranslation;
  final double opacity;

  const ResultOverlayPainter({
    required this.blocks,
    required this.showTranslation,
    required this.opacity,
  });

  @override
  void paint(Canvas canvas, Size size) {
    for (final block in blocks) {
      final rect = Rect.fromLTWH(
        block.left * size.width,
        block.top * size.height,
        block.width * size.width,
        block.height * size.height,
      );

      final bgPaint = Paint()
        ..color = showTranslation
            ? const Color(0xFF1565C0).withOpacity(opacity)
            : const Color(0xFF2E7D32).withOpacity(opacity);

      canvas.drawRRect(
        RRect.fromRectAndRadius(rect, const Radius.circular(6)),
        bgPaint,
      );

      final text = showTranslation
          ? (block.translatedText.isNotEmpty
          ? block.translatedText
          : block.originalText)
          : block.originalText;

      if (text.trim().isEmpty) continue;

      final isRTL = RegExp(r'[\u0600-\u06FF]').hasMatch(text);
      final fontSize = _adaptiveFontSize(rect);

      final tp = TextPainter(
        text: TextSpan(
          text: text,
          style: TextStyle(
            color: Colors.white,
            fontSize: fontSize,
            fontWeight: FontWeight.w600,
            height: 1.1,
            shadows: const [Shadow(color: Colors.black54, blurRadius: 3)],
          ),
        ),
        textDirection: isRTL ? TextDirection.rtl : TextDirection.ltr,
        maxLines: 5,
        ellipsis: '…',
      )..layout(maxWidth: rect.width - 8);

      final dy = (rect.top + (rect.height - tp.height) / 2)
          .clamp(rect.top + 2, rect.bottom - tp.height - 2);
      final dx = isRTL ? rect.right - tp.width - 4 : rect.left + 4;

      tp.paint(canvas, Offset(dx, dy));
    }
  }

  double _adaptiveFontSize(Rect rect) {
    final area = rect.width * rect.height;
    if (area < 2000) return 9;
    if (area < 5000) return 11;
    if (area < 10000) return 13;
    return 15;
  }

  @override
  bool shouldRepaint(covariant ResultOverlayPainter old) =>
      old.blocks != blocks ||
          old.showTranslation != showTranslation ||
          old.opacity != opacity;
}