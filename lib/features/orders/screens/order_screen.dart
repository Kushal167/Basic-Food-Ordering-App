import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/widgets/custom_app_bar.dart';
import '../../menu/providers/menu_provider.dart';
import '../../menu/screens/menu_screen.dart';
import '../../tables/models/table_model.dart';
import '../../tables/providers/tables_provider.dart';
import '../providers/order_provider.dart';
import '../../payment/screens/payment_screen.dart';

class OrderScreen extends ConsumerStatefulWidget {
  final TableModel table;
  const OrderScreen({super.key, required this.table});

  @override
  ConsumerState<OrderScreen> createState() => _OrderScreenState();
}

class _OrderScreenState extends ConsumerState<OrderScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      final outletId = ref.read(tablesProvider).selectedOutlet?.identifier ?? 0;
      ref
          .read(orderProvider.notifier)
          .loadTableOrders(
            outletIdentifier: outletId,
            tableId: widget.table.tableId,
          );
    });
  }

  Future<void> _placeOrder() async {
    final outletId = ref.read(tablesProvider).selectedOutlet?.identifier ?? 0;
    final cartItems = ref.read(menuProvider).cart;

    final success = await ref
        .read(orderProvider.notifier)
        .placeOrder(
          outletIdentifier: outletId,
          tableId: widget.table.tableId,
          cover: widget.table.cover,
          cartItems: cartItems,
        );

    if (success && mounted) {
      // clear menu and refresh tables so this table updates to occupied
      ref.read(menuProvider.notifier).resetCartAndSearch();
      ref.read(tablesProvider.notifier).refreshTables();
    }
  }

  @override
  Widget build(BuildContext context) {
    final orderState = ref.watch(orderProvider);
    final menuState = ref.watch(menuProvider);
    final cart = menuState.cart;

    ref.listen<OrderState>(orderProvider, (previous, next) {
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

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: CustomAppBar(
        title: '${widget.table.tableName} Orders',
        actions: [
          IconButton(
            tooltip: 'Add More Items',
            icon: const Icon(Icons.add_shopping_cart),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => MenuScreen(table: widget.table),
                ),
              );
            },
          ),
        ],
      ),
      body: orderState.isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                /// New Items in the cart (waiting to be ordered)
                if (cart.isNotEmpty) ...[
                  const Text(
                    'New Items to Order',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  ...cart.map((cartItem) {
                    return Card(
                      color: AppColors.surface,
                      margin: const EdgeInsets.only(bottom: 8),
                      child: ListTile(
                        title: Text(
                          cartItem.item.menuName,
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        subtitle: Text(
                          'Rs. ${cartItem.item.rate.toStringAsFixed(2)} x ${cartItem.quantity}',
                        ),
                        trailing: Text(
                          'Rs. ${cartItem.totalPrice.toStringAsFixed(2)}',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            color: AppColors.primary,
                          ),
                        ),
                      ),
                    );
                  }),

                  const SizedBox(height: 10),
                  SizedBox(
                    height: 48,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: AppColors.white,
                      ),
                      onPressed: orderState.isSubmitting ? null : _placeOrder,
                      child: orderState.isSubmitting
                          ? const SizedBox(
                              height: 22,
                              width: 22,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.5,
                                color: AppColors.white,
                              ),
                            )
                          : Text(
                              'Place Order (Rs. ${menuState.totalCartAmount.toStringAsFixed(2)})',
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                    ),
                  ),
                  const SizedBox(height: 24),
                ],

                /// Already ordered Items on this table
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Ordered Items on the Table',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    Text(
                      'Total: Rs. ${orderState.existingTotal.toStringAsFixed(2)}',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: AppColors.primary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),

                if (orderState.existingOrders.isEmpty)
                  const Card(
                    color: AppColors.surface,
                    child: Padding(
                      padding: EdgeInsets.all(20),
                      child: Center(
                        child: Text(
                          'No items ordered on this table yet.',
                          style: TextStyle(color: AppColors.textSecondary),
                        ),
                      ),
                    ),
                  )
                else
                  ...orderState.existingOrders.map((ordered) {
                    return Card(
                      color: AppColors.surface,
                      margin: const EdgeInsets.only(bottom: 8),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: AppColors.warning.withValues(
                            alpha: 0.15,
                          ),
                          child: Text(
                            '${ordered.quantity.toInt()}x',
                            style: const TextStyle(
                              color: AppColors.warning,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        title: Text(
                          ordered.menuName,
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        subtitle: Text(
                          'KOT #${ordered.kotNo} . Rs. ${ordered.rate.toStringAsFixed(2)}',
                        ),
                        trailing: Text(
                          'Rs. ${ordered.totalPrice.toStringAsFixed(2)}',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                    );
                  }),
              ],
            ),
      bottomNavigationBar: orderState.existingOrders.isEmpty
          ? null
          : SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: SizedBox(
                  height: 50,
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.sucess,
                      foregroundColor: Colors.white,
                    ),
                    icon: const Icon(Icons.payments_outlined),
                    label: Text(
                      'Pay Now (Rs. ${orderState.existingTotal.toStringAsFixed(2)})',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => PaymentScreen(table: widget.table),
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),
    );
  }
}
