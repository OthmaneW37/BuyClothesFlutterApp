import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/utilisateur.dart';
import '../models/vetement.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  /// Retourne l'utilisateur si login/password correspondent, sinon null.
  Future<Utilisateur?> connexion(String login, String password) async {
    final snap = await _db
        .collection('utilisateurs')
        .where('login', isEqualTo: login)
        .where('password', isEqualTo: password)
        .limit(1)
        .get();
    if (snap.docs.isEmpty) return null;
    return Utilisateur.fromFirestore(snap.docs.first);
  }

  /// US#2 : flux temps réel de tous les vêtements
  Stream<List<Vetement>> vetements() {
    return _db.collection('vetements').snapshots().map(
          (snap) => snap.docs.map((d) => Vetement.fromFirestore(d)).toList(),
        );
  }

  /// US#3 : ajoute un vêtement au panier de l'utilisateur
  Future<void> ajouterAuPanier(String userId, Vetement v) {
    return _db.collection('panier').add({
      'userId': userId,
      'vetementId': v.id,
      'titre': v.titre,
      'taille': v.taille,
      'prix': v.prix,
      'image': v.image,
      'ajouteLe': FieldValue.serverTimestamp(),
    });
  }
}