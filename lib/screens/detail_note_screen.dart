// ============================================================
// 📄 FICHIER : lib/screens/detail_note_screen.dart
// 🎯 RÔLE   : Page qui affiche le détail complet d'une note
// ============================================================

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/note.dart';

class DetailNoteScreen extends StatelessWidget {
  final Note note;
  final VoidCallback onModifier;
  final VoidCallback onSupprimer;

  const DetailNoteScreen({
    super.key,
    required this.note,
    required this.onModifier,
    required this.onSupprimer,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final dateFormatee = DateFormat("EEEE d MMMM yyyy 'à' HH:mm", 'fr_FR')
        .format(note.dateCreation);

    return Scaffold(
      backgroundColor: theme.colorScheme.surface,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_rounded),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          // Bouton modifier
          IconButton(
            icon: Icon(Icons.edit_rounded, color: theme.colorScheme.primary),
            onPressed: () {
              Navigator.pop(context);
              onModifier();
            },
          ),
          // Bouton supprimer
          IconButton(
            icon: Icon(Icons.delete_outline_rounded, color: Colors.red[400]),
            onPressed: () {
              Navigator.pop(context);
              onSupprimer();
            },
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ─── Titre ───
            Text(
              note.titre,
              style: theme.textTheme.headlineMedium?.copyWith(
                fontWeight: FontWeight.bold,
                color: theme.colorScheme.onSurface,
              ),
            ),

            const SizedBox(height: 12),

            // ─── Date ───
            Row(
              children: [
                Icon(Icons.calendar_today_rounded,
                  size: 14, color: theme.colorScheme.outline),
                const SizedBox(width: 6),
                Text(
                  dateFormatee,
                  style: TextStyle(
                    fontSize: 12,
                    color: theme.colorScheme.outline,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 16),

            // ─── Description (badge) ───
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              decoration: BoxDecoration(
                color: theme.colorScheme.primaryContainer,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                note.description,
                style: TextStyle(
                  fontSize: 13,
                  color: theme.colorScheme.onPrimaryContainer,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),

            const SizedBox(height: 28),
            Divider(color: theme.colorScheme.outlineVariant),
            const SizedBox(height: 20),

            // ─── Contenu complet ───
            Text(
              note.contenu,
              style: theme.textTheme.bodyLarge?.copyWith(
                height: 1.8,
                color: theme.colorScheme.onSurface,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
