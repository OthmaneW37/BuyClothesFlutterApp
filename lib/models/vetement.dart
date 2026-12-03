import 'package:cloud_firestore/cloud_firestore.dart';

class Vetement {
  final String id;
  final String titre;
  final String categorie;
  final String taille;

  /// Tailles proposées au choix.
  final List<String> tailles;
  final String marque;
  final double prix;
  final String image;

  const Vetement({
    required this.id,
    required this.titre,
    required this.categorie,
    required this.taille,
    required this.tailles,
    required this.marque,
    required this.prix,
    required this.image,
  });

  factory Vetement.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data()!;
    final taille = data['taille']?.toString() ?? '';
    return Vetement(
      id: doc.id,
      titre: data['titre'] as String? ?? '',
      categorie: data['categorie'] as String? ?? '',
      taille: taille,
      tailles: _lireTailles(data['tailles'], taille),
      marque: data['marque'] as String? ?? '',
      prix: (data['prix'] as num?)?.toDouble() ?? 0,
      image: data['image'] as String? ?? '',
    );
  }

  /// Le champ `tailles` (tableau) de Firestore, sinon une grille standard
  /// choisie selon que la taille du vêtement est un nombre ou une lettre.
  static List<String> _lireTailles(Object? champ, String taille) {
    if (champ is List && champ.isNotEmpty) {
      return champ.map((t) => t.toString()).toList();
    }
    final standard = int.tryParse(taille) != null
        ? [for (var t = 36; t <= 46; t += 2) '$t']
        : ['XS', 'S', 'M', 'L', 'XL', 'XXL'];
    if (taille.isEmpty || standard.contains(taille)) return standard;
    return [taille, ...standard];
  }

  /// Résumé affiché dans la liste, par exemple « XS – XXL ».
  String get resumeTailles => tailles.length > 1
      ? '${tailles.first} – ${tailles.last}'
      : tailles.join();
}
