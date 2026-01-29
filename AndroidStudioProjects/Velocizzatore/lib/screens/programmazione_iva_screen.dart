import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ProgrammazioneIvaScreen extends StatefulWidget {
  const ProgrammazioneIvaScreen({super.key});

  @override
  State<ProgrammazioneIvaScreen> createState() => _ProgrammazioneIvaScreenState();
}

class _ProgrammazioneIvaScreenState extends State<ProgrammazioneIvaScreen> {
  List<Map<String, dynamic>> _aliquote = [];

  @override
  void initState() {
    super.initState();
    _caricaAliquote();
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

  Future<void> _salvaAliquote() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('aliquote_iva', jsonEncode(_aliquote));
  }

  void _aggiungiAliquota() {
    int numeroAliquota = 1;
    String valore = '';
    String? natura;

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setStateDialog) {
            bool isZero = (double.tryParse(valore.replaceAll(',', '.')) ?? -1) == 0;

            return AlertDialog(
              title: const Text('Nuova Aliquota IVA'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  DropdownButton<int>(
                    value: numeroAliquota,
                    items: List.generate(
                      10,
                          (index) => DropdownMenuItem<int>(
                        value: index + 1,
                        child: Text('Aliquota ${index + 1}'),
                      ),
                    ),
                    onChanged: (val) {
                      setStateDialog(() {
                        numeroAliquota = val ?? 1;
                      });
                    },
                  ),
                  TextField(
                    decoration: const InputDecoration(labelText: 'Valore %'),
                    keyboardType: TextInputType.number,
                    onChanged: (val) {
                      setStateDialog(() {
                        valore = val;
                      });
                    },
                  ),
                  if (isZero) // Mostra campo Natura solo se aliquota = 0%
                    DropdownButton<String>(
                      value: natura,
                      hint: const Text('Seleziona Natura'),
                      items: ['N1', 'N2', 'N3', 'N4', 'N5', 'N6', 'VI']
                          .map((n) => DropdownMenuItem<String>(
                        value: n,
                        child: Text(n),
                      ))
                          .toList(),
                      onChanged: (val) {
                        setStateDialog(() {
                          natura = val;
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
                    if (valore.isEmpty) return;

                    double? perc = double.tryParse(valore.replaceAll(',', '.'));
                    if (perc == null) return;

                    // 🔹 Validazione: massimo 30%
                    if (perc > 30) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('⚠️ Percentuale troppo elevata')),
                      );
                      return;
                    }

                    // 🔹 Se è zero, deve avere natura
                    if (perc == 0 && (natura == null || natura!.isEmpty)) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('⚠️ Seleziona la Natura')),
                      );
                      return;
                    }

                    // Rimuove eventuale aliquota già esistente con lo stesso numero
                    _aliquote.removeWhere((a) => a['numero'] == numeroAliquota);

                    setState(() {
                      _aliquote.add({
                        'numero': numeroAliquota,
                        'valore': perc,
                        'natura': perc == 0 ? natura : null,
                      });
                    });
                    _salvaAliquote();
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

  void _eliminaAliquota(int numero) {
    setState(() {
      _aliquote.removeWhere((a) => a['numero'] == numero);
    });
    _salvaAliquote();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Aliquote IVA')),
      body: _aliquote.isEmpty
          ? const Center(child: Text('Nessuna aliquota impostata'))
          : ListView.builder(
        itemCount: _aliquote.length,
        itemBuilder: (context, index) {
          final a = _aliquote[index];
          return ListTile(
            title: Text('Aliquota ${a['numero']}'),
            subtitle: Text(
              '${a['valore'].toString().replaceAll(RegExp(r"\.0$"), "")}%'
                  '${a['natura'] != null ? " - Natura ${a['natura']}" : ""}',
            ),
            trailing: IconButton(
              icon: const Icon(Icons.delete),
              onPressed: () => _eliminaAliquota(a['numero']),
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _aggiungiAliquota,
        child: const Icon(Icons.add),
      ),
    );
  }
}
