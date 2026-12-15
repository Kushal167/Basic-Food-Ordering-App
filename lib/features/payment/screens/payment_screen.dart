import 'package:basic/features/payment/providers/paymennt_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/widgets/custom_app_bar.dart';
import '../../orders/providers/order_provider.dart';
import '../../tables/models/table_model.dart';
import '../../tables/providers/tables_provider.dart';

// import '../providers/payment_provider.dart';

class PaymentScreen extends ConsumerStatefulWidget {
  final TableModel table;

  const PaymentScreen({super.key, required this.table});

  @override
  ConsumerState<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends ConsumerState<PaymentScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      final outletId = ref.read(tablesProvider).selectedOutlet?.identifier ?? 0;
      ref
          .read(paymentProvider.notifier)
          .prepareBill(
            outletIdentifier: outletId,
            tableId: widget.table.tableId,
          );
    });
  }

  Future<void> _confirmAndPay() async {
    final outletId = ref.read(tablesProvider).selectedOutlet?.identifier ?? 0;
    final terminalId = ref.read(orderProvider).baseData?.terminalId ?? 0;

    final paid = await ref
        .read(paymentProvider.notifier)
        .payCash(
          outletIdentifier: outletId,
          tableId: widget.table.tableId,
          terminalId: terminalId,
        );

    if (paid && mounted) {
      // Refresh tables so this table turns back to Green (Free)
      // await ref.read(tablesProvider.notifier).refreshTables();
      // if (mounted) {
      //   Navigator.popUntil(context, ModalRoute.withName('/tables'));
      // }
      ref.read(tablesProvider.notifier).refreshTables();
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(paymentProvider);
    final bill = state.billSummary;

    ref.listen<PaymentState>(paymentProvider, (previous, next) {
      if (next.errorMessage != null &&
          next.errorMessage != previous?.errorMessage) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(next.errorMessage!),
            backgroundColor: AppColors.error,
          ),
        );
      }
      if (next.successMessage != null &&
          next.successMessage != previous?.successMessage) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(next.successMessage!),
            backgroundColor: AppColors.sucess,
          ),
        );
      }
    });

    if (state.generatedBill != null) {
      final receipt = state.generatedBill!;
      return Scaffold(
        backgroundColor: AppColors.background,
        appBar: CustomAppBar(title: 'Bill #${receipt.billNumber}'),
        body: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Expanded(
                child: Card(
                  color: AppColors.surface,
                  child: ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      Text(
                        receipt.outletName,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Bill No: ${receipt.billNumber}\n'
                        'Transaction time: ${receipt.billedDate}\n Billed time: ${receipt.billedTime}\n'
                        'Payment: ${receipt.paymentMode}',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 13,
                        ),
                      ),
                      const Divider(height: 24),
                      ...receipt.items.map(
                        (item) => Padding(
                          padding: const EdgeInsets.symmetric(vertical: 4),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Text(
                                  '${item.quantity.toInt()}x ${item.itemName}',
                                ),
                              ),
                              Text('Rs. ${item.value.toStringAsFixed(2)}'),
                            ],
                          ),
                        ),
                      ),
                      const Divider(height: 24),
                      _row('Subtotal', receipt.subTotal),
                      _row('Discount', receipt.discount),
                      _row('VAT / Tax', receipt.vatAmount),
                      const Divider(height: 16),
                      _row('Grand Total', receipt.grandTotal, isBold: true),
                      // if (receipt.inWords.isNotEmpty) ...[
                      //   const SizedBox(height: 12),
                      //   Text(
                      //     receipt.inWords,
                      //     style: const TextStyle(
                      //       fontSize: 12,
                      //       fontStyle: FontStyle.italic,
                      //       color: AppColors.textSecondary,
                      //     ),
                      //   ),
                      // ],
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                  ),
                  onPressed: () {
                    Navigator.popUntil(context, ModalRoute.withName('/tables'));
                  },
                  child: const Text(
                    'Done - Back to Tables',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: CustomAppBar(title: 'Pay • ${widget.table.tableName}'),
      body: state.isLoading
          ? const Center(child: CircularProgressIndicator())
          : bill == null
          ? const Center(child: Text('Could not load bill summary.'))
          : Padding(
              padding: const EdgeInsets.all(15),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Card(
                    color: AppColors.surface,
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        children: [
                          _row('Subtotal', bill.subTotal),
                          const SizedBox(height: 8),
                          _row('Discount', bill.discount),
                          const SizedBox(height: 8),
                          _row('Tax / Service', bill.totalTax),
                          const Divider(height: 24),
                          _row('Grand Total', bill.grandTotal, isBold: true),
                        ],
                      ),
                    ),
                  ),
                  const Spacer(),
                  SizedBox(
                    height: 52,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.sucess,
                        foregroundColor: Colors.white,
                      ),
                      onPressed: state.isPaying ? null : _confirmAndPay,
                      child: state.isPaying
                          ? const SizedBox(
                              height: 22,
                              width: 22,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.5,
                                color: Colors.white,
                              ),
                            )
                          : Text(
                              'Pay Cash (Rs. ${bill.grandTotal.toStringAsFixed(2)})',
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  Widget _row(String label, double amount, {bool isBold = false}) {
    final style = TextStyle(
      fontSize: isBold ? 18 : 15,
      fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
      color: isBold ? AppColors.primary : AppColors.textPrimary,
    );
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: style),
        Text('Rs. ${amount.toStringAsFixed(2)}', style: style),
      ],
    );
  }
}
