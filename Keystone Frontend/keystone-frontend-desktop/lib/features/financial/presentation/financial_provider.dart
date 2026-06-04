import 'package:keystone_frontend/features/financial/data/financial_repository.dart';
import 'package:keystone_frontend/features/financial/domain/financial_model.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';

final financialStartDateProvider = StateProvider<DateTime?>((ref) => null);
final financialEndDateProvider = StateProvider<DateTime?>((ref) => null);

final tempStartDateProvider = StateProvider<DateTime?>((ref) => null);
final tempEndDateProvider = StateProvider<DateTime?>((ref) => null);

final financialProvider = FutureProvider<FinancialResponseDTO>((ref) async {
  final repo = ref.watch(financialRepositoryProvider);
  final start = ref.watch(financialStartDateProvider);
  final end = ref.watch(financialEndDateProvider);

  return await repo.getFinancialStatement(start: start, end: end);
});

Future<void> payBalance(WidgetRef ref, double amount) async {
  final repo = ref.watch(financialRepositoryProvider);
  await repo.payAmount(amount);
  ref.invalidate(financialProvider);
}

Future<String> deleteRecord(WidgetRef ref, int id) async {
  final repo = ref.watch(financialRepositoryProvider);
  final responseText = await repo.deleteRecord(id);
  ref.invalidate(financialProvider);
  return responseText;
}

Future<int> getSaleId(WidgetRef ref, int id) async {
  final repo = ref.watch(financialRepositoryProvider);
  final saleId = await repo.getSaleId(id);
  return saleId;
}