import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'screens/home_screen.dart';

void main() {
  runApp(const VelocizzatoreApp());
}

class VelocizzatoreApp extends StatefulWidget {
  const VelocizzatoreApp({super.key});

  @override
  State<VelocizzatoreApp> createState() => _VelocizzatoreAppState();
}

class _VelocizzatoreAppState extends State<VelocizzatoreApp> {
  String? partitaIva;
  String? nomeAzienda;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _caricaDati();
  }

  Future<void> _caricaDati() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      partitaIva = prefs.getString('partitaIva');
      nomeAzienda = prefs.getString('nomeAzienda');
      _loading = false;
    });
  }

  Future<void> _setDati(String piva, String nome) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('partitaIva', piva);
    await prefs.setString('nomeAzienda', nome);
    setState(() {
      partitaIva = piva;
      nomeAzienda = nome;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const MaterialApp(
        home: Scaffold(
          body: Center(child: CircularProgressIndicator()),
        ),
      );
    }

    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: HomeScreen(),
    );
  }
}


