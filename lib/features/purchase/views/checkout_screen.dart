import 'dart:math' as math;

import 'package:cached_network_image/cached_network_image.dart';
import 'package:dotted_border/dotted_border.dart';
import 'package:flutter/material.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:form_builder_validators/form_builder_validators.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:hive_flutter/adapters.dart';
import 'package:lms/core/constants/app_colors.dart';
import 'package:lms/core/constants/app_constants.dart';
import 'package:lms/core/navigation/app_router.dart';
import 'package:lms/core/utils/extensions.dart';
import 'package:lms/core/utils/global_function.dart';
import 'package:lms/core/widgets/BG.dart';
import 'package:lms/features/dashboard/logic/providers.dart';
import 'package:lms/features/home/logic/home_controller.dart';
import 'package:lms/features/home/models/home_model/course.dart';
import 'package:lms/features/purchase/logic/plan_controller.dart';
import 'package:lms/features/purchase/logic/provider.dart';
import 'package:lms/features/purchase/views/widgets/currency_widget.dart';
import 'package:lms/features/shop/views/widgets/my_cart_screen.dart';
import 'package:lms/gen/assets.gen.dart';
import 'package:lms/generated/l10n.dart';

class CheckoutScreen extends ConsumerStatefulWidget {
  CheckoutScreen(
      {super.key,
      required this.features,
      required this.name,
      required this.amount,
      this.course,
      this.subscriptionType});

  List<dynamic> features;
  String name;
  String amount;
  Course? course;
  String? subscriptionType;

  @override
  ConsumerState<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends ConsumerState<CheckoutScreen> {
  TextEditingController couponController = TextEditingController();

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    GlobalFunction.logDebug("Features: ${widget.features}");
    GlobalFunction.logDebug("name: ${widget.name}");
    GlobalFunction.logDebug("amount: ${widget.amount}");
  }

