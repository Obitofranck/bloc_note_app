// ============================================================
// 📄 FICHIER : lib/widgets/note_card.dart
// 🎯 RÔLE   : La carte qui affiche chaque note dans la liste
// ============================================================

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/note.dart';

// Liste de couleurs pour varier l'apparence des cartes
const List<Color> _couleursCarte = [
  Color(0xFFFFF9C4), // jaune pâle
  Color(0xFFE8F5E9), // vert pâle
  Color(0xFFE3F2FD), // bleu pâle
  Color(0xFFFCE4EC), // rose pâle
  Color(0xFFF3E5F5), // violet pâle
  Color(0xFFE0F7FA), // cyan pâle
  Color(0xFFFFF3E0), // orange pâle
];

const List<Color> _couleursIcone = [
  Color(0xFFF9A825),
  Color(0xFF388E3C),
  Color(0xFF1565C0),
  Color(0xFFAD1457),
  Color(0xFF6A1B9A),
  Color(0xFF00838F),
  Color(0xFFE65100),
];

class NoteCard extends StatelessWidget {
  final Note note;
  final VoidCallback onModifier;
  final VoidCallback onSupprimer;
  final VoidCallback onTap;

  const NoteCard({
    super.key,
    required this.note,
    required this.onModifier,
    required this.onSupprimer,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    // Choisir une couleur basée sur l'id de la note (pour varier les couleurs)
    final index = (note.id ?? 0) % _couleursCarte.length;
    final couleurFond = _couleursCarte[index];
    final couleurIcone = _couleursIcone[index];

    // Formater la date en français
    final dateFormatee = DateFormat("d MMM yyyy 'à' HH:mm", 'fr_FR')
        .format(note.dateCreation);

    return Card(
      elevation: 0,
      color: couleurFond,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(
          color: couleurIcone.withOpacity(0.2),
          width: 1.5,
        ),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ─── En-tête de la carte ───
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Icône colorée
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: couleurIcone.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(
                      Icons.sticky_note_2_rounded,
                      color: couleurIcone,
                      size: 18,
                    ),
                  ),
                  const SizedBox(width: 10),
                  // Titre
                  Expanded(
                    child: Text(
                      note.titre,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1A1A2E),
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  // Menu contextuel (3 points)
                  _MenuOptions(
                    onModifier: onModifier,
                    onSupprimer: onSupprimer,
                    couleur: couleurIcone,
                  ),
                ],
              ),

              const SizedBox(height: 10),

              // ─── Aperçu du contenu ───
              Text(
                note.contenu,
                style: TextStyle(
                  fontSize: 13,
                  color: Colors.grey[700],
                  height: 1.5,
                ),
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
              ),

              const SizedBox(height: 10),

              // ─── Description (tag) ───
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: couleurIcone.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: couleurIcone.withOpacity(0.3)),
                ),
                child: Text(
                  note.description,
                  style: TextStyle(
                    fontSize: 11,
                    color: couleurIcone,
                    fontWeight: FontWeight.w500,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),

              const SizedBox(height: 8),

              // ─── Date ───
              Row(
                children: [
                  Icon(Icons.access_time_rounded, size: 12, color: Colors.grey[500]),
                  const SizedBox(width: 4),
                  Text(
                    dateFormatee,
                    style: TextStyle(
                      fontSize: 11,
                      color: Colors.grey[500],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─── Widget privé : le menu 3 points ───
class _MenuOptions extends StatelessWidget {
  final VoidCallback onModifier;
  final VoidCallback onSupprimer;
  final Color couleur;

  const _MenuOptions({
    required this.onModifier,
    required this.onSupprimer,
    required this.couleur,
  });

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<String>(
      icon: Icon(Icons.more_vert_rounded, color: couleur, size: 20),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      onSelected: (valeur) {
        if (valeur == 'modifier') onModifier();
        if (valeur == 'supprimer') onSupprimer();
      },
      itemBuilder: (context) => [
        PopupMenuItem(
          value: 'modifier',
          child: Row(
            children: [
              Icon(Icons.edit_rounded, size: 18, color: couleur),
              const SizedBox(width: 10),
              const Text('Modifier'),
            ],
          ),
        ),
        PopupMenuItem(
          value: 'supprimer',
          child: Row(
            children: [
              Icon(Icons.delete_outline_rounded, size: 18, color: Colors.red[400]),
              const SizedBox(width: 10),
              Text('Supprimer', style: TextStyle(color: Colors.red[400])),
            ],
          ),
        ),
      ],
    );
  }
}
