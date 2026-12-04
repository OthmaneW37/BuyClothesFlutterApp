import 'package:cloud_firestore/cloud_firestore.dart';

import 'lecture.dart';

/// Un document de la collection `panier`.
class ArticlePanier {
  final String id;
  final String titre;
  final String taille;
  final double prix;
  final int quantite;
  final String image;
  final DateTime? ajouteLe;

  const ArticlePanier({
    required this.id,
    required this.titre,
    required this.taille,
    required this.prix,
    required this.quantite,
    required this.image,
    this.ajouteLe,
  });

  factory ArticlePanier.fromFirestore(
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data()!;
    final quantite = lireNombre(data['quantite']).toInt();
    return ArticlePanier(
      id: doc.id,
      titre: lireTexte(data['titre']),
      taille: lireTexte(data['taille']),
      prix: lireNombre(data['prix']),
      // Les articles ajoutés avant le choix de quantité comptent pour 1.
      quantite: quantite > 0 ? quantite : 1,
      image: lireTexte(data['image']),
      // Nul un court instant, le temps que le serveur fixe la date.
      ajouteLe: switch (data['ajouteLe']) {
        Timestamp t => t.toDate(),
        _ => null,
      },
    );
  }
}
