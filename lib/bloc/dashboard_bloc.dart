import 'package:flutter_bloc/flutter_bloc.dart';
import '../models/activity_item.dart';
import '../services/pocketbase_service.dart';

// ─── Events ──────────────────────────────────────────────────────────────

sealed class DashboardEvent {}

final class LoadDashboard extends DashboardEvent {}

final class RefreshDashboard extends DashboardEvent {}

// ─── State ───────────────────────────────────────────────────────────────

sealed class DashboardState {}

final class DashboardInitial extends DashboardState {}

final class DashboardLoading extends DashboardState {}

final class DashboardLoaded extends DashboardState {
  final double totalMonthSpent;
  final int totalShops;
  final int shopsOverLimit;
  final double totalItemsToday;
  final List<ActivityItem> recentActivity;

  DashboardLoaded({
    required this.totalMonthSpent,
    required this.totalShops,
    required this.shopsOverLimit,
    required this.totalItemsToday,
    required this.recentActivity,
  });
}

final class DashboardError extends DashboardState {
  final String message;
  DashboardError(this.message);
}

// ─── Bloc ────────────────────────────────────────────────────────────────

class DashboardBloc extends Bloc<DashboardEvent, DashboardState> {
  final PocketBaseService _pb;

  DashboardBloc({PocketBaseService? pocketBaseService})
      : _pb = pocketBaseService ?? PocketBaseService(),
        super(DashboardInitial()) {
    on<LoadDashboard>(_onLoad);
    on<RefreshDashboard>(_onRefresh);
  }

  Future<void> _onLoad(
      LoadDashboard event, Emitter<DashboardState> emit) async {
    emit(DashboardLoading());
    await _fetchDashboard(emit);
  }

  Future<void> _onRefresh(
      RefreshDashboard event, Emitter<DashboardState> emit) async {
    await _fetchDashboard(emit);
  }

  Future<void> _fetchDashboard(Emitter<DashboardState> emit) async {
    try {
      final shops = await _pb.getShops();
      final totalMonthSpent = await _pb.getTotalSpentThisMonth();
      final spendingByShop = await _pb.getMonthlySpendingByShop();

      int shopsOver = 0;
      for (final shop in shops) {
        final spent = spendingByShop[shop.id] ?? 0;
        if (shop.monthlyLimit > 0 && spent > shop.monthlyLimit) shopsOver++;
      }

      double totalItems = 0;
      final startOfMonth =
          DateTime(DateTime.now().year, DateTime.now().month, 1);
      final allItems = await _pb.getItems();
      for (final item in allItems) {
        if (item.purchasedDate.isAfter(startOfMonth)) {
          totalItems += item.quantity;
        }
      }

      final items = await _pb.getItems(sortField: '-created');
      final payments = await _pb.getPayments(sortField: '-created');

      final shopMap = {for (final s in shops) s.id: s.name};

      final combined = <ActivityItem>[
        ...items.map((i) => ItemActivity(i, shopName: shopMap[i.shopId])),
        ...payments.map((p) => PaymentActivity(p, shopName: shopMap[p.shopId])),
      ];
      combined.sort((a, b) => b.created.compareTo(a.created));

      emit(DashboardLoaded(
        totalMonthSpent: totalMonthSpent,
        totalShops: shops.length,
        shopsOverLimit: shopsOver,
        totalItemsToday: totalItems,
        recentActivity: combined.take(10).toList(),
      ));
    } catch (e) {
      emit(DashboardError(e.toString()));
    }
  }
}
