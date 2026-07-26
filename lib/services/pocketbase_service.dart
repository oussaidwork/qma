import 'package:pocketbase/pocketbase.dart';
import '../config.dart';
import '../models/shop.dart';
import '../models/item.dart';
import '../models/payment.dart';

class PocketBaseService {
  static final PocketBaseService _instance = PocketBaseService._internal();
  factory PocketBaseService() => _instance;
  PocketBaseService._internal();

  late final PocketBase _pb;

  PocketBase get client => _pb;

  bool _initialized = false;

  Future<void> initialize({String? customUrl}) async {
    if (_initialized) return;
    _pb = PocketBase(customUrl ?? AppConfig.pocketBaseUrl);
    _initialized = true;
  }

  // ─── Auth ──────────────────────────────────────────────────────────────

  bool get isAuthenticated => _pb.authStore.isValid;

  String? get userId => _pb.authStore.model?.id;

  Future<void> registerEmail(String email, String password) async {
    await _pb.collection('users').create(
      body: {'email': email, 'password': password, 'passwordConfirm': password},
    );
  }

  Future<void> loginEmail(String email, String password) async {
    await _pb.collection('users').authWithPassword(email, password);
  }

  Future<void> logout() {
    _pb.authStore.clear();
    return Future.value();
  }

  // ─── Shops ─────────────────────────────────────────────────────────────

  Future<List<Shop>> getShops({String? sortField, bool ascending = true}) async {
    final sortDir = ascending ? '' : '-';
    final sort = sortField != null ? '$sortDir$sortField' : 'name';
    final records = await _pb.collection('shops').getFullList(
          sort: sort,
          expand: '',
        );
    return records.map((r) => Shop.fromRecord(r)).toList();
  }

  Future<Shop> getShop(String id) async {
    final record = await _pb.collection('shops').getOne(id);
    return Shop.fromRecord(record);
  }

  Future<Shop> createShop(Shop shop) async {
    final record = await _pb.collection('shops').create(body: shop.toJson());
    return Shop.fromRecord(record);
  }

  Future<Shop> updateShop(String id, Shop shop) async {
    final record = await _pb.collection('shops').update(id, body: shop.toJson());
    return Shop.fromRecord(record);
  }

  Future<void> deleteShop(String id) async {
    // Delete related items and payments first
    final items = await _pb.collection('items').getFullList(
          filter: "shop = '$id'",
        );
    for (final item in items) {
      await _pb.collection('items').delete(item.id);
    }
    final payments = await _pb.collection('payments').getFullList(
          filter: "shop = '$id'",
        );
    for (final payment in payments) {
      await _pb.collection('payments').delete(payment.id);
    }
    await _pb.collection('shops').delete(id);
  }

  // ─── Items ─────────────────────────────────────────────────────────────

  Future<List<GroceryItem>> getItems({
    String? shopId,
    String? category,
    String? sortField,
    bool ascending = true,
  }) async {
    final filters = <String>[];
    if (shopId != null) filters.add("shop = '$shopId'");
    if (category != null && category.isNotEmpty) filters.add("category = '$category'");

    final sortDir = ascending ? '' : '-';
    final sort = sortField != null ? '$sortDir$sortField' : '-purchased_date';

    final records = await _pb.collection('items').getFullList(
          filter: filters.isNotEmpty ? filters.join(' && ') : null,
          sort: sort,
        );
    return records.map((r) => GroceryItem.fromRecord(r)).toList();
  }

  Future<GroceryItem> createItem(GroceryItem item) async {
    final record = await _pb.collection('items').create(body: item.toJson());
    return GroceryItem.fromRecord(record);
  }

  Future<GroceryItem> updateItem(String id, GroceryItem item) async {
    final record = await _pb.collection('items').update(id, body: item.toJson());
    return GroceryItem.fromRecord(record);
  }

  Future<void> deleteItem(String id) async {
    await _pb.collection('items').delete(id);
  }

  Future<List<String>> getCategories() async {
    final records = await _pb.collection('items').getFullList();
    final categories = records
        .map((r) => r.data['category'] as String?)
        .where((c) => c != null && c.isNotEmpty)
        .toSet()
        .toList();
    categories.sort();
    return categories.cast<String>();
  }

  // ─── Payments ──────────────────────────────────────────────────────────

