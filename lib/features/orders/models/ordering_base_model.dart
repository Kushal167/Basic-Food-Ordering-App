// ignore_for_file: public_member_api_docs, sort_constructors_first
class AttendantModel {
  final int id;
  final String name;

  AttendantModel({required this.id, required this.name});

  factory AttendantModel.fromJson(Map<String, dynamic> json) {
    return AttendantModel(
      id: json['attendant_id'] ?? 0,
      name: json['attendant_name']?.toString() ?? 'Attendant',
    );
  }
}

class OrderingBaseModel {
  final int orderTypeId;
  final int attendantId;
  final int terminalId;
  final List<AttendantModel> attendants;

  OrderingBaseModel({
    required this.orderTypeId,
    required this.attendantId,
    required this.terminalId,
    this.attendants = const [],
  });

  factory OrderingBaseModel.fromJson(Map<String, dynamic> json) {
    final data = json['data'] as Map<String, dynamic>? ?? {};

    // Pick first non-NC order type (normal Dine-In order)
    final List orderTypes = data['order_type'] ?? [];
    int orderTypeId = 0;
    for (final ot in orderTypes) {
      if (ot['is_nc'] != true) {
        orderTypeId = ot['order_type_id'] ?? 0;
        break;
      }
    }
    if (orderTypeId == 0 && orderTypes.isNotEmpty) {
      orderTypeId = orderTypes.first['order_type_id'] ?? 0;
    }

    // Pick first attendant ( or 0 if none)

    final List rawAttendants = data['attendant'] ?? [];
    final attendants =
        rawAttendants
            .map((e) => AttendantModel.fromJson(e as Map<String, dynamic>))
            .toList()
          ..sort(
            (a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()),
          );

    final int attendantId = attendants.isNotEmpty ? attendants.first.id : 0;

    // Pick first terminal if outlet requires one
    final bool isTerminalRequired =
        data['is_outlet_terminal_required'] ?? false;
    final List terminals = data['outlet_terminal'] ?? [];
    final int terminalId = (isTerminalRequired && terminals.isNotEmpty)
        ? (terminals.first['id'] ?? 0)
        : 0;

    return OrderingBaseModel(
      orderTypeId: orderTypeId,
      attendantId: attendantId,
      terminalId: terminalId,
      attendants: attendants,
    );
  }
}
