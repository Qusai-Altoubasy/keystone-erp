import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/network/dio_client.dart';
import '../domain/customer_model.dart';

final customerRepositoryProvider = Provider((ref) {
  final dio = ref.watch(dioProvider);
  return CustomerRepository(dio);
});

class CustomerRepository {
  final Dio _dio;
  CustomerRepository(this._dio);

  Future<List<Customer>> getAllCustomers() async {
    final response = await _dio.get('/customers');

    return (response.data as List)
        .map((json) => Customer.fromJson(json))
        .toList();
  }

  Future<Customer> addCustomer(Customer customer) async {
    final response = await _dio.post('/customers', data: customer.toJson());

    return Customer.fromJson(response.data);
  }

  Future<CustomerStatementDTO> getCustomerStatement(int customerId) async {
    final response = await _dio.get('/customers/$customerId/transactions');

    return CustomerStatementDTO.fromJson(response.data);
  }

  Future<CustomerStatementDTO> getCustomerFullDetailsStatement(int customerId) async {
    final response = await _dio.get('/customers/$customerId/fullDetailsTransactions');

    return CustomerStatementDTO.fromJson(response.data);
  }

  Future<Customer> pay(int customerId, double amount) async {
    final response = await _dio.post(
      '/payment/$customerId/pay',
      queryParameters: {"amount": amount}
    );

    return Customer.fromJson(response.data);
  }

  Future<Customer> deletePayment(int paymentId) async {
    final response = await _dio.delete(
      "/payment/deletePayment/$paymentId"
    );

    return Customer.fromJson(response.data);
  }
}