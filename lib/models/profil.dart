import 'package:cloud_firestore/cloud_firestore.dart';

import 'lecture.dart';

/// Les informations modifiables d'un document `utilisateurs`.
class Profil {
  final String password;
  final DateTime? anniversaire;
  final String adresse;
  final String codePostal;
  final String ville;

  const Profil({
    required this.password,
    required this.anniversaire,
    required this.adresse,
    required this.codePostal,
    required this.ville,
  });

  factory Profil.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data()!;
    return Profil(
      password: lireTexte(data['password']),
      anniversaire: _lireDate(data['anniversaire']),
      adresse: lireTexte(data['adresse']),
      codePostal: lireTexte(data['codePostal']),
      ville: lireTexte(data['ville']),
    );
  }

  Map<String, dynamic> toFirestore() => {
    'password': password,
    // Absente si la date n'a pas pu être lue : la valeur en base est gardée.
    if (anniversaire != null) 'anniversaire': Timestamp.fromDate(anniversaire!),
    'adresse': adresse,
    'codePostal': codePostal,
    'ville': ville,
  };

  /// Accepte un Timestamp, ou un texte « jj/mm/aaaa » ou « aaaa-mm-jj ».
  static DateTime? _lireDate(Object? valeur) {
    if (valeur is Timestamp) return valeur.toDate();
    if (valeur is! String) return null;
    final p = valeur.split('/');
    if (p.length == 3) {
      return DateTime.tryParse(
        '${p[2]}-${p[1].padLeft(2, '0')}-${p[0].padLeft(2, '0')}',
      );
    }
    return DateTime.tryParse(valeur);
  }
}
