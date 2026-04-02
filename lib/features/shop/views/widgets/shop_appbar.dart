import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:lms/core/constants/app_colors.dart';
import 'package:lms/core/utils/extensions.dart';
import 'package:lms/core/widgets/shop_appBar_with_BG.dart';
import 'package:lms/features/shop/logic/providers.dart';
import 'package:lms/features/shop/logic/shop_controller.dart';

import '../../../../generated/l10n.dart';

class ShopAppbar extends ConsumerWidget {
  const ShopAppbar({
    super.key,
  });
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedCategoryId = ref.watch(selectedCategoryIdProvider);
    return ShopAppbarWithBg(
      title: S.of(context).shop,
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: ref.watch(categoryListProvider).when(
              data: (list) {
                return list == null
                    ? const Center(
                        child: Text("No Data Found"),
                      )
                    : Row(
                        children: [
                          // Initial "All products" chip which sets selectedCategoryId to null
                          Row(
                            children: [
                              InkWell(
                                onTap: () {
                                  ref
                                      .read(selectedCategoryIdProvider.notifier)
                                      .state = null;
                                },
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                          horizontal: 16, vertical: 10)
                                      .r,
                                  decoration: BoxDecoration(
                                    color: selectedCategoryId == null
                                        ? context.isDarkMode
                                            ? AppColors.darkScaffoldColor
                                            : Colors.white
                                        : Colors.transparent,
                                    borderRadius: BorderRadius.circular(32).r,
                                  ),
                                  child: Text(
                                    // Using a simple label here; replace with a localized key if preferred
                                    'All products',
                                    style: TextStyle(
                                      fontSize: 16.sp,
                                      fontWeight: FontWeight.w500,
                                      color: selectedCategoryId == null
                                          ? AppColors.primaryLightColor
                                          : Colors.white,
                                    ),
                                  ),
                                ),
                              ),
                              Text(
                                "|",
                                style: TextStyle(
                                  fontSize: 18.sp,
                                  color: AppColors.primaryColor.withAlpha(128),
                                ),
                              ),
                            ],
                          ),
                          // ...existing code for category chips...
                          ...List.generate(
                            list.length,
                            (index) => Row(
                              children: [
                                InkWell(
                                  onTap: () {
                                    ref
                                        .read(selectedCategoryIdProvider.notifier)
                                        .state = list[index].id;
                                  },
                                  child: Container(
                                    // margin: const EdgeInsets.symmetric(horizontal: 5).r,
                                    padding: const EdgeInsets.symmetric(
                                            horizontal: 16, vertical: 10)
                                        .r,
                                    decoration: BoxDecoration(
                                      color: list[index].id == selectedCategoryId
                                          ? context.isDarkMode
                                              ? AppColors.darkScaffoldColor
                                              : Colors.white
                                          : Colors.transparent,
                                      borderRadius: BorderRadius.circular(32).r,
                                    ),
                                    child: Text(
                                      list[index].name ?? '',
                                      style: TextStyle(
                                        fontSize: 16.sp,
                                        fontWeight: FontWeight.w500,
                                        color: list[index].id == selectedCategoryId
                                            ? AppColors.primaryLightColor
                                            : Colors.white,
                                      ),
                                    ),
                                  ),
                                ),
                                Text(
                                  "|",
                                  style: TextStyle(
                                    fontSize: 18.sp,
                                    color: AppColors.primaryColor.withAlpha(128),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      );
              },
              error: (error, stack) => Text("Error: $error"),
              loading: () => const CircularProgressIndicator(),
            ),
      ),
    );
  }
}
