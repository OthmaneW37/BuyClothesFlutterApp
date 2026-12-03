import 'package:flutter/material.dart';
import '../services/firestore_service.dart';
import '../theme.dart';
import 'home_page.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _loginCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  final _service = FirestoreService();
  bool _chargement = false;

  @override
  void dispose() {
    _loginCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  void _message(String texte) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(texte)));
  }

  Future<void> _seConnecter() async {
    final login = _loginCtrl.text.trim();
    final password = _passwordCtrl.text;

    // Critère #6 : champs vides -> l'app reste fonctionnelle
    if (login.isEmpty || password.isEmpty) {
      debugPrint('Connexion refusée : champs vides');
      _message('Veuillez remplir les deux champs');
      return;
    }

    setState(() => _chargement = true);
    try {
      final utilisateur = await _service.connexion(login, password);
      if (!mounted) return;
      if (utilisateur == null) {
        // Critère #5 : log console si l'utilisateur n'existe pas
        debugPrint('Connexion refusée : utilisateur "$login" introuvable');
        _message('Login ou mot de passe incorrect');
      } else {
        debugPrint('Connexion réussie : ${utilisateur.login}');
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => HomePage(utilisateur: utilisateur),
          ),
        );
      }
    } catch (e) {
      debugPrint('Erreur de connexion : $e');
      if (mounted) _message('Erreur de connexion à la base');
    } finally {
      if (mounted) setState(() => _chargement = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(nomApp),
        centerTitle: true,
        backgroundColor: AppColors.fond,
      ),
      body: Center(
        // Défile quand le clavier ou un petit écran réduit la place.
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 412),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'Bienvenue',
                  style: TextStyle(
                    fontSize: 38,
                    fontWeight: FontWeight.w300,
                    letterSpacing: -1,
                  ),
                ),
                const Text(
                  'Connectez-vous pour continuer',
                  style: TextStyle(color: AppColors.discret),
                ),
                const SizedBox(height: 32),
                TextField(
                  controller: _loginCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Login',
                    prefixIcon: Icon(Icons.person_outline),
                    border: OutlineInputBorder(),
                  ),
                  textInputAction: TextInputAction.next,
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: _passwordCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Password',
                    prefixIcon: Icon(Icons.lock_outline),
                    border: OutlineInputBorder(),
                  ),
                  obscureText: true,
                  onSubmitted: (_) => _seConnecter(),
                ),
                const SizedBox(height: 24),
                _chargement
                    ? const Center(child: CircularProgressIndicator())
                    : FilledButton(
                        onPressed: _seConnecter,
                        child: const Text('Se connecter'),
                      ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
