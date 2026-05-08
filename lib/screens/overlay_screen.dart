import 'dart:io';
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import 'package:provider/provider.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:image/image.dart' as img;
import 'package:path_provider/path_provider.dart';

import '../services/language_service.dart';
import '../services/translation_service.dart';
import '../providers/settings_provider.dart';
import '../services/app_translations.dart';

// Marque
const _brandBlue = Color(0xFF2563EB);
const _brandNavy = Color(0xFF1E3A5F);

class OverlayScreen extends StatefulWidget {
  const OverlayScreen({super.key});

  @override
  State<OverlayScreen> createState() => _OverlayScreenState();
}

class _OverlayScreenState extends State<OverlayScreen>
    with WidgetsBindingObserver {
  CameraController? _camCtrl;
  List<CameraDescription> _cameras = [];

  final _ocr = TextRecognizer(script: TextRecognitionScript.latin);
  final _langSvc = LanguageService();
  final _transSvc = TranslationService();

  bool _isProcessing = false;
  bool _isRunning = true;

  String _originalText = '';
  String _translatedText = '';

  int _countdown = 0;
  Timer? _countdownTimer;
  Timer? _scanTimer;

  String _sourceLang = 'auto';
  String _targetLang = 'fr';

  final _previewKey = GlobalKey();

  static const _frameW = 300.0;
  static const _frameH = 180.0;

  static const _sourceLangs = <String, String>{
    'auto': '🔍 Auto',
    'fr': 'Français',
    'en': 'English',
    'ar': 'العربية',
    'es': 'Español',
    'de': 'Deutsch',
    'it': 'Italiano',
    'zh': '中文',
    'ja': '日本語',
    'ko': '한국어',
    'pt': 'Português',
    'ru': 'Русский',
  };

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _targetLang = context.read<SettingsProvider>().targetLang;
    _initCameras();
  }

  Future<void> _initCameras() async {
    try {
      _cameras = await availableCameras();
      if (_cameras.isNotEmpty) await _startCamera();
    } catch (e) {
      debugPrint('Camera init error: $e');
    }
  }

  Future<void> _startCamera() async {
    await _camCtrl?.dispose();
    _camCtrl = null;
    final ctrl = CameraController(
      _cameras.first,
      ResolutionPreset.high,
      enableAudio: false,
      imageFormatGroup: ImageFormatGroup.jpeg,
    );
    try {
      await ctrl.initialize();
      if (!mounted) return;
      setState(() => _camCtrl = ctrl);
      WidgetsBinding.instance.addPostFrameCallback((_) => _startAutoScan());
    } catch (e) {
      debugPrint('Camera start error: $e');
    }
  }

  void _startAutoScan() {
    _scanTimer?.cancel();
    _scanTimer = Timer.periodic(const Duration(seconds: 3), (_) {
      if (_isRunning && !_isProcessing && _translatedText.isEmpty) {
        _scanFrame();
      }
    });
  }

  Future<void> _scanFrame() async {
    if (_camCtrl == null || !_camCtrl!.value.isInitialized || _isProcessing) return;
    _isProcessing = true;

    try {
      final xFile = await _camCtrl!.takePicture();
      final bytes = await File(xFile.path).readAsBytes();
      final full = img.decodeImage(bytes);
      if (full == null) { _isProcessing = false; return; }

      final renderBox = _previewKey.currentContext?.findRenderObject() as RenderBox?;
      if (renderBox == null) { _isProcessing = false; return; }
      final previewSize = renderBox.size;

      final camW = _camCtrl!.value.previewSize!.width;
      final camH = _camCtrl!.value.previewSize!.height;
      final imgW = full.width.toDouble();
      final imgH = full.height.toDouble();

      final scaleX = imgW / previewSize.width;
      final scaleY = imgH / previewSize.height;

      final cx = previewSize.width / 2;
      final cy = previewSize.height / 2;

      final frameLeft = cx - _frameW / 2;
      final frameTop  = cy - _frameH / 2;

      int cropX = (frameLeft * scaleX).round().clamp(0, full.width - 1);
      int cropY = (frameTop  * scaleY).round().clamp(0, full.height - 1);
      int cropW = (_frameW * scaleX).round().clamp(1, full.width  - cropX);
      int cropH = (_frameH * scaleY).round().clamp(1, full.height - cropY);

      final cropped = img.copyCrop(full, x: cropX, y: cropY, width: cropW, height: cropH);

      final dir = await getTemporaryDirectory();
      final cropFile = File('${dir.path}/crop_${DateTime.now().millisecondsSinceEpoch}.jpg');
      await cropFile.writeAsBytes(img.encodeJpg(cropped, quality: 95));

      try { File(xFile.path).deleteSync(); } catch (_) {}

      final inputImage = InputImage.fromFilePath(cropFile.path);
      final recognized = await _ocr.processImage(inputImage);
      final text = recognized.text.trim();

      try { cropFile.deleteSync(); } catch (_) {}

      if (text.isEmpty || text == _originalText) {
        _isProcessing = false;
        return;
      }

      final srcLang = _sourceLang == 'auto'
          ? await _langSvc.detectLanguage(text)
          : _sourceLang;

      String translated;
      if (srcLang == _targetLang) {
        translated = text;
      } else {
        await _transSvc.ensureModelDownloaded(srcLang);
        await _transSvc.ensureModelDownloaded(_targetLang);
        translated = await _transSvc.translate(
          text: text,
          sourceLanguage: srcLang,
          targetLanguage: _targetLang,
        );
      }

      if (mounted) {
        setState(() {
          _originalText = text;
          _translatedText = translated;
          _countdown = 20;
        });
        _startCountdown();
      }
    } catch (e) {
      debugPrint('Scan error: $e');
    } finally {
      _isProcessing = false;
    }
  }

  void _startCountdown() {
    _countdownTimer?.cancel();
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) { t.cancel(); return; }
      setState(() => _countdown--);
      if (_countdown <= 0) {
        t.cancel();
        setState(() {
          _originalText = '';
          _translatedText = '';
          _countdown = 0;
        });
      }
    });
  }

  Future<void> _scanNow() async {
    _countdownTimer?.cancel();
    setState(() {
      _originalText = '';
      _translatedText = '';
      _countdown = 0;
    });
    await _scanFrame();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused || state == AppLifecycleState.inactive) {
      _isRunning = false;
      _scanTimer?.cancel();
      _countdownTimer?.cancel();
      _camCtrl?.dispose();
      _camCtrl = null;
    } else if (state == AppLifecycleState.resumed) {
      _isRunning = true;
      _initCameras();
    }
  }

  @override
  void dispose() {
    _isRunning = false;
    _scanTimer?.cancel();
    _countdownTimer?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    _camCtrl?.dispose();
    _ocr.close();
    _langSvc.dispose();
    _transSvc.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final lang = context.watch<SettingsProvider>().appLocale.languageCode;
    String t(String key) => AppTranslations.get(lang, key);
    final hasResult = _translatedText.isNotEmpty;

    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Stack(fit: StackFit.expand, children: [

          // Caméra plein écran
          if (_camCtrl != null && _camCtrl!.value.isInitialized)
            CameraPreview(_camCtrl!, key: _previewKey)
          else
            const Center(child: CircularProgressIndicator(color: Colors.white)),

          // Overlay sombre avec trou
          _ScanFrameOverlay(frameW: _frameW, frameH: _frameH),

          // ── Barre du haut ──
          Positioned(
            top: 0, left: 0, right: 0,
            child: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Colors.black87, Colors.transparent],
                ),
              ),
              padding: const EdgeInsets.fromLTRB(4, 8, 12, 24),
              child: Row(children: [
                IconButton(
                  icon: const Icon(Icons.arrow_back_rounded, color: Colors.white),
                  onPressed: () {
                    _isRunning = false;
                    _scanTimer?.cancel();
                    _countdownTimer?.cancel();
                    _camCtrl?.dispose();
                    Navigator.of(context).pop();
                  },
                ),
                Expanded(child: Row(children: [
                  Expanded(child: _LangDropdown(
                    value: _sourceLang,
                    items: _sourceLangs,
                    onChanged: (v) {
                      if (v != null) setState(() {
                        _sourceLang = v;
                        _originalText = '';
                        _translatedText = '';
                        _countdown = 0;
                      });
                    },
                  )),
                  GestureDetector(
                    onTap: () {
                      if (_sourceLang == 'auto') return;
                      setState(() {
                        final tmp = _sourceLang;
                        _sourceLang = _targetLang;
                        _targetLang = tmp;
                        _originalText = '';
                        _translatedText = '';
                        _countdown = 0;
                      });
                    },
                    child: Container(
                      margin: const EdgeInsets.symmetric(horizontal: 6),
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: _brandBlue.withOpacity(0.3),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(Icons.swap_horiz_rounded, color: Colors.white, size: 18),
                    ),
                  ),
                  Expanded(child: _LangDropdown(
                    value: _targetLang,
                    items: Map.fromEntries(LanguageService.allLanguages.entries),
                    onChanged: (v) {
                      if (v != null) {
                        setState(() {
                          _targetLang = v;
                          _originalText = '';
                          _translatedText = '';
                          _countdown = 0;
                        });
                        context.read<SettingsProvider>().setTargetLang(v);
                      }
                    },
                  )),
                ])),
              ]),
            ),
          ),

          // ── Cadre de scan ──
          Center(
            child: SizedBox(
              width: _frameW, height: _frameH,
              child: Stack(children: [
                Container(
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.white54, width: 1.5),
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                ..._buildCorners(_brandBlue),
                if (_isProcessing)
                  Positioned(
                    top: 0, left: 0, right: 0,
                    child: ClipRRect(
                      borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
                      child: LinearProgressIndicator(
                        backgroundColor: Colors.transparent,
                        color: _brandBlue,
                        minHeight: 3,
                      ),
                    ),
                  ),
                if (!hasResult && !_isProcessing)
                  Center(
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: Colors.black45,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(t('alignText'),
                          style: const TextStyle(color: Colors.white70, fontSize: 13)),
                    ),
                  ),
              ]),
            ),
          ),

          // ── Bouton scan + countdown ──
          Positioned(
            bottom: hasResult ? 210 : 120,
            left: 0, right: 0,
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              if (_countdown > 0)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Stack(alignment: Alignment.center, children: [
                    SizedBox(
                      width: 44, height: 44,
                      child: CircularProgressIndicator(
                        value: _countdown / 20.0,
                        color: _brandBlue,
                        backgroundColor: Colors.white24,
                        strokeWidth: 3,
                      ),
                    ),
                    Text('$_countdown',
                        style: const TextStyle(
                            color: Colors.white, fontSize: 13, fontWeight: FontWeight.w700)),
                  ]),
                ),
              GestureDetector(
                onTap: _isProcessing ? null : _scanNow,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  width: 64, height: 64,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: _isProcessing ? Colors.white38 : Colors.white,
                    border: Border.all(
                      color: hasResult ? _brandBlue : Colors.white38,
                      width: 3,
                    ),
                    boxShadow: hasResult
                        ? [BoxShadow(color: _brandBlue.withOpacity(0.5), blurRadius: 12)]
                        : [],
                  ),
                  child: _isProcessing
                      ? const CircularProgressIndicator(color: Colors.black, strokeWidth: 2)
                      : Icon(
                      hasResult ? Icons.refresh_rounded : Icons.translate_rounded,
                      color: Colors.black, size: 28),
                ),
              ),
            ]),
          ),

          // ── Panneau traduction ──
          AnimatedPositioned(
            duration: const Duration(milliseconds: 350),
            curve: Curves.easeOut,
            bottom: hasResult ? 0 : -220,
            left: 0, right: 0,
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.bottomCenter,
                  end: Alignment.topCenter,
                  colors: [
                    Colors.black.withOpacity(0.95),
                    Colors.black.withOpacity(0.85),
                    Colors.transparent,
                  ],
                ),
                border: Border(
                  top: BorderSide(color: _brandBlue.withOpacity(0.6), width: 1.5),
                ),
              ),
              padding: const EdgeInsets.fromLTRB(20, 32, 20, 30),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Badge langue
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: _brandBlue,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      LanguageService.langName(_targetLang),
                      style: const TextStyle(
                          color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600),
                    ),
                  ),
                  const SizedBox(height: 10),
                  // Traduction
                  Text(
                    _translatedText,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      height: 1.3,
                      shadows: [Shadow(color: Colors.black, blurRadius: 8)],
                    ),
                  ),
                ],
              ),
            ),
          ),

          // ── Badge Auto/Scanning ──
          Positioned(
            top: 72, right: 12,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: _isProcessing ? _brandBlue : Colors.black45,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                Icon(
                    _isProcessing ? Icons.radar_rounded : Icons.wifi_tethering_rounded,
                    color: Colors.white, size: 12),
                const SizedBox(width: 4),
                Text(
                    _isProcessing ? t('scanning') : t('autoScan'),
                    style: const TextStyle(color: Colors.white, fontSize: 11)),
              ]),
            ),
          ),
        ]),
      ),
    );
  }

  List<Widget> _buildCorners(Color color) {
    const size = 20.0;
    const thick = 3.0;
    return [
      Positioned(top: -1, left: -1,
          child: _Corner(size: size, thick: thick, color: color, top: true, left: true)),
      Positioned(top: -1, right: -1,
          child: _Corner(size: size, thick: thick, color: color, top: true, left: false)),
      Positioned(bottom: -1, left: -1,
          child: _Corner(size: size, thick: thick, color: color, top: false, left: true)),
      Positioned(bottom: -1, right: -1,
          child: _Corner(size: size, thick: thick, color: color, top: false, left: false)),
    ];
  }
}

