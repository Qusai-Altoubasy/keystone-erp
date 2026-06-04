import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import '../data/customer_repository.dart';
import '../domain/customer_model.dart';

final selectedTabProvider = StateProvider<String>((ref) => 'الكل');

final searchProvider = StateProvider<String>((ref) => '');

final debouncedSearchProvider = StreamProvider<String>((ref) async* {
  final query = ref.watch(searchProvider);
  await Future.delayed(const Duration(milliseconds: 400));
  yield query;
});

final customersListProvider = FutureProvider<List<Customer>>((ref) async {
  final repo = ref.watch(customerRepositoryProvider);
  return repo.getAllCustomers();
});

final filteredCustomersProvider = Provider<AsyncValue<List<Customer>>>((ref) {
  final customersAsync = ref.watch(customersListProvider);
  final searchAsync = ref.watch(debouncedSearchProvider);
  final tab = ref.watch(selectedTabProvider);

  return customersAsync.whenData((dataList){
    final query = (searchAsync.asData?.value ?? '').toLowerCase();

    final filteredList = dataList.where((element){
          if(tab == "الكل"){
            return element.name.toLowerCase().contains(query);
          }else{
            return element.address.toLowerCase().contains(tab) && element.name.toLowerCase().contains(query);
          }
    }).toList();
    return filteredList;
  });
});

final customerStatementProvider = FutureProvider.family<CustomerStatementDTO, int>((ref, id) async {
  final repo = ref.watch(customerRepositoryProvider);
  return repo.getCustomerStatement(id);
});

final customerFullDetailsStatementProvider = FutureProvider.family<CustomerStatementDTO, int>((ref, id) async {
  final repo = ref.watch(customerRepositoryProvider);
  return repo.getCustomerFullDetailsStatement(id);
});

class CustomerActions {
  final CustomerRepository _repo;
  final Ref _ref;

  CustomerActions(this._repo, this._ref);

  /// ➕ Add Customer
  Future<Customer> addCustomer(String name, String phone, String address) async {
    final newCustomer = Customer(
      id: 0,
      name: name,
      phoneNumber: phone,
      address: address,
      currentBalance: 0.0,
    );

    final created = await _repo.addCustomer(newCustomer);

    _ref.invalidate(customersListProvider);

    return created;
  }

  /// 💰 Pay Amount
  Future<Customer> pay(int customerId, double amount) async {
    final updated = await _repo.pay(customerId, amount);

    _ref.invalidate(customersListProvider);
    _ref.invalidate(customerStatementProvider(customerId));

    return updated;
  }

  /// 🔁 Delete Payment
  Future<Customer> deletePayment(int paymentId, int customerId) async {
    final updated = await _repo.deletePayment(paymentId);

    _ref.invalidate(customersListProvider);
    _ref.invalidate(customerStatementProvider(customerId));

    return updated;
  }
}

final customerActionsProvider = Provider<CustomerActions>((ref) {
  final repo = ref.watch(customerRepositoryProvider);
  return CustomerActions(repo, ref);
});