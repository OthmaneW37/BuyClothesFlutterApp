import 'package:cloud_firestore/cloud_firestore.dart';
import 'grille_tailles.dart';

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

  /// Le champ `tailles` (tableau) de Firestore. Les anciens vêtements, qui
  /// n'ont qu'une `taille`, reçoivent une grille standard.
  static List<String> _lireTailles(Object? champ, String taille) {
    if (champ is List && champ.isNotEmpty) {
      return champ.map((t) => t.toString()).toList();
    }
    final standard = int.tryParse(taille) != null
        ? GrilleTailles.chiffres.tailles
        : GrilleTailles.lettres.tailles;
    if (taille.isEmpty || standard.contains(taille)) return standard;
    return [taille, ...standard];
  }

  /// Texte de la liste : « Taille unique », « Taille M », « Tailles S · L »
  /// ou, au-delà de trois tailles, « Tailles XS – XXL ».
  String get libelleTailles {
    if (tailles.length == 1) {
      final t = tailles.first;
      return t == tailleUnique ? 'Taille unique' : 'Taille $t';
    }
    final resume = tailles.length <= 3
        ? tailles.join(' · ')
        : '${tailles.first} – ${tailles.last}';
    return 'Tailles $resume';
  }
}
