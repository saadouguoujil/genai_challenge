import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'ai_service.dart';

class ChallengePage extends StatefulWidget {
  const ChallengePage({super.key});

  @override
  State<ChallengePage> createState() => _ChallengePageState();
}

class _ChallengePageState extends State<ChallengePage> {
  // Les contrôleurs lisent ce que l'utilisateur tape
  final TextEditingController _subjectController = TextEditingController();
  final TextEditingController _daysController = TextEditingController();

  // Le niveau est choisi avec des boutons, on le garde dans une variable
  String _level = 'Débutant';

  // Nombre de jours maximum (sera utilisé pour la validation à l'étape 6)
  static const int _maxDays = 7;

  // Résultat généré par le LLM (null = rien à afficher)
  String? _result;

  // Message d'erreur à afficher (null = pas d'erreur)
  String? _error;

  // Vrai pendant l'attente de la réponse
  bool _isLoading = false;

  // Construit l'instruction envoyée au LLM à partir des 3 paramètres
  String _buildPrompt(String subject, int days, String level) {
    return '''Tu es un coach pédagogique. Réponds en français.
Crée un planning d'étude pour apprendre "$subject".
Niveau de l'étudiant : $level. Durée : $days jour(s).

Règles strictes :
- Exactement $days ligne(s), une par jour, format : "Jour N : thème - activité".
- 15 mots maximum par ligne.
- Aucune introduction, aucune conclusion, aucun commentaire.''';
  }

  // Transforme une exception technique en message compréhensible
  String _friendlyError(Object e) {
    if (e is TimeoutException) {
      return 'Le serveur met trop de temps à répondre. '
          'Réessayez dans un instant.';
    }
    if (e is http.ClientException) {
      return 'Impossible de joindre le serveur. '
          'Vérifiez que le backend (port 8001) est lancé.';
    }
    // Erreurs renvoyées par le backend (ex : "LLM inaccessible: ...")
    return e.toString().replaceFirst('Exception: ', '');
  }

  // Valide les champs, appelle le backend et gère les erreurs
  Future<void> _generatePlan() async {
    final subject = _subjectController.text.trim();
    final days = int.tryParse(_daysController.text.trim());

    // Validation des entrées
    if (subject.length < 3) {
      setState(() {
        _result = null;
        _error = 'Entrez un sujet d\'au moins 3 caractères.';
      });
      return;
    }
    if (days == null || days < 1 || days > _maxDays) {
      setState(() {
        _result = null;
        _error = 'Le nombre de jours doit être compris entre 1 et $_maxDays.';
      });
      return;
    }

    FocusScope.of(context).unfocus(); // ferme le clavier

    // Début du chargement
    setState(() {
      _isLoading = true;
      _error = null;
      _result = null;
    });

    // Appel à l'IA
    try {
      final answer =
          await AIService.generate(_buildPrompt(subject, days, _level));
      if (!mounted) return;
      setState(() => _result = answer);
    } catch (e) {
      if (!mounted) return;
      setState(() => _error = _friendlyError(e));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  // Découpe la réponse du LLM en lignes non vides
  List<String> _planLines(String raw) {
    return raw
        .split('\n')
        .map((l) => l.replaceAll('**', '').trim())
        .where((l) => l.isNotEmpty)
        .toList();
  }

  // Copie le planning dans le presse-papiers
  Future<void> _copyPlan() async {
    await Clipboard.setData(ClipboardData(text: _result ?? ''));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Planning copié !')),
    );
  }

  // Affiche le planning : une carte par jour
  Widget _buildResult() {
    final lines = _planLines(_result!);
    // Reconnaît "Jour 3 : texte" pour séparer le numéro du contenu
    final dayPattern = RegExp(r'^jour\s*(\d+)\s*[:\-]?\s*(.*)$',
        caseSensitive: false);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            const Expanded(
              child: Text(
                'Ton planning',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ),
            IconButton(
              onPressed: _copyPlan,
              icon: const Icon(Icons.copy),
              tooltip: 'Copier',
            ),
          ],
        ),
        for (final line in lines)
          Builder(builder: (context) {
            final match = dayPattern.firstMatch(line);
            return Card(
              child: ListTile(
                leading: CircleAvatar(
                  child: Text(match != null ? match.group(1)! : '•'),
                ),
                title: Text(match != null ? match.group(2)! : line),
                subtitle: match != null ? Text('Jour ${match.group(1)}') : null,
              ),
            );
          }),
      ],
    );
  }

  // Libère la mémoire quand la page est fermée
  @override
  void dispose() {
    _subjectController.dispose();
    _daysController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: const Text(
          'AI Study Planner',
          style: TextStyle(color: Colors.white),
        ),
        backgroundColor: Colors.blueAccent,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // En-tête
            const Icon(Icons.school, size: 56, color: Colors.blueAccent),
            const SizedBox(height: 8),
            const Text(
              'Planifie tes révisions avec l\'IA',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            const Text(
              'Indique ce que tu veux apprendre, on s\'occupe du planning.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),

            // le sujet
            TextField(
              controller: _subjectController,
              maxLength: 100,
              decoration: const InputDecoration(
                labelText: 'Matière ou sujet à apprendre',
                hintText: 'Ex : Algorithmique, Flutter, Anglais B2...',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.menu_book),
              ),
            ),
            const SizedBox(height: 12),

            // le nombre de jours
            TextField(
              controller: _daysController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: 'Nombre de jours (1 à $_maxDays)',
                hintText: 'Ex : 5',
                border: const OutlineInputBorder(),
                prefixIcon: const Icon(Icons.calendar_today),
              ),
            ),
            const SizedBox(height: 16),

            // le niveau
            const Text('Niveau'),
            const SizedBox(height: 8),
            SegmentedButton<String>(
              segments: const [
                ButtonSegment(value: 'Débutant', label: Text('Débutant')),
                ButtonSegment(
                    value: 'Intermédiaire', label: Text('Intermédiaire')),
                ButtonSegment(value: 'Avancé', label: Text('Avancé')),
              ],
              selected: {_level},
              onSelectionChanged: (selection) {
                setState(() => _level = selection.first);
              },
            ),
            const SizedBox(height: 16),

            // Bouton : désactivé pendant le chargement
            FilledButton.icon(
              onPressed: _isLoading ? null : _generatePlan,
              icon: const Icon(Icons.auto_awesome),
              label: const Text('Générer mon planning'),
            ),
            const SizedBox(height: 24),

            // Zone du résultat : chargement, erreur ou planning
            if (_isLoading)
              const Center(
                child: Column(
                  children: [
                    CircularProgressIndicator(),
                    SizedBox(height: 12),
                    Text('Génération en cours, cela peut prendre un moment...'),
                  ],
                ),
              )
            else if (_error != null)
              Card(
                color: Theme.of(context).colorScheme.errorContainer,
                child: ListTile(
                  leading: Icon(
                    Icons.error_outline,
                    color: Theme.of(context).colorScheme.onErrorContainer,
                  ),
                  title: Text(
                    _error!,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.onErrorContainer,
                    ),
                  ),
                ),
              )
            else if (_result != null)
              _buildResult(),
          ],
        ),
      ),
    );
  }
}