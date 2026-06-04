import 'package:flutter/material.dart';

// ─── Response Models ────────────────────────────────────────

class PurchaseDetailResponse {
  final int id;
  final DateTime date;
  final double totalCost;
  final List<ItemDetail> items;

  PurchaseDetailResponse({
    required this.id,
    required this.date,
    required this.totalCost,
    required this.items,
  });

  factory PurchaseDetailResponse.fromJson(Map<String, dynamic> json) {
    return PurchaseDetailResponse(
      id: json['purchaseId'],
      date: json['date'] != null
          ? DateTime.parse(json['date'])
          : DateTime.now(),
      totalCost: (json['totalCost'] as num? ?? 0).toDouble(),
      items: (json['items'] as List<dynamic>? ?? [])
          .map((e) => ItemDetail.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}

class ItemDetail {
  final int id;
  final String productName;
  final int quantity;
  final double cost;

  ItemDetail({
    required this.id,
    required this.productName,
    required this.quantity,
    required this.cost,
  });

  factory ItemDetail.fromJson(Map<String, dynamic> json) {
    return ItemDetail(
      id: json['itemId'],
      productName: json['productName'] ?? '',
      quantity: json['quantity'] ?? 0,
      cost: (json['cost'] as num? ?? 0).toDouble(),
    );
  }
}

// ─── Request Models ─────────────────────────────────────────

class PurchaseRequest {
  final List<PurchaseItemRequest> items;

  PurchaseRequest({
    required this.items,
  });

  Map<String, dynamic> toJson() => {
    'items': items.map((e) => e.toJson()).toList(),
  };
}

class PurchaseItemRequest {
  final int productId;
  final int quantity;

  PurchaseItemRequest({
    required this.productId,
    required this.quantity,
  });

  Map<String, dynamic> toJson() => {
    'productId': productId,
    'quantity': quantity,
  };
}

// ─── UI Input Model (for the create form) ───────────────────

class PurchaseItemInput {
  final int productId;
  final TextEditingController nameController;
  final TextEditingController qtyController;

  PurchaseItemInput({
    required this.productId,
    required this.nameController,
    required this.qtyController,
  });

  void dispose() {
    nameController.dispose();
    qtyController.dispose();
  }
}