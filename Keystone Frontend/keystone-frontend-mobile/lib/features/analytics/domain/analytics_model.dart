class MainAnalyticsResponse {
  final double totalSalesAmount;
  final double totalSalesProfit;
  final int salesCount;

  final List<ProductsRiskDTO> products;

  final List<double> last30DaysSales;

  MainAnalyticsResponse(
      this.totalSalesAmount,
      this.totalSalesProfit,
      this.salesCount,
      this.products,
      this.last30DaysSales,
      );

  factory MainAnalyticsResponse.fromJson(Map<String, dynamic> json) {
    return MainAnalyticsResponse(
      (json['totalSalesAmount'] as num).toDouble(),
      (json['totalSalesProfit'] as num).toDouble(),
      json['salesCount'] as int,
      (json['products'] as List<dynamic>)
          .map((e) => ProductsRiskDTO.fromJson(e as Map<String, dynamic>))
          .toList(),
      (json['last30DaysSales'] as List<dynamic>)
          .map((e) => (e as num).toDouble())
          .toList(),
    );
  }
}

class ProductsRiskDTO {
  final int id;
  final String name;
  final int currentQuantity;
  final double avgDailySold;
  final double daysOfStockLeft;
  final String riskLevel;
  final double totalSold1m;
  final int totalDays;

  ProductsRiskDTO(
      this.id,
      this.name,
      this.currentQuantity,
      this.avgDailySold,
      this.daysOfStockLeft,
      this.riskLevel,
      this.totalSold1m,
      this.totalDays,
      );

  factory ProductsRiskDTO.fromJson(Map<String, dynamic> json) {
    return ProductsRiskDTO(
      json['id'] as int,
      json['name'] as String,
      json['currentQuantity'] as int,
      (json['avgDailySold'] as num).toDouble(),
      (json['daysOfStockLeft'] as num).toDouble(),
      json['riskLevel'] as String,
      (json['totalSold1m'] as num? ?? 0).toDouble(),
      json['totalDays'] as int,
    );
  }
}