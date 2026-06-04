import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';

enum DashboardSection { sales, analytics, customers, inventory, financial , purchases }

extension DashboardSectionX on DashboardSection {
  int get index => DashboardSection.values.indexOf(this);
}

final dashboardSectionProvider = StateProvider<DashboardSection>((ref) {
  return DashboardSection.analytics;
});

final isSidebarVisibleProvider = StateProvider<bool>((ref) => true);

final timeProvider = StreamProvider<DateTime>((ref) {
  return Stream.periodic(const Duration(minutes: 1), (_) => DateTime.now());
});