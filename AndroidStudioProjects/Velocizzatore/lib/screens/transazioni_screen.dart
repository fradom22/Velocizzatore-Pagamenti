import 'package:flutter/material.dart';

class TransazioniScreen extends StatefulWidget {
  final List<Map<String, dynamic>> transazioni;
  final Function(String) onAnnulla;

  const TransazioniScreen({
    super.key,
    required this.transazioni,
    required this.onAnnulla,
  });

  @override
  State<TransazioniScreen> createState() => _TransazioniScreenState();
}

class _TransazioniScreenState extends State<TransazioniScreen> {
  late List<Map<String, dynamic>> _listaTransazioni;

  @override
  void initState() {
    super.initState();
    _listaTransazioni = List.from(widget.transazioni); // Copia per modifica locale
  }

  void _annullaTransazione(String id) {
    setState(() {
      _listaTransazioni.removeWhere((t) => t['id'] == id);
    });
    widget.onAnnulla(id); // Comunica alla Home per rimuoverla anche lì
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Transazioni Recenti")),
      body: _listaTransazioni.isEmpty
          ? const Center(child: Text("Nessuna transazione"))
          : ListView.builder(
        itemCount: _listaTransazioni.length,
        itemBuilder: (context, index) {
          final t = _listaTransazioni[index];
          return ListTile(
            title: Text(
              "Totale: ${t['totale'].toStringAsFixed(2).replaceAll('.', ',')} €",
            ),
            subtitle: Text("Pagamento: ${t['pagamento']}"),
            trailing: IconButton(
              icon: const Icon(Icons.cancel, color: Colors.red),
              onPressed: () {
                // Conferma annullamento
                showDialog(
                  context: context,
                  builder: (context) => AlertDialog(
                    title: const Text("Conferma annullamento"),
                    content: const Text("Vuoi annullare questa transazione?"),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(context),
                        child: const Text("Annulla"),
                      ),
                      TextButton(
                        onPressed: () {
                          Navigator.pop(context); // Chiude dialog
                          _annullaTransazione(t['id']);
                        },
                        child: const Text("Conferma"),
                      ),
                    ],
                  ),
                );
              },
            ),
            onTap: () {
              // Dettagli transazione
              showDialog(
                context: context,
                builder: (context) => AlertDialog(
                  title: const Text("Dettagli Transazione"),
                  content: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      ...t['prodotti'].map<Widget>((p) {
                        return ListTile(
                          dense: true,
                          title: Text("${p['reparto']}"),
                          subtitle: Text(
                            "Prezzo: ${p['importo'].toStringAsFixed(2).replaceAll('.', ',')} € - IVA ${p['iva']}%",
                          ),
                        );
                      }).toList(),
                      const Divider(),
                      Text(
                        "Totale: ${t['totale'].toStringAsFixed(2).replaceAll('.', ',')} €",
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text("Chiudi"),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}

