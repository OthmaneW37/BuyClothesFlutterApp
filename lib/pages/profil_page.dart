import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../models/profil.dart';
import '../models/utilisateur.dart';
import '../services/firestore_service.dart';
import '../theme.dart';
import 'ajout_vetement_page.dart';
import 'login_page.dart';

class ProfilPage extends StatefulWidget {
  final Utilisateur utilisateur;
  const ProfilPage({super.key, required this.utilisateur});

  @override
  State<ProfilPage> createState() => _ProfilPageState();
}

class _ProfilPageState extends State<ProfilPage> {
  final _service = FirestoreService();
  final _formulaire = GlobalKey<FormState>();
  late final _login = TextEditingController(text: widget.utilisateur.login);
  final _password = TextEditingController();
  final _anniversaire = TextEditingController();
  final _adresse = TextEditingController();
  final _codePostal = TextEditingController();
  final _ville = TextEditingController();

  DateTime? _date;
  bool _chargement = true;
  bool _erreur = false;
  bool _enregistrement = false;

  @override
  void initState() {
    super.initState();
    _charger();
  }

  @override
  void dispose() {
    for (final c in [
      _login,
      _password,
      _anniversaire,
      _adresse,
      _codePostal,
      _ville,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _charger() async {
    try {
      final profil = await _service.lireProfil(widget.utilisateur.id);
      if (!mounted) return;
      _password.text = profil.password;
      _adresse.text = profil.adresse;
      _codePostal.text = profil.codePostal;
      _ville.text = profil.ville;
      _definirDate(profil.anniversaire);
    } catch (e) {
      debugPrint('Erreur chargement profil : $e');
      // Pas de formulaire vide : « Valider » écraserait les données.
      _erreur = true;
    }
    if (mounted) setState(() => _chargement = false);
  }

  void _definirDate(DateTime? date) {
    _date = date;
    _anniversaire.text = date == null
        ? ''
        : '${date.day.toString().padLeft(2, '0')}/'
              '${date.month.toString().padLeft(2, '0')}/${date.year}';
  }

  Future<void> _choisirDate() async {
    final premiere = DateTime(1900);
    final derniere = DateTime.now();
    // Une date incohérente en base ne doit pas bloquer le calendrier.
    var initiale = _date ?? DateTime(2000);
    if (initiale.isBefore(premiere)) initiale = premiere;
    if (initiale.isAfter(derniere)) initiale = derniere;
    final date = await showDatePicker(
      context: context,
      initialDate: initiale,
      firstDate: premiere,
      lastDate: derniere,
      helpText: 'Date d’anniversaire',
      cancelText: 'Annuler',
      confirmText: 'OK',
    );
    if (date != null && mounted) _definirDate(date);
  }

  void _message(String texte) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(texte)));
  }

  Future<void> _valider() async {
    if (!_formulaire.currentState!.validate()) return;
    setState(() => _enregistrement = true);
    try {
      await _service.enregistrerProfil(
        widget.utilisateur.id,
        Profil(
          password: _password.text,
          anniversaire: _date,
          adresse: _adresse.text.trim(),
          codePostal: _codePostal.text,
          ville: _ville.text.trim(),
        ),
      );
      if (mounted) _message('Profil enregistré');
    } catch (e) {
      debugPrint('Erreur enregistrement profil : $e');
      if (mounted) _message("Erreur lors de l'enregistrement");
    }
    if (mounted) setState(() => _enregistrement = false);
  }

  void _seDeconnecter() {
    // Vide la pile : impossible de revenir en arrière après déconnexion.
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginPage()),
      (_) => false,
    );
  }

  Widget _champ(
    String libelle,
    TextEditingController controleur, {
    required IconData icone,
    bool lectureSeule = false,
    bool masque = false,
    TextInputType? clavier,
    List<TextInputFormatter>? filtres,
    VoidCallback? onTap,
    FormFieldValidator<String>? validateur,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextFormField(
        controller: controleur,
        readOnly: lectureSeule,
        obscureText: masque,
        keyboardType: clavier,
        inputFormatters: filtres,
        onTap: onTap,
        validator: validateur,
        decoration: InputDecoration(
          labelText: libelle,
          prefixIcon: Icon(icone),
          border: const OutlineInputBorder(),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_chargement) {
      return const Center(child: CircularProgressIndicator());
    }

    return LayoutBuilder(
      builder: (context, contraintes) {
        final marge = margeLaterale(contraintes.maxWidth);
        return SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(marge, 24, marge, 32),
          child: Form(
            key: _formulaire,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text('Mon profil', style: styleTitrePage),
                const SizedBox(height: 24),
                if (_erreur)
                  const Padding(
                    padding: EdgeInsets.only(bottom: 16),
                    child: Text('Impossible de charger le profil'),
                  )
                else ...[
                  _champ(
                    'Login',
                    _login,
                    icone: Icons.person_outline,
                    lectureSeule: true,
                  ),
                  _champ(
                    'Password',
                    _password,
                    icone: Icons.lock_outline,
                    masque: true,
                    validateur: (v) => (v == null || v.isEmpty)
                        ? 'Le mot de passe est obligatoire'
                        : null,
                  ),
                  _champ(
                    'Anniversaire',
                    _anniversaire,
                    icone: Icons.cake_outlined,
                    lectureSeule: true,
                    onTap: _choisirDate,
                  ),
                  _champ('Adresse', _adresse, icone: Icons.home_outlined),
                  _champ(
                    'Code postal',
                    _codePostal,
                    icone: Icons.markunread_mailbox_outlined,
                    clavier: TextInputType.number,
                    filtres: [
                      FilteringTextInputFormatter.digitsOnly,
                      LengthLimitingTextInputFormatter(5),
                    ],
                    validateur: (v) =>
                        (v != null && v.isNotEmpty && v.length != 5)
                        ? 'Le code postal contient 5 chiffres'
                        : null,
                  ),
                  _champ('Ville', _ville, icone: Icons.location_city_outlined),
                  FilledButton(
                    onPressed: _enregistrement ? null : _valider,
                    child: _enregistrement
                        ? const SizedBox.square(
                            dimension: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Text('Valider'),
                  ),
                  const SizedBox(height: 12),
                ],
                // US#6
                FilledButton.tonalIcon(
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const AjoutVetementPage(),
                    ),
                  ),
                  icon: const Icon(Icons.add),
                  label: const Text('Ajouter un vêtement'),
                ),
                const SizedBox(height: 12),
                OutlinedButton(
                  onPressed: _seDeconnecter,
                  child: const Text('Se déconnecter'),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
