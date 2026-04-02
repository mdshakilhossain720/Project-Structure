import 'package:dio/dio.dart';

abstract class IapRepository {
  Future<Response> verifyPurchase({required Map<String, dynamic> data});
}
