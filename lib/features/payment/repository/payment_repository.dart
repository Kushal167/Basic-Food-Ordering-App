import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/api_endpoints.dart';
import '../../../core/network/dio_client.dart';
import '../../../core/network/error_handler.dart';
import '../models/bill_summary_model.dart';
import '../models/generated_bill_model.dart';

class PaymentRepository {
  final DioClient _dioClient;

  PaymentRepository(this._dioClient);

  /// 1. Calculate final bill (single PrepareBill call)
  Future<BillSummaryModel> prepareBill({
    required int outletIdentifier,
    required int tableId,
  }) async {
    try {
      final response = await _dioClient.dio.post(
        ApiEndpoints.prepareBill,
        data: {
          'outlet_identifier': outletIdentifier,
          'table_id': tableId,
          'take_away_uid': null,
          'room_id': 0,
          'should_split_on_menu_type_by_force': false,
        },
      );

      final data = response.data;
      if (data is! Map<String, dynamic>) {
        throw 'Unexpected response from the server.';
      }
      if (data['error_code'] != '0') {
        throw data['message']?.toString() ?? 'Failed to prepare bill.';
      }

      final summary = BillSummaryModel.fromJson(data);
      return BillSummaryModel(
        billSplitId: summary.billSplitId,
        subTotal: summary.subTotal,
        discount: summary.discount,
        totalTax: summary.totalTax,
        grandTotal: double.parse(summary.grandTotal.toStringAsFixed(2)),
      );
    } on DioException catch (e) {
      throw ApiErrorHandler.getErrorMessages(e);
    } catch (e) {
      if (e is String) rethrow;
      throw 'Something went wrong: $e';
    }
  }

  /// 2. Settle bill in Cash & clear the table
  Future<GeneratedBillModel> generateBill({
    required int outletIdentifier,
    required int tableId,
    required int terminalId,
    required int billSplitId,
    required double grandTotal,
  }) async {
    try {
      final payload = {
        'outlet_identifier': outletIdentifier,
        'table_id': tableId,
        'take_away_uid': null,
        'room_id': 0,
        'bill_split_id': billSplitId,
        'generate_abb_invoice': true,
        'terminal_id': terminalId,
        'items': [
          {
            'static_settlement_option_id': 1, // 1 = Cash
            'card_type_id': 0,
            'card_number': '',
            'card_expiry_date': null,
            'authorized_by': '',
            'cheque_number': '',
            'cheque_date': null,
            'bank_name': '',
            'branch_name': '',
            'bill_settlement_amount': grandTotal,
            'tip_amount': 0.0,
            'receivable_profile_id': 0,
            'registration_id': 0,
            'registration_guest_id': 0,
            'remarks': 'Cash payment',
            'void_bill_reason_id': 0,
            'wallet_ref_transaction_date': null,
            'wallet_ref_number': null,
          },
        ],
      };

      final response = await _dioClient.dio.post(
        ApiEndpoints.generateBill,
        data: payload,
      );

      final data = response.data;
      if (data is! Map<String, dynamic>) {
        throw 'Unexpected response from the server.';
      }
      if (data['error_code'] != '0') {
        throw data['message']?.toString() ?? 'Failed to generate bill.';
      }

      return GeneratedBillModel.fromJson(data);
    } on DioException catch (e) {
      throw ApiErrorHandler.getErrorMessages(e);
    } catch (e) {
      if (e is String) rethrow;
      throw 'Something went wrong: $e';
    }
  }
}

final paymentRepositoryProvider = Provider<PaymentRepository>((ref) {
  return PaymentRepository(ref.watch(dioClientProvider));
});
