// ============================================================
// 📄 FICHIER : lib/widgets/note_bottom_sheet.dart
// 🎯 RÔLE   : Le formulaire qui apparaît depuis le bas
//
// C'est le panel qui s'affiche quand on clique sur le bouton (+).
// Il contient le formulaire pour créer ou modifier une note.
// ============================================================

import 'package:flutter/material.dart';
import '../models/note.dart';

class NoteBottomSheet extends StatefulWidget {
  // note existante si on est en mode édition, null si création
  final Note? noteExistante;
  // Callback : fonction appelée après l'enregistrement
  final Function(String titre, String contenu, String description) onSauvegarder;

  const NoteBottomSheet({
    super.key,
    this.noteExistante,
    required this.onSauvegarder,
  });

  @override
  State<NoteBottomSheet> createState() => _NoteBottomSheetState();
}

class _NoteBottomSheetState extends State<NoteBottomSheet> {
  // ─── Contrôleurs de texte ───
  // Un TextEditingController permet de lire/modifier le contenu d'un TextField
  late TextEditingController _titreController;
  late TextEditingController _contenuController;
  late TextEditingController _descriptionController;

  // Clé pour valider le formulaire
  final _formKey = GlobalKey<FormState>();

  // Pour afficher un indicateur de chargement pendant la sauvegarde
  bool _estEnChargement = false;

  @override
  void initState() {
    super.initState();
    // initState : appelée une seule fois à la création du widget

    // Si on édite une note existante, on pré-remplit les champs
    _titreController = TextEditingController(
      text: widget.noteExistante?.titre ?? '',
    );
    _contenuController = TextEditingController(
      text: widget.noteExistante?.contenu ?? '',
    );
    _descriptionController = TextEditingController(
      text: widget.noteExistante?.description ?? '',
    );
  }

  @override
  void dispose() {
    // dispose : appelée quand le widget est détruit
    // IMPORTANT : toujours libérer les contrôleurs pour éviter les fuites mémoire
    _titreController.dispose();
    _contenuController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  // ─── Méthode de sauvegarde ───
  Future<void> _sauvegarder() async {
    // Valider le formulaire avant de sauvegarder
    if (!_formKey.currentState!.validate()) return;

    setState(() => _estEnChargement = true);

    // Appeler la fonction de sauvegarde passée par le parent
    await widget.onSauvegarder(
      _titreController.text.trim(),
      _contenuController.text.trim(),
      _descriptionController.text.trim(),
    );

    setState(() => _estEnChargement = false);

    // Fermer le bottom sheet
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final bool estEdition = widget.noteExistante != null;
    final theme = Theme.of(context);

    return Container(
      // ─── Style du conteneur principal ───
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(28),
        ),
      ),
      // padding: évite que le clavier cache les champs
      padding: EdgeInsets.only(
        left: 24,
        right: 24,
        top: 8,
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min, // prend le minimum d'espace nécessaire
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // ─── Barre de drag (trait en haut du panel) ───
          Center(
            child: Container(
              width: 44,
              height: 5,
              margin: const EdgeInsets.symmetric(vertical: 12),
              decoration: BoxDecoration(
                color: theme.colorScheme.outlineVariant,
                borderRadius: BorderRadius.circular(3),
              ),
            ),
          ),

          // ─── Titre du panel ───
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: theme.colorScheme.primaryContainer,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  estEdition ? Icons.edit_note : Icons.note_add_rounded,
                  color: theme.colorScheme.primary,
                  size: 22,
                ),
              ),
              const SizedBox(width: 12),
              Text(
                estEdition ? 'Modifier la note' : 'Nouvelle note',
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: theme.colorScheme.onSurface,
                ),
              ),
            ],
          ),

          const SizedBox(height: 24),

          // ─── Formulaire ───
          Form(
            key: _formKey,
            child: Column(
              children: [
                // ── Champ 1 : Titre ──
                _ChampFormulaire(
                  controller: _titreController,
                  label: 'Titre',
                  hint: 'Ex: Idées de projet, Liste de courses...',
                  icone: Icons.title_rounded,
                  // Validation : le champ ne peut pas être vide
                  validateur: (valeur) {
                    if (valeur == null || valeur.trim().isEmpty) {
                      return 'Le titre est obligatoire';
                    }
                    if (valeur.trim().length < 2) {
                      return 'Le titre doit contenir au moins 2 caractères';
                    }
                    return null; // null = pas d'erreur
                  },
                ),

                const SizedBox(height: 16),

                // ── Champ 2 : Contenu (grand) ──
                _ChampFormulaire(
                  controller: _contenuController,
                  label: 'Contenu',
                  hint: 'Écris ta note ici...',
                  icone: Icons.notes_rounded,
                  maxLignes: 5,   // champ plus grand
                  minLignes: 4,
                  validateur: (valeur) {
                    if (valeur == null || valeur.trim().isEmpty) {
                      return 'Le contenu ne peut pas être vide';
                    }
                    return null;
                  },
                ),

                const SizedBox(height: 16),

                // ── Champ 3 : Description ──
                _ChampFormulaire(
                  controller: _descriptionController,
                  label: 'Description',
                  hint: 'Ajoute une courte description...',
                  icone: Icons.short_text_rounded,
                  maxLignes: 2,
                  minLignes: 2,
                  validateur: (valeur) {
                    if (valeur == null || valeur.trim().isEmpty) {
                      return 'La description est obligatoire';
                    }
                    return null;
                  },
                ),
              ],
            ),
          ),

          const SizedBox(height: 28),

          // ─── Bouton de sauvegarde ───
          SizedBox(
            height: 54,
            child: ElevatedButton(
              onPressed: _estEnChargement ? null : _sauvegarder,
              style: ElevatedButton.styleFrom(
                backgroundColor: theme.colorScheme.primary,
                foregroundColor: theme.colorScheme.onPrimary,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              child: _estEnChargement
                  ? const SizedBox(
                      height: 22,
                      width: 22,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.5,
                        color: Colors.white,
                      ),
                    )
                  : Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          estEdition ? Icons.save_rounded : Icons.add_circle_outline_rounded,
                          size: 20,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          estEdition ? 'Sauvegarder les modifications' : 'Enregistrer la note',
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
            ),
          ),
        ],
      ),
    );
  }
}

// ============================================================
// Widget privé : un champ de formulaire réutilisable
// En le séparant, on évite de répéter le même code 3 fois
// ============================================================
class _ChampFormulaire extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final String hint;
  final IconData icone;
  final int maxLignes;
  final int minLignes;
  final String? Function(String?)? validateur;

  const _ChampFormulaire({
    required this.controller,
    required this.label,
    required this.hint,
    required this.icone,
    this.maxLignes = 1,
    this.minLignes = 1,
    this.validateur,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return TextFormField(
      controller: controller,
      maxLines: maxLignes,
      minLines: minLignes,
      validator: validateur,
      textInputAction: maxLignes > 1 ? TextInputAction.newline : TextInputAction.next,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        hintStyle: TextStyle(color: theme.colorScheme.outline),
        prefixIcon: Icon(icone, color: theme.colorScheme.primary, size: 20),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: theme.colorScheme.outline),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: theme.colorScheme.outlineVariant),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: theme.colorScheme.primary, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: theme.colorScheme.error),
        ),
        filled: true,
        fillColor: theme.colorScheme.surfaceContainerHighest.withOpacity(0.4),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),
    );
  }
}
