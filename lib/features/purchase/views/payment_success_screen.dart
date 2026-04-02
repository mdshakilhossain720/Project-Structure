import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/svg.dart';
import 'package:go_router/go_router.dart';
import 'package:hive_flutter/adapters.dart';
import 'package:lms/core/constants/app_colors.dart';
import 'package:lms/core/navigation/app_router.dart';
import 'package:lms/core/utils/global_function.dart';
import 'package:lms/core/widgets/custom_button.dart';
import 'package:lms/generated/l10n.dart';

import '../../../core/constants/app_constants.dart';
import '../../home/logic/home_controller.dart';

class PaymentResultScreen extends ConsumerWidget {
  final bool isSuccess;

  PaymentResultScreen({
    super.key,
    required this.isSuccess,
  });

  void _navigateToDashboard(BuildContext context, WidgetRef ref) {
    Box appSettings = Hive.box(AppConstants.appSettingsBox);
    bool hasChoosePlan =
        appSettings.get(AppConstants.hasChoosePlan, defaultValue: false);
    GlobalFunction.logDebug("Has Choose Plan : ${hasChoosePlan.toString()}");
    bool hasSubscription =
        appSettings.get(AppConstants.hasSubscription, defaultValue: false);
    GlobalFunction.logDebug("Has SUBSCRIPTION : ${hasSubscription.toString()}");
    ref.invalidate(homeControllerProvider);

    if (!isSuccess) {
      if (!hasChoosePlan || !hasSubscription) {
        context.go(Routes.academicInfo);
      }
      else{
        context.go(Routes.dashboard);
      }
    } else {
      Hive.box(AppConstants.appSettingsBox).put(AppConstants.hasChoosePlan, true);
      Hive.box(AppConstants.appSettingsBox).put(AppConstants.hasSubscription, true);
      context.go(Routes.dashboard);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final title =
        isSuccess ? S.of(context).paymentSuccess : S.of(context).paymentFailed;

    final description = isSuccess
        ? S.of(context).paymentSuccessDes
        : S.of(context).paymentFailedDes;

    final assetPath =
        isSuccess ? "assets/svgs/done_icon.svg" : "assets/svgs/cancel_icon.svg";

    final color = isSuccess ? AppColors.primaryColor : AppColors.errorColor;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.primaryColor,
        // title: Text(title),
        centerTitle: true,
        // backgroundColor: color,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SvgPicture.asset(
                assetPath, // Change to PNG if needed
                height: 120,
                // color: color,
                // // colorFilter: ColorFilter.mode(color, BlendMode.colorBurn),
              ),
              const SizedBox(height: 30),
              Text(
                title,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      color: color,
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: 24),
              Text(
                description,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 50),
              Card(
                child: CustomButton(
                    title: (isSuccess)
                        ? S.of(context).goToHome
                        : S.of(context).tryAgain,
                    onPressed: () => _navigateToDashboard(context, ref)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
