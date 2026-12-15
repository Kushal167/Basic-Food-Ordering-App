import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/bill_summary_model.dart';
import '../models/generated_bill_model.dart';
import '../repository/payment_repository.dart';

class PaymentState {
  final bool isLoading;
  final bool isPaying;
  final BillSummaryModel? billSummary;
  final GeneratedBillModel? generatedBill;
  final String? errorMessage;
  final String? successMessage;

  const PaymentState({
    this.isLoading = false,
    this.isPaying = false,
    this.billSummary,
    this.generatedBill,
    this.errorMessage,
    this.successMessage,
  });

  PaymentState copyWith({
    bool? isLoading,
    bool? isPaying,
    BillSummaryModel? billSummary,
    GeneratedBillModel? generatedBill,
    String? errorMessage,
    String? successMessage,
  }) {
    return PaymentState(
      isLoading: isLoading ?? this.isLoading,
      isPaying: isPaying ?? this.isPaying,
      billSummary: billSummary ?? this.billSummary,
      generatedBill: generatedBill,
      errorMessage: errorMessage,
      successMessage: successMessage,
    );
  }
}

class PaymentNotifier extends StateNotifier<PaymentState> {
  final PaymentRepository _paymentRepository;

  PaymentNotifier(this._paymentRepository) : super(const PaymentState());

  /// Reset previous bill & calculate current table's bill via PrepareBill
  Future<void> prepareBill({
    required int outletIdentifier,
    required int tableId,
  }) async {
    state = const PaymentState(isLoading: true);
    try {
      final summary = await _paymentRepository.prepareBill(
        outletIdentifier: outletIdentifier,
        tableId: tableId,
      );
      state = state.copyWith(isLoading: false, billSummary: summary);
    } catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: e.toString());
    }
  }

  /// Settle bill in Cash via GenerateBill (clears the table); returns true on success
  Future<bool> payCash({
    required int outletIdentifier,
    required int tableId,
    required int terminalId,
  }) async {
    final bill = state.billSummary;
    if (bill == null) return false;

    state = state.copyWith(
      isPaying: true,
      errorMessage: null,
      successMessage: null,
    );

    try {
      final generatedBill = await _paymentRepository.generateBill(
        outletIdentifier: outletIdentifier,
        tableId: tableId,
        terminalId: terminalId,
        billSplitId: bill.billSplitId,
        grandTotal: bill.grandTotal,
      );

      state = state.copyWith(
        isPaying: false,
        generatedBill: generatedBill,
        successMessage: 'Payment successful! Bill #${generatedBill.billNumber}',
      );
      return true;
    } catch (e) {
      state = state.copyWith(isPaying: false, errorMessage: e.toString());
      return false;
    }
  }
}

final paymentProvider = StateNotifierProvider<PaymentNotifier, PaymentState>((
  ref,
) {
  final repository = ref.watch(paymentRepositoryProvider);
  return PaymentNotifier(repository);
});
