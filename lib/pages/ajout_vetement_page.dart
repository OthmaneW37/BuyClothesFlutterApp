import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';

import '../models/grille_tailles.dart';
import '../models/vetement.dart';
import '../services/detecteur_categorie.dart';
import '../services/detecteur_gemini.dart';
import '../services/firestore_service.dart';
import '../theme.dart';

/// US#6 : formulaire d'ajout d'un vêtement.
class AjoutVetementPage extends StatefulWidget {
  /// Remplaçables, par exemple par un modèle local ou dans les tests.
  final DetecteurCategorie? detecteur;
  final ImagePicker? selecteurImage;
  const AjoutVetementPage({super.key, this.detecteur, this.selecteurImage});

  @override
  State<AjoutVetementPage> createState() => _AjoutVetementPageState();
}

class _AjoutVetementPageState extends State<AjoutVetementPage> {
  /// Un document Firestore est limité à 1 Mo, et le base64 ajoute un tiers.
  static const _tailleMaxImage = 600 * 1024;

  late final DetecteurCategorie _detecteur =
      widget.detecteur ?? DetecteurGemini();
  late final ImagePicker _selecteur = widget.selecteurImage ?? ImagePicker();
  final _formulaire = GlobalKey<FormState>();
  final _titre = TextEditingController();
  final _categorie = TextEditingController();
  final _marque = TextEditingController();
  final _prix = TextEditingController();

  Uint8List? _image;
  String? _typeMime;
  bool _detection = false;
  bool _enregistrement = false;

  GrilleTailles _grille = GrilleTailles.lettres;
  Set<String> _tailles = {};

  /// Vrai dès que l'utilisateur choisit lui-même le système ou une taille :
  /// la détection ne modifie alors plus ses choix.
  bool _taillesModifiees = false;

  @override
  void dispose() {
    for (final c in [_titre, _categorie, _marque, _prix]) {
      c.dispose();
    }
    super.dispose();
  }

