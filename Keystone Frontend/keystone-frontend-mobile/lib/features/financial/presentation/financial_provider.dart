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

class FinancialActions {
  final FinancialRepository _repo;
  final Ref _ref;

  FinancialActions(this._repo, this._ref);

  /// 💰 Pay Balance
  Future<void> pay(double amount) async {
    await _repo.payAmount(amount);

    _ref.invalidate(financialProvider);
  }

  /// 🗑️ Delete Record
  Future<String> deleteRecord(int id) async {
    final response = await _repo.deleteRecord(id);

    _ref.invalidate(financialProvider);

    return response;
  }

  /// 🔍 Get Sale Id (no invalidate needed)
  Future<int> getSaleId(int id) async {
    return _repo.getSaleId(id);
  }

  /// 🧠 Apply Filter (من temp إلى actual)
  void applyDateFilter() {
    final tempStart = _ref.read(tempStartDateProvider);
    final tempEnd = _ref.read(tempEndDateProvider);

    _ref.read(financialStartDateProvider.notifier).state = tempStart;
    _ref.read(financialEndDateProvider.notifier).state = tempEnd;

    _ref.invalidate(financialProvider);
  }

  /// ♻️ Reset Filter
  void resetFilter() {
    _ref.read(tempStartDateProvider.notifier).state = null;
    _ref.read(tempEndDateProvider.notifier).state = null;
    _ref.read(financialStartDateProvider.notifier).state = null;
    _ref.read(financialEndDateProvider.notifier).state = null;

    _ref.invalidate(financialProvider);
  }
}

final financialActionsProvider = Provider<FinancialActions>((ref) {
  final repo = ref.watch(financialRepositoryProvider);
  return FinancialActions(repo, ref);
});