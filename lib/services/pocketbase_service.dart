import 'dart:collection';
import 'package:pocketbase/pocketbase.dart';
import '../config.dart';
import '../models/shop.dart';
import '../models/item.dart';
import '../models/payment.dart';

// ══════════════════════════════════════════════════════════════════════════
// Smart Cache — TTL-based with stale-while-revalidate + request dedup
// ══════════════════════════════════════════════════════════════════════════

class _CacheEntry<T> {
  final T data;
  final DateTime cachedAt;
  final Duration ttl;

  const _CacheEntry(this.data, this.cachedAt, this.ttl);

  bool get isStale => DateTime.now().difference(cachedAt) > ttl;

  /// After 2× TTL the entry is considered expired (no longer returned).
  bool get isExpired => DateTime.now().difference(cachedAt) > ttl * 2;
}

class _DataCache {
  final _store = HashMap<String, _CacheEntry<Object>>();
  // Use Future<Object?> with .then() erasure because Future is
  // invariant (e.g. Future<List<GroceryItem>> is NOT a Future<Object?>).
  final _pending = HashMap<String, Future<Object?>>();

  // Default TTLs per key prefix
  static const _ttls = <String, Duration>{
    'shops': Duration(minutes: 5),
    'shop:': Duration(minutes: 5),
    'items': Duration(minutes: 2),
    'payments': Duration(minutes: 2),
    'categories': Duration(minutes: 10),
    'stats': Duration(minutes: 5),
    'recent': Duration(minutes: 1),
  };

  Duration _ttl(String key) {
    for (final entry in _ttls.entries) {
      if (key.startsWith(entry.key)) return entry.value;
    }
    return const Duration(minutes: 2);
  }

  /// Get cached value. Returns `null` if missing or expired.
  T? get<T>(String key) {
    final entry = _store[key];
    if (entry == null) return null;
    if (entry.isExpired) {
      _store.remove(key);
      return null;
    }
    return entry.data as T;
  }

  /// Returns `true` when a fresh (non-stale) value exists.
  bool hasFresh(String key) {
    final entry = _store[key];
    return entry != null && !entry.isStale;
  }

  /// Returns cached value even if stale (but not expired), or null.
  T? getStale<T>(String key) {
    final entry = _store[key];
    if (entry == null || entry.isExpired) return null;
    return entry.data as T;
  }

  void set<T>(String key, T data, {Duration? ttl}) {
    _store[key] =
        _CacheEntry<Object>(data as Object, DateTime.now(), ttl ?? _ttl(key));
  }

  void invalidate(String key) {
    _store.remove(key);
    _pending.remove(key);
  }

  void invalidateAll() {
    _store.clear();
    _pending.clear();
  }

  /// Deduplicate in-flight requests — if the same key is already being
  /// fetched, await the existing future instead of starting a new call.
  Future<T> fetch<T>(String key, Future<T> Function() fn) async {
    // If we have a fresh value, return immediately (no network call).
    final fresh = get<T>(key);
    if (fresh != null) return fresh;

    // If a fetch is already in-flight, await it.
    if (_pending.containsKey(key)) {
      return (await _pending[key]!) as T;
    }

    // Start a new fetch — store the future so concurrent callers share it.
    // Use .then() to safely erase the type parameter (Future is invariant).
    final future = fn();
    _pending[key] = future.then<Object?>((v) => v);
    try {
      final result = await future;
      set(key, result);
      return result;
    } finally {
      _pending.remove(key);
    }
  }

  /// Stale-while-revalidate: return stale data immediately, then refresh
  /// in the background. If nothing is cached, await the network.
  Future<T> serve<T>(String key, Future<T> Function() fn) async {
    final stale = getStale<T>(key);
    if (stale != null) {
      // Fire background revalidation (fire-and-forget).
      _revalidate(key, fn);
      return stale;
    }
    return fetch(key, fn);
  }

  Future<void> _revalidate<T>(String key, Future<T> Function() fn) async {
    // Avoid duplicate revalidation.
    if (_pending.containsKey(key)) return;
    final future = fn();
    _pending[key] = future.then<Object?>((v) => v);
    try {
      final result = await future;
      set(key, result);
    } finally {
      _pending.remove(key);
    }
  }
}

