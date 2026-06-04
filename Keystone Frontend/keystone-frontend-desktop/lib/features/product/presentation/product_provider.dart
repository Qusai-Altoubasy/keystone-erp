import 'package:keystone_frontend/features/product/data/product_repository.dart';
import 'package:keystone_frontend/features/product/domain/product_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';

final searchProvider = StateProvider<String>((ref) => '');

final debouncedSearchProvider = StreamProvider<String>((ref) async* {
  final query = ref.watch(searchProvider);
  await Future.delayed(const Duration(milliseconds: 500));
  yield query;
});

final productsListProvider = FutureProvider<List<Product>>((ref) async {
  final repo = ref.watch(productRepositoryProvider);
  return repo.getAllProducts();
});

final filteredProductsProvider = Provider<AsyncValue<List<Product>>>((ref) {
  final productsAsync = ref.watch(productsListProvider);
  final searchAsync = ref.watch(debouncedSearchProvider);

  return productsAsync.whenData((dataList){
    final query = (searchAsync.asData?.value ?? '').toLowerCase();

    return dataList.where((element){
      return element.name.toLowerCase().contains(query);
    }).toList();

  });
});

Future<Product> patchProduct(WidgetRef ref, Product product) async {
  final repo = ref.read(productRepositoryProvider);
  final newProduct = await repo.updateProduct(product);
  ref.invalidate(productsListProvider);
  return newProduct;
}

final salesItemProvider = FutureProvider.family<List<SaleItemSummaryDTO>, int>((ref, productId) async {
  final repo = ref.watch(productRepositoryProvider);
  return await repo.getSalesItem(productId);
});

Future<Product> addProduct(WidgetRef ref, TextEditingController name, TextEditingController qty, TextEditingController price, TextEditingController purchasePrice) async {
  final repo = ref.watch(productRepositoryProvider);
  Product newProduct = Product(0, name.text, double.tryParse(price.text) ?? 0, double.tryParse(purchasePrice.text) ?? 0, int.tryParse(qty.text) ?? 0);
  newProduct = await repo.addNewProduct(newProduct);
  ref.invalidate(productsListProvider);
  return newProduct;
}