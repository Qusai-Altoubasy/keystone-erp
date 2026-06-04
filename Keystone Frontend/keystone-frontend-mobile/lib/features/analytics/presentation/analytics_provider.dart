import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/analytics_repository.dart';
import '../domain/analytics_model.dart';

final analyticsProvider = FutureProvider<MainAnalyticsResponse>((ref) async{
  final repo = ref.watch(analyticsRepositoryProvider);
  return repo.getMainAnalytics();
});