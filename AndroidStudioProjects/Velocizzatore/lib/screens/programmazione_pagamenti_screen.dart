import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ProgrammazionePagamentiScreen extends StatefulWidget {
  const ProgrammazionePagamentiScreen({super.key});

  @override
  State<ProgrammazionePagamentiScreen> createState() => _ProgrammazionePagamentiScreenState();
}

class _ProgrammazionePagamentiScreenState extends State<ProgrammazionePagamentiScreen> {
  List<String> _metodi = [];

  @override
  void initState() {
    super.initState();
    _caricaMetodi();
  }

  Future<void> _caricaMetodi() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonString = prefs.getString('metodi_pagamento');
    List<String> extra = [];
    if (jsonString != null) {
      extra = List<String>.from(jsonDecode(jsonString));
    }

    // Includo sempre i due predefiniti
    setState(() {
      _metodi = ["Contanti", "Bancomat", ...extra];
    });
  }

  Future<void> _salvaMetodi() async {
    final prefs = await SharedPreferences.getInstance();

    // Salvo senza i due predefiniti
    final personalizzati = _metodi.where((m) => m != "Contanti" && m != "Bancomat").toList();
    await prefs.setString('metodi_pagamento', jsonEncode(personalizzati));
  }

  void _aggiungiMetodo() {
    String nome = '';
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Nuovo Metodo di Pagamento'),
        content: TextField(
          decoration: const InputDecoration(labelText: 'Nome metodo'),
          onChanged: (val) => nome = val,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Annulla'),
          ),
          TextButton(
            onPressed: () {
              if (nome.isEmpty) return;
              setState(() {
                _metodi.add(nome);
              });
              _salvaMetodi();
              Navigator.pop(context);
            },
            child: const Text('Salva'),
          ),
        ],
      ),
    );
  }

  void _eliminaMetodo(int index) {
    setState(() {
      _metodi.removeAt(index);
    });
    _salvaMetodi();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Metodi di Pagamento')),
      body: _metodi.isEmpty
          ? const Center(child: Text('Nessun metodo aggiunto'))
          : ListView.builder(
        itemCount: _metodi.length,
        itemBuilder: (context, index) {
          final metodo = _metodi[index];
          return ListTile(
            title: Text(metodo),
            trailing: IconButton(
              icon: const Icon(Icons.delete),
              onPressed: () => _eliminaMetodo(index),
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _aggiungiMetodo,
        child: const Icon(Icons.add),
      ),
    );
  }
}
