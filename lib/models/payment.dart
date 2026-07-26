import 'package:pocketbase/pocketbase.dart';

class Payment {
  final String id;
  final String shopId;
  final double amount;
  final String paymentMethod;
  final DateTime paymentDate;
  final String? note;
  final DateTime created;
  final DateTime updated;

  Payment({
    required this.id,
    required this.shopId,
    required this.amount,
    this.paymentMethod = 'Cash',
    required this.paymentDate,
    this.note,
    required this.created,
    required this.updated,
  });

  static const List<String> paymentMethods = [
    'Cash',
    'Card',
    'Transfer',
    'Other',
  ];

  factory Payment.fromJson(Map<String, dynamic> json) {
    return Payment(
      id: json['id'] as String,
      shopId: json['shop'] as String,
      amount: (json['amount'] as num).toDouble(),
      paymentMethod: json['payment_method'] as String? ?? 'Cash',
      paymentDate: DateTime.parse(json['payment_date'] as String),
      note: json['note'] as String?,
      created: DateTime.parse(json['created'] as String),
      updated: DateTime.parse(json['updated'] as String),
    );
  }

  /// Parse from a PocketBase RecordModel.
  /// Use this instead of [fromJson] when working with PocketBase records,
  /// because [RecordModel.data] doesn't include system fields (id, created, updated).
  factory Payment.fromRecord(RecordModel record) {
    return Payment(
      id: record.id,
      shopId: record.data['shop'] as String,
      amount: (record.data['amount'] as num).toDouble(),
      paymentMethod: record.data['payment_method'] as String? ?? 'Cash',
      paymentDate: DateTime.parse(record.data['payment_date'] as String),
      note: record.data['note'] as String?,
      created: DateTime.parse(record.created),
      updated: DateTime.parse(record.updated),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'shop': shopId,
      'amount': amount,
      'payment_method': paymentMethod,
      'payment_date': paymentDate.toIso8601String().split('T')[0],
      if (note != null) 'note': note,
    };
  }

  Payment copyWith({
    double? amount,
    String? paymentMethod,
    DateTime? paymentDate,
    String? note,
  }) {
    return Payment(
      id: id,
      shopId: shopId,
      amount: amount ?? this.amount,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      paymentDate: paymentDate ?? this.paymentDate,
      note: note ?? this.note,
      created: created,
      updated: updated,
    );
  }
}
