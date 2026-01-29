import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/transazione.dart';

class ApiService {
  static const String baseUrl = 'https://webhook.site/4ef28c28-19dd-4d78-a45c-c07471f2f78e'; // <-- Cambialo poi!

  Future<bool> inviaTransazione(Transazione t) async {
    final response = await http.post(
      Uri.parse('$baseUrl/invia-corrispettivo'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(t.toJson()),
    );
    return response.statusCode == 200;
  }

  Future<bool> annullaTransazione(String idTransazione) async {
    final response = await http.post(
      Uri.parse('$baseUrl/annulla-corrispettivo'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'id_transazione': idTransazione}),
    );
    return response.statusCode == 200;
  }
}
