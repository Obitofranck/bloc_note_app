// ============================================================
// 📄 FICHIER : lib/screens/home_screen.dart
// 🎯 RÔLE   : Écran principal — affiche toutes les notes
//
// C'est ici que se passe l'essentiel de l'application :
//   - Afficher la liste des notes
//   - Bouton (+) pour ajouter une note
//   - Barre de recherche
//   - Gestion des états (chargement, liste vide, erreur)
// ============================================================

import 'package:flutter/material.dart';
import '../database/database_helper.dart';
import '../models/note.dart';
import '../widgets/note_bottom_sheet.dart';
import '../widgets/note_card.dart';
import 'detail_note_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  // ─── État de l'écran ───
  List<Note> _notes = [];            // toutes les notes
  List<Note> _notesFiltrees = [];    // notes après filtrage par recherche
  bool _estEnChargement = true;      // true pendant le chargement initial
  String _texteRecherche = '';       // texte saisi dans la barre de recherche

  // Contrôleur de la barre de recherche
  final _rechercheController = TextEditingController();

  @override
  void initState() {
    super.initState();
    // Charger les notes au démarrage
    _chargerNotes();
  }

  @override
  void dispose() {
    _rechercheController.dispose();
    super.dispose();
  }

  // ════════════════════════════════════════════════════════
  // 📥 Charger toutes les notes depuis SQLite
  // ════════════════════════════════════════════════════════
  Future<void> _chargerNotes() async {
    setState(() => _estEnChargement = true);

    try {
      final notes = await DatabaseHelper.instance.obtenirToutesLesNotes();
      setState(() {
        _notes = notes;
        _notesFiltrees = notes; // au départ, pas de filtre
        _estEnChargement = false;
      });
    } catch (e) {
      setState(() => _estEnChargement = false);
      _afficherErreur('Erreur lors du chargement des notes');
    }
  }

  // ════════════════════════════════════════════════════════
  // 🔍 Filtrer les notes selon la recherche
  // ════════════════════════════════════════════════════════
  void _filtrerNotes(String texte) {
    setState(() {
      _texteRecherche = texte;
      if (texte.isEmpty) {
        // Pas de filtre : afficher toutes les notes
        _notesFiltrees = _notes;
      } else {
        // Filtrer : garder les notes qui contiennent le texte recherché
        _notesFiltrees = _notes.where((note) {
          return note.titre.toLowerCase().contains(texte.toLowerCase()) ||
              note.contenu.toLowerCase().contains(texte.toLowerCase()) ||
              note.description.toLowerCase().contains(texte.toLowerCase());
        }).toList();
      }
    });
  }

  // ════════════════════════════════════════════════════════
  // ➕ Ouvrir le formulaire d'ajout (BottomSheet)
  // ════════════════════════════════════════════════════════
  void _ouvrirFormulaire({Note? noteAModifier}) {
    showModalBottomSheet(
      context: context,
      // isScrollControlled: true = permet au bottom sheet d'être plus grand
      isScrollControlled: true,
      // useSafeArea: évite que le notch cache des éléments
      useSafeArea: true,
      // Coins arrondis en haut
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      // Builder : fonction qui construit le contenu du bottom sheet
      builder: (context) => DraggableScrollableSheet(
        // initialChildSize: taille initiale (75% de l'écran)
        initialChildSize: 0.75,
        // minChildSize: taille minimale quand on fait glisser vers le bas
        minChildSize: 0.5,
        // maxChildSize: taille maximale (95% de l'écran)
        maxChildSize: 0.95,
        // expand: false = ne prend pas toute la hauteur par défaut
        expand: false,
        builder: (context, scrollController) => SingleChildScrollView(
          controller: scrollController,
          child: NoteBottomSheet(
            noteExistante: noteAModifier,
            onSauvegarder: (titre, contenu, description) async {
              if (noteAModifier != null) {
                // Mode édition : mettre à jour la note existante
                await _modifierNote(noteAModifier, titre, contenu, description);
              } else {
                // Mode création : créer une nouvelle note
                await _ajouterNote(titre, contenu, description);
              }
            },
          ),
        ),
      ),
    );
  }

  // ════════════════════════════════════════════════════════
  // ➕ Ajouter une nouvelle note dans SQLite
  // ════════════════════════════════════════════════════════
  Future<void> _ajouterNote(
      String titre, String contenu, String description) async {
    final nouvelleNote = Note(
      titre: titre,
      contenu: contenu,
      description: description,
      dateCreation: DateTime.now(),
    );

    try {
      await DatabaseHelper.instance.ajouterNote(nouvelleNote);
      await _chargerNotes(); // Recharger pour voir la nouvelle note
      _afficherSucces('Note créée avec succès ! 🎉');
    } catch (e) {
      _afficherErreur('Erreur lors de la création');
    }
  }

  // ════════════════════════════════════════════════════════
  // ✏️ Modifier une note existante dans SQLite
  // ════════════════════════════════════════════════════════
  Future<void> _modifierNote(
      Note note, String titre, String contenu, String description) async {
    final noteModifiee = note.copyWith(
      titre: titre,
      contenu: contenu,
      description: description,
    );

    try {
      await DatabaseHelper.instance.modifierNote(noteModifiee);
      await _chargerNotes();
      _afficherSucces('Note modifiée avec succès ! ✅');
    } catch (e) {
      _afficherErreur('Erreur lors de la modification');
    }
  }

  // ════════════════════════════════════════════════════════
  // 🗑️ Supprimer une note avec confirmation
  // ════════════════════════════════════════════════════════
  Future<void> _supprimerNote(Note note) async {
    // Afficher une boîte de dialogue de confirmation
    final confirme = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Supprimer la note ?'),
        content: Text(
          'La note "${note.titre}" sera définitivement supprimée.',
          style: const TextStyle(fontSize: 14),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false), // Annuler
            child: const Text('Annuler'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true), // Confirmer
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            child: const Text('Supprimer'),
          ),
        ],
      ),
    );

    if (confirme == true) {
      try {
        await DatabaseHelper.instance.supprimerNote(note.id!);
        await _chargerNotes();
        _afficherSucces('Note supprimée');
      } catch (e) {
        _afficherErreur('Erreur lors de la suppression');
      }
    }
  }

  // ─── Afficher un message de succès ───
  void _afficherSucces(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.green[600],
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.all(16),
      ),
    );
  }

  // ─── Afficher un message d'erreur ───
  void _afficherErreur(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red[600],
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.all(16),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.colorScheme.surface,

      // ─── AppBar ───
      body: CustomScrollView(
        slivers: [
          // SliverAppBar : AppBar qui se réduit en défilant
          SliverAppBar(
            expandedHeight: 120,
            floating: true,
            pinned: true,
            backgroundColor: theme.colorScheme.surface,
            elevation: 0,
            flexibleSpace: FlexibleSpaceBar(
              titlePadding: const EdgeInsets.only(left: 20, bottom: 16),
              title: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.primaryContainer,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(
                      Icons.book_rounded,
                      color: theme.colorScheme.primary,
                      size: 18,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Mes Bloc-Notes',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: theme.colorScheme.onSurface,
                        ),
                      ),
                      Text(
                        '${_notes.length} note${_notes.length > 1 ? 's' : ''}',
                        style: TextStyle(
                          fontSize: 11,
                          color: theme.colorScheme.outline,
                          fontWeight: FontWeight.normal,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          // ─── Barre de recherche ───
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              child: TextField(
                controller: _rechercheController,
                onChanged: _filtrerNotes,
                decoration: InputDecoration(
                  hintText: 'Rechercher une note...',
                  prefixIcon: const Icon(Icons.search_rounded),
                  suffixIcon: _texteRecherche.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear_rounded),
                          onPressed: () {
                            _rechercheController.clear();
                            _filtrerNotes('');
                          },
                        )
                      : null,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide.none,
                  ),
                  filled: true,
                  fillColor: theme.colorScheme.surfaceContainerHighest.withOpacity(0.5),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16),
                ),
              ),
            ),
          ),

          // ─── Contenu principal ───
          if (_estEnChargement)
            // État de chargement
            const SliverFillRemaining(
              child: Center(child: CircularProgressIndicator()),
            )
          else if (_notes.isEmpty)
            // État : aucune note
            SliverFillRemaining(child: _EtatVide())
          else if (_notesFiltrees.isEmpty)
            // État : aucun résultat de recherche
            SliverFillRemaining(
              child: _EtatAucunResultat(recherche: _texteRecherche),
            )
          else
            // Liste des notes
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 100),
              sliver: SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    final note = _notesFiltrees[index];
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: NoteCard(
                        note: note,
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => DetailNoteScreen(
                              note: note,
                              onModifier: () => _ouvrirFormulaire(noteAModifier: note),
                              onSupprimer: () => _supprimerNote(note),
                            ),
                          ),
                        ),
                        onModifier: () => _ouvrirFormulaire(noteAModifier: note),
                        onSupprimer: () => _supprimerNote(note),
                      ),
                    );
                  },
                  childCount: _notesFiltrees.length,
                ),
              ),
            ),
        ],
      ),

      // ─── Bouton flottant (+) ───
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _ouvrirFormulaire(),
        icon: const Icon(Icons.add_rounded),
        label: const Text(
          'Nouvelle note',
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
        elevation: 4,
      ),
    );
  }
}

// ============================================================
// Widget : État vide (aucune note)
// ============================================================
class _EtatVide extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.note_alt_outlined,
            size: 80,
            color: Colors.grey[300],
          ),
          const SizedBox(height: 16),
          Text(
            'Aucune note pour l\'instant',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.grey[400],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Appuyez sur + pour créer votre première note !',
            style: TextStyle(fontSize: 14, color: Colors.grey[400]),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

// ============================================================
// Widget : Aucun résultat de recherche
// ============================================================
class _EtatAucunResultat extends StatelessWidget {
  final String recherche;
  const _EtatAucunResultat({required this.recherche});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.search_off_rounded, size: 64, color: Colors.grey[300]),
          const SizedBox(height: 16),
          Text(
            'Aucun résultat pour "$recherche"',
            style: TextStyle(fontSize: 15, color: Colors.grey[500]),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
