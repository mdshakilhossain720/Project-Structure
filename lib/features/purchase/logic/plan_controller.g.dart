// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'plan_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$subscriptionPlanHash() => r'20d66d362ce07a24e1692551ddbacb0dbc517102';

/// See also [SubscriptionPlan].
@ProviderFor(SubscriptionPlan)
final subscriptionPlanProvider =
    AutoDisposeAsyncNotifierProvider<SubscriptionPlan, PlanModel>.internal(
  SubscriptionPlan.new,
  name: r'subscriptionPlanProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$subscriptionPlanHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

typedef _$SubscriptionPlan = AutoDisposeAsyncNotifier<PlanModel>;
String _$applyCouponHash() => r'b58fd2f80259d21be60a4d679826d469a99d13a6';

/// See also [ApplyCoupon].
@ProviderFor(ApplyCoupon)
final applyCouponProvider =
    AutoDisposeNotifierProvider<ApplyCoupon, bool>.internal(
  ApplyCoupon.new,
  name: r'applyCouponProvider',
  debugGetCreateSourceHash:
      const bool.fromEnvironment('dart.vm.product') ? null : _$applyCouponHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

typedef _$ApplyCoupon = AutoDisposeNotifier<bool>;
String _$purchasePlanHash() => r'd89ac41185cc6eb5740d588c372de9f7ba26f615';

/// See also [PurchasePlan].
@ProviderFor(PurchasePlan)
final purchasePlanProvider =
    AutoDisposeNotifierProvider<PurchasePlan, bool>.internal(
  PurchasePlan.new,
  name: r'purchasePlanProvider',
  debugGetCreateSourceHash:
      const bool.fromEnvironment('dart.vm.product') ? null : _$purchasePlanHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

typedef _$PurchasePlan = AutoDisposeNotifier<bool>;
String _$courseSubscriptionHash() =>
    r'a42b682f0bcfc353b243ccb4d2d8090e21542087';

/// See also [CourseSubscription].
@ProviderFor(CourseSubscription)
final courseSubscriptionProvider =
    AutoDisposeNotifierProvider<CourseSubscription, bool>.internal(
  CourseSubscription.new,
  name: r'courseSubscriptionProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$courseSubscriptionHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

typedef _$CourseSubscription = AutoDisposeNotifier<bool>;
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member, deprecated_member_use_from_same_package
