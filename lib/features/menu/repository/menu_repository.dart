// ignore_for_file: public_member_api_docs, sort_constructors_first
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/api_endpoints.dart';
import '../../../core/network/dio_client.dart';
import '../../../core/network/error_handler.dart';
import '../models/menu_item_model.dart';

class MenuRepository {
  final DioClient _dioClient;

  MenuRepository(this._dioClient);

  Future<List<MenuItemModel>> getMenuItems({
    required int outletIdentifier,
  }) async {
    try {
      final response = await _dioClient.dio.get(
        ApiEndpoints.getTouchOrderMenuItems,
        queryParameters: {
          'outlet_identifier': outletIdentifier,
          'company_id': 0,
          'menu_category_id': 0,
        },
      );

      final data = response.data;
      if (data is! Map<String, dynamic>) {
        throw 'Unexpected response from the server.';
      }
      if (data["error_code"] != '0') {
        throw data['message']?.toString() ?? 'Failed to load menu items.';
      }

      final List<dynamic> rawList = data['data']?['menu_list'] ?? [];
      return rawList
          .map((json) => MenuItemModel.fromJson(json as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      throw ApiErrorHandler.getErrorMessages(e);
    } catch (e) {
      if (e is String) rethrow;
      throw 'Something went wrong: $e';
    }
  }
}

final menuRepositoryProvider = Provider<MenuRepository>((ref) {
  return MenuRepository(ref.watch(dioClientProvider));
});