// ── Overlay sombre avec trou ─────────────────
class _ScanFrameOverlay extends StatelessWidget {
  final double frameW, frameH;
  const _ScanFrameOverlay({required this.frameW, required this.frameH});
  @override
  Widget build(BuildContext context) => CustomPaint(
    painter: _OverlayPainter(frameW: frameW, frameH: frameH),
    child: const SizedBox.expand(),
  );
}

class _OverlayPainter extends CustomPainter {
  final double frameW, frameH;
  const _OverlayPainter({required this.frameW, required this.frameH});
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = Colors.black.withOpacity(0.5);
    final cx = size.width / 2;
    final cy = size.height / 2;
    final rect = RRect.fromRectAndRadius(
      Rect.fromCenter(center: Offset(cx, cy), width: frameW, height: frameH),
      const Radius.circular(12),
    );
    final full = Path()..addRect(Rect.fromLTWH(0, 0, size.width, size.height));
    final hole = Path()..addRRect(rect);
    canvas.drawPath(Path.combine(PathOperation.difference, full, hole), paint);
  }
  @override
  bool shouldRepaint(_OverlayPainter old) => false;
}

// ── Coins ─────────────────────────────────────────────────
class _Corner extends StatelessWidget {
  final double size, thick;
  final Color color;
  final bool top, left;
  const _Corner({required this.size, required this.thick, required this.color,
    required this.top, required this.left});
  @override
  Widget build(BuildContext context) => SizedBox(
    width: size, height: size,
    child: CustomPaint(
        painter: _CornerPainter(color: color, thick: thick, top: top, left: left)),
  );
}

