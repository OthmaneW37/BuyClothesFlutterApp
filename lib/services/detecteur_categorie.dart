import 'dart:typed_data';

/// Catégories possibles d'un vêtement.
const categories = [
  'Haut',
  'Pantalon',
  'Short',
  'Robe',
  'Jupe',
  'Veste',
  'Chaussures',
  'Accessoire',
  'Autre',
];

/// Trouve la catégorie d'un vêtement à partir de sa photo.
/// Pour passer à un modèle local, il suffit d'écrire une autre implémentation.
abstract interface class DetecteurCategorie {
  Future<String> detecter(Uint8List image, String typeMime);
}
