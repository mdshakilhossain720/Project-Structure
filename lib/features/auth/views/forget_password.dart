import 'package:flutter/material.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:form_builder_validators/form_builder_validators.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:lms/core/utils/global_function.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/navigation/app_router.dart';
import '../../../core/widgets/common_appBar_with_BG.dart';
import '../../../core/widgets/custom_button.dart';
import '../../../gen/assets.gen.dart';
import '../../../generated/l10n.dart';
import '../logic/auth_controller.dart';

class ForgetPasswordScreen extends ConsumerStatefulWidget {
  const ForgetPasswordScreen({super.key});

  @override
  ConsumerState<ForgetPasswordScreen> createState() =>
      _ForgetPasswordScreenState();
}

class _ForgetPasswordScreenState extends ConsumerState<ForgetPasswordScreen> {
  final _formKey = GlobalKey<FormBuilderState>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        body: Column(
      children: [
        GlobalFunction.appBar(context, "Forgot Password"),
        Gap(50.h),
        Padding(
          padding: const EdgeInsets.all(18.0),
          child: FormBuilder(
              key: _formKey,
              child: Column(
                children: [
                  FormBuilderTextField(
                    name: "phone",
                    keyboardType: TextInputType.phone,
                    decoration: InputDecoration(
                      label: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(S.of(context).phone),
                          Gap(6.w),
                          SvgPicture.asset(
                            Assets.svgs.star,
                            height: 8.r,
                          )
                        ],
                      ),
                    ),
                    validator: FormBuilderValidators.compose([
                      FormBuilderValidators.required(),
                      FormBuilderValidators.numeric(),
                    ]),
                  ),
                  Gap(50),
                  Consumer(
                    builder: (context, ref, child) {
                      final loading = ref.watch(forgetPasswordProvider);
                      return loading
                          ? const Center(
                              child: CircularProgressIndicator(),
                            )
                          : CustomButton(
                              title: S.of(context).proceedNext,
                              backgroundColor: AppColors.primaryColor,
                              foregroundColor: AppColors.whiteColor,
                              onPressed: () async {
                                if (_formKey.currentState!.saveAndValidate()) {
                                  await ref
                                      .read(forgetPasswordProvider.notifier)
                                      .resetPassword(
                                        phone: _formKey.currentState!
                                            .fields['phone']!.value,
                                      )
                                      .then((value) {
                                    GlobalFunction.logDebug(value!.data);
                                    context.go(Routes.otpScreen, extra: {
                                      'isParentLogin': false,
                                      'otpCode': "",
                                      'phoneNumber': _formKey
                                          .currentState!.fields['phone']!.value
                                          .toString(),
                                      'forgetPassword': true
                                    });
                                  });
                                }
                              },
                            );
                    },
                  ),
                ],
              )),
        )
      ],
    ));
  }
}
