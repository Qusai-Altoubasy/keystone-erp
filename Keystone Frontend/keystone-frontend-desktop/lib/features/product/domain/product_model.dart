class Product {
  final int id;
  final String name;
  final double price;
  final double purchasePrice;
  final int quantity;

  Product(this.id, this.name, this.price, this.purchasePrice, this.quantity);

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      json['id'] ?? 0,
      json['name'] ?? '',
      (json['price'] as num? ?? 0.0).toDouble(),
      (json['purchasePrice'] as num? ?? 0.0).toDouble(),
      json['quantity'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'price': price,
      'purchasePrice': purchasePrice,
      'quantity': quantity,
    };
  }
}

class SaleItemSummaryDTO{
  final DateTime date;
  final String name;
  final int quantity;

  SaleItemSummaryDTO(this.date, this.name, this.quantity);

  factory SaleItemSummaryDTO.fromJson(Map<String, dynamic> json){
    return SaleItemSummaryDTO(
        json['date'] != null
            ? DateTime.parse(json['date'])
            : DateTime.now(),
        json["productName"] ?? "",
        json["qty"] ?? 0
    );
  }
}