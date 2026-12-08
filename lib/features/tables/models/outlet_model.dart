// ignore_for_file: public_member_api_docs, sort_constructors_first
// model to fetch outlets
class OutletModel {
  final int identifier;
  final int id;
  final String outletCode;
  final String outletName;

  OutletModel({
    required this.identifier,
    required this.id,
    required this.outletCode,
    required this.outletName,
  });

  factory OutletModel.fromJson(Map<String, dynamic> json) {
    return OutletModel(
      identifier: json["identifier"] ?? 0,
      id: json["id"] ?? 0,
      outletCode: json["outlet_code"]?.toString() ?? '',
      outletName: json["outlet_name"]?.toString() ?? '',
    );
  }
}
