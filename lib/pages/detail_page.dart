import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../models/grille_tailles.dart';
import '../models/utilisateur.dart';
import '../models/vetement.dart';
import '../services/firestore_service.dart';
import '../theme.dart';
import '../utils/format.dart';
import '../widgets/bouton_ajout_panier.dart';
import '../widgets/photo_vetement.dart';

class DetailPage extends StatefulWidget {
  final Vetement vetement;
  final Utilisateur utilisateur;
  const DetailPage({
    super.key,
    required this.vetement,
    required this.utilisateur,
  });

  @override
  State<DetailPage> createState() => _DetailPageState();
}

class _DetailPageState extends State<DetailPage> {
  static const _quantiteMax = 10;

  late final Vetement vetement = widget.vetement;
  late String _taille = vetement.tailles.contains(vetement.taille)
      ? vetement.taille
      : vetement.tailles.first;
  int _quantite = 1;

  @override
  Widget build(BuildContext context) {
    final ecran = MediaQuery.sizeOf(context);
    final marge = margeLaterale(ecran.width);
    // La photo laisse la place au choix de la taille et de la quantité.
    final hauteurPhoto = min(ecran.height * 0.4, 520.0);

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
          SizedBox(
            height: hauteurPhoto,
            child: PhotoVetement(vetement: vetement),
          ),
          const SizedBox(height: 20),
          Text(
            vetement.titre,
            style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 4),
          Text(
            formatPrix(vetement.prix),
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w700,
              color: AppColors.accent,
            ),
          ),
          const SizedBox(height: 20),
          const Text('Taille', style: TextStyle(color: AppColors.discret)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final taille in vetement.tailles)
                ChoiceChip(
                  label: Text(
                    taille == tailleUnique ? 'Taille unique' : taille,
                  ),
                  selected: taille == _taille,
                  onSelected: (_) => setState(() => _taille = taille),
                ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              const Text(
                'Quantité',
                style: TextStyle(color: AppColors.discret),
              ),
              const Spacer(),
              IconButton.outlined(
                tooltip: 'Diminuer',
                onPressed: _quantite > 1
                    ? () => setState(() => _quantite--)
                    : null,
                icon: const Icon(Icons.remove),
              ),
              SizedBox(
                width: 40,
                child: Text(
                  '$_quantite',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              IconButton.outlined(
                tooltip: 'Augmenter',
                onPressed: _quantite < _quantiteMax
                    ? () => setState(() => _quantite++)
                    : null,
                icon: const Icon(Icons.add),
              ),
            ],
          ),
          const SizedBox(height: 20),
          _Caracteristique(libelle: 'Catégorie', valeur: vetement.categorie),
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
                  onAjouter: () => FirestoreService().ajouterAuPanier(
                    widget.utilisateur.id,
                    vetement,
                    taille: _taille,
                    quantite: _quantite,
                  ),
                  // Retour à la liste, à l'endroit où on l'avait laissée.
                  onTermine: () => Navigator.pop(context),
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
