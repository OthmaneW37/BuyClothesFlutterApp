import 'package:cloud_firestore/cloud_firestore.dart';

import 'grille_tailles.dart';
import 'lecture.dart';

class Vetement {
  final String id;
  final String titre;
  final String categorie;

  /// Ancien champ à taille unique, gardé pour les premiers vêtements.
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
    this.taille = '',
    required this.tailles,
    required this.marque,
    required this.prix,
    required this.image,
  });

  factory Vetement.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data()!;
    final taille = lireTexte(data['taille']).trim();
    return Vetement(
      id: doc.id,
      titre: lireTexte(data['titre']),
      categorie: lireTexte(data['categorie']),
      taille: taille,
      tailles: _lireTailles(data['tailles'], taille),
      marque: lireTexte(data['marque']),
      prix: lireNombre(data['prix']),
      image: lireTexte(data['image']),
    );
  }

  Map<String, dynamic> toFirestore() => {
    'titre': titre,
    'categorie': categorie,
    if (taille.isNotEmpty) 'taille': taille,
    'tailles': tailles,
    'marque': marque,
    'prix': prix,
    'image': image,
  };

  /// Le champ `tailles` (tableau) de Firestore. Un ancien vêtement, qui n'a
  /// qu'une `taille`, ne propose que celle-ci : rien n'est inventé.
  static List<String> _lireTailles(Object? champ, String taille) {
    final tailles = [
      if (champ is List)
        for (final t in champ)
          if (lireTexte(t).trim().isNotEmpty) lireTexte(t).trim(),
    ];
    if (tailles.isNotEmpty) return tailles;
    return [taille.isEmpty ? tailleUnique : taille];
  }

  /// Texte de la liste : « Taille unique », « Taille M », « Tailles S · L »
  /// ou, au-delà de trois tailles, « Tailles XS – XXL ».
  String get libelleTailles {
    if (tailles.length == 1) return libelleTaille(tailles.first);
    final resume = tailles.length <= 3
        ? tailles.join(' · ')
        : '${tailles.first} – ${tailles.last}';
    return 'Tailles $resume';
  }
}
