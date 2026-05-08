import 'dart:async';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import '../models/text_block.dart' as model;

class OcrResult {
  final String fullText;
  final List<model.TextBlock> blocks;
  final double imageWidth;
  final double imageHeight;

  OcrResult({
    required this.fullText,
    required this.blocks,
    required this.imageWidth,
    required this.imageHeight,
  });

  bool get isEmpty => fullText.trim().isEmpty;
}

class OcrService {
  final TextRecognizer _recognizer = TextRecognizer(
    script: TextRecognitionScript.latin,
  );

  Future<OcrResult> extractText(String imagePath) async {
    final inputImage = InputImage.fromFilePath(imagePath);
    final RecognizedText recognized =
    await _recognizer.processImage(inputImage);

    // Obtenir les dimensions de l'image
    final imgFile = File(imagePath);
    final bytes = await imgFile.readAsBytes();
    final completer = Completer<ui.Image>();
    ui.decodeImageFromList(bytes, completer.complete);
    final decodedImage = await completer.future;

    final imgW = decodedImage.width.toDouble();
    final imgH = decodedImage.height.toDouble();

    final blocks = <model.TextBlock>[];
    for (final block in recognized.blocks) {
      final bbox = block.boundingBox;
      if (block.text.trim().isNotEmpty) {
        blocks.add(model.TextBlock(
          originalText: block.text.trim(),
          left: bbox.left / imgW,
          top: bbox.top / imgH,
          width: bbox.width / imgW,
          height: bbox.height / imgH,
        ));
      }
    }

    return OcrResult(
      fullText: recognized.text,
      blocks: blocks,
      imageWidth: imgW,
      imageHeight: imgH,
    );
  }

  void dispose() {
    _recognizer.close();
  }
}