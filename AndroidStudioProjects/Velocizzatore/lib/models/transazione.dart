class Transazione {
  final String id;
  final double importo;
  final String metodoPagamento;

  Transazione({
    required this.id,
    required this.importo,
    required this.metodoPagamento,
  });

  Map<String, dynamic> toJson() {
    return {
      'id_transazione': id,
      'importo': importo,
      'pagamento': metodoPagamento,
    };
  }

  factory Transazione.fromJson(Map<String, dynamic> json) {
    return Transazione(
      id: json['id_transazione'],
      importo: json['importo'],
      metodoPagamento: json['pagamento'],
    );
  }
}
