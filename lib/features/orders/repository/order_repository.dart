import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/api_endpoints.dart';
import '../../../core/network/dio_client.dart';
import '../../../core/network/error_handler.dart';
import '../../menu/models/cart_item_model.dart';
import '../models/ordered_item_model.dart';
import '../models/ordering_base_model.dart';

class OrderRepository {
  final DioClient _dioClient;
  OrderRepository(this._dioClient);

  /// Fetch default orderTypeId, attendantId, terminalId for this outlet
  Future<OrderingBaseModel> getOrderingBaseData({
    required int outletIdentifier,
  }) async {
    try {
      final response = await _dioClient.dio.get(
        ApiEndpoints.getOrderingBaseData,
        queryParameters: {'outlet_identifier': outletIdentifier},
      );

      final data = response.data;
      if (data is! Map<String, dynamic>) {
        throw "Unexpected response from the server.";
      }
      if (data['error_code'] != '0') {
        throw data['message']?.toString() ??
            'Failed to load ordering base data.';
      }
      return OrderingBaseModel.fromJson(data);
    } on DioException catch (e) {
      throw ApiErrorHandler.getErrorMessages(e);
    } catch (e) {
      if (e is String) rethrow;
      throw 'Something went wrong: $e';
    }
  }

  /// Fetch existing ordered items for a specific table
  Future<List<OrderedItemModel>> getOrderDetails({
    required int outletIdentifier,
    required int tableId,
  }) async {
    try {
      final response = await _dioClient.dio.get(
        ApiEndpoints.getOrderDetails,
        queryParameters: {
          'outlet_identifier': outletIdentifier,
          'type': 1,
          'type_id': tableId,
        },
      );

      final data = response.data;
      if (data is! Map<String, dynamic>) {
        throw 'Unexpected resposne from the server.';
      }
      if (data['error_code'] != '0') {
        throw data['message']?.toString() ?? 'Failed to load details.';
      }

      final List<dynamic> rawOrders = data['data']?['orders'] ?? [];
      return rawOrders
          .map(
            (json) => OrderedItemModel.fromJson(json as Map<String, dynamic>),
          )
          .toList();
    } on DioException catch (e) {
      throw ApiErrorHandler.getErrorMessages(e);
    } catch (e) {
      if (e is String) rethrow;
      throw 'Something went Wrong: $e';
    }
  }

  /// Send cart items to the backend to place an order
  Future<String> placeOrder({
    required int outletIdentifier,
    required int tableId,
    required int cover,
    required OrderingBaseModel baseData,
    required List<CartItemModel> cartItems,
    int? attendantId,
  }) async {
    try {
      final payload = {
        'outlet_identifier': outletIdentifier,
        'terminal_id': baseData.terminalId,
        'table_id': tableId,
        'take_away_uid': null,
        'room_id': 0,
        'cover': cover > 0 ? cover : 1,
        'attendant_id': attendantId ?? baseData.attendantId,
        'guest_id': 0,
        'company_id': 0,
        'order_type_id': baseData.orderTypeId,
        'nc_authority_id': 0,
        'kot_number': 0,
        'registration_guest_id': 0,
        'take_away_cover': 0,
        'take_away_attendant_id': 0,
        'is_delivery': false,
        'delivery_person_id': 0,
        'delivery_address': null,
        'delivery_order_number': null,
        'membership_id': null,
        'guest_name': null,
        'items': cartItems.map((cartItem) {
          final item = cartItem.item;
          return {
            'outlet_identifier': outletIdentifier,
            'menu_id': item.menuId,
            'menu_name': item.menuName,
            'kot_group_id': item.kotGroupId,
            'kot_group_name': item.kotGroupName,
            'rate': item.rate,
            'quantity': cartItem.quantity.toDouble(),
            'tax_structure_id': item.taxStructureId,
            'is_discount_allowed': item.isDiscountAllowed,
            'is_nc_allowed': item.isNcAllowed,
            'is_supplement': item.isSupplement,
            'is_combo_menu': item.isComboMenu,
            'cost_percentage': 0,
            'combo_items': [],
            'kitchen_id': 0,
            'menu_group_id': 0,
            'open_item_name': '',
            'kitchen_note': '',
          };
        }).toList(),
      };

      final response = await _dioClient.dio.post(
        ApiEndpoints.orderItem,
        data: payload,
      );

      final data = response.data;
      if (data is! Map<String, dynamic>) {
        throw 'Unexpected response from the server.';
      }
      if (data['error_code'] != '0') {
        throw data['message']?.toString() ?? 'Failed to place order.';
      }

      return data['message']?.toString() ?? 'Order placed sucessfully!.';
    } on DioException catch (e) {
      throw ApiErrorHandler.getErrorMessages(e);
    } catch (e) {
      if (e is String) rethrow;
      throw 'Something went wrong: $e';
    }
  }
}

final orderRepositoryProvider = Provider<OrderRepository>((ref) {
  return OrderRepository(ref.watch(dioClientProvider));
});
