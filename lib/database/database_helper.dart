// ============================================================
// 📄 FICHIER : lib/database/database_helper.dart
// 🎯 RÔLE   : Gère toutes les opérations SQLite (CRUD)
//
// CRUD = Create (créer), Read (lire), Update (modifier), Delete (supprimer)
//
// Ce fichier est le "pont" entre notre application et la
// base de données SQLite stockée sur le téléphone.
//
// On utilise le pattern "Singleton" : une seule instance
// de cette classe existe dans toute l'application.
// ============================================================

import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/note.dart';

class DatabaseHelper {
  // ─── Singleton : une seule instance partagée ───
  static final DatabaseHelper instance = DatabaseHelper._internal();
  static Database? _database;

  // Constructeur privé (empêche la création d'autres instances)
  DatabaseHelper._internal();

  // ─── Accès à la base de données ───
  // "async/await" = opération qui prend du temps (lecture disque)
  Future<Database> get database async {
    // Si la base existe déjà, on la retourne directement
    if (_database != null) return _database!;
    // Sinon, on la crée
    _database = await _initDatabase();
    return _database!;
  }

  // ─── Initialisation de la base de données ───
  Future<Database> _initDatabase() async {
    // Trouver le dossier de stockage du téléphone
    String dossier = await getDatabasesPath();

    // Chemin complet vers notre fichier de base de données
    String chemin = join(dossier, 'bloc_notes.db');

    // Ouvrir (ou créer) la base de données
    return await openDatabase(
      chemin,
      version: 1, // version du schéma
      onCreate: _creerTables, // fonction appelée à la 1ère création
    );
  }

  // ─── Création des tables ───
  // Appelée une seule fois, lors de la première ouverture
  Future<void> _creerTables(Database db, int version) async {
    // SQL : langage pour interagir avec les bases de données
    await db.execute('''
      CREATE TABLE notes (
        id          INTEGER PRIMARY KEY AUTOINCREMENT,
        titre       TEXT    NOT NULL,
        contenu     TEXT    NOT NULL,
        description TEXT    NOT NULL,
        dateCreation TEXT   NOT NULL
      )
    ''');
    // AUTOINCREMENT = SQLite attribue l'id automatiquement (1, 2, 3...)
    // NOT NULL = le champ ne peut pas être vide
  }

  // ════════════════════════════════════════════════════════
  // 📥 CREATE : Ajouter une nouvelle note
  // ════════════════════════════════════════════════════════
  Future<int> ajouterNote(Note note) async {
    final db = await database;
    // "insert" retourne l'id attribué automatiquement
    int id = await db.insert(
      'notes',         // nom de la table
      note.toMap(),    // données à insérer
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
    return id;
  }

  // ════════════════════════════════════════════════════════
  // 📤 READ : Lire toutes les notes
  // ════════════════════════════════════════════════════════
  Future<List<Note>> obtenirToutesLesNotes() async {
    final db = await database;

    // Récupérer toutes les lignes, triées par date (la plus récente en premier)
    final List<Map<String, dynamic>> maps = await db.query(
      'notes',
      orderBy: 'dateCreation DESC', // DESC = du plus récent au plus ancien
    );

    // Convertir chaque Map en objet Note
    return List.generate(maps.length, (i) => Note.fromMap(maps[i]));
  }

  // ════════════════════════════════════════════════════════
  // 🔍 READ : Lire une note par son id
  // ════════════════════════════════════════════════════════
  Future<Note?> obtenirNoteParId(int id) async {
    final db = await database;
    final maps = await db.query(
      'notes',
      where: 'id = ?',     // condition WHERE
      whereArgs: [id],      // valeur de la condition
    );
    if (maps.isNotEmpty) return Note.fromMap(maps.first);
    return null; // retourner null si non trouvé
  }

  // ════════════════════════════════════════════════════════
  // ✏️ UPDATE : Modifier une note existante
  // ════════════════════════════════════════════════════════
  Future<int> modifierNote(Note note) async {
    final db = await database;
    return await db.update(
      'notes',
      note.toMap(),
      where: 'id = ?',
      whereArgs: [note.id],
    );
  }

  // ════════════════════════════════════════════════════════
  // 🗑️ DELETE : Supprimer une note
  // ════════════════════════════════════════════════════════
  Future<int> supprimerNote(int id) async {
    final db = await database;
    return await db.delete(
      'notes',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // ════════════════════════════════════════════════════════
  // 🔍 SEARCH : Rechercher des notes
  // ════════════════════════════════════════════════════════
  Future<List<Note>> rechercherNotes(String motCle) async {
    final db = await database;
    // LIKE '%mot%' = contient "mot" n'importe où dans le texte
    final maps = await db.query(
      'notes',
      where: 'titre LIKE ? OR contenu LIKE ? OR description LIKE ?',
      whereArgs: ['%$motCle%', '%$motCle%', '%$motCle%'],
      orderBy: 'dateCreation DESC',
    );
    return List.generate(maps.length, (i) => Note.fromMap(maps[i]));
  }

  // ─── Fermer la base de données ───
  Future<void> fermer() async {
    final db = await database;
    db.close();
  }
}
