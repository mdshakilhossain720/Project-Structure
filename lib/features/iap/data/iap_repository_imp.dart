import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lms/core/constants/app_constants.dart';
import 'package:lms/features/iap/data/iap_repository.dart';
import 'package:lms/utils/api_client.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'iap_repository_imp.g.dart';

@riverpod
IapRepositoryImp iapRepositoryImp(ref) {
  return IapRepositoryImp(ref);
}

class IapRepositoryImp implements IapRepository {
  final Ref ref;
  IapRepositoryImp(this.ref);

  @override
  Future<Response> verifyPurchase({required Map<String, dynamic> data}) {
    return ref
        .read(apiClientProvider)
        .post(AppConstants.verifyPurchase, data: data);
  }
}
