// ignore_for_file: public_member_api_docs, sort_constructors_first
// holds the receipt after payment
class BillItemDetail {
  final String itemName;
  final double quantity;
  final double rate;
  final double value;

  BillItemDetail({
    required this.itemName,
    required this.quantity,
    required this.rate,
    required this.value,
  });

  factory BillItemDetail.fromJson(Map<String, dynamic> json) {
    return BillItemDetail(
      itemName: json['item_name']?.toString() ?? '',
      quantity: (json['quantity'] as num?)?.toDouble() ?? 0.0,
      rate: (json['rate'] as num?)?.toDouble() ?? 0.0,
      value: (json['value'] as num?)?.toDouble() ?? 0.0,
    );
  }
}

class GeneratedBillModel {
  final String billNumber;
  final String outletName;
  final String billedDate;
  final String billedTime;
  final String billedBy;
  final String attendantName;
  final String paymentMode;
  final double subTotal;
  final double discount;
  final double vatAmount;
  final double grandTotal;
  final String inWords;
  final List<BillItemDetail> items;

  GeneratedBillModel({
    required this.billNumber,
    required this.outletName,
    required this.billedDate,
    required this.billedTime,
    required this.billedBy,
    required this.attendantName,
    required this.paymentMode,
    required this.subTotal,
    required this.discount,
    required this.vatAmount,
    required this.grandTotal,
    required this.inWords,
    required this.items,
  });

  factory GeneratedBillModel.fromJson(Map<String, dynamic> json) {
    final data = json['data'] as Map<String, dynamic>? ?? {};
    final bill = data['bill'] as Map<String, dynamic>? ?? {};
    final List rawItems = data['bill_detail'] ?? [];

    return GeneratedBillModel(
      billNumber: bill['bill_number']?.toString() ?? '',
      outletName: bill['outlet_name']?.toString() ?? '',
      billedDate: bill['billed_date']?.toString() ?? '',
      billedTime: bill['billed_time']?.toString() ?? '',
      billedBy: bill['billed_by']?.toString() ?? '',
      attendantName: bill['attendant_name']?.toString() ?? '',
      paymentMode: bill['payment_mode']?.toString() ?? '',
      subTotal: (bill['sub_total'] as num?)?.toDouble() ?? 0.0,
      discount: (bill['discount'] as num?)?.toDouble() ?? 0.0,
      vatAmount: (bill['vat_amount'] as num?)?.toDouble() ?? 0.0,
      grandTotal: (bill['grand_total'] as num?)?.toDouble() ?? 0.0,
      inWords: data['in_words']?.toString() ?? '',
      items: rawItems
          .map((e) => BillItemDetail.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}
