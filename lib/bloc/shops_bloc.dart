import 'package:flutter_bloc/flutter_bloc.dart';
import '../models/shop.dart';
import '../services/pocketbase_service.dart';

// ─── Time Period ─────────────────────────────────────────────────────────

enum TimePeriod { day, week, month, year }

// ─── Events ──────────────────────────────────────────────────────────────

sealed class ShopsEvent {}

final class LoadShops extends ShopsEvent {}

final class RefreshShops extends ShopsEvent {}

final class SearchShops extends ShopsEvent {
  final String query;
  SearchShops(this.query);
}

final class SortShops extends ShopsEvent {
  final String field;
  SortShops(this.field);
}

final class ToggleSortDirection extends ShopsEvent {}

final class ChangeTimePeriod extends ShopsEvent {
  final TimePeriod period;
  ChangeTimePeriod(this.period);
}

final class DeleteShopEvent extends ShopsEvent {
  final Shop shop;
  DeleteShopEvent(this.shop);
}

// ─── State ───────────────────────────────────────────────────────────────

sealed class ShopsState {}

final class ShopsInitial extends ShopsState {}

final class ShopsLoading extends ShopsState {}

final class ShopsLoaded extends ShopsState {
  final List<Shop> allShops;
  final List<Shop> filteredShops;
  final String searchQuery;
  final String sortField;
  final bool ascending;
  final TimePeriod selectedPeriod;
  final double totalItemsAmount;
  final double totalPaymentsAmount;
  final Map<String, double> shopTotals;
  final bool loadingSummary;

  ShopsLoaded({
    required this.allShops,
    required this.filteredShops,
    required this.searchQuery,
    required this.sortField,
    required this.ascending,
    required this.selectedPeriod,
    required this.totalItemsAmount,
    required this.totalPaymentsAmount,
    required this.shopTotals,
    required this.loadingSummary,
  });

  ShopsLoaded copyWith({
    List<Shop>? allShops,
    List<Shop>? filteredShops,
    String? searchQuery,
    String? sortField,
    bool? ascending,
    TimePeriod? selectedPeriod,
    double? totalItemsAmount,
    double? totalPaymentsAmount,
    Map<String, double>? shopTotals,
    bool? loadingSummary,
  }) {
    return ShopsLoaded(
      allShops: allShops ?? this.allShops,
      filteredShops: filteredShops ?? this.filteredShops,
      searchQuery: searchQuery ?? this.searchQuery,
      sortField: sortField ?? this.sortField,
      ascending: ascending ?? this.ascending,
      selectedPeriod: selectedPeriod ?? this.selectedPeriod,
      totalItemsAmount: totalItemsAmount ?? this.totalItemsAmount,
      totalPaymentsAmount: totalPaymentsAmount ?? this.totalPaymentsAmount,
      shopTotals: shopTotals ?? this.shopTotals,
      loadingSummary: loadingSummary ?? this.loadingSummary,
    );
  }
}

final class ShopsError extends ShopsState {
  final String message;
  ShopsError(this.message);
}

// ─── Bloc ────────────────────────────────────────────────────────────────

class ShopsBloc extends Bloc<ShopsEvent, ShopsState> {
  final PocketBaseService _pb;

  ShopsBloc({PocketBaseService? pocketBaseService})
      : _pb = pocketBaseService ?? PocketBaseService(),
        super(ShopsInitial()) {
    on<LoadShops>(_onLoad);
    on<RefreshShops>(_onRefresh);
    on<SearchShops>(_onSearch);
    on<SortShops>(_onSort);
    on<ToggleSortDirection>(_onToggleSort);
    on<ChangeTimePeriod>(_onChangePeriod);
    on<DeleteShopEvent>(_onDeleteShop);
  }

  (DateTime, DateTime) _getDateRange(TimePeriod period) {
    final now = DateTime.now();
    switch (period) {
      case TimePeriod.day:
        final start = DateTime(now.year, now.month, now.day);
        return (start, start.add(const Duration(days: 1)));
      case TimePeriod.week:
        final start = now.subtract(Duration(days: now.weekday - 1));
        final startDate = DateTime(start.year, start.month, start.day);
        return (startDate, startDate.add(const Duration(days: 7)));
      case TimePeriod.month:
        return (
          DateTime(now.year, now.month, 1),
          DateTime(now.year, now.month + 1, 0),
        );
      case TimePeriod.year:
        return (DateTime(now.year, 1, 1), DateTime(now.year, 12, 31));
    }
  }

