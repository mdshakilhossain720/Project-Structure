/*
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lms/features/iap/logic/iap_controller.dart';

import '../home/models/home_model/course.dart';



class PurchaseScreen extends ConsumerWidget {
  final Course course;

  const PurchaseScreen({super.key, required this.course});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final iapState = ref.watch(iapControllerProvider);


    return Scaffold(
      appBar: AppBar(title: Text(course.title.toString())),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Text(course.description, style: const TextStyle(fontSize: 16)),
            // const SizedBox(height: 24),
            // if (iapState.isLoading)
            //   const Center(child: CircularProgressIndicator()),
            // if (!iapState.isLoading && iapState.error != null)
            //   Text(iapState.error!, style: const TextStyle(color: Colors.red)),
            // if (!iapState.isLoading && iapState.purchasePending)
            //   const Center(child: CircularProgressIndicator()),
            // const Spacer(),
            // ElevatedButton(
            //   onPressed: iapState.isLoading || iapState.purchasePending
            //       ? null
            //       : () => iapController.buyCourse(course.iapProductId),
            //   child: const Text("Enroll Now"),
            // ),
            // const SizedBox(height: 16),
            // if (iapState.purchaseDetails != null)
            //   const Text(
            //     "✅ Purchase successful! You now have access to the course.",
            //     style: TextStyle(color: Colors.green),
            //   ),

            if (iapState.isLoading) const CircularProgressIndicator(),
            if (iapState.error != null)
              Text(iapState.error!, style: const TextStyle(color: Colors.red)),
            if (iapState.successMessage != null)
              Text(iapState.successMessage!,
                  style: const TextStyle(color: Colors.green)),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: iapState.purchasePending
                  ? null
                  : () {
                      // Step 1: Call buyCourse with productId
                      ref
                          .read(iapControllerProvider.notifier)
                          .buyCourse(course.priceToken.toString());
                    },
              child: Text(
                  iapState.purchasePending ? 'Processing...' : 'Buy Course'),
            ),
          ],
        ),
      ),
    );
  }
}
*/
