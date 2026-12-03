import 'dart:math';

import 'package:flutter/material.dart';
import '../models/utilisateur.dart';
import '../models/vetement.dart';
import '../services/firestore_service.dart';
import '../theme.dart';
import '../widgets/vetement_card.dart';
import 'detail_page.dart';

class ListePage extends StatelessWidget {
  final Utilisateur utilisateur;
  ListePage({super.key, required this.utilisateur});

  final _service = FirestoreService();

  /// Largeur maximale de la colonne, pour rester lisible sur grand écran.
  static const _largeurMax = 460.0;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<Vetement>>(
      stream: _service.vetements(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          debugPrint('Erreur liste : ${snapshot.error}');
          return const Center(child: Text('Erreur de chargement'));
        }
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        final vetements = snapshot.data!;
        if (vetements.isEmpty) {
          return const Center(child: Text('Aucun vêtement disponible'));
        }
        return LayoutBuilder(
          builder: (context, contraintes) {
            // La marge centre la colonne tout en laissant défiler toute la page.
            final marge = max(24.0, (contraintes.maxWidth - _largeurMax) / 2);
            return ListView.separated(
              // Retrouve la position après un passage par un autre onglet.
              key: const PageStorageKey('liste'),
              padding: EdgeInsets.fromLTRB(marge, 24, marge, 32),
              itemCount: vetements.length + 1, // +1 pour l'en-tête
              separatorBuilder: (_, _) => const SizedBox(height: 32),
              itemBuilder: (context, i) {
                if (i == 0) return _EnTete(nombre: vetements.length);
                return InkWell(
                  borderRadius: BorderRadius.circular(20),
                  // US#3 : ouvrir le détail du vêtement
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => DetailPage(
                        vetement: vetements[i - 1],
                        utilisateur: utilisateur,
                      ),
                    ),
                  ),
                  child: VetementCard(vetement: vetements[i - 1]),
                );
              },
            );
          },
        );
      },
    );
  }
}

class _EnTete extends StatelessWidget {
  final int nombre;
  const _EnTete({required this.nombre});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          nomApp.toUpperCase(),
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            letterSpacing: 4,
            color: AppColors.accent,
          ),
        ),
        const SizedBox(height: 8),
        const Text(
          'Le vestiaire',
          style: TextStyle(
            fontSize: 38,
            fontWeight: FontWeight.w300,
            letterSpacing: -1,
          ),
        ),
        Text(
          nombre > 1 ? '$nombre pièces à découvrir' : '1 pièce à découvrir',
          style: const TextStyle(color: AppColors.discret),
        ),
      ],
    );
  }
}
