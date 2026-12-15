// holds the totals before payment
class BillSummaryModel {
  final int billSplitId;
  final double subTotal;
  final double discount;
  final double totalTax;
  final double grandTotal;

  BillSummaryModel({
    required this.billSplitId,
    required this.subTotal,
    required this.discount,
    required this.totalTax,
    required this.grandTotal,
  });

  factory BillSummaryModel.fromJson(Map<String, dynamic> json) {
    final List splits = json['data']?['bill_split'] ?? [];
    final Map<String, dynamic> split = splits.isNotEmpty
        ? Map<String, dynamic>.from(splits.first)
        : {};

    return BillSummaryModel(
      billSplitId: split['bill_split_id'] ?? 0,
      subTotal: (split['sub_total'] as num?)?.toDouble() ?? 0.0,
      discount: (split['discount'] as num?)?.toDouble() ?? 0.0,
      totalTax: (split['total_tax'] as num?)?.toDouble() ?? 0.0,
      grandTotal: (split['grand_total'] as num?)?.toDouble() ?? 0.0,
    );
  }
}
