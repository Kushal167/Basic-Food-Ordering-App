// ignore_for_file: public_member_api_docs, sort_constructors_first
import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/api_endpoints.dart';
import '../../../core/network/dio_client.dart';
import '../../../core/network/error_handler.dart';
import '../models/outlet_model.dart';
import '../models/table_model.dart';

class TablesRepository {
  final DioClient _dioClient;

  TablesRepository({required DioClient dioClient}) : _dioClient = dioClient;

  // Fetching outlets for the dropdown
  Future<List<OutletModel>> getOutlets() async {
    try {
      final response = await _dioClient.dio.get(
        ApiEndpoints.takeOrderOutletList,
      );

      final data = response.data;
      if (data is! Map<String, dynamic>) {
        throw "Unexpected response from the server.";
      }
      if (data["error_code"] != '0') {
        throw data["message"]?.toString() ?? 'Failed to load outlets.';
      }

      final List<dynamic> rawList = data['data']?['outlet_status'] ?? [];
      return rawList
          .map((json) => OutletModel.fromJson(json as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      throw ApiErrorHandler.getErrorMessages(e);
    } catch (e) {
      if (e is String) rethrow;
      throw 'Something went Wrong: $e';
    }
  }

  // Fetching tables of selected outlet
  Future<List<TableModel>> getTables({required int outletIdentifier}) async {
    try {
      final response = await _dioClient.dio.get(
        ApiEndpoints.listTableOrRoom,
        queryParameters: {'outlet_identifier': outletIdentifier},
      );

      final data = response.data;
      if (data is! Map<String, dynamic>) {
        throw 'Unexpected response from the server.';
      }
      if (data["error_code"] != '0') {
        throw data["message"]?.toString() ?? 'Failed to load tables.';
      }

      final List<dynamic> rawList = data['data']?['item'] ?? [];
      return rawList
          .map((json) => TableModel.fromJson(json as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      throw ApiErrorHandler.getErrorMessages(e);
    } catch (e) {
      if (e is String) rethrow;
      throw 'Something went wrong: $e';
    }
  }
}

final tablesRepositoryProvider = Provider<TablesRepository>((ref) {
  return TablesRepository(dioClient: ref.watch(dioClientProvider));
});
