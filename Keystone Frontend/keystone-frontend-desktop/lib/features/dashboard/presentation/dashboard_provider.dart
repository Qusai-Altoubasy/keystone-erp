import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';

enum DashboardSection { sales, customers, inventory, financial , purchases }

final dashboardSectionProvider = StateProvider<DashboardSection>((ref) {
  return DashboardSection.sales;
});

final isSidebarVisibleProvider = StateProvider<bool>((ref) => true);

final timeProvider = StreamProvider<DateTime>((ref) {
  return Stream.periodic(const Duration(minutes: 1), (_) => DateTime.now());
});