import 'package:flutter/cupertino.dart';

enum SaleStatus {
  DESIGN,
  WAITING_APPROVAL,
  PRINTING,
  READY,
  ON_ITS_WAY,
  DELIVERED,
  VERIFIED
}

class SaleSummary {
  final int id;
  final DateTime date;
  final String customerName;
  final double totalAmount;
  final bool isGomla;
  final bool facebook;

  SaleSummary({
    required this.id,
    required this.date,
    required this.customerName,
    required this.totalAmount,
    required this.isGomla,
    required this.facebook
  });

  factory SaleSummary.fromJson(Map<String, dynamic> json) {
    return SaleSummary(
      id: json['id'],
      date: DateTime.parse(json['date']),
      customerName: json['customerName'] ?? 'زبون',
      totalAmount: (json['totalAmount'] as num).toDouble(),
      isGomla: json['gomla'] ?? false,
      facebook: json['facebook'] ?? false
    );
  }
}

class SaleItemStatus {
  final int saleId;
  final int saleItemId;
  final DateTime date;
  final String customerName;
  final String? groomName;
  final String? customerPhone;
  final String? deliveryTarget;
  final String productName;
  final String status;
  final int qty;
  final double price;

  SaleItemStatus({
    required this.saleId,
    required this.saleItemId,
    required this.date,
    required this.customerName,
    this.groomName,
    required this.productName,
    required this.status,
    required this.qty,
    required this.price,
    this.customerPhone,
    this.deliveryTarget,
  });

  factory SaleItemStatus.fromJson(Map<String, dynamic> json) {
    return SaleItemStatus(
      saleId: json['saleId'],
      saleItemId: json['saleItemId'],
      date: DateTime.parse(json['date']),
      customerName: json['customerName'] ?? '',
      groomName: json['groomName'],
      productName: json['productName'],
      status: json['status'],
      qty: json['qty'],
      price: (json['price'] as num).toDouble(),
      customerPhone: (json["customerPhone"]),
      deliveryTarget: json["deliveryTarget"]
    );
  }
}

enum SalesTableType { summary, items }

class SaleResponse {
  final int id;
  final DateTime date;
  final String? customerName;
  final String? customerPhone;
  final String? deliveryTarget;
  final bool gomla;
  final bool facebook;
  final double totalAmount;
  final double remainingAmount;
  final double deposit;
  final double discount;
  final double deliveryFee;
  final double designFee;
  final List<SaleItemResponse> items;

  SaleResponse({
    required this.id, required this.date, this.customerName,
    this.customerPhone, this.deliveryTarget, required this.gomla,
    required this.facebook, required this.totalAmount,
    required this.remainingAmount,
    required this.deposit, required this.discount,
    required this.deliveryFee, required this.designFee,
    required this.items,
  });

  factory SaleResponse.fromJson(Map<String, dynamic> json) {
    return SaleResponse(
      id: json['id'],
      date: DateTime.parse(json['date']),
      customerName: json['customerName'],
      customerPhone: json['customerPhone'],
      deliveryTarget: json['deliveryTarget'] ?? "",
      gomla: json['gomla'] ?? false,
      facebook: json['facebook'] ?? false,
      totalAmount: (json['totalAmount'] as num).toDouble(),
      remainingAmount: (json['remainingAmount'] as num).toDouble(),
      deposit: (json['deposit'] as num).toDouble(),
      discount: (json['discount'] as num).toDouble(),
      deliveryFee: (json['deliveryFee'] as num).toDouble(),
      designFee: (json['designFee'] as num).toDouble(),
      items: (json['items'] as List).map((i) => SaleItemResponse.fromJson(i)).toList(),
    );
  }
}

class SaleItemResponse {
  final int id;
  final String productName;
  final String? groomName;
  final int quantity;
  final double price;
  final String status;

  SaleItemResponse({
    required this.id,
    required this.productName,
    this.groomName,
    required this.quantity,
    required this.price,
    required this.status,
  });

  factory SaleItemResponse.fromJson(Map<String, dynamic> json) {
    return SaleItemResponse(
      id: json['id'],
      productName: json['productName'],
      groomName: json['groomName'],
      quantity: json['quantity'],
      price: (json['price'] as num).toDouble(),
      status: json['status'],
    );
  }
}

class SaleItemInput {

  int? productId;
  final TextEditingController nameController;
  final TextEditingController qtyController;
  final TextEditingController groomNameController;
  final TextEditingController manualPriceController;
  final bool designReady;

  SaleItemInput({
    required this.nameController,
    required this.qtyController,
    required this.groomNameController,
    required this.manualPriceController,
    this.productId,
    required this.designReady,
  });
}

class SaleRequest{
   List<ItemRequest> items;
   double discount;
   String customerPhone;
   String deliveryTarget;
   int ?customerId;
   bool gomla;
   bool facebook;
   bool delivery;
   double deposit;

   SaleRequest(this.items, this.discount, this.customerPhone,
       this.deliveryTarget, this.customerId, this.gomla, this.facebook, this.delivery,
       this.deposit);

   Map<String, dynamic> toJson() {
     return {
       'items': items.map((item) => item.toJson()).toList(),
       'discount': discount,
       'customerPhone': customerPhone,
       'deliveryTarget': deliveryTarget,
       'customerId': customerId,
       'Gomla': gomla,
       'facebook' : facebook,
       'delivery': delivery,
       'deposit': deposit,
     };
   }
}

class ItemRequest {
   int productId;
   String ?groomName;
   bool designReady;
   int quantity;
   double manualPrice;

   ItemRequest(this.productId, this.groomName, this.designReady, this.quantity,
       this.manualPrice);

   Map<String, dynamic> toJson() {
     return {
       'productId': productId,
       'groomName': groomName,
       'designReady': designReady,
       'quantity': quantity,
       'manualPrice': manualPrice,
     };
   }

}