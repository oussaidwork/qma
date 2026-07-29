import 'package:flutter_bloc/flutter_bloc.dart';
import '../models/shop.dart';
import '../models/item.dart';
import '../models/payment.dart';
import '../services/pocketbase_service.dart';

// ─── Events ──────────────────────────────────────────────────────────────

sealed class ShopDetailEvent {}

final class LoadShopDetail extends ShopDetailEvent {
  final String shopId;
  LoadShopDetail(this.shopId);
}

final class RefreshShopDetail extends ShopDetailEvent {}

final class SetItemCategoryFilter extends ShopDetailEvent {
  final String category;
  SetItemCategoryFilter(this.category);
}

final class SetItemSort extends ShopDetailEvent {
  final String field;
  SetItemSort(this.field);
}

final class SetPaymentMethodFilter extends ShopDetailEvent {
  final String method;
  SetPaymentMethodFilter(this.method);
}

final class SetPaymentSort extends ShopDetailEvent {
  final String field;
  SetPaymentSort(this.field);
}

final class DeleteItemEvent extends ShopDetailEvent {
  final GroceryItem item;
  DeleteItemEvent(this.item);
}

final class DeletePaymentEvent extends ShopDetailEvent {
  final Payment payment;
  DeletePaymentEvent(this.payment);
}

final class ItemAdded extends ShopDetailEvent {}

final class PaymentAdded extends ShopDetailEvent {}

// ─── State ───────────────────────────────────────────────────────────────

sealed class ShopDetailState {}

final class ShopDetailInitial extends ShopDetailState {}

final class ShopDetailLoading extends ShopDetailState {}

final class ShopDetailLoaded extends ShopDetailState {
  final Shop shop;
  final List<GroceryItem> items;
  final List<Payment> payments;
  final bool loadingItems;
  final bool loadingPayments;
  final double monthSpent;
  final double itemsTotal;
  final double paymentsTotal;
  final String itemCategoryFilter;
  final String itemSortField;
  final bool itemAscending;
  final String paymentMethodFilter;
  final String paymentSortField;
  final bool paymentAscending;
  final List<String> categories;

  ShopDetailLoaded({
    required this.shop,
    required this.items,
    required this.payments,
    required this.loadingItems,
    required this.loadingPayments,
    required this.monthSpent,
    required this.itemsTotal,
    required this.paymentsTotal,
    required this.itemCategoryFilter,
    required this.itemSortField,
    required this.itemAscending,
    required this.paymentMethodFilter,
    required this.paymentSortField,
    required this.paymentAscending,
    required this.categories,
  });

  ShopDetailLoaded copyWith({
    Shop? shop,
    List<GroceryItem>? items,
    List<Payment>? payments,
    bool? loadingItems,
    bool? loadingPayments,
    double? monthSpent,
    double? itemsTotal,
    double? paymentsTotal,
    String? itemCategoryFilter,
    String? itemSortField,
    bool? itemAscending,
    String? paymentMethodFilter,
    String? paymentSortField,
    bool? paymentAscending,
    List<String>? categories,
  }) {
    return ShopDetailLoaded(
      shop: shop ?? this.shop,
      items: items ?? this.items,
      payments: payments ?? this.payments,
      loadingItems: loadingItems ?? this.loadingItems,
      loadingPayments: loadingPayments ?? this.loadingPayments,
      monthSpent: monthSpent ?? this.monthSpent,
      itemsTotal: itemsTotal ?? this.itemsTotal,
      paymentsTotal: paymentsTotal ?? this.paymentsTotal,
      itemCategoryFilter: itemCategoryFilter ?? this.itemCategoryFilter,
      itemSortField: itemSortField ?? this.itemSortField,
      itemAscending: itemAscending ?? this.itemAscending,
      paymentMethodFilter: paymentMethodFilter ?? this.paymentMethodFilter,
      paymentSortField: paymentSortField ?? this.paymentSortField,
      paymentAscending: paymentAscending ?? this.paymentAscending,
      categories: categories ?? this.categories,
    );
  }

  double get budgetRatio =>
      shop.monthlyLimit > 0 ? monthSpent / shop.monthlyLimit : 0;
}

final class ShopDetailError extends ShopDetailState {
  final String message;
  ShopDetailError(this.message);
}

// ─── Bloc ────────────────────────────────────────────────────────────────

class ShopDetailBloc extends Bloc<ShopDetailEvent, ShopDetailState> {
  final PocketBaseService _pb;
  String _shopId = '';

  ShopDetailBloc({PocketBaseService? pocketBaseService})
      : _pb = pocketBaseService ?? PocketBaseService(),
        super(ShopDetailInitial()) {
    on<LoadShopDetail>(_onLoad);
    on<RefreshShopDetail>(_onRefresh);
    on<SetItemCategoryFilter>(_onSetItemCategory);
    on<SetItemSort>(_onSetItemSort);
    on<SetPaymentMethodFilter>(_onSetPaymentMethod);
    on<SetPaymentSort>(_onSetPaymentSort);
    on<DeleteItemEvent>(_onDeleteItem);
    on<DeletePaymentEvent>(_onDeletePayment);
    on<ItemAdded>(_onItemAdded);
    on<PaymentAdded>(_onPaymentAdded);
  }

  Future<void> _onLoad(
      LoadShopDetail event, Emitter<ShopDetailState> emit) async {
    _shopId = event.shopId;
    emit(ShopDetailLoading());
    await _fetchAll(emit);
  }

  Future<void> _onRefresh(
      RefreshShopDetail event, Emitter<ShopDetailState> emit) async {
    await _fetchAll(emit);
  }

