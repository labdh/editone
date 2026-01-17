import 'package:core/constants/endpoints.dart';
import 'package:core/core.dart';
import 'package:core/enums/store_product_enum.dart';
import 'package:core/models/store_product.dart';
import 'package:flutter/foundation.dart';
import 'package:get_it/get_it.dart';

HttpClient httpClient = GetIt.instance<HttpClient>();

Future<List<StoreProductDTO>> fetchProductsRequest(PaymentGateway paymentGateway) async {
  final path = '$reelApiPrefix$apiPrefix$v1Prefix$subscriptionPrefix/products';
  final response = await httpClient.get(
    path,
    parameters: {'paymentGateway': paymentGateway.name},
    maxAttempts: 3,
  );
  List<dynamic> data = response != null ? response as List<dynamic> : List.empty();
  Future<List<StoreProductDTO>> storeProductDTOList =
      compute((data) => data.map((e) => StoreProductDTO.fromJson(e as Map<String, dynamic>)).toList(), data);
  return storeProductDTOList;
}
