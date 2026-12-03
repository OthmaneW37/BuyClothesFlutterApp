import 'dart:math';

import 'package:flutter/material.dart';
import '../models/utilisateur.dart';
import '../models/vetement.dart';
import '../services/firestore_service.dart';
import '../theme.dart';

class DetailPage extends StatelessWidget {
  final Vetement vetement;
  final Utilisateur utilisateur;
  const DetailPage(
      {super.key, required this.vetement, required this.utilisateur});

  /// Largeur maximale de la colonne, comme sur la liste.
  static const _largeurMax = 460.0;

  Future<void> _ajouterAuPanier(BuildContext context) async {
    final messager = ScaffoldMessenger.of(context);
    try {
      await FirestoreService().ajouterAuPanier(utilisateur.id, vetement);
      messager.showSnackBar(
        SnackBar(content: Text('${vetement.titre} ajouté au panier')),
      );
    } catch (e) {
      debugPrint('Erreur ajout panier : $e');
      messager.showSnackBar(
        const SnackBar(content: Text("Erreur lors de l'ajout au panier")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final marge =
        max(24.0, (MediaQuery.sizeOf(context).width - _largeurMax) / 2);

    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.fond,
        // Le bouton « Retour » est en bas de page, avec son libellé.
        automaticallyImplyLeading: false,
        title: Text(vetement.titre),
      ),
      body: ListView(
        padding: EdgeInsets.fromLTRB(marge, 8, marge, 24),
        children: [
          AspectRatio(
            aspectRatio: 4 / 5,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: ColoredBox(
                color: AppColors.trait,
                child: Image.network(
                  vetement.image,
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) => const Icon(
                    Icons.image_not_supported_outlined,
                    size: 48,
                    color: AppColors.discret,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 20),
          Text(
            vetement.titre,
            style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 4),
          Text(
            '${vetement.prix.toStringAsFixed(2).replaceAll('.', ',')} €',
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w700,
              color: AppColors.accent,
            ),
          ),
          const SizedBox(height: 20),
          _Caracteristique(libelle: 'Catégorie', valeur: vetement.categorie),
          _Caracteristique(libelle: 'Taille', valeur: vetement.taille),
          _Caracteristique(libelle: 'Marque', valeur: vetement.marque),
        ],
      ),
      // Les boutons restent visibles pendant le défilement.
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: EdgeInsets.fromLTRB(marge, 12, marge, 16),
          child: Row(
            children: [
              OutlinedButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Retour'),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton.icon(
                  onPressed: () => _ajouterAuPanier(context),
                  icon: const Icon(Icons.shopping_bag_outlined),
                  label: const Text('Ajouter au panier'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Caracteristique extends StatelessWidget {
  final String libelle;
  final String valeur;
  const _Caracteristique({required this.libelle, required this.valeur});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14),
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: AppColors.trait)),
      ),
      child: Row(
        children: [
          Text(libelle, style: const TextStyle(color: AppColors.discret)),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              valeur,
              textAlign: TextAlign.end,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}
