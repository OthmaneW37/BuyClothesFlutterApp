import 'package:material_ui/material_ui.dart';

/// Bouton « Ajouter au panier » : désactivé pendant l'enregistrement,
/// puis affiche « Ajouté » un court instant avant d'appeler [onTermine].
class BoutonAjoutPanier extends StatefulWidget {
  final Future<void> Function() onAjouter;
  final VoidCallback onTermine;
  const BoutonAjoutPanier({
    super.key,
    required this.onAjouter,
    required this.onTermine,
  });

  @override
  State<BoutonAjoutPanier> createState() => _BoutonAjoutPanierState();
}

enum _Etat { pret, enCours, ajoute }

class _BoutonAjoutPanierState extends State<BoutonAjoutPanier> {
  _Etat _etat = _Etat.pret;

  Future<void> _ajouter() async {
    setState(() => _etat = _Etat.enCours);
    try {
      await widget.onAjouter();
      if (!mounted) return;
      setState(() => _etat = _Etat.ajoute);
      await Future<void>.delayed(const Duration(milliseconds: 700));
      // Rien à faire si l'utilisateur a déjà quitté la page.
      if (mounted && ModalRoute.of(context)!.isCurrent) widget.onTermine();
      return;
    } catch (e) {
      debugPrint('Erreur ajout panier : $e');
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Erreur lors de l'ajout au panier")),
      );
    }
    // La page a pu être fermée entre-temps.
    if (mounted) setState(() => _etat = _Etat.pret);
  }

  @override
  Widget build(BuildContext context) {
    final (icone, texte) = switch (_etat) {
      _Etat.pret => (Icons.shopping_bag_outlined, 'Ajouter au panier'),
      _Etat.enCours => (Icons.hourglass_empty, 'Ajout en cours…'),
      _Etat.ajoute => (Icons.check, 'Ajouté'),
    };

    return FilledButton(
      // null désactive le bouton et évite les doubles clics.
      onPressed: _etat == _Etat.pret ? _ajouter : null,
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 250),
        child: Row(
          key: ValueKey(_etat),
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icone, size: 18),
            const SizedBox(width: 8),
            Flexible(child: Text(texte, overflow: TextOverflow.ellipsis)),
          ],
        ),
      ),
    );
  }
}
