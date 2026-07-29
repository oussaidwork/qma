import 'item.dart';
import 'payment.dart';

/// Unified activity item — wraps [GroceryItem] or [Payment] for a combined list.
sealed class ActivityItem {
  DateTime get created;
  String? get shopName;
}

class ItemActivity extends ActivityItem {
  final GroceryItem item;
  @override
  final String? shopName;
  ItemActivity(this.item, {this.shopName});
  @override
  DateTime get created => item.created;
}

class PaymentActivity extends ActivityItem {
  final Payment payment;
  @override
  final String? shopName;
  PaymentActivity(this.payment, {this.shopName});
  @override
  DateTime get created => payment.created;
}
