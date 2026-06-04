import 'dart:async';
import 'package:keystone_frontend/core/config/app_config.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';

import '../data/sales_repository.dart';
import '../domain/sales_models.dart';

class SalesTableData {
  final List<dynamic> items;
  final SalesTableType type;
  SalesTableData(this.items, this.type);
}

final selectedTabProvider = StateProvider<String>((ref) => 'DESIGN');

final searchQueryProvider = StateProvider<String>((ref) => '');

final salesDataProvider = FutureProvider.autoDispose<List<dynamic>>((ref) async {
  final salesRepo = ref.read(salesRepositoryProvider);
  final tab = ref.watch(selectedTabProvider);

  if (tab == 'ALL') {
    return await salesRepo.getSalesSummary();
  } else {
    return await salesRepo.getItemsByStatus(tab);
  }
});

final debouncedSearchProvider = StreamProvider<String>((ref) async* {
  final query = ref.watch(searchQueryProvider);
  await Future.delayed(const Duration(milliseconds: 500));
  yield query;
});

final filteredSalesProvider = Provider<AsyncValue<SalesTableData>>((ref) {
  final salesAsync = ref.watch(salesDataProvider);
  final searchAsync = ref.watch(debouncedSearchProvider);
  final tab = ref.watch(selectedTabProvider);

  return salesAsync.whenData((dataList) {
    final query = (searchAsync.asData?.value ?? '').toLowerCase();

    final filteredList = query.isEmpty
        ? dataList
        : dataList.where((element) {
      if (element is SaleSummary) {
        return element.customerName.toLowerCase().contains(query) ||
            element.id.toString().contains(query);
      }
      else if (element is SaleItemStatus) {
        return element.customerName.toLowerCase().contains(query) ||
            (element.groomName?.toLowerCase().contains(query) ?? false) ||
            element.productName.toLowerCase().contains(query);
      }
      return false;
    }).toList();

    final type = (tab == 'ALL') ? SalesTableType.summary : SalesTableType.items;

    return SalesTableData(filteredList, type);
  });
});

final saleDetailsProvider = FutureProvider.family<SaleResponse, int>((ref, id) async {
  final repo = ref.watch(salesRepositoryProvider);
  return repo.getSaleById(id);
});

final saleActionsProvider = Provider<SaleActions>((ref) {
  final repo = ref.read(salesRepositoryProvider);
  return SaleActions(repo, ref);
});

class SaleActions {
  final SalesRepository _repo;
  final Ref _ref;

  SaleActions(this._repo, this._ref);

  Future<void> deleteSale(int saleId) async {
    await _repo.deleteSale(saleId);

    _ref.invalidate(salesDataProvider);
  }

  Future<void> deleteItem(int saleId, int itemId) async {
    await _repo.deleteSaleItem(itemId);

      _ref.invalidate(saleDetailsProvider(saleId));
      _ref.invalidate(salesDataProvider);
  }

  Future<void> updateItemStatus(int saleId, int itemId, String status) async {
    await _repo.updateSingleItemStatus(itemId, status);

    _ref.invalidate(salesDataProvider);
    _ref.invalidate(saleDetailsProvider(saleId));
  }

  Future<void> updateSaleStatus(int saleId, String status)async {
    await _repo.updateAllItemsStatus(saleId, status);

    _ref.invalidate(salesDataProvider);
    _ref.invalidate(saleDetailsProvider(saleId));
  }

  Future<void> payInvoice(int saleId, double amount) async {
    await _repo.payAmount(saleId, amount);

    _ref.invalidate(salesDataProvider);
    _ref.invalidate(saleDetailsProvider(saleId));
  }

}

// Create Sale

final isGomla = StateProvider<bool>((ref) => false);
final isFacebook = StateProvider<bool>((ref) => false);
final isDelivery = StateProvider<bool>((ref) => false);
final isManualPrice = StateProvider<bool>((ref) => false);
final isWithPrinting = StateProvider<bool>((ref) => false);
final isDesignReady = StateProvider<bool>((ref) => false);

final saleItemsListProvider = StateNotifierProvider<SaleItemsNotifier, List<SaleItemInput>>((ref) {
  return SaleItemsNotifier(ref);
});

class SaleItemsNotifier extends StateNotifier<List<SaleItemInput>> {
  final Ref _ref;
  SaleItemsNotifier(this._ref) : super([]){
    addItem();
  }

  SaleItemInput _createNewItem() {
    final gomla = _ref.read(isGomla);
    final withPrinting = _ref.read(isWithPrinting);
    final globalDesignReady = _ref.read(isDesignReady);

    bool initialValue;
    if (!gomla) {
      initialValue = false;
    } else {
      initialValue = withPrinting ? globalDesignReady : false;
    }

    return SaleItemInput(
      nameController: TextEditingController(),
      qtyController: TextEditingController(),
      productId: DateTime.now().millisecondsSinceEpoch,
      groomNameController: TextEditingController(),
      manualPriceController: TextEditingController(),
      designReady: initialValue,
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

Future<void> sendSale(
    WidgetRef ref,
    double discount,
    String customerPhone,
    String deliveryTarget,
    String customerName,
    bool gomla,
    bool facebook,
    bool delivery,
    double deposit,
    List<SaleItemInput> items,
    String groom
    )
async {

  final config = ref.read(appConfigProvider).asData?.value;
  if (config == null) throw Exception("بيانات الإعدادات غير محملة");

  int ?customerId;
  if (gomla && customerName.isNotEmpty) {
    customerId = config.customers.firstWhere((c) => c.name == customerName).id;
  }

  List<ItemRequest> filteredItems = items.map((item){

    int productId;
    productId = config.products.firstWhere((p) => p.name == item.nameController.text).id;

    String? groomName;
    if(!gomla){
       groomName = groom;
    }else{
      groomName = item.groomNameController.text.isNotEmpty ? item.groomNameController.text : null;
    }
    return ItemRequest(
      productId,
      groomName,
        gomla ? item.designReady : false,
      int.tryParse(item.qtyController.text) ?? 0,
      double.tryParse(item.manualPriceController.text) ?? 0
    );
  }).toList();

  SaleRequest saleRequest = SaleRequest(
    filteredItems,
    discount,
    customerPhone,
    deliveryTarget,
    customerId,
    gomla,
    facebook,
    delivery,
    deposit
  );

  await ref.read(salesRepositoryProvider).createSale(saleRequest);
  ref.invalidate(salesDataProvider);

}

Future<void> processSale(
    WidgetRef ref,
    TextEditingController discount,
    TextEditingController customerPhone,
    TextEditingController deliveryTarget,
    TextEditingController customerName,
    bool gomla,
    bool facebook,
    bool delivery,
    TextEditingController deposit,
    List<SaleItemInput> items,
    TextEditingController groom
    ) async {
  await sendSale(
    ref,
    double.tryParse(discount.text) ?? 0,
    customerPhone.text,
    deliveryTarget.text,
    customerName.text,
    gomla,
    facebook,
    delivery,
    double.tryParse(deposit.text) ?? 0,
    items,
    groom.text
  );
}