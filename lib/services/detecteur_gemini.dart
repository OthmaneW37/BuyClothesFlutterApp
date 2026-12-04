import 'dart:typed_data';

import 'package:firebase_ai/firebase_ai.dart';

import 'detecteur_categorie.dart';

/// Détection par Gemini, via Firebase AI Logic (la photo est envoyée à Google).
class DetecteurGemini implements DetecteurCategorie {
  static const _modele = 'gemini-3.5-flash-lite';

  @override
  Future<String> detecter(Uint8List image, String typeMime) async {
    final modele = FirebaseAI.googleAI().generativeModel(
      model: _modele,
      // La réponse est forcément l'une des catégories.
      generationConfig: GenerationConfig(
        responseMimeType: 'text/x.enum',
        responseSchema: Schema.enumString(enumValues: categories),
      ),
    );
    final reponse = await modele
        .generateContent([
          Content.multi([
            const TextPart(
              'Quelle est la catégorie du vêtement sur cette photo ? '
              'Réponds « Autre » si aucune ne convient.',
            ),
            InlineDataPart(typeMime, image),
          ]),
        ])
        .timeout(const Duration(seconds: 30));

    final categorie = reponse.text?.trim();
    if (!categories.contains(categorie)) {
      throw StateError('Réponse inattendue : $categorie');
    }
    return categorie!;
  }
}
