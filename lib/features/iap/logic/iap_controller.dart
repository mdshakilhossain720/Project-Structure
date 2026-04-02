import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:lms/features/iap/logic/verify_controller.dart';
import 'package:lms/features/purchase/logic/provider.dart';

/// ----------------------------
/// IAP Controller
/// ----------------------------
final iapControllerProvider = StateNotifierProvider<IAPController, IAPState>(
  (ref) => IAPController(ref),
);

class IAPController extends StateNotifier<IAPState> {
  IAPController(this.ref) : super(IAPState()) {
    // if(Platform.isIOS){
    //   _initialize();
    // }
  }
  final Ref ref;
  late final InAppPurchase _iap;
  StreamSubscription<List<PurchaseDetails>>? _subscription;

  Future<void> initialize() async {
    if (Platform.isIOS) {
      await _initialize();
    }
  }

  /// ----------------------------
  /// Step 1: Initialize IAP
  /// ----------------------------
  Future<void> _initialize() async {
    debugPrint('Initializing In-App Purchases...');

    _iap = InAppPurchase.instance;

    // Check if IAP is available
    final available = await _iap.isAvailable();
    if (!available) {
      state = state.copyWith(
        error: 'In-App Purchases not available on this device',
        isLoading: false,
      );
      return;
    }

    // // Set iOS delegate if on iOS
    // if (Platform.isIOS) {
    //   final iosAddition =
    //       _iap.getPlatformAddition<InAppPurchaseStoreKitPlatformAddition>();
    //   await iosAddition.setDelegate(PaymentQueueDelegate());
    // }

    // Listen to purchase updates
    _subscription = _iap.purchaseStream.listen(
      _listenToPurchaseUpdated,
      onError: (error) {
        debugPrint('Purchase stream error: $error');
        state = state.copyWith(
          error: 'Purchase stream error: ${error.toString()}',
          purchasePending: false,
        );
      },
      onDone: () {
        // cancel subscription when done
        _subscription?.cancel();
      },
    );

    // // Restore any pending purchases automatically
    // await _iap.restorePurchases();
  }

  /// ----------------------------
  /// Step 2: Buy a course
  /// ----------------------------
  /// Takes `productId` directly from API
  Future<void> buyCourse(
    String productId,
  ) async {
    if (state.purchasePending) {
      state = state.copyWith(error: 'Another purchase is in progress');
      return;
    }

    state = state.copyWith(purchasePending: true, error: null);

    await initialize();

    final response = await _iap.queryProductDetails({productId});
    debugPrint('Product query response: $response');
    debugPrint('Product query response: ${response.productDetails}');
    if (response.productDetails.isEmpty) {
      state = state.copyWith(
        isLoading: false,
        error: 'Product not found: $productId',
      );
      return;
    }

    final currentProduct = response.productDetails.first;

    final purchaseParam = PurchaseParam(productDetails: currentProduct);
    debugPrint('Initiating purchase for $productId');

    // Initiate purchase
    try {
      await _iap.buyNonConsumable(purchaseParam: purchaseParam);
    } on PlatformException catch (e) {
      if (e.code == 'storekit2_purchase_cancelled') {
        // User closed the sheet → cancel
        debugPrint('User cancelled purchase before transaction started');
        state = state.copyWith(
          purchasePending: false,
          error: null,
          successMessage: null,
        );
      } else {
        // Other real error
        debugPrint('Buy error: ${e.message}');
        state = state.copyWith(
          purchasePending: false,
          error: e.message ?? 'Unknown purchase error',
        );
      }
    } catch (e) {
      debugPrint('Buy error: $e');
      state = state.copyWith(
        purchasePending: false,
        error: e.toString(),
      );
    }
  }

  /// ----------------------------
  /// Step 2b: Buy a subscription
  /// ----------------------------
  Future<void> buySubscription(String productId) async {
    state = state.copyWith(purchasePending: true, error: null);
    await initialize();
    final response = await _iap.queryProductDetails({productId});
    if (response.productDetails.isEmpty) {
      state = state.copyWith(
          purchasePending: false, error: 'Subscription not found');
      return;
    }

    final product = response.productDetails.first;
    final purchaseParam = PurchaseParam(productDetails: product);

    try {
      await _iap.buyNonConsumable(purchaseParam: purchaseParam);
    } catch (e) {
      debugPrint("Subscription purchase error: $e");
      state = state.copyWith(error: e.toString());
    }
  }

