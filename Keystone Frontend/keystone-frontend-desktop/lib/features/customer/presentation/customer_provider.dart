import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import '../data/customer_repository.dart';
import '../domain/customer_model.dart';

final selectedTabProvider = StateProvider<String>((ref) => 'الكل');

final searchProvider = StateProvider<String>((ref) => '');

final debouncedSearchProvider = StreamProvider<String>((ref) async* {
  final query = ref.watch(searchProvider);
  await Future.delayed(const Duration(milliseconds: 500));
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

Future<Customer> addNewCustomer(WidgetRef ref, TextEditingController name, TextEditingController phone, TextEditingController address) async {
  Customer newCustomer = Customer(id: 0, name: name.text, phoneNumber: phone.text, address: address.text, currentBalance: 0.0);
  final repo = ref.watch(customerRepositoryProvider);
  newCustomer = await repo.addCustomer(newCustomer);
  ref.invalidate(customersListProvider);
  return newCustomer;
}

final customerStatementProvider = FutureProvider.family<CustomerStatementDTO, int>((ref, id) async {
  final repo = ref.watch(customerRepositoryProvider);
  return repo.getCustomerStatement(id);
});

Future<Customer> payAmount(WidgetRef ref, int customerId, double amount) async {
  final repo = ref.watch(customerRepositoryProvider);
  final newCustomer = await repo.pay(customerId, amount);
  ref.invalidate(customersListProvider);
  ref.invalidate(customerStatementProvider);
  return newCustomer;
}

Future<Customer> retrievePayment(WidgetRef ref, int paymentId) async {
  final repo = ref.watch(customerRepositoryProvider);
  final newCustomer = await repo.deletePayment(paymentId);
  ref.invalidate(customersListProvider);
  ref.invalidate(customerStatementProvider);
  return newCustomer;
}