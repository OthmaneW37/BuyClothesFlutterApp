import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/utilisateur.dart';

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
}