  /// ----------------------------
  /// Step 3: Listen to purchase updates
  /// ----------------------------
  void _listenToPurchaseUpdated(List<PurchaseDetails> purchases) {
    for (final purchase in purchases) {
      switch (purchase.status) {
        case PurchaseStatus.pending:
          debugPrint('status: pending');
          state = state.copyWith(purchasePending: true);
          break;

        case PurchaseStatus.purchased:
          debugPrint('status: purchased');
          _handleSuccessfulPurchase(purchase);
          break;
        case PurchaseStatus.restored:
          debugPrint('status: restored');
          _handleRestoredPurchase(purchase);

          break;

        case PurchaseStatus.error:
          final errorCode = purchase.error?.code;
          final errorMessage = purchase.error?.message;
          debugPrint('status: error: $errorMessage');
          debugPrint('errorCode: $errorCode');
          debugPrint('errorMessage: $errorMessage');
          debugPrint('purchase.error: ${purchase.error}');

          state = state.copyWith(
            error: errorMessage ?? 'Unknown purchase error',
            purchasePending: false,
          );
          break;

        case PurchaseStatus.canceled:
          debugPrint('status: canceled');
          state = state.copyWith(
            error: 'Purchase was canceled',
            purchasePending: false,
          );
          break;
      }
    }
  }

  /// ----------------------------
  /// Step 4: Handle successful purchase
  /// ----------------------------
  /// Verify with Laravel backend and complete purchase
  Future<void> _handleSuccessfulPurchase(
    PurchaseDetails purchase,
  ) async {
    debugPrint('productId: ${purchase.productID}');
    debugPrint('status: ${purchase.status}');
    debugPrint('purchaseId: ${purchase.purchaseID}');
    debugPrint('transactionDate: ${purchase.transactionDate}');
    debugPrint(
        'serverVerificationData: ${purchase.verificationData.serverVerificationData}');
    debugPrint('source: ${purchase.verificationData.source}');
    debugPrint(
        'localVerificationData: ${purchase.verificationData.localVerificationData}');

    final localData = purchase.verificationData.localVerificationData;

    final Map<String, dynamic> data = jsonDecode(localData);
    debugPrint("verify start");
    try {
      final courseId = ref.watch(selectdIapCourseIdProvider);
      final planId = ref.watch(selectedPlanIdProvider);
      debugPrint("planId $planId");
      final response = await ref
          .read(verifyPurchaseProvider.notifier)
          .verifyPurchase(
            courseId: courseId,
            productId: purchase.productID,
            transactionId: purchase.purchaseID ?? '',
            purchaseId: purchase.purchaseID ?? '',
            verificationData: purchase.verificationData.serverVerificationData,
            source: purchase.verificationData.source,
            orderId: purchase.purchaseID ?? '',
            amount: data['price'].toString(),
            currency: data['currency'],
            planId: planId,
          );

      final message =
          response?.data['message'] ?? 'Purchase verified successfully';
      debugPrint("verifyMessage $message");

      // Step 4b: Complete purchase to finish transaction
      if (purchase.pendingCompletePurchase) {
        await _iap.completePurchase(purchase);
      }

      // Step 4c: Update state
      state = state.copyWith(
        purchaseDetails: purchase,
        purchasePending: false,
        successMessage: message,
        error: null,
      );
    } catch (e) {
      debugPrint('Purchase verification error: $e');

      // Complete purchase even if verification fails
      if (purchase.pendingCompletePurchase) {
        await _iap.completePurchase(purchase);
      }

      state = state.copyWith(
        purchasePending: false,
        error: 'Purchase completed but verification failed. Contact support.',
      );
    }
  }

