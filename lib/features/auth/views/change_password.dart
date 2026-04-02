import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:form_builder_validators/form_builder_validators.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/navigation/app_router.dart';
import '../../../core/utils/global_function.dart';
import '../../../core/widgets/custom_button.dart';
import '../../../gen/assets.gen.dart';
import '../../../generated/l10n.dart';
import '../logic/auth_controller.dart';

class ChangePasswordScreen extends ConsumerStatefulWidget {
  const ChangePasswordScreen({super.key});

  @override
  ConsumerState<ChangePasswordScreen> createState() =>
      _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends ConsumerState<ChangePasswordScreen> {
  final _formKey = GlobalKey<FormBuilderState>();
  bool _isPasswordVisible = false;
  bool _isConfirmPasswordVisible = false;
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          GlobalFunction.appBar(context, "Change Password"),
          Gap(50.h),
          Padding(
            padding: const EdgeInsets.all(18.0),
            child: FormBuilder(
                key: _formKey,
                child: Column(
                  children: [
                    FormBuilderTextField(
                      name: "password",
                      obscureText: !_isPasswordVisible,
                      decoration: InputDecoration(
                        label: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(S.of(context).password),
                            Gap(6.w),
                            SvgPicture.asset(
                              Assets.svgs.star,
                              height: 8.r,
                            )
                          ],
                        ),
                        suffixIcon: IconButton(
                          icon: Icon(
                            _isPasswordVisible
                                ? Icons.visibility
                                : Icons.visibility_off,
                            color: AppColors.primaryColor,
                          ),
                          onPressed: () {
                            setState(() {
                              _isPasswordVisible = !_isPasswordVisible;
                            });
                          },
                        ),

                      ),
                      validator: FormBuilderValidators.compose([
                        FormBuilderValidators.required(),
                        FormBuilderValidators.minLength(8),
                      ]),
                    ),
                    Gap(20),
                    FormBuilderTextField(
                      name: "confirmpassword",
                      obscureText: !_isConfirmPasswordVisible,
                      decoration: InputDecoration(
                        label: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(S.of(context).confirmPassword),
                            Gap(6.w),
                            SvgPicture.asset(
                              Assets.svgs.star,
                              height: 8.r,
                            )
                          ],
                        ),
                        suffixIcon: IconButton(
                          icon: Icon(
                            _isConfirmPasswordVisible
                                ? Icons.visibility
                                : Icons.visibility_off,
                            color: AppColors.primaryColor,
                          ),
                          onPressed: () {
                            setState(() {
                              _isConfirmPasswordVisible = !_isConfirmPasswordVisible;
                            });
                          },
                        ),
                      ),
                      validator: FormBuilderValidators.compose([
                        FormBuilderValidators.required(),
                        FormBuilderValidators.minLength(8),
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
                          title: S.of(context).confirmPassword,
                          backgroundColor: AppColors.primaryColor,
                          foregroundColor: AppColors.whiteColor,
                          onPressed: () async {
                            if (_formKey.currentState!.saveAndValidate()) {
                              await ref
                                  .read(forgetPasswordProvider.notifier)
                                  .updatePassword(
                                password: _formKey
                                    .currentState!.fields['password']!.value,
                                confirmPassword: _formKey
                                    .currentState!.fields['confirmpassword']!.value,
                              )
                                  .then((value) {
                                GlobalFunction.logDebug(value!.message);
                                context.go(Routes.login);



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
      ),
    );
  }
}
