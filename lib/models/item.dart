import 'package:pocketbase/pocketbase.dart';

class GroceryItem {
  final String id;
  final String shopId;
  final String name;
  final double price;
  final double quantity;
  final String? category;
  final DateTime purchasedDate;
  final String? notes;
  final DateTime created;
  final DateTime updated;

  GroceryItem({
    required this.id,
    required this.shopId,
    required this.name,
    required this.price,
    this.quantity = 1,
    this.category,
    required this.purchasedDate,
    this.notes,
    required this.created,
    required this.updated,
  });

  double get totalPrice => price * quantity;

  factory GroceryItem.fromJson(Map<String, dynamic> json) {
    return GroceryItem(
      id: json['id'] as String,
      shopId: json['shop'] as String,
      name: json['name'] as String,
      price: (json['price'] as num).toDouble(),
      quantity: (json['quantity'] as num?)?.toDouble() ?? 1,
      category: json['category'] as String?,
      purchasedDate: DateTime.parse(json['purchased_date'] as String),
      notes: json['notes'] as String?,
      created: DateTime.parse(json['created'] as String),
      updated: DateTime.parse(json['updated'] as String),
    );
  }

  /// Parse from a PocketBase RecordModel.
  /// Use this instead of [fromJson] when working with PocketBase records,
  /// because [RecordModel.data] doesn't include system fields (id, created, updated).
  factory GroceryItem.fromRecord(RecordModel record) {
    return GroceryItem(
      id: record.id,
      shopId: record.data['shop'] as String,
      name: record.data['name'] as String,
      price: (record.data['price'] as num).toDouble(),
      quantity: (record.data['quantity'] as num?)?.toDouble() ?? 1,
      category: record.data['category'] as String?,
      purchasedDate: DateTime.parse(record.data['purchased_date'] as String),
      notes: record.data['notes'] as String?,
      created: DateTime.parse(record.created),
      updated: DateTime.parse(record.updated),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'shop': shopId,
      'name': name,
      'price': price,
      'quantity': quantity,
      if (category != null) 'category': category,
      'purchased_date': purchasedDate.toIso8601String().split('T')[0],
      if (notes != null) 'notes': notes,
    };
  }

  GroceryItem copyWith({
    String? name,
    double? price,
    double? quantity,
    String? category,
    DateTime? purchasedDate,
    String? notes,
  }) {
    return GroceryItem(
      id: id,
      shopId: shopId,
      name: name ?? this.name,
      price: price ?? this.price,
      quantity: quantity ?? this.quantity,
      category: category ?? this.category,
      purchasedDate: purchasedDate ?? this.purchasedDate,
      notes: notes ?? this.notes,
      created: created,
      updated: updated,
    );
  }
}
