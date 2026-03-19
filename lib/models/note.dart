// ============================================================
// 📄 FICHIER : lib/models/note.dart
// 🎯 RÔLE   : Définit la structure d'un bloc-note
//
// Un "modèle" c'est simplement une classe qui représente
// les données de notre application. Chaque bloc-note a :
//   - un id (numéro unique attribué automatiquement)
//   - un titre
//   - un contenu (le texte principal)
//   - une description
//   - une date de création
// ============================================================

class Note {
  // "int?" signifie que l'id peut être null (avant d'être sauvegardé)
  final int? id;
  final String titre;
  final String contenu;
  final String description;
  final DateTime dateCreation;

  // Constructeur : permet de créer un objet Note
  Note({
    this.id, // optionnel car SQLite l'attribue automatiquement
    required this.titre,
    required this.contenu,
    required this.description,
    required this.dateCreation,
  });

  // ─── Conversion Note → Map (pour sauvegarder en base de données) ───
  // SQLite stocke les données sous forme de tableau clé→valeur (Map)
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'titre': titre,
      'contenu': contenu,
      'description': description,
      // On convertit la date en texte pour la stocker
      'dateCreation': dateCreation.toIso8601String(),
    };
  }

  // ─── Conversion Map → Note (pour lire depuis la base de données) ───
  // "factory" signifie que c'est une méthode qui crée un objet
  factory Note.fromMap(Map<String, dynamic> map) {
    return Note(
      id: map['id'],
      titre: map['titre'],
      contenu: map['contenu'],
      description: map['description'],
      // On reconvertit le texte en objet DateTime
      dateCreation: DateTime.parse(map['dateCreation']),
    );
  }

  // ─── Méthode utilitaire : créer une copie modifiée ───
  Note copyWith({
    int? id,
    String? titre,
    String? contenu,
    String? description,
    DateTime? dateCreation,
  }) {
    return Note(
      id: id ?? this.id,
      titre: titre ?? this.titre,
      contenu: contenu ?? this.contenu,
      description: description ?? this.description,
      dateCreation: dateCreation ?? this.dateCreation,
    );
  }
}
