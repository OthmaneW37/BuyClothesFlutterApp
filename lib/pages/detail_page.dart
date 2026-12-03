import 'dart:math';

import 'package:flutter/material.dart';
import '../models/utilisateur.dart';
import '../models/vetement.dart';
import '../services/firestore_service.dart';
import '../theme.dart';
import '../widgets/bouton_ajout_panier.dart';
import '../widgets/photo_vetement.dart';

class DetailPage extends StatelessWidget {
  final Vetement vetement;
  final Utilisateur utilisateur;
  const DetailPage(
      {super.key, required this.vetement, required this.utilisateur});

  /// Largeur maximale de la colonne, comme sur la liste.
  static const _largeurMax = 460.0;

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
            child: PhotoVetement(vetement: vetement),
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
                child: BoutonAjoutPanier(
                  onAjouter: () => FirestoreService()
                      .ajouterAuPanier(utilisateur.id, vetement),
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
