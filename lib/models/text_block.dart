class TextBlock {
  final String originalText;
  String translatedText;
  final double left;
  final double top;
  final double width;
  final double height;

  TextBlock({
    required this.originalText,
    required this.left,
    required this.top,
    required this.width,
    required this.height,
    this.translatedText = '',
  });
}