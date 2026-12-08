// ignore_for_file: public_member_api_docs, sort_constructors_first
// model to fetch tables
class TableModel {
  final int tableId;
  final String tableName;
  final int areaId;
  final String areaName;
  final int optimumPax;
  final int cover;
  final bool isOrderProcessing;
  final bool isReserved;
  final int? outletTableOrderId;
  final int? areaOrderId;

  TableModel({
    required this.tableId,
    required this.tableName,
    required this.areaId,
    required this.areaName,
    required this.optimumPax,
    required this.cover,
    required this.isOrderProcessing,
    required this.isReserved,
    this.outletTableOrderId,
    this.areaOrderId,
  });

  factory TableModel.fromJson(Map<String, dynamic> json) {
    return TableModel(
      tableId: json["table_id"] ?? 0,
      tableName: json["table_name"]?.toString() ?? '',
      areaId: json["area_id"] ?? 0,
      areaName: json["area_name"]?.toString() ?? '',
      optimumPax: json["optimum_pax"] ?? 0,
      cover: json["cover"] ?? 0,
      isOrderProcessing: json["is_order_processing"] ?? false,
      isReserved: json["is_reserved"] ?? false,
      outletTableOrderId: json["outlet_table_order_id"],
      areaOrderId: json["area_order_id"],
    );
  }
}
