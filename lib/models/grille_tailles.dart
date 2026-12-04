/// Valeur enregistrée pour un article en taille unique.
const tailleUnique = 'Unique';

/// Libellé d'une taille : « Taille M » ou « Taille unique ».
String libelleTaille(String taille) =>
    taille == tailleUnique ? 'Taille unique' : 'Taille $taille';

/// Systèmes de tailles proposés à l'ajout d'un vêtement.
enum GrilleTailles {
  lettres('Lettres (XS à XXL)', ['XS', 'S', 'M', 'L', 'XL', 'XXL']),
  chiffres('Chiffres (34 à 48)', [
    '34',
    '36',
    '38',
    '40',
    '42',
    '44',
    '46',
    '48',
  ]),
  pointures('Pointures (36 à 46)', [
    '36',
    '37',
    '38',
    '39',
    '40',
    '41',
    '42',
    '43',
    '44',
    '45',
    '46',
  ]),
  unique('Taille unique', [tailleUnique]);

  final String libelle;
  final List<String> tailles;
  const GrilleTailles(this.libelle, this.tailles);

  /// Système le plus probable pour une catégorie détectée.
  static GrilleTailles pour(String categorie) => switch (categorie) {
    'Pantalon' || 'Short' || 'Jupe' => chiffres,
    'Chaussures' => pointures,
    'Accessoire' => unique,
    _ => lettres,
  };
}
