import 'package:cloud_firestore/cloud_firestore.dart';

class Vetement {
  final String id;
  final String titre;
  final String categorie;
  final String taille;
  final String marque;
  final double prix;
  final String image;

  const Vetement({
    required this.id,
    required this.titre,
    required this.categorie,
    required this.taille,
    required this.marque,
    required this.prix,
    required this.image,
  });

  factory Vetement.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data()!;
    return Vetement(
      id: doc.id,
      titre: data['titre'] as String? ?? '',
      categorie: data['categorie'] as String? ?? '',
      taille: data['taille']?.toString() ?? '',
      marque: data['marque'] as String? ?? '',
      prix: (data['prix'] as num?)?.toDouble() ?? 0,
      image: data['image'] as String? ?? '',
    );
  }
}
