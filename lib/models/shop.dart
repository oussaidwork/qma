import 'package:pocketbase/pocketbase.dart';

class Shop {
  final String id;
  final String name;
  final double monthlyLimit;
  final String? description;
  final DateTime created;
  final DateTime updated;

  Shop({
    required this.id,
    required this.name,
    required this.monthlyLimit,
    this.description,
    required this.created,
    required this.updated,
  });

  factory Shop.fromJson(Map<String, dynamic> json) {
    return Shop(
      id: json['id'] as String,
      name: json['name'] as String,
      monthlyLimit: (json['monthly_limit'] as num).toDouble(),
      description: json['description'] as String?,
      created: DateTime.parse(json['created'] as String),
      updated: DateTime.parse(json['updated'] as String),
    );
  }

  /// Parse from a PocketBase RecordModel.
  /// Use this instead of [fromJson] when working with PocketBase records,
  /// because [RecordModel.data] doesn't include system fields (id, created, updated).
  factory Shop.fromRecord(RecordModel record) {
    return Shop(
      id: record.id,
      name: record.data['name'] as String,
      monthlyLimit: (record.data['monthly_limit'] as num).toDouble(),
      description: record.data['description'] as String?,
      created: DateTime.parse(record.created),
      updated: DateTime.parse(record.updated),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'monthly_limit': monthlyLimit,
      if (description != null) 'description': description,
    };
  }

  Shop copyWith({
    String? name,
    double? monthlyLimit,
    String? description,
  }) {
    return Shop(
      id: id,
      name: name ?? this.name,
      monthlyLimit: monthlyLimit ?? this.monthlyLimit,
      description: description ?? this.description,
      created: created,
      updated: updated,
    );
  }
}