  Future<List<Payment>> getPayments({
    String? shopId,
    String? paymentMethod,
    String? sortField,
    bool ascending = true,
  }) async {
    final filters = <String>[];
    if (shopId != null) filters.add("shop = '$shopId'");
    if (paymentMethod != null && paymentMethod.isNotEmpty) {
      filters.add("payment_method = '$paymentMethod'");
    }

    final sortDir = ascending ? '' : '-';
    final sort = sortField != null ? '$sortDir$sortField' : '-payment_date';

    final records = await _pb.collection('payments').getFullList(
          filter: filters.isNotEmpty ? filters.join(' && ') : null,
          sort: sort,
        );
    return records.map((r) => Payment.fromRecord(r)).toList();
  }

  Future<Payment> createPayment(Payment payment) async {
    final record = await _pb.collection('payments').create(body: payment.toJson());
    return Payment.fromRecord(record);
  }

  Future<Payment> updatePayment(String id, Payment payment) async {
    final record = await _pb.collection('payments').update(id, body: payment.toJson());
    return Payment.fromRecord(record);
  }

  Future<void> deletePayment(String id) async {
    await _pb.collection('payments').delete(id);
  }

  // ─── Stats ─────────────────────────────────────────────────────────────

  Future<double> getTotalSpentThisMonth({String? shopId}) async {
    final now = DateTime.now();
    final firstDay = DateTime(now.year, now.month, 1);
    final lastDay = DateTime(now.year, now.month + 1, 0);

    final filters = <String>[
      "payment_date >= '${_dateStr(firstDay)}'",
      "payment_date <= '${_dateStr(lastDay)}'",
    ];
    if (shopId != null) filters.add("shop = '$shopId'");

    final records = await _pb.collection('payments').getFullList(
          filter: filters.join(' && '),
        );
    return records.fold<double>(
        0, (sum, r) => sum + ((r.data['amount'] as num).toDouble()));
  }

  Future<Map<String, double>> getMonthlySpendingByShop() async {
    final now = DateTime.now();
    final firstDay = DateTime(now.year, now.month, 1);
    final lastDay = DateTime(now.year, now.month + 1, 0);

    final records = await _pb.collection('payments').getFullList(
          filter:
              "payment_date >= '${_dateStr(firstDay)}' && payment_date <= '${_dateStr(lastDay)}'",
        );

    final spending = <String, double>{};
    for (final r in records) {
      final shopId = r.data['shop'] as String;
      final amount = (r.data['amount'] as num).toDouble();
      spending[shopId] = (spending[shopId] ?? 0) + amount;
    }
    return spending;
  }

  /// Returns recent actions (items and payments combined) for the home screen
  Future<List<RecentAction>> getRecentActions({int limit = 10}) async {
    final actions = <RecentAction>[];

    final items = await _pb.collection('items').getList(
          page: 1,
          perPage: limit,
          sort: '-created',
          expand: 'shop',
        );

    for (final r in items.items) {
      String shopName = 'Unknown';
      final expanded = r.expand;
      if (expanded case {'shop': final shopList} when shopList.isNotEmpty) {
        shopName = shopList.first.data['name'] as String? ?? 'Unknown';
      }
      actions.add(RecentAction(
        type: ActionType.item,
        description: '${r.data['name']} @ \$${r.data['price']}',
        shopName: shopName,
        date: DateTime.parse(r.created),
        id: r.id,
      ));
    }

    final payments = await _pb.collection('payments').getList(
          page: 1,
          perPage: limit,
          sort: '-created',
          expand: 'shop',
        );

    for (final r in payments.items) {
      String shopName = 'Unknown';
      final expanded = r.expand;
      if (expanded case {'shop': final shopList} when shopList.isNotEmpty) {
        shopName = shopList.first.data['name'] as String? ?? 'Unknown';
      }
      actions.add(RecentAction(
        type: ActionType.payment,
        description: '\$${(r.data['amount'] as num).toStringAsFixed(2)}',
        shopName: shopName,
        date: DateTime.parse(r.created),
        id: r.id,
      ));
    }

    // Sort by date descending and limit
    actions.sort((a, b) => b.date.compareTo(a.date));
    return actions.take(limit).toList();
  }

  String _dateStr(DateTime date) =>
      '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
}

enum ActionType { item, payment }

class RecentAction {
  final ActionType type;
  final String description;
  final String shopName;
  final DateTime date;
  final String id;

  RecentAction({
    required this.type,
    required this.description,
    required this.shopName,
    required this.date,
    required this.id,
  });
}
