// ignore_for_file: public_member_api_docs, sort_constructors_first

class MenuItemModel {
  final int menuId;
  final String menuName;
  final String menuCode;
  final int menuCategoryId;
  final String menuCategory;
  final double rate;
  final int? kotGroupId;
  final String? kotGroupName;
  final int? taxStructureId;
  final bool isDiscountAllowed;
  final bool isNcAllowed;
  final bool isSupplement;
  final bool isComboMenu;

  MenuItemModel({
    required this.menuId,
    required this.menuName,
    required this.menuCode,
    required this.menuCategoryId,
    required this.menuCategory,
    required this.rate,
    this.kotGroupId,
    this.kotGroupName,
    this.taxStructureId,
    this.isDiscountAllowed = false,
    this.isNcAllowed = false,
    this.isSupplement = false,
    this.isComboMenu = false,
  });

  factory MenuItemModel.fromJson(Map<String, dynamic> json) {
    return MenuItemModel(
      menuId: json['menu_id'] ?? 0,
      menuName: json['menu_name']?.toString() ?? '',
      menuCode: json['menu_code']?.toString() ?? '',
      menuCategoryId: json['menu_category_id'] ?? 0,
      menuCategory: json['menu_category']?.toString() ?? '',
      rate: (json['rate'] as num?)?.toDouble() ?? 0.0,
      kotGroupId: json['kot_group_id'] ?? 0,
      kotGroupName: json['kot_group_name']?.toString() ?? '',
      taxStructureId: json['tax_structure_id'] ?? 0,
      isDiscountAllowed: json['is_discount_allowed'] ?? false,
      isNcAllowed: json['is_nc_allowed'] ?? false,
      isSupplement: json['is_supplement'] ?? false,
      isComboMenu: json['is_combo_menu'] ?? false,
    );
  }
}
