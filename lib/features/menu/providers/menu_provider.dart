// ignore_for_file: public_member_api_docs, sort_constructors_first
import 'package:basic/features/menu/repository/menu_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/cart_item_model.dart';
import '../models/menu_item_model.dart';

class MenuState {
  final bool isLoading;
  final List<MenuItemModel> menuItems;
  final List<CartItemModel> cart;
  final int? loadedOutletId;
  final String? searchQuery;
  final String? errorMessage;

  const MenuState({
    this.isLoading = false,
    this.menuItems = const [],
    this.cart = const [],
    this.loadedOutletId,
    this.searchQuery = '',
    this.errorMessage,
  });

  // Total number of items in the cart
  int get totalCartCount => cart.fold(0, (sum, item) => sum + item.quantity);

  // Total price of everything in the cart
  double get totalCartAmount =>
      cart.fold(0.0, (sum, item) => sum + item.totalPrice);

  // Helper to check how many of a specific dish are currently in the cart
  int getItemQuantity(int menuId) {
    final index = cart.indexWhere((c) => c.item.menuId == menuId);
    if (index == -1) return 0;
    return cart[index].quantity;
  }

  MenuState copyWith({
    bool? isLoading,
    List<MenuItemModel>? menuItems,
    List<CartItemModel>? cart,
    int? loadedOutletId,
    String? searchQuery,
    String? errorMessage,
  }) {
    return MenuState(
      isLoading: isLoading ?? this.isLoading,
      menuItems: menuItems ?? this.menuItems,
      cart: cart ?? this.cart,
      loadedOutletId: loadedOutletId ?? this.loadedOutletId,
      searchQuery: searchQuery ?? this.searchQuery,
      errorMessage: errorMessage,
    );
  }
}

class MenuNotifier extends StateNotifier<MenuState> {
  final MenuRepository _menuRepository;

  MenuNotifier(this._menuRepository) : super(const MenuState());

  /// Fetch menu items once per outlet (cached unless forceRefresh is true)
  Future<void> loadMenu(
    int outletIdentifier, {
    bool forceRefresh = false,
  }) async {
    if (!forceRefresh &&
        state.menuItems.isNotEmpty &&
        state.loadedOutletId == outletIdentifier) {
      return;
    }

    state = state.copyWith(isLoading: true, errorMessage: null);
    try {
      final items = await _menuRepository.getMenuItems(
        outletIdentifier: outletIdentifier,
      );
      state = state.copyWith(
        isLoading: false,
        menuItems: items,
        loadedOutletId: outletIdentifier,
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: e.toString());
    }
  }

  /// Update search text
  void setSearchQuery(String query) {
    state = state.copyWith(searchQuery: query);
  }

  /// Tap a menu item to add in cart
  void addToCart(MenuItemModel item) {
    final index = state.cart.indexWhere((c) => c.item.menuId == item.menuId);

    if (index == -1) {
      state = state.copyWith(
        cart: [
          ...state.cart,
          CartItemModel(item: item, quantity: 1),
        ],
      );
    } else {
      final updatedCart = [
        for (int i = 0; i < state.cart.length; i++)
          if (i == index)
            state.cart[i].copyWith(quantity: state.cart[i].quantity + 1)
          else
            state.cart[i],
      ];
      state = state.copyWith(cart: updatedCart);
    }
  }

  /// Tap '-' to decrease quantity (remove if quantity reaches 0)
  void decrementFromCart(int menuId) {
    final index = state.cart.indexWhere((c) => c.item.menuId == menuId);
    if (index == -1) return;

    final currentQty = state.cart[index].quantity;

    if (currentQty <= 1) {
      final updatedCart = state.cart
          .where((c) => c.item.menuId != menuId)
          .toList();
      state = state.copyWith(cart: updatedCart);
    } else {
      final updatedCart = [
        for (int i = 0; i < state.cart.length; i++)
          if (i == index)
            state.cart[i].copyWith(quantity: currentQty - 1)
          else
            state.cart[i],
      ];
      state = state.copyWith(cart: updatedCart);
    }
  }

  /// Clear cart & search (called when opening a new table or after placing order)
  void resetCartAndSearch() {
    state = state.copyWith(cart: [], searchQuery: '');
  }
}

final menuProvider = StateNotifierProvider<MenuNotifier, MenuState>((ref) {
  final repository = ref.watch(menuRepositoryProvider);
  return MenuNotifier(repository);
});
