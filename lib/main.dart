import 'package:flutter/material.dart';

/// Punt d'entrada: arrenca l'aplicació.
void main() => runApp(const MyApp());

/// Widget arrel: configura el tema i la pantalla inicial.
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'RA2_1_Ac1',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorSchemeSeed: Colors.indigo, useMaterial3: true),
      home: const FormScreen(),
    );
  }
}

/// PANTALLA 1: formulari amb Nom, Correu, Checkbox i Dropdown.
/// És Stateful perquè el checkbox, el dropdown i el valor retornat canvien.
class FormScreen extends StatefulWidget {
  const FormScreen({super.key});

  @override
  State<FormScreen> createState() => _FormScreenState();
}

class _FormScreenState extends State<FormScreen> {
  // Clau del Form: permet validar tots els camps alhora.
  final _formKey = GlobalKey<FormState>();

  // Controladors per llegir el text dels TextFormField.
  final _nomCtrl = TextEditingController();
  final _correuCtrl = TextEditingController();

  // Estat del Checkbox (termes acceptats o no).
  bool _acceptaTermes = false;

  // Llista predefinida del Dropdown i opció triada (null = cap).
  static const ciutats = ['Lleida', 'Barcelona', 'Girona', 'Tarragona'];
  String? _ciutat;

  // Valor que ens retorna la segona pantalla en tancar-se.
  String? _resultat;

  @override
  void dispose() {
    // Alliberem els controladors per evitar fuites de memòria.
    _nomCtrl.dispose();
    _correuCtrl.dispose();
    super.dispose();
  }

  /// Valida el formulari i navega a la pantalla 2 esperant un valor de retorn.
  Future<void> _enviar() async {
    // validate() executa el validator de cada camp; si algun falla, sortim.
    if (!_formKey.currentState!.validate()) return;
    if (!_acceptaTermes) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Cal acceptar els termes i condicions')),
      );
      return;
    }

    // Navigator.push afegeix la pantalla 2 a la pila i retorna un Future
    // que es completa amb el valor passat a Navigator.pop.
    final resposta = await Navigator.push<String>(
      context,
      MaterialPageRoute(
        builder: (_) => DetailScreen(
          nom: _nomCtrl.text.trim(),
          correu: _correuCtrl.text.trim(),
          ciutat: _ciutat!,
        ),
      ),
    );

    // Si el widget ja no és a l'arbre, no podem fer setState.
    if (!mounted) return;
    // Si l'usuari torna amb la fletxa enrere, resposta és null.
    setState(() => _resultat = resposta ?? 'Sense resposta (enrere)');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Formulari de registre')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Camp Nom: obligatori.
              TextFormField(
                key: const Key('nom'),
                controller: _nomCtrl,
                decoration: const InputDecoration(
                  labelText: 'Nom',
                  prefixIcon: Icon(Icons.person),
                  border: OutlineInputBorder(),
                ),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Introdueix el nom' : null,
              ),
              const SizedBox(height: 12),
              // Camp Correu: obligatori i amb format vàlid (regex simple).
              TextFormField(
                key: const Key('correu'),
                controller: _correuCtrl,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(
                  labelText: 'Correu electrònic',
                  prefixIcon: Icon(Icons.email),
                  border: OutlineInputBorder(),
                ),
                validator: (v) {
                  if (v == null || v.trim().isEmpty) return 'Introdueix el correu';
                  final ok = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(v.trim());
                  return ok ? null : 'Correu no vàlid';
                },
              ),
              const SizedBox(height: 12),
              // Dropdown: tria una ciutat de la llista; obligatori.
              DropdownButtonFormField<String>(
                key: const Key('ciutat'),
                value: _ciutat,
                decoration: const InputDecoration(
                  labelText: 'Ciutat',
                  prefixIcon: Icon(Icons.location_city),
                  border: OutlineInputBorder(),
                ),
                // Convertim cada String en un DropdownMenuItem.
                items: ciutats
                    .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                    .toList(),
                onChanged: (v) => setState(() => _ciutat = v),
                validator: (v) => v == null ? 'Tria una ciutat' : null,
              ),
              const SizedBox(height: 8),
              // Checkbox amb text: CheckboxListTile fa clicable tota la fila.
              CheckboxListTile(
                key: const Key('termes'),
                title: const Text('Accepto els termes i condicions'),
                value: _acceptaTermes,
                controlAffinity: ListTileControlAffinity.leading,
                contentPadding: EdgeInsets.zero,
                onChanged: (v) => setState(() => _acceptaTermes = v ?? false),
              ),
              const SizedBox(height: 12),
              FilledButton.icon(
                key: const Key('enviar'),
                onPressed: _enviar,
                icon: const Icon(Icons.send),
                label: const Text('Enviar i continuar'),
              ),
              const SizedBox(height: 24),
              // Mostra el valor retornat per la pantalla 2.
              if (_resultat != null)
                Card(
                  child: ListTile(
                    leading: const Icon(Icons.reply),
                    title: const Text('Valor retornat'),
                    subtitle: Text(_resultat!, key: const Key('resultat')),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// PANTALLA 2: rep les dades pel constructor i retorna un codi amb pop.
class DetailScreen extends StatelessWidget {
  const DetailScreen({
    super.key,
    required this.nom,
    required this.correu,
    required this.ciutat,
  });

  // Dades rebudes de la pantalla 1 (pas de dades per constructor).
  final String nom;
  final String correu;
  final String ciutat;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Confirmació')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Nom: $nom', style: Theme.of(context).textTheme.titleMedium),
            Text('Correu: $correu'),
            Text('Ciutat: $ciutat'),
            const Spacer(),
            // Navigator.pop tanca la pantalla i retorna el valor a la 1.
            FilledButton(
              key: const Key('confirmar'),
              onPressed: () => Navigator.pop(context, 'CONFIRMAT: $nom'),
              child: const Text('Confirmar'),
            ),
            const SizedBox(height: 8),
            OutlinedButton(
              key: const Key('cancellar'),
              onPressed: () => Navigator.pop(context, 'CANCEL·LAT'),
              child: const Text('Cancel·lar'),
            ),
          ],
        ),
      ),
    );
  }
}