  void _message(String texte) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(texte)));
  }

  void _appliquerGrille(GrilleTailles grille) {
    _grille = grille;
    // Une taille unique est forcément disponible.
    _tailles = grille == GrilleTailles.unique ? {tailleUnique} : {};
  }

  /// Reconnaît le format d'après les premiers octets du fichier.
  static String? _lireTypeMime(Uint8List o) {
    if (o.length < 12) return null;
    if (o[0] == 0xFF && o[1] == 0xD8) return 'image/jpeg';
    if (o[0] == 0x89 && o[1] == 0x50) return 'image/png';
    if (String.fromCharCodes(o.sublist(8, 12)) == 'WEBP') return 'image/webp';
    return null;
  }

  Future<void> _choisirImage() async {
    final fichier = await _selecteur.pickImage(
      source: ImageSource.gallery,
      maxWidth: 800,
      maxHeight: 1000,
      imageQuality: 70,
    );
    if (fichier == null) return;
    final octets = await fichier.readAsBytes();
    if (!mounted) return;

    final typeMime = _lireTypeMime(octets);
    if (typeMime == null) {
      _message('Format non pris en charge (JPEG, PNG ou WebP)');
      return;
    }
    if (octets.length > _tailleMaxImage) {
      _message('Image trop lourde, choisissez-en une plus petite');
      return;
    }
    setState(() {
      _image = octets;
      _typeMime = typeMime;
    });
    await _detecterCategorie();
  }

  Future<void> _detecterCategorie() async {
    setState(() {
      _detection = true;
      _categorie.clear();
    });
    try {
      final categorie = await _detecteur.detecter(_image!, _typeMime!);
      if (!mounted) return;
      _categorie.text = categorie;
      // Propose le système de tailles adapté (pointures pour des chaussures…).
      if (!_taillesModifiees) _appliquerGrille(GrilleTailles.pour(categorie));
    } catch (e) {
      debugPrint('Erreur détection catégorie : $e');
      if (mounted) _message('Catégorie non détectée, réessayez');
    }
    if (mounted) setState(() => _detection = false);
  }

  Future<void> _valider() async {
    final complet = _formulaire.currentState!.validate();
    if (_image == null) {
      _message('Ajoutez une image');
      return;
    }
    if (!complet || _categorie.text.isEmpty) return;

    setState(() => _enregistrement = true);
    try {
      await FirestoreService().ajouterVetement(
        Vetement(
          id: '', // attribué par Firestore
          titre: _titre.text.trim(),
          categorie: _categorie.text,
          // Dans l'ordre de la grille, quel que soit l'ordre des clics.
          tailles: _grille.tailles.where(_tailles.contains).toList(),
          marque: _marque.text.trim(),
          prix: int.parse(_prix.text).toDouble(),
          image: 'data:$_typeMime;base64,${base64Encode(_image!)}',
        ),
      );
      if (!mounted) return;
      _message('Vêtement ajouté');
      Navigator.pop(context);
    } catch (e) {
      debugPrint('Erreur ajout vêtement : $e');
      if (!mounted) return;
      _message("Erreur lors de l'enregistrement");
      setState(() => _enregistrement = false);
    }
  }

  Widget _champ(
    String libelle,
    TextEditingController controleur, {
    bool lectureSeule = false,
    String? aide,
    String? suffixe,
    TextInputType? clavier,
    TextCapitalization majuscules = TextCapitalization.none,
    List<TextInputFormatter>? filtres,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextFormField(
        controller: controleur,
        readOnly: lectureSeule,
        enableInteractiveSelection: !lectureSeule,
        keyboardType: clavier,
        textCapitalization: majuscules,
        inputFormatters: filtres,
        validator: (v) =>
            (v == null || v.trim().isEmpty) ? 'Champ obligatoire' : null,
        decoration: InputDecoration(
          labelText: libelle,
          helperText: aide,
          suffixText: suffixe,
          border: const OutlineInputBorder(),
        ),
      ),
    );
  }

  Widget _zoneImage() {
    final occupe = _detection || _enregistrement;
    return MouseRegion(
      cursor: occupe ? MouseCursor.defer : SystemMouseCursors.click,
      child: GestureDetector(
        onTap: occupe ? null : _choisirImage,
        child: Container(
          height: 240,
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            color: AppColors.trait,
            borderRadius: BorderRadius.circular(20),
          ),
          child: _image == null
              ? const Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.add_a_photo_outlined, size: 40),
                    SizedBox(height: 8),
                    Text('Choisir une image'),
                  ],
                )
              : Stack(
                  fit: StackFit.expand,
                  children: [
                    Image.memory(
                      _image!,
                      fit: BoxFit.contain,
                      errorBuilder: (_, _, _) => const Center(
                        child: Icon(Icons.image_not_supported_outlined),
                      ),
                    ),
                    Positioned(
                      right: 12,
                      bottom: 12,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(30),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.edit_outlined, size: 16),
                            SizedBox(width: 6),
                            Text('Changer l’image'),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }

  Widget _zoneTailles() {
    final toutCoche = _tailles.length == _grille.tailles.length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: DropdownButtonFormField<GrilleTailles>(
            // Recréé quand la détection change le système.
            key: ValueKey(('systeme', _grille)),
            initialValue: _grille,
            decoration: const InputDecoration(
              labelText: 'Système de tailles',
              helperText: 'Proposé selon la catégorie détectée',
              border: OutlineInputBorder(),
            ),
            items: [
              for (final g in GrilleTailles.values)
                DropdownMenuItem(value: g, child: Text(g.libelle)),
            ],
            onChanged: (g) => setState(() {
              _taillesModifiees = true;
              _appliquerGrille(g!);
            }),
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: FormField<Set<String>>(
            key: ValueKey(('tailles', _grille)),
            autovalidateMode: AutovalidateMode.onUserInteraction,
            validator: (_) =>
                _tailles.isEmpty ? 'Cochez au moins une taille' : null,
            builder: (champ) {
              void modifier(void Function() action) {
                setState(() {
                  _taillesModifiees = true;
                  action();
                });
                champ.didChange(_tailles);
              }

              return InputDecorator(
                decoration: InputDecoration(
                  labelText: 'Tailles disponibles',
                  helperText: 'Cochez toutes les tailles proposées',
                  errorText: champ.errorText,
                  border: const OutlineInputBorder(),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 4),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final t in _grille.tailles)
                          FilterChip(
                            label: Text(
                              t == tailleUnique ? 'Taille unique' : t,
                            ),
                            selected: _tailles.contains(t),
                            onSelected: (coche) => modifier(
                              () =>
                                  coche ? _tailles.add(t) : _tailles.remove(t),
                            ),
                          ),
                      ],
                    ),
                    if (_grille.tailles.length > 1)
                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton(
                          onPressed: () => modifier(
                            () => _tailles = toutCoche
                                ? {}
                                : {..._grille.tailles},
                          ),
                          child: Text(
                            toutCoche ? 'Tout décocher' : 'Tout cocher',
                          ),
                        ),
                      ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final marge = margeLaterale(MediaQuery.sizeOf(context).width);

    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.fond,
        title: const Text('Nouveau vêtement'),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(marge, 8, marge, 32),
        child: Form(
          key: _formulaire,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _zoneImage(),
              const SizedBox(height: 20),
              _champ('Titre', _titre, majuscules: TextCapitalization.sentences),
              // Non éditable : rempli par la détection.
              _champ(
                'Catégorie',
                _categorie,
                lectureSeule: true,
                aide: _detection
                    ? 'Détection en cours…'
                    : 'Remplie automatiquement à partir de l’image',
              ),
              if (_image != null && !_detection && _categorie.text.isEmpty)
                TextButton.icon(
                  onPressed: _detecterCategorie,
                  icon: const Icon(Icons.refresh),
                  label: const Text('Relancer la détection'),
                ),
              _zoneTailles(),
              _champ('Marque', _marque, majuscules: TextCapitalization.words),
              _champ(
                'Prix',
                _prix,
                suffixe: '€',
                clavier: TextInputType.number,
                filtres: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(6),
                ],
              ),
              FilledButton(
                onPressed: _detection || _enregistrement ? null : _valider,
                child: const Text('Valider'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
