class Reparto {
  String nome;
  double? prezzoFisso; // null = prezzo variabile
  double aliquotaIVA;

  Reparto({
    required this.nome,
    this.prezzoFisso,
    required this.aliquotaIVA,
  });

  Map<String, dynamic> toJson() => {
    'nome': nome,
    'prezzoFisso': prezzoFisso,
    'aliquotaIVA': aliquotaIVA,
  };

  static Reparto fromJson(Map<String, dynamic> json) {
    return Reparto(
      nome: json['nome'],
      prezzoFisso: json['prezzoFisso'] != null
          ? (json['prezzoFisso'] as num).toDouble()
          : null,
      aliquotaIVA: (json['aliquotaIVA'] as num).toDouble(),
    );
  }
}

