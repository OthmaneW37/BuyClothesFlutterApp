// Tests d'interface qui ne nécessitent pas de connexion à Firebase.
import 'package:buyclothes/models/grille_tailles.dart';
import 'package:buyclothes/models/utilisateur.dart';
import 'package:buyclothes/models/vetement.dart';
import 'package:buyclothes/pages/ajout_vetement_page.dart';
import 'package:buyclothes/pages/detail_page.dart';
import 'package:buyclothes/theme.dart';
import 'package:buyclothes/widgets/bouton_ajout_panier.dart';
import 'package:buyclothes/widgets/vetement_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

const vetement = Vetement(
  id: 'v1',
  titre: 'Veste en jean délavée à col en velours côtelé',
  categorie: 'Haut',
  taille: 'M',
  tailles: ['XS', 'S', 'M', 'L', 'XL', 'XXL'],
  marque: 'Marque test',
  prix: 39.9,
  image: 'https://exemple.invalid/photo.jpg',
);

const detail = DetailPage(
  vetement: vetement,
  utilisateur: Utilisateur(id: 'u1', login: 'test'),
);

void ecran(WidgetTester tester, Size taille) {
  tester.view.physicalSize = taille;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

Widget app(Widget home) => MaterialApp(theme: appTheme, home: home);

void main() {
  testWidgets('carte : titre, tailles et prix, sur un écran étroit',
      (tester) async {
    ecran(tester, const Size(320, 640));
    await tester.pumpWidget(app(const Scaffold(
      body: SingleChildScrollView(child: VetementCard(vetement: vetement)),
    )));
    expect(find.text(vetement.titre), findsOneWidget);
    expect(find.text('Tailles XS – XXL'), findsOneWidget);
    expect(find.text('39,90 €'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  for (final taille in const [Size(320, 568), Size(390, 844), Size(844, 390)]) {
    testWidgets('détail sans débordement en $taille', (tester) async {
      ecran(tester, taille);
      await tester.pumpWidget(app(detail));
      await tester.pump();
      expect(find.text('Retour'), findsOneWidget);
      expect(find.text('Ajouter au panier'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('détail : le choix des tailles est visible sans défiler',
      (tester) async {
    ecran(tester, const Size(390, 844));
    await tester.pumpWidget(app(detail));
    expect(find.byType(ChoiceChip).hitTestable(), findsWidgets);
  });

  testWidgets('détail : informations, taille et quantité', (tester) async {
    ecran(tester, const Size(500, 2000));
    await tester.pumpWidget(app(detail));
    for (final texte in ['Haut', 'Marque test', '39,90 €']) {
      expect(find.text(texte), findsOneWidget);
    }
    await tester.tap(find.widgetWithText(ChoiceChip, 'L'));
    await tester.tap(find.byTooltip('Augmenter'));
    await tester.pump();
    final puce = tester
        .widget<ChoiceChip>(find.widgetWithText(ChoiceChip, 'L'));
    expect(puce.selected, isTrue);
    expect(find.text('2'), findsOneWidget);
  });

  testWidgets('bouton : un seul ajout, puis fin', (tester) async {
    var ajouts = 0;
    var fini = false;
    await tester.pumpWidget(app(Scaffold(
      body: BoutonAjoutPanier(
        onAjouter: () async => ajouts++,
        onTermine: () => fini = true,
      ),
    )));
    await tester.tap(find.byType(FilledButton));
    await tester.pump();
    await tester.tap(find.byType(FilledButton));
    await tester.pump(const Duration(seconds: 1));
    expect(ajouts, 1);
    expect(fini, isTrue);
  });

  test('libellé des tailles dans la liste', () {
    Vetement avec(List<String> tailles) => Vetement(
          id: 'x', titre: '', categorie: '', taille: '', tailles: tailles,
          marque: '', prix: 0, image: '');
    expect(avec(['Unique']).libelleTailles, 'Taille unique');
    expect(avec(['M']).libelleTailles, 'Taille M');
    expect(avec(['S', 'L']).libelleTailles, 'Tailles S · L');
    expect(avec(['36', '38', '40', '42']).libelleTailles, 'Tailles 36 – 42');
  });

  testWidgets('ajout : tailles à cocher selon le système choisi',
      (tester) async {
    ecran(tester, const Size(500, 2000));
    await tester.pumpWidget(app(const AjoutVetementPage()));
    bool coche(String texte) => tester
        .widget<FilterChip>(find.widgetWithText(FilterChip, texte))
        .selected;

    // Aucune taille cochée : refusé.
    await tester.tap(find.text('Valider'));
    await tester.pump();
    expect(find.text('Cochez au moins une taille'), findsOneWidget);

    await tester.tap(find.widgetWithText(FilterChip, 'M'));
    await tester.pump();
    expect(coche('M'), isTrue);
    expect(find.text('Cochez au moins une taille'), findsNothing);

    await tester.tap(find.text('Tout cocher'));
    await tester.pump();
    expect(GrilleTailles.lettres.tailles.every(coche), isTrue);

    // Changer de système remplace la grille et vide les cases.
    await tester.tap(find.byType(DropdownButtonFormField<GrilleTailles>));
    await tester.pumpAndSettle();
    await tester.tap(find.text(GrilleTailles.pointures.libelle).last);
    await tester.pumpAndSettle();
    expect(find.widgetWithText(FilterChip, 'M'), findsNothing);
    expect(coche('42'), isFalse);

    await tester.tap(find.byType(DropdownButtonFormField<GrilleTailles>));
    await tester.pumpAndSettle();
    await tester.tap(find.text(GrilleTailles.unique.libelle).last);
    await tester.pumpAndSettle();
    expect(coche('Taille unique'), isTrue);
  });
}
