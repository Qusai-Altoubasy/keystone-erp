import 'package:keystone_frontend/features/product/data/product_repository.dart';
import 'package:keystone_frontend/features/product/domain/product_model.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';

final searchProvider = StateProvider<String>((ref) => '');

final debouncedSearchProvider = StreamProvider<String>((ref) async* {
  final query = ref.watch(searchProvider);
  await Future.delayed(const Duration(milliseconds: 400));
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

final salesItemProvider = FutureProvider.family<List<SaleItemSummaryDTO>, int>((ref, productId) async {
  final repo = ref.watch(productRepositoryProvider);
  return await repo.getSalesItem(productId);
});

class ProductActions {
  final ProductRepository _repo;
  final Ref _ref;

  ProductActions(this._repo, this._ref);

  /// ➕ Add Product
  Future<Product> addProduct(String name, String qty, String price, String purchasePrice) async {
    final newProduct = Product(
      0,
      name,
      double.tryParse(price) ?? 0,
      double.tryParse(purchasePrice) ?? 0,
      int.tryParse(qty) ?? 0,
    );

    final created = await _repo.addNewProduct(newProduct);

    _ref.invalidate(productsListProvider);

    return created;
  }

  /// ✏️ Update Product
  Future<Product> updateProduct(Product product) async {
    final updated = await _repo.updateProduct(product);

    _ref.invalidate(productsListProvider);

    return updated;
  }
}


/// =============================
/// 6. ACTIONS PROVIDER
/// =============================

final productActionsProvider = Provider<ProductActions>((ref) {
  final repo = ref.watch(productRepositoryProvider);
  return ProductActions(repo, ref);
});