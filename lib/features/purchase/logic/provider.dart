import 'package:flutter_riverpod/flutter_riverpod.dart';

final selectedPlanIdProvider = StateProvider<int?>((ref) {
  return null;
});
final selectedPlanIdPriceProvider = StateProvider<int?>((ref) {
  return null;
});

final purchasePlanTokenCodeProvider = StateProvider<String?>((ref){
  return null;
});


final discountProvider = StateProvider<double>((ref) => 0.0);
final payableAmountProvider = StateProvider<double>((ref) => 0.0);
