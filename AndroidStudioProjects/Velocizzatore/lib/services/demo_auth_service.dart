class DemoAuthService {
  String? accessToken;

  Future<String?> loginSpidDemo() async {
    // Simulazione login SPID
    await Future.delayed(const Duration(seconds: 1));
    accessToken = 'token_demo_finto_12345';
    print('🧪 loginSpidDemo() eseguito');
    return accessToken;
  }

  Future<bool> inviaTransazione({
    required double importo,
    required String pagamento,
    required String cfCliente,
  }) async {
    // Simulazione invio
    if (accessToken == null) return false;

    await Future.delayed(const Duration(seconds: 1));
    print('✅ Transazione inviata: $importo € - $pagamento - CF: $cfCliente');
    return true;
  }
}

