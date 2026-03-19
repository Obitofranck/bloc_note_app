// ============================================================
// 📄 FICHIER : lib/main.dart
// 🎯 RÔLE   : Point d'entrée de l'application
//
// C'est le premier fichier exécuté quand l'app démarre.
// Il configure le thème et lance l'écran principal.
// ============================================================

import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'screens/home_screen.dart';

// main() : fonction principale, point de démarrage de toute appli Dart
void main() async {
  // WidgetsFlutterBinding.ensureInitialized() : nécessaire quand on fait
  // des opérations async avant runApp (ici, initialisation du français)
  WidgetsFlutterBinding.ensureInitialized();

  // Initialiser les données de localisation française (pour les dates)
  await initializeDateFormatting('fr_FR', null);

  // runApp() : lance l'application avec le widget racine
  runApp(const BlocNoteApp());
}

class BlocNoteApp extends StatelessWidget {
  const BlocNoteApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      // Nom de l'application (affiché dans le gestionnaire de tâches)
      title: 'Mes Bloc-Notes',

      // Masquer le bandeau "DEBUG" en haut à droite
      debugShowCheckedModeBanner: false,

      // ─── Thème clair ───
      theme: ThemeData(
        useMaterial3: true, // Utiliser Material Design 3 (le plus récent)
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF6750A4), // Violet principal
          brightness: Brightness.light,
        ),
        // Arrondir tous les inputs par défaut
        inputDecorationTheme: InputDecorationTheme(
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ),

      // ─── Thème sombre ───
      darkTheme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF6750A4),
          brightness: Brightness.dark,
        ),
      ),

      // Suivre le thème du système (clair/sombre selon les préférences téléphone)
      themeMode: ThemeMode.system,

      // Écran de démarrage
      home: const HomeScreen(),
    );
  }
}
