// ignore_for_file: public_member_api_docs, sort_constructors_first
import 'package:flutter/material.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lms/core/navigation/app_router.dart';

import '../../../core/utils/global_function.dart';

class WebPayementScreen extends ConsumerStatefulWidget {
  final String paymentUrl;
  const WebPayementScreen({
    super.key,
    required this.paymentUrl,
  });

  @override
  ConsumerState<WebPayementScreen> createState() => _WebPayementScreenState();
}

class _WebPayementScreenState extends ConsumerState<WebPayementScreen> {
  late InAppWebViewController _webViewController;
  bool _isLoading = true;
  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      child: Scaffold(
        appBar: AppBar(
          leading: IconButton(
            onPressed: () {
              _buildRouting(isSuccess: false);
            },
            icon: const Icon(Icons.arrow_back),
          ),
        ),
        body: Stack(
          children: [
            InAppWebView(
              initialUrlRequest: URLRequest(url: WebUri(widget.paymentUrl)),
              onWebViewCreated: (controller) {
                _webViewController = controller;
              },
              onLoadStart: (controller, url) {
                final String onLoadUrl = url.toString();
                GlobalFunction.logDebug("loadurl $onLoadUrl");
                if (onLoadUrl.trim().contains('/success')) {
                  _buildRouting(isSuccess: true);

                  // _buildPaymentDoneDialog();
                } else if (onLoadUrl.contains('/cancel')) {
                  _buildRouting(isSuccess: false);
                }
                setState(() {
                  _isLoading = true;
                });
              },
              onLoadStop: (controller, url) {
                setState(() {
                  _isLoading = false;
                });
              },
            ),
            if (_isLoading)
              const Center(
                child: CircularProgressIndicator(),
              ),
          ],
        ),
      ),
    );
  }

  _buildRouting({required bool isSuccess}) {
    // if (widget.webPaymentScreenAr.orderId != null) {
    //   final data = ref.refresh(
    //       orderDetailsControllerProvider(widget.webPaymentScreenAr.orderId!));
    //   debugPrint(data.toString());
    //   context.nav.pop();
    // } else {
    //   context.nav.pushNamedAndRemoveUntil(
    //       Routes.getCoreRouteName(AppConstants.appServiceName),
    //       (route) => false);
    // }

    context.go(Routes.paymentResult, extra: isSuccess);
  }

  // Future _buildPaymentDoneDialog() {
  //   return showDialog(
  //     context: context,
  //     // GlobalFunction.scaffoldMessengerKey.currentState!.context,
  //     builder: (_) => CustomDialog(
  //       title: S.of(context).paymentSuccess,
  //       des: S.of(context).paymentSuccessDes,
  //       assetName: "assets/svgs/done_icon.svg",
  //       buttonText: S.of(context).close,
  //       callback: () {
  //         context.pop();
  //       },
  //     ),
  //   );
  // }

  // Future _buildPaymentDoneDialog() {
  //   return GlobalFunction.showSafeDialog(
  //     //  fallbackContext: context,
  //     builder: (_) => CustomDialog(
  //       title: S.of(context).paymentSuccess,
  //       des: S.of(context).paymentSuccessDes,
  //       assetName: "assets/svgs/done_icon.svg",
  //       buttonText: S.of(context).close,
  //       callback: () {
  //         Navigator.of(context).pop();
  //       },
  //     ),
  //   );
  // }

  // Future _buildPaymentFailedDialog() {
  //   return showDialog(
  //     context: context,
  //     // GlobalFunction.scaffoldMessengerKey.currentState!.context,
  //     builder: (_) => CustomDialog(
  //       title: S.of(context).paymentFailed,
  //       des: S.of(context).paymentFailedDes,
  //       assetName: "assets/svgs/cancel_icon.svg",
  //       buttonText: S.of(context).close,
  //       callback: () {
  //         context.pop();
  //       },
  //     ),
  //   );
  // }
}

class WebPaymentScreenArg {
  final String paymentUrl;
  WebPaymentScreenArg({
    required this.paymentUrl,
  });
}
