import 'package:material_ui/material_ui.dart';

import '../models/utilisateur.dart';
import '../models/vetement.dart';
import '../services/firestore_service.dart';
import '../theme.dart';
import '../widgets/vetement_card.dart';
import 'detail_page.dart';

class ListePage extends StatefulWidget {
  final Utilisateur utilisateur;
  const ListePage({super.key, required this.utilisateur});

  @override
  State<ListePage> createState() => _ListePageState();
}

class _ListePageState extends State<ListePage> {
  /// Créé une seule fois : reconstruire la page ne relance pas la requête.
  late final Stream<List<Vetement>> _vetements = FirestoreService().vetements();

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<Vetement>>(
      stream: _vetements,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          debugPrint('Erreur liste : ${snapshot.error}');
          return const Center(child: Text('Erreur de chargement'));
        }
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        final vetements = snapshot.data!;
        if (vetements.isEmpty) return const _ListeVide();
        return LayoutBuilder(
          builder: (context, contraintes) {
            // La marge centre la colonne tout en laissant défiler toute la page.
            final marge = margeLaterale(contraintes.maxWidth);
            return ListView.separated(
              // Retrouve la position après un passage par un autre onglet.
              key: const PageStorageKey('liste'),
              padding: EdgeInsets.fromLTRB(marge, 24, marge, 32),
              itemCount: vetements.length + 1, // +1 pour l'en-tête
              separatorBuilder: (_, _) => const SizedBox(height: 32),
              itemBuilder: (context, i) {
                if (i == 0) return _EnTete(nombre: vetements.length);
                final vetement = vetements[i - 1];
                return InkWell(
                  borderRadius: BorderRadius.circular(20),
                  // US#3 : ouvrir le détail du vêtement
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => DetailPage(
                        vetement: vetement,
                        utilisateur: widget.utilisateur,
                      ),
                    ),
                  ),
                  child: VetementCard(vetement: vetement),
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
        const Text('Le vestiaire', style: styleTitrePage),
        Text(
          nombre > 1 ? '$nombre pièces à découvrir' : '1 pièce à découvrir',
          style: const TextStyle(color: AppColors.discret),
        ),
      ],
    );
  }
}

class _ListeVide extends StatelessWidget {
  const _ListeVide();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: SingleChildScrollView(
        padding: EdgeInsets.all(24),
        child: Column(
          children: [
            Icon(Icons.checkroom_outlined, size: 64, color: AppColors.discret),
            SizedBox(height: 16),
            Text('Aucun vêtement disponible', style: TextStyle(fontSize: 18)),
            SizedBox(height: 4),
            Text(
              'Ajoutez-en un depuis l’onglet « Profil ».',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.discret),
            ),
          ],
        ),
      ),
    );
  }
}
