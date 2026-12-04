import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/article_panier.dart';
import '../models/profil.dart';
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

  /// US#5 : lit le profil en base
  Future<Profil> lireProfil(String userId) async {
    final doc = await _db.collection('utilisateurs').doc(userId).get();
    return Profil.fromFirestore(doc);
  }

  /// US#5 : enregistre le profil (le login n'est jamais modifié)
  Future<void> enregistrerProfil(String userId, Profil profil) {
    return _db
        .collection('utilisateurs')
        .doc(userId)
        .update(profil.toFirestore());
  }

  /// US#6 : ajoute un vêtement à la vente
  Future<void> ajouterVetement({
    required String titre,
    required String categorie,
    required List<String> tailles,
    required String marque,
    required int prix,
    required String image,
  }) {
    return _db.collection('vetements').add({
      'titre': titre,
      'categorie': categorie,
      'tailles': tailles,
      'marque': marque,
      'prix': prix,
      'image': image,
    });
  }

  /// US#2 : flux temps réel de tous les vêtements
  Stream<List<Vetement>> vetements() {
    return _db.collection('vetements').snapshots().map(
          (snap) => snap.docs.map((d) => Vetement.fromFirestore(d)).toList(),
        );
  }

  /// US#3 : ajoute un vêtement au panier, dans la taille et la quantité
  /// choisies. Le même vêtement dans la même taille cumule les quantités.
  Future<void> ajouterAuPanier(
    String userId,
    Vetement v, {
    required String taille,
    required int quantite,
  }) {
    // Un identifiant Firestore ne peut pas contenir « / ».
    final id = '${userId}_${v.id}_${taille.replaceAll('/', '-')}';
    return _db.collection('panier').doc(id).set({
      'userId': userId,
      'vetementId': v.id,
      'titre': v.titre,
      'taille': taille,
      'quantite': FieldValue.increment(quantite),
      'prix': v.prix,
      'image': v.image,
      'ajouteLe': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  /// US#4 : flux temps réel du panier d'un utilisateur, dans l'ordre d'ajout
  Stream<List<ArticlePanier>> panier(String userId) {
    return _db
        .collection('panier')
        .where('userId', isEqualTo: userId)
        .snapshots()
        .map((snap) {
      final articles = snap.docs.map(ArticlePanier.fromFirestore).toList();
      // Tri côté application : évite de créer un index composite.
      final maintenant = DateTime.now();
      articles.sort((a, b) =>
          (a.ajouteLe ?? maintenant).compareTo(b.ajouteLe ?? maintenant));
      return articles;
    });
  }

  /// US#4 : retire un article du panier
  Future<void> retirerDuPanier(String articleId) {
    return _db.collection('panier').doc(articleId).delete();
  }
}