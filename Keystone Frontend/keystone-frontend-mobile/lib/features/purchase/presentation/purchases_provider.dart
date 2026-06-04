
import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';

import '../../../core/config/app_config.dart';
import '../data/purchases_repository.dart';
import '../domain/purchase_models.dart';

final purchaseStartDateProvider = StateProvider<DateTime?>((ref) => null);
final purchaseEndDateProvider = StateProvider<DateTime?>((ref) => null);

final tempStartDateProvider = StateProvider<DateTime?>((ref) => null);
final tempEndDateProvider = StateProvider<DateTime?>((ref) => null);

final purchasesProvider = FutureProvider<List<PurchaseDetailResponse>>((ref) async {
  final repo = ref.watch(purchasesRepositoryProvider);

  final start = ref.watch(purchaseStartDateProvider);
  final end = ref.watch(purchaseEndDateProvider);

  return repo.getHistory(start: start, end: end);
});


final purchaseDetailsProvider = FutureProvider.family<PurchaseDetailResponse, int>((ref, id) async {
  final repo = ref.watch(purchasesRepositoryProvider);
  return await repo.getDetails(id);
});


class PurchaseActions {
  final PurchasesRepository _repo;
  final Ref _ref;

  PurchaseActions(this._repo, this._ref);

  /// 🗑️ Delete Purchase
  Future<String> deletePurchase(int id) async {
    final response = await _repo.deletePurchase(id);

    _ref.invalidate(purchasesProvider);

    return response;
  }

  /// 🗑️ Delete Item
  Future<String> deleteItem(int itemId, int purchaseId) async {
    final response = await _repo.deleteItem(itemId);

    _ref.invalidate(purchasesProvider);
    _ref.invalidate(purchaseDetailsProvider(purchaseId));

    return response;
  }

  /// 🚀 Create Purchase
  Future<void> createPurchase(List<PurchaseItemInput> items) async {
    final config = _ref.read(appConfigProvider).asData?.value;

    if (config == null) {
      throw Exception("بيانات الإعدادات غير محملة");
    }

    final mappedItems = items.map((item) {
      final productId = config.products
          .firstWhere((p) => p.name == item.nameController.text)
          .id;

      return PurchaseItemRequest(
        productId: productId,
        quantity: int.tryParse(item.qtyController.text) ?? 0,
      );
    }).toList();

    final request = PurchaseRequest(items: mappedItems);

    await _repo.createPurchase(request);

    _ref.invalidate(purchasesProvider);
    _ref.invalidate(purchaseItemsProvider);
  }

  /// 🧠 Apply Filter
  void applyDateFilter() {
    final start = _ref.read(tempStartDateProvider);
    final end = _ref.read(tempEndDateProvider);

    _ref.read(purchaseStartDateProvider.notifier).state = start;
    _ref.read(purchaseEndDateProvider.notifier).state = end;

    _ref.invalidate(purchasesProvider);
  }

  /// ♻️ Reset Filter
  void resetFilter() {
    _ref.read(purchaseStartDateProvider.notifier).state = null;
    _ref.read(purchaseEndDateProvider.notifier).state = null;
    _ref.read(tempStartDateProvider.notifier).state = null;
    _ref.read(tempEndDateProvider.notifier).state = null;

    _ref.invalidate(purchasesProvider);
  }
}

/// =============================
/// 4. ACTIONS PROVIDER
/// =============================

final purchaseActionsProvider = Provider<PurchaseActions>((ref) {
  final repo = ref.watch(purchasesRepositoryProvider);
  return PurchaseActions(repo, ref);
});


// Create Purchase
final purchaseItemsProvider = StateNotifierProvider<PurchaseItems, List<PurchaseItemInput>>((ref) {
  return PurchaseItems();
});

class PurchaseItems extends StateNotifier<List<PurchaseItemInput>>{

  PurchaseItems() : super([]){
    addItem();
  }

  PurchaseItemInput _createNewItem(){
    return PurchaseItemInput(
        productId: null,
        nameController: TextEditingController(),
        qtyController: TextEditingController()
    );
  }

  void addItem() {
    final newItem = _createNewItem();
    state = [...state, newItem];
  }

  void removeItem(PurchaseItemInput itemToRemove) {
    if (state.length > 1) {
      state = state.where((item) => item != itemToRemove).toList();
    }
  }
}