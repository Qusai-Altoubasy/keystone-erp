import 'dart:async';
import 'package:keystone_frontend/core/config/app_config.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';

import '../data/sales_repository.dart';
import '../domain/sales_models.dart';

final salesStartDateProvider = StateProvider<DateTime?>((ref) => null);
final salesEndDateProvider = StateProvider<DateTime?>((ref) => null);

final tempStartDateProvider = StateProvider<DateTime?>((ref) => null);
final tempEndDateProvider = StateProvider<DateTime?>((ref) => null);

final selectedTabProvider = StateProvider<String>((ref) => 'WAITING_FOR_VERIFICATION');

final searchQueryProvider = StateProvider<String>((ref) => '');

final debouncedSearchProvider = StreamProvider<String>((ref) async* {
  final query = ref.watch(searchQueryProvider);
  await Future.delayed(const Duration(milliseconds: 400));
  yield query;
});

final salesDataProvider = FutureProvider.autoDispose<List<dynamic>>((ref) async {
  final salesRepo = ref.read(salesRepositoryProvider);
  final tab = ref.watch(selectedTabProvider);

  if (tab == 'WAITING_FOR_VERIFICATION') {
    return await salesRepo.getSalesSummaryWithDeliveredStatus();
  } else if (tab == 'VERIFIED'){
    final start = ref.watch(salesStartDateProvider);
    final end = ref.watch(salesEndDateProvider);

    return await salesRepo.getSalesSummaryWithVerifiedStatus(start: start, end: end);
  } else {
    return await salesRepo.getItemsByStatus(tab);
  }
});

class SalesTableData {
  final List<dynamic> items;
  final SalesTableType type;

  SalesTableData(this.items, this.type);
}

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

  /// 🧠 Apply Filter
  void applyDateFilter() {
    final start = _ref.read(tempStartDateProvider);
    final end = _ref.read(tempEndDateProvider);

    _ref.read(salesStartDateProvider.notifier).state = start;
    _ref.read(salesEndDateProvider.notifier).state = end;

    _ref.invalidate(salesDataProvider);
  }

  /// ♻️ Reset Filter
  void resetFilter() {
    _ref.read(salesStartDateProvider.notifier).state = null;
    _ref.read(salesEndDateProvider.notifier).state = null;
    _ref.read(tempStartDateProvider.notifier).state = null;
    _ref.read(tempEndDateProvider.notifier).state = null;

    _ref.invalidate(salesDataProvider);
  }

  Future<void> createSale(
      double discount,
      String customerPhone,
      String deliveryTarget,
      int customerId,
      bool gomla,
      bool facebook,
      bool delivery,
      double deposit,
      List<SaleItemInput> items,
      String groom
      )
  async {

    final config = _ref.read(appConfigProvider).asData?.value;
    if (config == null) throw Exception("بيانات الإعدادات غير محملة");

    List<ItemRequest> filteredItems = items.map((item){

      String? groomName;
      if(!gomla){
        groomName = groom;
      }else{
        groomName = item.groomNameController.text.isNotEmpty ? item.groomNameController.text : null;
      }
      return ItemRequest(
          item.productId ?? 0,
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
        gomla? customerId: null,
        gomla,
        facebook,
        delivery,
        deposit
    );

    await _ref.read(salesRepositoryProvider).createSale(saleRequest);

    _ref.invalidate(isGomla);
    _ref.invalidate(isFacebook);
    _ref.invalidate(isDelivery);
    _ref.invalidate(isManualPrice);
    _ref.invalidate(isWithPrinting);
    _ref.invalidate(isDesignReady);
    _ref.invalidate(saleItemsListProvider);

    _ref.invalidate(salesDataProvider);
  }
}

// CREATE SALE STATES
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
      productId: null,
      groomNameController: TextEditingController(),
      manualPriceController: TextEditingController(),
      designReady: initialValue,
    );
  }

  void addItem() {
    final newItem = _createNewItem();
    state = [...state, newItem];
  }

  void removeItem(SaleItemInput itemToRemove) {
    if (state.length > 1) {
      state = state.where((item) => item != itemToRemove).toList();
    }
  }
}