class _CornerPainter extends CustomPainter {
  final Color color;
  final double thick;
  final bool top, left;
  const _CornerPainter({required this.color, required this.thick,
    required this.top, required this.left});
  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()..color = color..strokeWidth = thick..strokeCap = StrokeCap.round;
    final x = left ? 0.0 : size.width;
    final y = top ? 0.0 : size.height;
    canvas.drawLine(Offset(x, y), Offset(left ? size.width : 0, y), p);
    canvas.drawLine(Offset(x, y), Offset(x, top ? size.height : 0), p);
  }
  @override
  bool shouldRepaint(_CornerPainter old) => false;
}

// ── Dropdown langue ──────────────────────────────
class _LangDropdown extends StatelessWidget {
  final String value;
  final Map<String, String> items;
  final ValueChanged<String?> onChanged;
  const _LangDropdown({required this.value, required this.items, required this.onChanged});
  @override
  Widget build(BuildContext context) {
    final safeValue = items.containsKey(value) ? value : items.keys.first;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.85),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.white24),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: safeValue,
          isExpanded: true,
          dropdownColor: const Color(0xFF1E293B),
          style: const TextStyle(
              color: Colors.white, fontSize: 13, fontWeight: FontWeight.w600),
          iconEnabledColor: Colors.white54,
          items: items.entries
              .map((e) => DropdownMenuItem(
              value: e.key,
              child: Text(e.value, overflow: TextOverflow.ellipsis)))
              .toList(),
          onChanged: onChanged,
        ),
      ),
    );
  }
}