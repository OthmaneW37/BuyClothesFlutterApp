/// Lecture tolérante des champs Firestore : une donnée mal typée (un prix
/// enregistré en texte, par exemple) ne doit pas faire échouer toute la liste.
String lireTexte(Object? valeur) => valeur?.toString() ?? '';

double lireNombre(Object? valeur) => switch (valeur) {
  num n => n.toDouble(),
  String s => double.tryParse(s.trim().replaceAll(',', '.')) ?? 0,
  _ => 0,
};
