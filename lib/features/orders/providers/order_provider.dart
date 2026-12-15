// ignore_for_file: public_member_api_docs, sort_constructors_first
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../menu/models/cart_item_model.dart';
import '../models/ordered_item_model.dart';
import '../models/ordering_base_model.dart';
import '../repository/order_repository.dart';

class OrderState {
  final bool isLoading;
  final bool isSubmitting;
  final List<OrderedItemModel> existingOrders;
  final OrderingBaseModel? baseData;
  final int? loadedOutletId;
  final String? errorMessage;
  final String? successMessage;
  final AttendantModel? selectedAttendant;

  const OrderState({
    this.isLoading = false,
    this.isSubmitting = false,
    this.existingOrders = const [],
    this.baseData,
    this.loadedOutletId,
    this.errorMessage,
    this.successMessage,
    this.selectedAttendant,
  });

  double get existingTotal =>
      existingOrders.fold(0.0, (sum, item) => sum + item.totalPrice);

  OrderState copyWith({
    bool? isLoading,
    bool? isSubmitting,
    List<OrderedItemModel>? existingOrders,
    OrderingBaseModel? baseData,
    int? loadedOutletId,
    String? errorMessage,
    String? successMessage,
    AttendantModel? selectedAttendant,
    bool clearSelectedAttendant = false,
  }) {
    return OrderState(
      isLoading: isLoading ?? this.isLoading,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      existingOrders: existingOrders ?? this.existingOrders,
      baseData: baseData ?? this.baseData,
      loadedOutletId: loadedOutletId ?? this.loadedOutletId,
      errorMessage: errorMessage,
      successMessage: successMessage,
      selectedAttendant: clearSelectedAttendant
          ? null
          : (selectedAttendant ?? this.selectedAttendant),
    );
  }
}

class OrderNotifier extends StateNotifier<OrderState> {
  final OrderRepository _orderRepository;

  OrderNotifier(this._orderRepository) : super(const OrderState());

  /// Load base data (including attendants) once per outlet
  Future<void> loadBaseData(int outletIdentifier) async {
    if (state.baseData != null && state.loadedOutletId == outletIdentifier) {
      return;
    }

    state = state.copyWith(isLoading: true, errorMessage: null);
    try {
      final baseData = await _orderRepository.getOrderingBaseData(
        outletIdentifier: outletIdentifier,
      );
      state = state.copyWith(
        isLoading: false,
        baseData: baseData,
        loadedOutletId: outletIdentifier,
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: e.toString());
    }
  }

  /// Save which attendant the user tapped
  void selectAttendant(AttendantModel attendant) {
    state = state.copyWith(selectedAttendant: attendant);
  }

  /// Forget the selected attendant when opening the sheet
  void clearSelectedAttendant() {
    state = state.copyWith(clearSelectedAttendant: true);
  }

  /// Load existing ordered items for a table (and base data only if not cached)
  Future<void> loadTableOrders({
    required int outletIdentifier,
    required int tableId,
  }) async {
    state = state.copyWith(
      isLoading: true,
      errorMessage: null,
      successMessage: null,
    );
    try {
      final hasCachedBaseData =
          state.baseData != null && state.loadedOutletId == outletIdentifier;

      if (hasCachedBaseData) {
        final orders = await _orderRepository.getOrderDetails(
          outletIdentifier: outletIdentifier,
          tableId: tableId,
        );
        state = state.copyWith(isLoading: false, existingOrders: orders);
      } else {
        final results = await Future.wait([
          _orderRepository.getOrderDetails(
            outletIdentifier: outletIdentifier,
            tableId: tableId,
          ),
          _orderRepository.getOrderingBaseData(
            outletIdentifier: outletIdentifier,
          ),
        ]);
        state = state.copyWith(
          isLoading: false,
          existingOrders: results[0] as List<OrderedItemModel>,
          baseData: results[1] as OrderingBaseModel,
          loadedOutletId: outletIdentifier,
        );
      }
    } catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: e.toString());
    }
  }

  /// Place new cart items for the table; returns true if successful
  Future<bool> placeOrder({
    required int outletIdentifier,
    required int tableId,
    required int cover,
    required List<CartItemModel> cartItems,
  }) async {
    if (cartItems.isEmpty) return false;

    state = state.copyWith(
      isSubmitting: true,
      errorMessage: null,
      successMessage: null,
    );

    try {
      final baseData =
          (state.baseData != null && state.loadedOutletId == outletIdentifier)
          ? state.baseData!
          : await _orderRepository.getOrderingBaseData(
              outletIdentifier: outletIdentifier,
            );

      final message = await _orderRepository.placeOrder(
        outletIdentifier: outletIdentifier,
        tableId: tableId,
        cover: cover,
        baseData: baseData,
        cartItems: cartItems,
        attendantId: state.selectedAttendant?.id,
      );

      // Reload table's orders so newly placed items appear immediately
      final updatedOrders = await _orderRepository.getOrderDetails(
        outletIdentifier: outletIdentifier,
        tableId: tableId,
      );

      state = state.copyWith(
        isSubmitting: false,
        baseData: baseData,
        loadedOutletId: outletIdentifier,
        existingOrders: updatedOrders,
        successMessage: message,
        clearSelectedAttendant: true,
      );
      return true;
    } catch (e) {
      state = state.copyWith(isSubmitting: false, errorMessage: e.toString());
      return false;
    }
  }
}

final orderProvider = StateNotifierProvider<OrderNotifier, OrderState>((ref) {
  final repository = ref.watch(orderRepositoryProvider);
  return OrderNotifier(repository);
});
