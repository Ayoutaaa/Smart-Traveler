import 'dart:io';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../providers/travel_provider.dart';
import '../services/language_service.dart';
import '../models/scan_result.dart';

// Marque
const _brandBlue = Color(0xFF2563EB);
const _brandNavy = Color(0xFF1E3A5F);

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final history = context.watch<TravelProvider>().scanHistory;
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: cs.surface,
      appBar: AppBar(
        backgroundColor: cs.surface,
        elevation: 0,
        centerTitle: true,
        title: Text('Historique',
            style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: cs.onSurface)),
        leading: BackButton(color: cs.onSurface),
        actions: [
          if (history.isNotEmpty)
            TextButton(
              onPressed: () => _confirmClear(context),
              child: const Text('Effacer',
                  style: TextStyle(color: Color(0xFFEF4444))),
            ),
        ],
      ),
      body: history.isEmpty
          ? _EmptyHistory(cs: cs)
          : ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: history.length,
        separatorBuilder: (_, __) => const SizedBox(height: 12),
        itemBuilder: (ctx, i) =>
            _HistoryCard(result: history[i], cs: cs),
      ),
    );
  }

  void _confirmClear(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape:
        RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text("Effacer l'historique"),
        content: const Text(
            'Voulez-vous supprimer toutes vos traductions ?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Annuler')),
          TextButton(
            onPressed: () {
              context.read<TravelProvider>().clearHistory();
              Navigator.pop(ctx);
            },
            child: const Text('Effacer',
                style: TextStyle(color: Color(0xFFEF4444))),
          ),
        ],
      ),
    );
  }
}

// ────────────────────────────────────────────────────────────
// Carte d'un élément de l'historique
// ────────────────────────────────────────────────────────────
class _HistoryCard extends StatelessWidget {
  final ScanResult result;
  final ColorScheme cs;
  const _HistoryCard({required this.result, required this.cs});

  IconData get _categoryIcon {
    switch (result.category) {
      case 'camera':
        return Icons.camera_alt_rounded;
      case 'image':
        return Icons.photo_library_rounded;
      default:
        return Icons.translate_rounded;
    }
  }

  Color get _categoryColor {
    switch (result.category) {
      case 'camera':
        return const Color(0xFF059669);
      case 'image':
        return _brandBlue;
      default:
        return const Color(0xFF7C3AED);
    }
  }

  @override
  Widget build(BuildContext context) {
    final travel = context.read<TravelProvider>();

    return Container(
      decoration: BoxDecoration(
        // fond adaptatif comme sur la Home
        color: cs.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(20),   // plus doux
        border: Border.all(color: cs.outlineVariant),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          // Image miniature
          if (result.imagePath != null &&
              File(result.imagePath!).existsSync())
            ClipRRect(
              borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(20)),
              child: Image.file(
                File(result.imagePath!),
                height: 120,
                width: double.infinity,
                fit: BoxFit.cover,
              ),
            ),

          Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ── Ligne supérieure : icône + langues + date ──
                Row(
                  children: [
                    Container(
                      width: 34,
                      height: 34,
                      decoration: BoxDecoration(
                        color: _categoryColor.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(9),
                      ),
                      child: Icon(_categoryIcon,
                          color: _categoryColor, size: 18),
                    ),
                    const SizedBox(width: 10),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${LanguageService.langName(result.detectedLanguage)} → ${LanguageService.langName(result.targetLanguage)}',
                          style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: cs.onSurfaceVariant),
                        ),
                        Text(
                          _formatDate(result.timestamp),
                          style: TextStyle(
                              fontSize: 11,
                              color: cs.onSurfaceVariant
                                  .withOpacity(0.7)),
                        ),
                      ],
                    ),
                    const Spacer(),
                    // Favori
                    GestureDetector(
                      onTap: () => travel.toggleFavorite(result.id),
                      child: Icon(
                        result.isFavorite
                            ? Icons.star_rounded
                            : Icons.star_border_rounded,
                        color: result.isFavorite
                            ? const Color(0xFFD97706)
                            : cs.onSurfaceVariant,
                        size: 22,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 12),

                // Texte original
                Text(
                  result.originalText,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                      fontSize: 13, color: cs.onSurfaceVariant),
                ),

                const SizedBox(height: 6),

                // Traduction (cliquable)
                GestureDetector(
                  onTap: () {
                    // Utiliser setLastScanResult pour déclencher la navigation via le redirect
                    context.read<TravelProvider>().setLastScanResult(result);
                  },
                  child: Text(
                    result.translatedText,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: cs.onSurface),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime dt) {
    final now = DateTime.now();
    final diff = now.difference(dt);
    if (diff.inMinutes < 1) return 'À l\'instant';
    if (diff.inHours < 1) return 'Il y a ${diff.inMinutes} min';
    if (diff.inDays < 1) return 'Il y a ${diff.inHours}h';
    return '${dt.day}/${dt.month}/${dt.year}';
  }
}

// ────────────────────────────────────────────────────────────
// État vide
// ────────────────────────────────────────────────────────────
class _EmptyHistory extends StatelessWidget {
  final ColorScheme cs;
  const _EmptyHistory({required this.cs});

  @override
  Widget build(BuildContext context) => Center(
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(Icons.history_rounded,
            size: 72, color: cs.primary.withOpacity(0.3)),
        const SizedBox(height: 16),
        Text(
          'Aucune traduction',
          style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: cs.onSurface),
        ),
        const SizedBox(height: 8),
        Text(
          'Vos traductions apparaîtront ici',
          style: TextStyle(
              fontSize: 14, color: cs.onSurfaceVariant),
        ),
      ],
    ),
  );
}