  @override
  void dispose() {
    // TODO: implement dispose
    super.dispose();
    couponController.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final discount = ref.watch(discountProvider);
    final payable = ref.watch(payableAmountProvider);
    final selectedPlan = ref.watch(selectedPlanIdProvider);

    return PopScope(
      onPopInvokedWithResult: (e, s) {
        ref.invalidate(discountProvider);
        ref.invalidate(payableAmountProvider);
      },
      child: BG(
        child: Column(
          children: [
            _headerSection(context),
            Gap(40.h),
            Expanded(
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16).r,
                decoration: BoxDecoration(
                  color: context.containerColor,
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(20.r),
                    topRight: Radius.circular(20.r),
                  ),
                ),
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Gap(15.h),
                      Center(
                        child: Text(
                          S.of(context).checkout,
                          style: TextStyle(
                            fontSize: 24.sp,
                            fontWeight: FontWeight.bold,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                      Gap(20.h),
                      Container(
                        padding: const EdgeInsets.all(16).r,
                        width: double.infinity,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(16.r),
                          border: Border.all(
                            color: const Color(0xff0B9AEC),
                            width: 2,
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              widget.name.toUpperCase(),
                              style: TextStyle(
                                fontSize: 18.sp,
                                fontWeight: FontWeight.w600,
                                color: AppColors.primaryColor,
                                letterSpacing: 1.5,
                              ),
                            ),
                            Gap(8.h),
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: List.generate(
                                      widget.features.length,
                                      (index) {
                                        return Column(
                                          children: [
                                            Text(
                                              "${index + 1}. ${widget.features[index]}",
                                              style: TextStyle(
                                                fontSize: 14.sp,
                                                fontWeight: FontWeight.w500,
                                              ),
                                            ),
                                            Gap(5.h),
                                          ],
                                        );
                                      },
                                    ),
                                  ),
                                ),
                                CurrencyWidget(
                                  amount: widget.amount,
                                )
                              ],
                            ),
                          ],
                        ),
                      ),
                      Gap(25.h),
                      Row(
                        children: [
                          /// Coupon TextField
                          Expanded(
                            child: FormBuilderTextField(
                              controller: couponController,
                              name: "coupon",
                              decoration: InputDecoration(
                                filled: true,
                                fillColor: Color(0xE8F3F1F1),
                                label: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Image.asset(
                                      "assets/pngs/badge-discount-alt.png",
                                      height: 24,
                                      width: 24,
                                    ),
                                    SizedBox(width: 6),
                                    Text(
                                      S.of(context).enterPromoCode,
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        color: const Color(0xFFB0B0B0),
                                        fontSize: 16,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),

                          SizedBox(width: 12),

                          /// Apply Button
                          InkWell(
                            onTap: () {
                              if (couponController.text != "") {
                                GlobalFunction.logDebug(couponController.text);
                                ref
                                    .read(applyCouponProvider.notifier)
                                    .applyCoupon(
                                        couponController.text, widget.amount);
                              }else{
                                GlobalFunction.showCustomSnackbar(
                                    message: "Please provide your coupon code",
                                    isSuccess: false);
                              }


                            },
                            child: Container(
                              padding: EdgeInsets.symmetric(
                                  horizontal: 20, vertical: 14),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: Color(0xff0B9AEC),
                                  width: 2,
                                ),
                              ),
                              child: Text(
                                "Apply",
                                style: TextStyle(
                                  fontSize: 14.sp,
                                  color: Color(0xff0B9AEC),
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      Gap(10.h),
                      Text(
                        S.of(context).orderSummary,
                        style: TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 16.sp,
                            height: 1.50),
                      ),
                      Gap(10.h),
                      Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: Column(children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  S.of(context).subtotal,
                                  style: TextStyle(
                                    fontSize: 16.sp,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                CurrencyWidget(
                                  fontSize: 16.sp,
                                  color: Colors.black,
                                  fontWeight: FontWeight.normal,
                                  amount: widget.amount,
                                ),
                              ],
                            ),
                            Gap(15.h),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  S.of(context).cuponDiscount,
                                  style: TextStyle(
                                    fontSize: 16.sp,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                CurrencyWidget(
                                  isDiscount: true,
                                  amount: discount.toStringAsFixed(2),
                                  fontSize: 16.sp,
                                  fontWeight: FontWeight.normal,
                                  color: Colors.red,
                                )
                              ],
                            ),
                            Gap(10.h),
                            DottedLine(),
                            Gap(10.h),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  S.of(context).payableAmount,
                                  style: TextStyle(
                                    fontSize: 16.sp,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                CurrencyWidget(
                                  fontSize: 16.sp,
                                  color: Colors.black,
                                  fontWeight: FontWeight.normal,
                                  amount: (payable < 1)
                                      ? widget.amount
                                      : payable.toStringAsFixed(2),
                                ),
                              ],
                            ),
                          ])),
                      Gap(50.h),
                      Consumer(
                        builder: (context, ref, child) {
                          return TextButton(
                            style: TextButton.styleFrom(
                              backgroundColor: AppColors.primaryColor,
                              foregroundColor: AppColors.whiteColor,
                              padding: EdgeInsets.symmetric(
                                  horizontal: 32.w, vertical: 16.h),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(54.r),
                              ),
                              minimumSize: Size(double.infinity, 60.h),
                            ),
                            onPressed: () async {
                              if (widget.subscriptionType == "single") {
                                ref
                                    .read(courseSubscriptionProvider.notifier)
                                    .singleSubscription(queryParameters: {
                                  'course_id': widget.course?.id.toString(),
                                  "payment_gateway": "hesabe",
                                  "coupon_code": couponController.text,
                                }).then((value) {
                                  if (value.isSuccess == true) {
                                    ref.invalidate(homeControllerProvider);
                                    // save to local storage
                                    Hive.box(AppConstants.appSettingsBox)
                                        .put(AppConstants.hasChoosePlan, true);
                                    Hive.box(AppConstants.appSettingsBox).put(
                                        AppConstants.hasSubscription, true);
                                    GlobalFunction.logDebug(
                                        "Single Subscription");
                                    context.go(Routes.webviewPayment,
                                        extra: value.data);
                                    ref
                                        .read(bottomNavigationIndexProvider
                                            .notifier)
                                        .state = 0;
                                    GlobalFunction.showCustomSnackbar(
                                      message: "Successfully Purchased",
                                      isSuccess: true,
                                    );
                                  } /*else {
                                    context.push(Routes.login);
                                    GlobalFunction.showCustomSnackbar(
                                      message: "Please login first to continue",
                                      isSuccess: false,
                                    );
                                  }*/
                                });
                              }

                              final queryParameters = {
                                "payment_gateway": "hesabe",
                                "plan_id": selectedPlan,
                                "course_id": widget.course?.id,
                                "coupon_code": couponController.text,
                              };
                              final res = await ref
                                  .read(purchasePlanProvider.notifier)
                                  .purchasePlan(queryParameters);
                              if (res.isSuccess == true) {
                                if (context.mounted) {
                                  context.go(Routes.webviewPayment,
                                      extra: res.data);
                                }
                              }
                            },
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  S.of(context).pay,
                                  style: context.textTheme.bodySmall!.copyWith(
                                      fontSize: 16.sp,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.white),
                                ),
                                Gap(5.w),
                                CurrencyWidget(
                                  color: AppColors.whiteColor,
                                  amount: payable == 0
                                      ? widget.amount
                                      : payable.toStringAsFixed(2),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ),
            )
          ],
        ),
      ),
    );
  }

  Padding _headerSection(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16).r,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          InkWell(
            onTap: () {
              context.pop();
            },
            child: Transform(
              alignment: Alignment.center,
              transform: Localizations.localeOf(context).languageCode == 'ar'
                  ? Matrix4.rotationY(math.pi)
                  : Matrix4.identity(),
              child: Padding(
                padding:
                    const EdgeInsets.only(left: 8.0, right: 8.0, bottom: 8.0),
                child: SvgPicture.asset(
                  Assets.svgs.arrowLeft,
                ),
              ),
            ),
          ),
          const Spacer(),
          Assets.pngs.singleSubIcon.image(height: 100.h),
          const Spacer(),
        ],
      ),
    );
  }
}
