import 'package:material_ui/material_ui.dart';

import '../models/article_panier.dart';
import '../models/grille_tailles.dart';
import '../models/utilisateur.dart';
import '../services/firestore_service.dart';
import '../theme.dart';
import '../utils/format.dart';
import '../widgets/image_vetement.dart';

class PanierPage extends StatefulWidget {
  final Utilisateur utilisateur;
  const PanierPage({super.key, required this.utilisateur});

  @override
  State<PanierPage> createState() => _PanierPageState();
}

class _PanierPageState extends State<PanierPage> {
  final _service = FirestoreService();
  late final Stream<List<ArticlePanier>> _panier = _service.panier(
    widget.utilisateur.id,
  );

  Future<void> _retirer(ArticlePanier article) async {
    try {
      await _service.retirerDuPanier(article.id);
    } catch (e) {
      debugPrint('Erreur retrait panier : $e');
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Erreur lors du retrait')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<ArticlePanier>>(
      stream: _panier,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          debugPrint('Erreur panier : ${snapshot.error}');
          return const Center(child: Text('Erreur de chargement'));
        }
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        final articles = snapshot.data!;
        final total = articles.fold(
          0.0,
          (somme, a) => somme + a.prix * a.quantite,
        );

        return LayoutBuilder(
          builder: (context, contraintes) {
            final marge = margeLaterale(contraintes.maxWidth);
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: EdgeInsets.fromLTRB(marge, 24, marge, 12),
                  child: const Text('Mon panier', style: styleTitrePage),
                ),
                Expanded(
                  child: articles.isEmpty
                      ? const _PanierVide()
                      : ListView.separated(
                          padding: EdgeInsets.symmetric(horizontal: marge),
                          itemCount: articles.length,
                          separatorBuilder: (_, _) =>
                              const Divider(color: AppColors.trait),
                          itemBuilder: (context, i) => _LignePanier(
                            key: ValueKey(articles[i].id),
                            article: articles[i],
                            onRetirer: () => _retirer(articles[i]),
                          ),
                        ),
                ),
                _Total(total: total, marge: marge),
              ],
            );
          },
        );
      },
    );
  }
}

class _PanierVide extends StatelessWidget {
  const _PanierVide();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: SingleChildScrollView(
        padding: EdgeInsets.all(24),
        child: Column(
          children: [
            Icon(
              Icons.shopping_bag_outlined,
              size: 64,
              color: AppColors.discret,
            ),
            SizedBox(height: 16),
            Text('Votre panier est vide', style: TextStyle(fontSize: 18)),
            SizedBox(height: 4),
            Text(
              'Parcourez l’onglet « Acheter » pour le remplir.',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.discret),
            ),
          ],
        ),
      ),
    );
  }
}

/// Image, titre, taille, prix et croix de retrait.
class _LignePanier extends StatelessWidget {
  final ArticlePanier article;
  final VoidCallback onRetirer;
  const _LignePanier({
    super.key,
    required this.article,
    required this.onRetirer,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: ColoredBox(
              color: AppColors.trait,
              child: ImageVetement(article.image, width: 72, height: 90),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  article.titre,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  libelleTaille(article.taille),
                  style: const TextStyle(color: AppColors.discret),
                ),
                const SizedBox(height: 4),
                // Prix unitaire, suivi de la quantité quand elle dépasse 1.
                Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(
                        text: formatPrix(article.prix),
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          color: AppColors.accent,
                        ),
                      ),
                      if (article.quantite > 1)
                        TextSpan(
                          text: '  × ${article.quantite}',
                          style: const TextStyle(color: AppColors.discret),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: onRetirer,
            icon: const Icon(Icons.close),
            tooltip: 'Retirer',
          ),
        ],
      ),
    );
  }
}

class _Total extends StatelessWidget {
  final double total;
  final double marge;
  const _Total({required this.total, required this.marge});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.fromLTRB(marge, 16, marge, 16),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.trait)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Text('Total', style: TextStyle(fontSize: 18)),
          Text(
            formatPrix(total),
            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w700),
          ),
        ],
      ),
    );
  }
}