  Future<void> _fetchAll(Emitter<ShopDetailState> emit) async {
    try {
      // Load shop from cache
      final shops = await _pb.getShops();
      final shop = shops.firstWhere((s) => s.id == _shopId);

      final items = await _pb.getItems(shopId: _shopId);
      final payments = await _pb.getPayments(shopId: _shopId);
      final spent = await _pb.getTotalSpentThisMonth(shopId: _shopId);
      final cats = await _pb.getCategories();

      final itemsTotal =
          items.fold<double>(0, (s, i) => s + i.price * i.quantity);
      final paymentsTotal = payments.fold<double>(0, (s, p) => s + p.amount);

      emit(ShopDetailLoaded(
        shop: shop,
        items: items,
        payments: payments,
        loadingItems: false,
        loadingPayments: false,
        monthSpent: spent,
        itemsTotal: itemsTotal,
        paymentsTotal: paymentsTotal,
        itemCategoryFilter: '',
        itemSortField: '-purchased_date',
        itemAscending: false,
        paymentMethodFilter: '',
        paymentSortField: '-payment_date',
        paymentAscending: false,
        categories: cats,
      ));
    } catch (e) {
      emit(ShopDetailError(e.toString()));
    }
  }

  Future<void> _reloadItems(Emitter<ShopDetailState> emit) async {
    final current = state;
    if (current is! ShopDetailLoaded) return;
    emit(current.copyWith(loadingItems: true));
    try {
      final items = await _pb.getItems(
        shopId: _shopId,
        category: current.itemCategoryFilter,
        sortField: current.itemSortField,
        ascending: current.itemAscending,
      );
      final itemsTotal =
          items.fold<double>(0, (s, i) => s + i.price * i.quantity);
      if (state is ShopDetailLoaded) {
        emit((state as ShopDetailLoaded).copyWith(
          items: items,
          itemsTotal: itemsTotal,
          loadingItems: false,
        ));
      }
    } catch (_) {
      if (state is ShopDetailLoaded) {
        emit((state as ShopDetailLoaded).copyWith(loadingItems: false));
      }
    }
  }

  Future<void> _reloadPayments(Emitter<ShopDetailState> emit) async {
    final current = state;
    if (current is! ShopDetailLoaded) return;
    emit(current.copyWith(loadingPayments: true));
    try {
      final payments = await _pb.getPayments(
        shopId: _shopId,
        paymentMethod: current.paymentMethodFilter,
        sortField: current.paymentSortField,
        ascending: current.paymentAscending,
      );
      final paymentsTotal = payments.fold<double>(0, (s, p) => s + p.amount);
      if (state is ShopDetailLoaded) {
        emit((state as ShopDetailLoaded).copyWith(
          payments: payments,
          paymentsTotal: paymentsTotal,
          loadingPayments: false,
        ));
      }
    } catch (_) {
      if (state is ShopDetailLoaded) {
        emit((state as ShopDetailLoaded).copyWith(loadingPayments: false));
      }
    }
  }

  Future<void> _reloadMonthlySpent(Emitter<ShopDetailState> emit) async {
    try {
      final spent = await _pb.getTotalSpentThisMonth(shopId: _shopId);
      if (state is ShopDetailLoaded) {
        emit((state as ShopDetailLoaded).copyWith(monthSpent: spent));
      }
    } catch (_) {}
  }

  void _onSetItemCategory(
      SetItemCategoryFilter event, Emitter<ShopDetailState> emit) {
    final current = state;
    if (current is ShopDetailLoaded) {
      emit(current.copyWith(itemCategoryFilter: event.category));
      _reloadItems(emit);
    }
  }

  void _onSetItemSort(SetItemSort event, Emitter<ShopDetailState> emit) {
    final current = state;
    if (current is ShopDetailLoaded) {
      final sameField = current.itemSortField == event.field;
      emit(current.copyWith(
        itemSortField: event.field,
        itemAscending:
            sameField ? !current.itemAscending : event.field == 'name',
      ));
      _reloadItems(emit);
    }
  }

  void _onSetPaymentMethod(
      SetPaymentMethodFilter event, Emitter<ShopDetailState> emit) {
    final current = state;
    if (current is ShopDetailLoaded) {
      emit(current.copyWith(paymentMethodFilter: event.method));
      _reloadPayments(emit);
    }
  }

  void _onSetPaymentSort(SetPaymentSort event, Emitter<ShopDetailState> emit) {
    final current = state;
    if (current is ShopDetailLoaded) {
      final sameField = current.paymentSortField == event.field;
      emit(current.copyWith(
        paymentSortField: event.field,
        paymentAscending: sameField
            ? !current.paymentAscending
            : event.field == 'payment_method',
      ));
      _reloadPayments(emit);
    }
  }

  Future<void> _onDeleteItem(
      DeleteItemEvent event, Emitter<ShopDetailState> emit) async {
    await _pb.deleteItem(event.item.id);
    await _reloadItems(emit);
    await _reloadMonthlySpent(emit);
  }

  Future<void> _onDeletePayment(
      DeletePaymentEvent event, Emitter<ShopDetailState> emit) async {
    await _pb.deletePayment(event.payment.id);
    await _reloadPayments(emit);
    await _reloadMonthlySpent(emit);
  }

  Future<void> _onItemAdded(
      ItemAdded event, Emitter<ShopDetailState> emit) async {
    await _reloadItems(emit);
    await _reloadMonthlySpent(emit);
  }

  Future<void> _onPaymentAdded(
      PaymentAdded event, Emitter<ShopDetailState> emit) async {
    await _reloadPayments(emit);
    await _reloadMonthlySpent(emit);
  }
}
