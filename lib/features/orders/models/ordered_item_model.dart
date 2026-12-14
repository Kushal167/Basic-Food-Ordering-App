class OrderedItemModel {
  final int id;
  final int kotNo;
  final String menuName;
  final double quantity;
  final double rate;

  OrderedItemModel({
    required this.id,
    required this.kotNo,
    required this.menuName,
    required this.quantity,
    required this.rate,
  });

  double get totalPrice => rate * quantity;

  factory OrderedItemModel.fromJson(Map<String, dynamic> json) {
    return OrderedItemModel(
      id: json['id'] ?? 0,
      kotNo: json['kot_no'] ?? 0,
      menuName: json['menu_name']?.toString() ?? '',
      quantity: (json['quantity'] as num?)?.toDouble() ?? 0.0,
      rate: (json['rate'] as num?)?.toDouble() ?? 0.0,
    );
  }
}
