import 'package:cloud_firestore/cloud_firestore.dart';

class Utilisateur {
  final String id;
  final String login;

  const Utilisateur({required this.id, required this.login});

  factory Utilisateur.fromFirestore(
      DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data()!;
    return Utilisateur(id: doc.id, login: data['login'] as String);
  }
}
