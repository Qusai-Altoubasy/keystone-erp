class Customer {
  final int id;
  final String name;
  final String phoneNumber;
  final String address;
  final double currentBalance;

  Customer({
    required this.id,
    required this.name,
    required this.phoneNumber,
    required this.address,
    required this.currentBalance,
  });

  factory Customer.fromJson(Map<String, dynamic> json) {
    return Customer(
      id: json['id'],
      name: json['name'],
      phoneNumber: json['phoneNumber'],
      address: json['address'],
      currentBalance: (json['currentBalance'] as num?)?.toDouble() ?? 0.0,
    );
  }

  Map<String, dynamic> toJson() => {
    'name': name,
    'phoneNumber': phoneNumber,
    'address': address,
    'currentBalance': currentBalance,
  };
}

class CustomerStatementDTO{
  final String customerName;
  final double currentBalance;
  final List<TransactionDTO> transactions;

  CustomerStatementDTO(this.customerName, this.currentBalance,
      this.transactions);

  factory CustomerStatementDTO.fromJson(Map<String, dynamic> json) {
    return CustomerStatementDTO(
      json['customerName'] ?? '',
      (json['currentBalance'] as num? ?? 0).toDouble(),
      (json['transactions'] as List<dynamic>?)
          ?.map((transaction) => TransactionDTO.fromJson(transaction as Map<String, dynamic>))
          .toList() ??
          [],
    );
  }
}

class TransactionDTO{
  final DateTime dateTime;
  final String type;
  final double amount;
  final int referenceId;
  final String status;
  final List<String> items;

  TransactionDTO(this.dateTime, this.type, this.amount, this.referenceId,
      this.status, this.items);

  factory TransactionDTO.fromJson(Map<String, dynamic> json) {
    return TransactionDTO(
      json['date'] != null
          ? DateTime.parse(json['date'])
          : DateTime.now(),
      json['type'] ?? '',
      (json['amount'] as num? ?? 0).toDouble(),
      json['referenceId'] ?? 0,
      json['status'] ?? '',
      List<String>.from(json['items'] ?? []),
    );
  }


}