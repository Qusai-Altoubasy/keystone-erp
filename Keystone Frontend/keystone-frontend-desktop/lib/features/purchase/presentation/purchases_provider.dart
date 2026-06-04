
import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';

import '../../../core/config/app_config.dart';
import '../data/purchases_repository.dart';
import '../domain/purchase_models.dart';

final financialStartDateProvider = StateProvider<DateTime?>((ref) => null);
final financialEndDateProvider = StateProvider<DateTime?>((ref) => null);

final tempStartDateProvider = StateProvider<DateTime?>((ref) => null);
final tempEndDateProvider = StateProvider<DateTime?>((ref) => null);

// ─── Main List Provider ──────────────────────────────────────

final purchasesProvider = FutureProvider<List<PurchaseDetailResponse>>((ref) async {
  final repo = ref.watch(purchasesRepositoryProvider);
  final start = ref.watch(financialStartDateProvider);
  final end = ref.watch(financialEndDateProvider);
  return repo.getHistory(start: start, end: end);
});

// ─── Details Provider (family) ───────────────────────────────

final purchaseDetailsProvider = FutureProvider.family<PurchaseDetailResponse, int>((ref, id) async {
  final repo = ref.watch(purchasesRepositoryProvider);
  return await repo.getDetails(id);
});

// ─── Action Functions ─────────────────────────────────────────

Future<String> deletePurchase(WidgetRef ref, int id) async {
  final repo = ref.read(purchasesRepositoryProvider);
  String responseText = await repo.deletePurchase(id);
  ref.invalidate(purchasesProvider);
  return responseText;
}

Future<String> deleteItem(WidgetRef ref, int id) async {
  final repo = ref.read(purchasesRepositoryProvider);
  String responseText = await repo.deleteItem(id);
  ref.invalidate(purchasesProvider);
  ref.invalidate(purchaseDetailsProvider);
  return responseText;
}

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
        productId: DateTime.now().millisecondsSinceEpoch,
        nameController: TextEditingController(),
        qtyController: TextEditingController()
    );
  }

  void addItem() {
    final newItem = _createNewItem();
    state = [...state, newItem];
  }

  void removeItem(int id) {
    if (state.length > 1) {
      state = state.where((item) => item.productId != id).toList();
    }
  }
}

PurchaseRequest convertItemsList(WidgetRef ref, List<PurchaseItemInput> items){
  final config = ref.read(appConfigProvider).asData?.value;
  if (config == null) throw Exception("بيانات الإعدادات غير محملة");

  List<PurchaseItemRequest> result = items.map((item) {
    int productId;
    productId = config.products.firstWhere((p) => p.name == item.nameController.text).id;

    return PurchaseItemRequest(productId: productId, quantity: int.tryParse(item.qtyController.text) ?? 0);
  }).toList();
   return PurchaseRequest(items: result);
}

Future<void> createPurchase(WidgetRef ref, List<PurchaseItemInput> inputItems) async {
  final repo = ref.read(purchasesRepositoryProvider);
  await repo.createPurchase(convertItemsList(ref, inputItems));
  ref.invalidate(purchasesProvider);
}

