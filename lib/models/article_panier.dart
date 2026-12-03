import 'package:cloud_firestore/cloud_firestore.dart';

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
      DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data()!;
    return ArticlePanier(
      id: doc.id,
      titre: data['titre'] as String? ?? '',
      taille: data['taille']?.toString() ?? '',
      prix: (data['prix'] as num?)?.toDouble() ?? 0,
      // Les articles ajoutés avant le choix de quantité comptent pour 1.
      quantite: (data['quantite'] as num?)?.toInt() ?? 1,
      image: data['image'] as String? ?? '',
      // Nul un court instant, le temps que le serveur fixe la date.
      ajouteLe: (data['ajouteLe'] as Timestamp?)?.toDate(),
    );
  }
}