  Future<void> _onLoad(LoadShops event, Emitter<ShopsState> emit) async {
    emit(ShopsLoading());
    await _fetchAll(emit);
  }

  Future<void> _onRefresh(RefreshShops event, Emitter<ShopsState> emit) async {
    await _fetchAll(emit);
  }

  Future<void> _fetchAll(Emitter<ShopsState> emit) async {
    try {
      final shops = await _pb.getShops(sortField: 'name', ascending: true);
      final (start, end) = _getDateRange(TimePeriod.month);
      final summary = await _pb.getDateRangeSummary(start, end);

      emit(ShopsLoaded(
        allShops: shops,
        filteredShops: List.of(shops),
        searchQuery: '',
        sortField: 'name',
        ascending: true,
        selectedPeriod: TimePeriod.month,
        totalItemsAmount: summary.totalItemsAmount,
        totalPaymentsAmount: summary.totalPaymentsAmount,
        shopTotals: Map.of(summary.shopTotals),
        loadingSummary: false,
      ));
    } catch (e) {
      emit(ShopsError(e.toString()));
    }
  }

  void _onSearch(SearchShops event, Emitter<ShopsState> emit) {
    final current = state;
    if (current is ShopsLoaded) {
      final query = event.query.toLowerCase();
      final filtered = query.isEmpty
          ? List<Shop>.of(current.allShops)
          : current.allShops
              .where((s) => s.name.toLowerCase().contains(query))
              .toList();
      emit(current.copyWith(
        searchQuery: event.query,
        filteredShops: filtered,
      ));
    }
  }

  Future<void> _onSort(SortShops event, Emitter<ShopsState> emit) async {
    final current = state;
    if (current is ShopsLoaded) {
      final sameField = current.sortField == event.field;
      final ascending = sameField ? !current.ascending : true;
      try {
        final shops =
            await _pb.getShops(sortField: event.field, ascending: ascending);
        emit(current.copyWith(
          allShops: shops,
          filteredShops: _applyFilter(shops, current.searchQuery),
          sortField: event.field,
          ascending: ascending,
        ));
      } catch (_) {}
    }
  }

  Future<void> _onToggleSort(
      ToggleSortDirection event, Emitter<ShopsState> emit) async {
    final current = state;
    if (current is ShopsLoaded) {
      try {
        final shops = await _pb.getShops(
          sortField: current.sortField,
          ascending: !current.ascending,
        );
        emit(current.copyWith(
          allShops: shops,
          filteredShops: _applyFilter(shops, current.searchQuery),
          ascending: !current.ascending,
        ));
      } catch (_) {}
    }
  }

  Future<void> _onChangePeriod(
      ChangeTimePeriod event, Emitter<ShopsState> emit) async {
    final current = state;
    if (current is ShopsLoaded) {
      emit(current.copyWith(
        selectedPeriod: event.period,
        loadingSummary: true,
      ));
      try {
        final (start, end) = _getDateRange(event.period);
        final summary = await _pb.getDateRangeSummary(start, end);
        if (state is ShopsLoaded) {
          emit((state as ShopsLoaded).copyWith(
            selectedPeriod: event.period,
            totalItemsAmount: summary.totalItemsAmount,
            totalPaymentsAmount: summary.totalPaymentsAmount,
            shopTotals: Map.of(summary.shopTotals),
            loadingSummary: false,
          ));
        }
      } catch (_) {
        if (state is ShopsLoaded) {
          emit((state as ShopsLoaded).copyWith(loadingSummary: false));
        }
      }
    }
  }

  Future<void> _onDeleteShop(
      DeleteShopEvent event, Emitter<ShopsState> emit) async {
    await _pb.deleteShop(event.shop.id);
    // Refresh the list after deletion
    add(RefreshShops());
  }

  List<Shop> _applyFilter(List<Shop> shops, String query) {
    if (query.isEmpty) return List.of(shops);
    final q = query.toLowerCase();
    return shops.where((s) => s.name.toLowerCase().contains(q)).toList();
  }
}