  /// ----------------------------
  /// Step 5: Restore previous purchases
  /// ----------------------------
  Future<void> restorePurchases() async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      await _iap.restorePurchases();

    } catch (e) {
      state = state.copyWith(
        error: 'Failed to restore purchases: $e',
        isLoading: false,
      );
    }
  }

  /// ----------------------------
  /// Handle restored purchase
  /// ----------------------------
  Future<void> _handleRestoredPurchase(PurchaseDetails purchase) async {
    debugPrint('Restoring productId: ${purchase.productID}');
    debugPrint('purchaseId: ${purchase.purchaseID}');
    debugPrint(
        'serverVerificationData: ${purchase.verificationData.serverVerificationData}');
    debugPrint(
        'localVerificationData: ${purchase.verificationData.localVerificationData}');

    final localData = purchase.verificationData.localVerificationData;
    final Map<String, dynamic> data = jsonDecode(localData);

    try {
      final planId = ref.watch(selectedPlanIdProvider);
      debugPrint("planId $planId");
      final courseId = ref.watch(selectdIapCourseIdProvider);

      // Verify restored purchase with backend
      final response = await ref
          .read(verifyPurchaseProvider.notifier)
          .verifyPurchase(
            courseId: courseId,
            productId: purchase.productID,
            transactionId: purchase.purchaseID ?? '',
            purchaseId: purchase.purchaseID ?? '',
            verificationData: purchase.verificationData.serverVerificationData,
            source: purchase.verificationData.source,
            orderId: purchase.purchaseID ?? '',
            amount: data['price'].toString(),
            currency: data['currency'],
            planId: planId,
          );

      final message = response?.data['message'] ??
          'Restored purchase verified successfully';
      debugPrint("verifyMessage $message");

      // Complete the transaction if needed
      if (purchase.pendingCompletePurchase) {
        await _iap.completePurchase(purchase);
      }

      // Update state
      state = state.copyWith(
        purchaseDetails: purchase,
        purchasePending: false,
        successMessage: message,
        error: null,
      );
    } catch (e) {
      debugPrint('Restore verification error: $e');

      if (purchase.pendingCompletePurchase) {
        await _iap.completePurchase(purchase);
      }

      state = state.copyWith(
        purchasePending: false,
        error: 'Restored purchase verification failed. Contact support.',
      );
    }
  }

  /// ----------------------------
  /// Step 6: Clear error message
  /// ----------------------------
  void clearError() {
    state = state.copyWith(error: null);
  }

  /// ----------------------------
  /// Step 7: Clear success message
  /// ----------------------------
  void clearSuccessMessage() {
    state = state.copyWith(successMessage: null);
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }
}

/// ----------------------------
/// iOS Payment Queue Delegate
/// ----------------------------
// class PaymentQueueDelegate implements SKPaymentQueueDelegateWrapper {
//   @override
//   bool shouldContinueTransaction(
//       SKPaymentTransactionWrapper transaction, SKStorefrontWrapper storefront) {
//     return true;
//   }

//   @override
//   bool shouldShowPriceConsent() {
//     return false;
//   }
// }

class ApiService {
  static const String baseUrl = 'https://your-api-domain.com/api';

  /// Verify purchase with backend
  static Future<Map<String, dynamic>> verifyPurchase({
    required String productId,
    required String purchaseId,
    required String verificationData,
    required String source,
    required int userId,
  }) async {
    final response = await Dio().post(
      '$baseUrl/verify-purchase',
      options: Options(headers: await _getHeaders()),
      data: {
        'product_id': productId,
        'purchase_id': purchaseId,
        'verification_data': verificationData,
        'source': source,
        'user_id': userId,
        'platform': Platform.isIOS ? 'ios' : 'android',
      },
    );

    if (response.statusCode == 200) {
      return response.data;
    } else {
      throw Exception('Failed to verify purchase: ${response.statusCode}');
    }
  }

  /// Placeholder for auth headers
  static Future<Map<String, String>> _getHeaders() async {
    final token = await _getAuthToken();
    return {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      'Authorization': 'Bearer $token',
    };
  }

  static Future<String> _getAuthToken() async {
    return 'your-auth-token';
  }

  // Placeholder to get current user ID
  static Future<int> getCurrentUserId() async {
    return 1; // Replace with real user ID logic
  }
}

/// ----------------------------
/// IAP State
/// ----------------------------
class IAPState {
  final bool isLoading;
  final bool purchasePending;
  final bool isInitialized;
  final PurchaseDetails? purchaseDetails;
  final String? error;
  final String? successMessage;

  IAPState({
    this.isLoading = false,
    this.purchasePending = false,
    this.isInitialized = false,
    this.purchaseDetails,
    this.error,
    this.successMessage,
  });

  IAPState copyWith({
    bool? isLoading,
    bool? purchasePending,
    bool? isInitialized,
    PurchaseDetails? purchaseDetails,
    String? error,
    String? successMessage,
  }) {
    return IAPState(
      isLoading: isLoading ?? this.isLoading,
      purchasePending: purchasePending ?? this.purchasePending,
      isInitialized: isInitialized ?? this.isInitialized,
      purchaseDetails: purchaseDetails ?? this.purchaseDetails,
      error: error ?? this.error,
      successMessage: successMessage ?? this.successMessage,
    );
  }
}

final selectdIapCourseIdProvider = StateProvider<int?>((ref) => null);
