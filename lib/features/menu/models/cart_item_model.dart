// ignore_for_file: public_member_api_docs, sort_constructors_first
// contains menu Items
import 'menu_item_model.dart';

class CartItemModel {
  final MenuItemModel item;
  final int quantity;

  CartItemModel({required this.item, this.quantity = 1});

  double get totalPrice => item.rate * quantity;

  CartItemModel copyWith({int? quantity}) {
    return CartItemModel(item: item, quantity: quantity ?? this.quantity);
  }
}
