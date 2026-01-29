import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/reparto.dart';

class ProgrammazioneRepartiScreen extends StatefulWidget {
  const ProgrammazioneRepartiScreen({super.key});

  @override
  State<ProgrammazioneRepartiScreen> createState() => _ProgrammazioneRepartiScreenState();
}

class _ProgrammazioneRepartiScreenState extends State<ProgrammazioneRepartiScreen> {
  List<Reparto> reparti = [];
  List<Map<String, dynamic>> _aliquote = [];

  @override
  void initState() {
    super.initState();
    _caricaReparti();
    _caricaAliquote();
  }

  Future<void> _caricaReparti() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonString = prefs.getString('reparti');
    if (jsonString != null) {
      final List list = jsonDecode(jsonString);
      setState(() {
        reparti = list.map((e) => Reparto.fromJson(e)).toList();
      });
    }
  }

  Future<void> _caricaAliquote() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonString = prefs.getString('aliquote_iva');
    if (jsonString != null) {
      setState(() {
        _aliquote = List<Map<String, dynamic>>.from(jsonDecode(jsonString));
      });
    }
  }

  Future<void> _salvaReparti() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonString = jsonEncode(reparti.map((e) => e.toJson()).toList());
    await prefs.setString('reparti', jsonString);
  }

  void _aggiungiReparto() {
    String nome = '';
    String prezzo = '';
    int? aliquotaSelezionata;

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setStateDialog) {
            return AlertDialog(
              title: const Text('Nuovo Reparto'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    decoration: const InputDecoration(labelText: 'Nome Reparto'),
                    onChanged: (val) => nome = val,
                  ),
                  TextField(
                    decoration: const InputDecoration(
                        labelText: 'Prezzo fisso (vuoto = variabile)'),
                    keyboardType: TextInputType.number,
                    onChanged: (val) => prezzo = val,
                  ),
                  DropdownButton<int>(
                    value: aliquotaSelezionata,
                    hint: const Text('Seleziona aliquota IVA'),
                    items: _aliquote.map<DropdownMenuItem<int>>((a) {
                      return DropdownMenuItem<int>(
                        value: a['numero'] as int,
                        child: Text(
                          'Aliquota ${a['numero']} (${a['valore'].toString().replaceAll(RegExp(r"\.0$"), "")}%)',
                        ),
                      );
                    }).toList(),
                    onChanged: (val) {
                      setStateDialog(() {
                        aliquotaSelezionata = val;
                      });
                    },
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Annulla'),
                ),
                TextButton(
                  onPressed: () {
                    if (nome.isEmpty || aliquotaSelezionata == null) return;
                    setState(() {
                      reparti.add(
                        Reparto(
                          nome: nome,
                          prezzoFisso: prezzo.isEmpty
                              ? null
                              : double.tryParse(prezzo.replaceAll(',', '.')),
                          aliquotaIVA: aliquotaSelezionata!.toDouble(),
                        ),
                      );
                    });
                    _salvaReparti();
                    Navigator.pop(context);
                  },
                  child: const Text('Salva'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _modificaReparto(int index) {
    final nomeController = TextEditingController(text: reparti[index].nome);
    final prezzoController = TextEditingController(
        text: reparti[index].prezzoFisso?.toString() ?? '');
    int? aliquotaSelezionata = reparti[index].aliquotaIVA.toInt();

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setStateDialog) {
            return AlertDialog(
              title: const Text('Modifica Reparto'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    decoration: const InputDecoration(labelText: 'Nome Reparto'),
                    controller: nomeController,
                  ),
                  TextField(
                    decoration: const InputDecoration(
                        labelText: 'Prezzo fisso (vuoto = variabile)'),
                    keyboardType: TextInputType.number,
                    controller: prezzoController,
                  ),
                  DropdownButton<int>(
                    value: aliquotaSelezionata,
                    hint: const Text('Seleziona aliquota IVA'),
                    items: _aliquote.map<DropdownMenuItem<int>>((a) {
                      return DropdownMenuItem<int>(
                        value: a['numero'] as int,
                        child: Text(
                          'Aliquota ${a['numero']} (${a['valore'].toString().replaceAll(RegExp(r"\.0$"), "")}%)',
                        ),
                      );
                    }).toList(),
                    onChanged: (val) {
                      setStateDialog(() {
                        aliquotaSelezionata = val;
                      });
                    },
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Annulla'),
                ),
                TextButton(
                  onPressed: () {
                    if (nomeController.text.isEmpty ||
                        aliquotaSelezionata == null) {
                      return;
                    }
                    setState(() {
                      reparti[index] = Reparto(
                        nome: nomeController.text,
                        prezzoFisso: prezzoController.text.isEmpty
                            ? null
                            : double.tryParse(
                            prezzoController.text.replaceAll(',', '.')),
                        aliquotaIVA: aliquotaSelezionata!.toDouble(),
                      );
                    });
                    _salvaReparti();
                    Navigator.pop(context);
                  },
                  child: const Text('Salva'),
                ),
              ],
            );
          },
        );
      },
    );
  }


  void _eliminaReparto(int index) {
    setState(() {
      reparti.removeAt(index);
    });
    _salvaReparti();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Programmazione Reparti')),
      body: ListView.builder(
        itemCount: reparti.length,
        itemBuilder: (context, index) {
          final r = reparti[index];
          return ListTile(
            title: Text(r.nome),
            subtitle: Text(
              r.prezzoFisso != null
                  ? 'Prezzo fisso: ${r.prezzoFisso!.toStringAsFixed(2)} € - Aliquota ${r.aliquotaIVA.toInt()}'
                  : 'Prezzo variabile - Aliquota ${r.aliquotaIVA.toInt()}',
            ),
            trailing: IconButton(
              icon: const Icon(Icons.delete),
              onPressed: () => _eliminaReparto(index),
            ),
            onLongPress: () => _modificaReparto(index), // 👈 Modifica su pressione prolungata
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _aggiungiReparto,
        child: const Icon(Icons.add),
      ),
    );
  }
}

