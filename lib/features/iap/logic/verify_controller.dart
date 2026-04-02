import 'dart:io';
import 'package:dio/dio.dart';
import 'package:lms/core/utils/global_function.dart';
import 'package:lms/features/iap/data/iap_repository_imp.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'verify_controller.g.dart';

@riverpod
class VerifyPurchase extends _$VerifyPurchase {
  @override
  bool build() {
    return false;
  }

  Future<Response?> verifyPurchase(
      {required String productId,
       int? courseId,
      required String transactionId,
      required String purchaseId,
      required String verificationData,
      required String source,
      required String orderId,
      required String amount,
      required String currency,
      int? planId}) async {
    try {
      print('Starting purchase verification...');
      state = true;

      Map<String, dynamic> requestData = {
        'plan_id': planId,
        'course_id': courseId,
        'product_id': productId,
        'transaction_id': transactionId,
        'purchase_id': purchaseId,
        'verification_data': verificationData,
        'source': source,
        'order_id': orderId,
        'amount': amount,
        'currency': currency,
        'platform': Platform.isIOS ? 'ios' : 'android',
      };

      GlobalFunction.logDebug(requestData.toString());

      final response = await ref.read(iapRepositoryImpProvider).verifyPurchase(
            data: requestData,
          );

      if (response.statusCode == 200) {
        state = false;
        return response;
      }
    } catch (e, stackTrace) {
      state = false;
      GlobalFunction.logDebug('verifyPurchase error: $e');
      GlobalFunction.logDebug('Stack trace: $stackTrace');
      return null;
    }
    return null;
  }
}
