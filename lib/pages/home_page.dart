import 'package:material_ui/material_ui.dart';

import '../models/utilisateur.dart';
import '../theme.dart';
import 'liste_page.dart';
import 'panier_page.dart';
import 'profil_page.dart';

class HomePage extends StatefulWidget {
  final Utilisateur utilisateur;
  const HomePage({super.key, required this.utilisateur});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final pages = [
      ListePage(utilisateur: widget.utilisateur), // US#2
      PanierPage(utilisateur: widget.utilisateur), // US#4
      ProfilPage(utilisateur: widget.utilisateur), // US#5
    ];

    return Scaffold(
      body: SafeArea(child: pages[_index]),
      bottomNavigationBar: DecoratedBox(
        position: DecorationPosition.foreground,
        decoration: const BoxDecoration(
          border: Border(top: BorderSide(color: AppColors.trait)),
        ),
        child: BottomNavigationBar(
          currentIndex: _index,
          onTap: (i) => setState(() => _index = i),
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.sell_outlined),
              activeIcon: Icon(Icons.sell),
              label: 'Acheter',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.shopping_bag_outlined),
              activeIcon: Icon(Icons.shopping_bag),
              label: 'Panier',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.person_outline),
              activeIcon: Icon(Icons.person),
              label: 'Profil',
            ),
          ],
        ),
      ),
    );
  }
}
