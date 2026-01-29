import 'package:flutter/material.dart';

class AccessScreen extends StatefulWidget {
  final Function(String, String) onAccessComplete;
  // Ora passiamo anche il nome azienda

  const AccessScreen({super.key, required this.onAccessComplete});

  @override
  State<AccessScreen> createState() => _AccessScreenState();
}

class _AccessScreenState extends State<AccessScreen> {
  final _pivaController = TextEditingController();
  final _nomeAziendaController = TextEditingController();

  void _prosegui() {
    final piva = _pivaController.text.trim();
    final nome = _nomeAziendaController.text.trim();

    if (piva.isEmpty || nome.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Inserisci Partita IVA e Nome Azienda')),
      );
      return;
    }

    widget.onAccessComplete(piva, nome);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Accesso Azienda')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: _pivaController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Partita IVA'),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _nomeAziendaController,
              decoration: const InputDecoration(labelText: 'Nome Azienda'),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _prosegui,
              child: const Text('Entra nell’app'),
            ),
          ],
        ),
      ),
    );
  }
}

