import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/shop.dart';
import '../models/item.dart';
import '../models/payment.dart';
import '../services/pocketbase_service.dart';

// ─── PocketBase Service Provider (singleton) ──────────────────────────

final pbServiceProvider = Provider<PocketBaseService>((ref) {
  return PocketBaseService();
});

// ─── Shops (auto-cached) ─────────────────────────────────────────────

/// Cached list of all shops.
/// Invalidated when [shopInvalidator] fires.
final shopsProvider = FutureProvider<List<Shop>>((ref) async {
  final pb = ref.read(pbServiceProvider);
  return pb.getShops();
});

/// Call ref.read(shopInvalidator) to refresh shops anywhere.
final shopInvalidator = Provider((ref) => () => ref.invalidate(shopsProvider));

// ─── Items (auto-cached per shop) ────────────────────────────────────

/// Cache key: shopId
final itemsProvider = FutureProvider.family<List<GroceryItem>, String>(
  (ref, shopId) async {
    final pb = ref.read(pbServiceProvider);
    return pb.getItems(shopId: shopId);
  },
);

/// Invalidates items for a specific shop
final itemsInvalidator = Provider((ref) => (String shopId) {
  ref.invalidate(itemsProvider(shopId));
});

// ─── Payments (auto-cached per shop) ─────────────────────────────────

final paymentsProvider = FutureProvider.family<List<Payment>, String>(
  (ref, shopId) async {
    final pb = ref.read(pbServiceProvider);
    return pb.getPayments(shopId: shopId);
  },
);

final paymentsInvalidator = Provider((ref) => (String shopId) {
  ref.invalidate(paymentsProvider(shopId));
});

// ─── Stats (auto-cached, refreshed on invalidate) ────────────────────

final monthlySpendingProvider = FutureProvider<double>((ref) async {
  final pb = ref.read(pbServiceProvider);
  return pb.getTotalSpentThisMonth();
});

final spendingByShopProvider = FutureProvider<Map<String, double>>((ref) async {
  final pb = ref.read(pbServiceProvider);
  return pb.getMonthlySpendingByShop();
});

final recentActionsProvider = FutureProvider<List<RecentAction>>((ref) async {
  final pb = ref.read(pbServiceProvider);
  return pb.getRecentActions(limit: 10);
});

final allItemsProvider = FutureProvider<List<GroceryItem>>((ref) async {
  final pb = ref.read(pbServiceProvider);
  return pb.getItems();
});

/// Invalidates ALL dashboard data at once
final dashboardInvalidator = Provider((ref) => () {
  ref.invalidate(monthlySpendingProvider);
  ref.invalidate(spendingByShopProvider);
  ref.invalidate(recentActionsProvider);
  ref.invalidate(allItemsProvider);
  ref.invalidate(shopsProvider);
});

/// Invalidates everything (shops, items, payments, dashboard)
final fullInvalidator = Provider((ref) {
  final invalidateShop = ref.read(shopInvalidator);
  final invalidateDash = ref.read(dashboardInvalidator);
  return () {
    invalidateShop();
    invalidateDash();
    // Note: family providers need explicit shop IDs to invalidate
    // For full invalidation we rely on the provider auto-recreating
    ref.invalidate(itemsProvider);
    ref.invalidate(paymentsProvider);
  };
});
