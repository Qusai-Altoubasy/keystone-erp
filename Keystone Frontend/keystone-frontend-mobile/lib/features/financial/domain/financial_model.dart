class FinancialResponseDTO{
  final double currentBalance;
  final List<FinancialRecordsDTO> recordsList;

  FinancialResponseDTO(this.currentBalance, this.recordsList);

  factory FinancialResponseDTO.fromJson(Map<String, dynamic> json) {
    return FinancialResponseDTO(
      (json['currentBalance'] as num? ?? 0.0).toDouble(),

      json['recordsList'] != []
          ? (json['recordsList'] as List)
          .map((item) => FinancialRecordsDTO.fromJson(item))
          .toList()
          : [],
    );
  }
}

class FinancialRecordsDTO{
  final int id;
  final String description;
  final double amount;
  final DateTime date;

  FinancialRecordsDTO(this.id, this.description, this.amount, this.date);

  factory FinancialRecordsDTO.fromJson(Map<String, dynamic> json){
    return FinancialRecordsDTO(
        json["id"] ?? 0,
        json["description"] ?? "",
        json["amount"],
        json['date'] != null
          ? DateTime.parse(json['date'])
          : DateTime.now(),
    );
  }
}