// ══════════════════════════════════════════════════════════════════════════
// PocketBase Service with integrated caching
// ══════════════════════════════════════════════════════════════════════════

class PocketBaseService {
  static final PocketBaseService _instance = PocketBaseService._internal();
  factory PocketBaseService() => _instance;
  PocketBaseService._internal();

  late final PocketBase _pb;
  final _cache = _DataCache();

  PocketBase get client => _pb;

  bool _initialized = false;

  // ─── Cache control ──────────────────────────────────────────────────

  /// Force-refresh a specific key on next read.
  void invalidate([String? key]) {
    if (key != null) {
      _cache.invalidate(key);
    } else {
      _cache.invalidateAll();
    }
  }

  /// Invalidate all keys matching a prefix (e.g. 'items', 'shops').
  void invalidatePrefix(String prefix) {
    _cache._store.removeWhere((k, _) => k.startsWith(prefix));
    _cache._pending.removeWhere((k, _) => k.startsWith(prefix));
  }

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
    _cache.invalidateAll();
    return Future.value();
  }

  // ─── Shops ─────────────────────────────────────────────────────────────

  Future<List<Shop>> getShops(
      {String? sortField, bool ascending = true}) async {
    final sortDir = ascending ? '' : '-';
    final sort = sortField != null ? '$sortDir$sortField' : 'name';
    final key = 'shops:sort=$sort';

    return _cache.serve<List<Shop>>(key, () async {
      final records =
          await _pb.collection('shops').getFullList(sort: sort, expand: '');
      return records.map((r) => Shop.fromRecord(r)).toList();
    });
  }

  Future<Shop> getShop(String id) async {
    final key = 'shop:$id';
    return _cache.serve<Shop>(key, () async {
      final record = await _pb.collection('shops').getOne(id);
      return Shop.fromRecord(record);
    });
  }

  Future<Shop> createShop(Shop shop) async {
    final record = await _pb.collection('shops').create(body: shop.toJson());
    invalidatePrefix('shops');
    return Shop.fromRecord(record);
  }

  Future<Shop> updateShop(String id, Shop shop) async {
    final record =
        await _pb.collection('shops').update(id, body: shop.toJson());
    invalidatePrefix('shops');
    invalidate('shop:$id');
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
    invalidatePrefix('shops');
    invalidate('shop:$id');
    invalidatePrefix('items');
    invalidatePrefix('payments');
    invalidatePrefix('stats');
    invalidatePrefix('recent');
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
    if (category != null && category.isNotEmpty) {
      filters.add("category = '$category'");
    }

    final sortDir = ascending ? '' : '-';
    final sort = sortField != null ? '$sortDir$sortField' : '-purchased_date';

    // Build a deterministic cache key from all parameters
    final filterKey = filters.isNotEmpty ? filters.join('&&') : 'all';
    final key = 'items:f=$filterKey,sort=$sort';

    return _cache.serve<List<GroceryItem>>(key, () async {
      final records = await _pb.collection('items').getFullList(
            filter: filters.isNotEmpty ? filters.join(' && ') : null,
            sort: sort,
          );
      return records.map((r) => GroceryItem.fromRecord(r)).toList();
    });
  }

  Future<GroceryItem> createItem(GroceryItem item) async {
    final record = await _pb.collection('items').create(body: item.toJson());
    invalidatePrefix('items');
    invalidatePrefix('stats');
    invalidatePrefix('recent');
    return GroceryItem.fromRecord(record);
  }

  Future<GroceryItem> updateItem(String id, GroceryItem item) async {
    final record =
        await _pb.collection('items').update(id, body: item.toJson());
    invalidatePrefix('items');
    invalidatePrefix('stats');
    invalidatePrefix('recent');
    return GroceryItem.fromRecord(record);
  }

  Future<void> deleteItem(String id) async {
    await _pb.collection('items').delete(id);
    invalidatePrefix('items');
    invalidatePrefix('stats');
    invalidatePrefix('recent');
  }

  Future<List<String>> getCategories() async {
    const key = 'categories';
    return _cache.serve<List<String>>(key, () async {
      final records = await _pb.collection('items').getFullList();
      final categories = records
          .map((r) => r.data['category'] as String?)
          .where((c) => c != null && c.isNotEmpty)
          .toSet()
          .toList();
      categories.sort();
      return categories.cast<String>();
    });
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

    final filterKey = filters.isNotEmpty ? filters.join('&&') : 'all';
    final key = 'payments:f=$filterKey,sort=$sort';

    return _cache.serve<List<Payment>>(key, () async {
      final records = await _pb.collection('payments').getFullList(
            filter: filters.isNotEmpty ? filters.join(' && ') : null,
            sort: sort,
          );
      return records.map((r) => Payment.fromRecord(r)).toList();
    });
  }

  Future<Payment> createPayment(Payment payment) async {
    final record =
        await _pb.collection('payments').create(body: payment.toJson());
    invalidatePrefix('payments');
    invalidatePrefix('stats');
    invalidatePrefix('recent');
    return Payment.fromRecord(record);
  }

  Future<Payment> updatePayment(String id, Payment payment) async {
    final record =
        await _pb.collection('payments').update(id, body: payment.toJson());
    invalidatePrefix('payments');
    invalidatePrefix('stats');
    invalidatePrefix('recent');
    return Payment.fromRecord(record);
  }

  Future<void> deletePayment(String id) async {
    await _pb.collection('payments').delete(id);
    invalidatePrefix('payments');
    invalidatePrefix('stats');
    invalidatePrefix('recent');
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

    final key = 'stats:total:shop=${shopId ?? 'all'}';
    return _cache.serve<double>(key, () async {
      final records = await _pb.collection('payments').getFullList(
            filter: filters.join(' && '),
          );
      return records.fold<double>(
          0, (sum, r) => sum + ((r.data['amount'] as num).toDouble()));
    });
  }

  Future<Map<String, double>> getMonthlySpendingByShop() async {
    const key = 'stats:spending_by_shop';
    return _cache.serve<Map<String, double>>(key, () async {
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
    });
  }

  /// Returns recent actions (items and payments combined) for the home screen
  Future<List<RecentAction>> getRecentActions({int limit = 10}) async {
    final key = 'recent:limit=$limit';
    return _cache.serve<List<RecentAction>>(key, () async {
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
    });
  }

  // ─── Date-range summaries (shops tab) ────────────────────────────────

  /// Computes totals and per-shop net within a date range, cached.
  Future<DateRangeSummary> getDateRangeSummary(
      DateTime start, DateTime end) async {
    final startStr = _dateStr(start);
    final endStr = _dateStr(end);
    final key = 'stats:summary:$startStr:$endStr';

    return _cache.serve<DateRangeSummary>(key, () async {
      // Fetch all items and payments within range (uses cache internally
      // if these methods are called first).
      final allItems = await getItems();
      final allPayments = await getPayments();

      double totalItemsAmount = 0;
      final shopTotals = <String, double>{};

      for (final item in allItems) {
        if (item.purchasedDate.isBefore(start) ||
            item.purchasedDate.isAfter(end)) continue;
        final cost = item.price * item.quantity;
        totalItemsAmount += cost;
        shopTotals[item.shopId] = (shopTotals[item.shopId] ?? 0) + cost;
      }

      double totalPaymentsAmount = 0;
      for (final payment in allPayments) {
        if (payment.paymentDate.isBefore(start) ||
            payment.paymentDate.isAfter(end)) continue;
        totalPaymentsAmount += payment.amount;
        shopTotals[payment.shopId] =
            (shopTotals[payment.shopId] ?? 0) - payment.amount;
      }

      return DateRangeSummary(
        totalItemsAmount: totalItemsAmount,
        totalPaymentsAmount: totalPaymentsAmount,
        shopTotals: shopTotals,
      );
    });
  }

  String _dateStr(DateTime date) =>
      '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
}

/// Result of [PocketBaseService.getDateRangeSummary].
class DateRangeSummary {
  final double totalItemsAmount;
  final double totalPaymentsAmount;
  final Map<String, double> shopTotals;

  const DateRangeSummary({
    required this.totalItemsAmount,
    required this.totalPaymentsAmount,
    required this.shopTotals,
  });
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
