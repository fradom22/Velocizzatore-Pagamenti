import 'dart:convert';
import 'dart:io' show Platform;
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

// Pacchetto per la stampa Sunmi


import '../models/reparto.dart';
import '../services/demo_auth_service.dart';
import 'configurazione_screen.dart';
import 'transazioni_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {

  Future<void> _stampaConSunmi({
    required String nomeAzienda,
    required String metodoPagamento,
    required List<Map<String, dynamic>> items,
    required double totale,
  }) async {
    // Stampa disabilitata
    return;
  }

  String _amountText = "";
  final _uuid = const Uuid();
  final DemoAuthService authService = DemoAuthService();

  String? _accessToken;
  String? _nomeAzienda;

  List<Reparto> _reparti = [];
  List<Map<String, dynamic>> _aliquote = [];
  List<String> _metodiPagamento = ["Contanti", "Bancomat"];

  final List<Map<String, dynamic>> _carrello = [];
  final List<Map<String, dynamic>> _transazioni = [];

  final ScrollController _carrelloScrollController = ScrollController();
  bool _mostraOmbraCarrello = false;

  @override
  void initState() {
    super.initState();
    _caricaReparti();
    _caricaAliquote();
    _caricaMetodiPagamento();
    _carrelloScrollController.addListener(_verificaScroll);
  }

  @override
  void dispose() {
    _carrelloScrollController.dispose();
    super.dispose();
  }

  Future<void> _caricaReparti() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonString = prefs.getString('reparti');
    if (jsonString != null) {
      setState(() {
        _reparti = (jsonDecode(jsonString) as List)
            .map((e) => Reparto.fromJson(e))
            .toList();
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

  Future<void> _caricaMetodiPagamento() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonString = prefs.getString('metodi_pagamento');
    if (jsonString != null) {
      final extra = List<String>.from(jsonDecode(jsonString));
      setState(() {
        _metodiPagamento = ["Contanti", "Bancomat", ...extra];
      });
    }
  }

  void _verificaScroll() {
    if (!_carrelloScrollController.hasClients) return;
    final maxScroll = _carrelloScrollController.position.maxScrollExtent;
    final offset = _carrelloScrollController.offset;
    setState(() {
      _mostraOmbraCarrello = maxScroll > 0 && offset < maxScroll;
    });
  }

  double _getValoreIvaDaNumero(int numeroAliquota) {
    final match = _aliquote.firstWhere(
          (a) => a['numero'] == numeroAliquota,
      orElse: () => {'valore': 0.0},
    );
    return (match['valore'] as num).toDouble();
  }

  void _mostraMessaggio(String testo, {Color coloreSfondo = Colors.green}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).clearMaterialBanners();
    ScaffoldMessenger.of(context).showMaterialBanner(
      MaterialBanner(
        backgroundColor: coloreSfondo,
        content: Text(
          testo,
          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        actions: [
          TextButton(
            onPressed: () => ScaffoldMessenger.of(context).clearMaterialBanners(),
            child: const Text('OK', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) {
        ScaffoldMessenger.of(context).clearMaterialBanners();
      }
    });
  }

  void _loginDemoSpid() async {
    final token = await authService.loginSpidDemo();
    if (token != null) {
      setState(() {
        _accessToken = token;
        _nomeAzienda = "Demo Srl";
      });
      _mostraMessaggio('✅ Login SPID demo riuscito');
    }
  }

  void _aggiungiNumero(String numero) {
    setState(() {
      if (numero == "," && _amountText.contains(",")) return;
      _amountText += numero;
    });
  }

  void _cancellaUltimo() {
    setState(() {
      if (_amountText.isNotEmpty) {
        _amountText = _amountText.substring(0, _amountText.length - 1);
      }
    });
  }

  void _aggiungiProdottoDaReparto(Reparto reparto) {
    final double? importo =
        reparto.prezzoFisso ?? double.tryParse(_amountText.replaceAll(",", "."));
    if (importo == null) {
      _mostraMessaggio('⚠️ Inserisci un importo valido', coloreSfondo: Colors.red);
      return;
    }
    final valoreIva = _getValoreIvaDaNumero(reparto.aliquotaIVA.toInt());
    setState(() {
      _carrello.add({
        'reparto': reparto.nome,
        'iva': valoreIva,
        'importo': importo,
      });
      _amountText = "";
    });
  }

  double _totaleCarrello() {
    return _carrello.fold(0.0, (sum, item) => sum + (item['importo'] as double));
  }






  void _inviaCarrello(String metodoPagamento) async {
    if (_carrello.isEmpty) {
      _mostraMessaggio('⚠️ Il carrello è vuoto', coloreSfondo: Colors.red);
      return;
    }
  }

  Widget _buildKey(String label) {
    return Expanded(
      child: InkWell(
        onTap: () => _aggiungiNumero(label),
        child: Container(
          height: 80,
          alignment: Alignment.center,
          child: Text(label, style: const TextStyle(fontSize: 28)),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_accessToken == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Velocizzatore Fiscale')),
        body: Center(
          child: ElevatedButton(
            onPressed: _loginDemoSpid,
            child: const Text('Accedi con SPID'),
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(_nomeAzienda ?? "Azienda"),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const ConfigurazioneScreen()),
              ).then((_) {
                _caricaReparti();
                _caricaAliquote();
                _caricaMetodiPagamento();
              });
            },
          ),
          IconButton(
            icon: const Icon(Icons.autorenew),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => TransazioniScreen(
                    transazioni: _transazioni,
                    onAnnulla: (id) {
                      setState(() {
                        _transazioni.removeWhere((t) => t['id'] == id);
                      });
                      _mostraMessaggio('❌ Transazione annullata', coloreSfondo: Colors.orange);
                    },
                  ),
                ),
              );
            },
          )
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Text(
              _amountText.isEmpty
                  ? "0,00"
                  : double.tryParse(_amountText.replaceAll(",", "."))
                  ?.toStringAsFixed(2)
                  .replaceAll(".", ",") ??
                  _amountText,
              style: const TextStyle(fontSize: 40, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            Row(children: [_buildKey("1"), _buildKey("2"), _buildKey("3")]),
            Row(children: [_buildKey("4"), _buildKey("5"), _buildKey("6")]),
            Row(children: [_buildKey("7"), _buildKey("8"), _buildKey("9")]),
            Row(children: [
              _buildKey(","),
              _buildKey("0"),
              Expanded(
                child: InkWell(
                  onTap: _cancellaUltimo,
                  child: Container(
                    height: 80,
                    alignment: Alignment.center,
                    child: const Icon(Icons.backspace_outlined),
                  ),
                ),
              ),
            ]),
            const SizedBox(height: 8),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: _reparti.map((r) {
                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: ChoiceChip(
                      label: Text(r.nome),
                      selected: false,
                      onSelected: (_) => _aggiungiProdottoDaReparto(r),
                    ),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: Stack(
                children: [
                  ListView.builder(
                    controller: _carrelloScrollController,
                    itemCount: _carrello.length,
                    itemBuilder: (context, index) {
                      final p = _carrello[index];
                      return ListTile(
                        title: Text(
                          '${p['reparto']} - ${p['importo'].toStringAsFixed(2).replaceAll('.', ',')} €',
                        ),
                        subtitle: Text(
                          'IVA: ${p['iva'].toString().replaceAll(RegExp(r"\.0$"), "")}%',
                        ),
                        trailing: IconButton(
                          icon: const Icon(Icons.delete),
                          onPressed: () {
                            setState(() {
                              _carrello.removeAt(index);
                            });
                            _mostraMessaggio('🗑️ Prodotto rimosso',
                                coloreSfondo: Colors.orange);
                          },
                        ),
                      );
                    },
                  ),
                  if (_mostraOmbraCarrello)
                    Positioned(
                      bottom: 0,
                      left: 0,
                      right: 0,
                      height: 20,
                      child: IgnorePointer(
                        child: Container(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                Colors.transparent,
                                Colors.black.withOpacity(0.1),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: _metodiPagamento.take(3).map((metodo) {
                return Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        minimumSize: const Size(double.infinity, 50),
                        textStyle: const TextStyle(
                            fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                      onPressed: () => _inviaCarrello(metodo),
                      child: Text(metodo),
                    ),
                  ),
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }
}