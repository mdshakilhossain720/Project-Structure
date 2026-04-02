import 'package:hive_flutter/hive_flutter.dart';
import 'package:lms/core/constants/app_constants.dart';
import 'package:lms/features/purchase/data/plan_repository_imp.dart';
import 'package:lms/features/purchase/logic/provider.dart';
import 'package:lms/features/purchase/models/common_response_model.dart';
import 'package:lms/features/purchase/models/plan_model.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/utils/global_function.dart';

part 'plan_controller.g.dart';

@riverpod
class SubscriptionPlan extends _$SubscriptionPlan {
  @override
  FutureOr<PlanModel> build() async {
    final response = await ref.read(planRepositoryImpProvider).getPlanList();
    if (response.statusCode == 200) {
      return PlanModel.fromJson(response.data);
    } else {
      throw Exception('Failed to fetch plan list');
    }
  }
}

@riverpod
class ApplyCoupon extends _$ApplyCoupon {
  @override
  bool build() {
    return false;
  }

  Future<CommonResponse?> applyCoupon(String couponCode, String amount) async {
    state = true;
    final response =
        await ref.read(planRepositoryImpProvider).applyCoupon(couponCode);
    try {
      if (response.statusCode == 200) {
        double mainAmount = double.parse(amount);
        double discount = 0.0;

        GlobalFunction.logDebug(
            "Discount is : ${response.data['data']['coupon']['coupon_type']}");

        if (response.data['data']['coupon']['coupon_type'] == "flat") {
          discount = response.data['data']['coupon']['discount'];
          GlobalFunction.logDebug(
              "Discount is : ${discount.toStringAsFixed(2)}");
        } else if (response.data['data']['coupon']['coupon_type'] ==
            "percent") {
          discount =
              (mainAmount * response.data['data']['coupon']['discount'] / 100);
          GlobalFunction.logDebug(
              "Discount is : ${discount.toStringAsFixed(2)}");
        }
        ref.read(discountProvider.notifier).state = discount;
        ref.read(payableAmountProvider.notifier).state =
            (mainAmount - discount);

        CommonResponse model = CommonResponse(
            isSuccess: true,
            message: response.data["message"],
            data: response.data['data']);

        return model;
      }

      // 🔥 Handle 404
      if (response.statusCode == 404) {
      GlobalFunction.showCustomSnackbar(message: "Invalid coupon", isSuccess: false);
        return CommonResponse(
          isSuccess: false,
          message: "Invalid coupon",
          data: null,
        );
      }
    } catch (e) {
      GlobalFunction.logDebug('Error in applyCoupon: $e');

    } finally {
      state = false;
    }
  }
}

@riverpod
class PurchasePlan extends _$PurchasePlan {
  @override
  bool build() {
    return false;
  }

  Future<CommonResponse> purchasePlan(
      Map<String, dynamic> queryParameters) async {
    state = true;
    try {
      Box authBox = Hive.box(AppConstants.authBox);
      final response = await ref
          .read(planRepositoryImpProvider)
          .purchasePlan(queryParameters);

      if (response.statusCode == 200) {
        final identifier = response.data['data']['identifier'];
        authBox.put(AppConstants.isChatEnabled,
            response.data['data']['subscription']['available_chat']);
        // await ref.read(apiClientProvider).get(
        //     "http://192.168.0.119:8080/paypal/payment/success/$identifier");
        // await ref.read(apiClientProvider).get(
        //     "http://bridgelms.razinsoft.com/paypal/payment/success/$identifier");

        return CommonResponse(
            isSuccess: true,
            message: response.data['message'],
            data: response.data['data']['payment_webview_url']);
      } else {
        // Handle specific error codes if necessary
        return CommonResponse(
          isSuccess: false,
          message: response.data['message'],
        );
      }
    } catch (e) {
      // Optionally log the error or show a message to the user
      GlobalFunction.logDebug('Error in purchasePlan: $e');
      return CommonResponse(isSuccess: false, message: e.toString());
    } finally {
      state = false; // Ensure that the loading state is reset
    }
  }
}

@riverpod
class CourseSubscription extends _$CourseSubscription {
  @override
  bool build() {
    return false;
  }

  Future<CommonResponse> singleSubscription(
      {required Map<String, dynamic> queryParameters}) async {
    state = true;
    return ref
        .read(planRepositoryImpProvider)
        .singleSubscription(queryParameters)
        .then((res) {
      final message = res.data['message'];

      if (res.statusCode == 200) {
        final paymentUrl = res.data['data']['payment_webview_url'];
        return CommonResponse(
            isSuccess: true, message: message, data: paymentUrl);
      } else {
        return CommonResponse(isSuccess: false, message: message);
      }
    }).catchError((e) {
      state = false;
      GlobalFunction.logDebug('Error in singleSubscription: $e');
      return CommonResponse(isSuccess: false, message: e.toString());
    }).whenComplete(() => state = false);
  }
}
