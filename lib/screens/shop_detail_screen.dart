import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import '../models/shop.dart';
import '../models/item.dart';
import '../models/payment.dart';
import '../theme.dart';
import '../bloc/shop_detail_bloc.dart';
import 'add_item_screen.dart';
import 'add_payment_screen.dart';
import 'add_edit_shop_screen.dart';

class ShopDetailScreen extends StatelessWidget {
  final String shopId;

  const ShopDetailScreen({super.key, required this.shopId});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => ShopDetailBloc()..add(LoadShopDetail(shopId)),
      child: const _ShopDetailBody(),
    );
  }
}

class _ShopDetailBody extends StatefulWidget {
  const _ShopDetailBody();

  @override
  State<_ShopDetailBody> createState() => _ShopDetailBodyState();
}

class _ShopDetailBodyState extends State<_ShopDetailBody>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _tabController.addListener(() {
      if (!_tabController.indexIsChanging) setState(() {});
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ShopDetailBloc, ShopDetailState>(
      builder: (context, state) {
        return switch (state) {
          ShopDetailInitial() =>
            const Scaffold(body: Center(child: CircularProgressIndicator())),
          ShopDetailLoading() =>
            const Scaffold(body: Center(child: CircularProgressIndicator())),
          ShopDetailError(:final message) =>
            Scaffold(body: Center(child: Text('Error: $message'))),
          ShopDetailLoaded(
            :final shop,
            :final items,
            :final payments,
            :final loadingItems,
            :final loadingPayments,
            :final monthSpent,
            :final itemsTotal,
            :final paymentsTotal,
            :final itemCategoryFilter,
            :final itemSortField,
            :final itemAscending,
            :final paymentMethodFilter,
            :final paymentSortField,
            :final paymentAscending,
            :final categories,
          ) =>
            _ShopDetailView(
              tabController: _tabController,
              shop: shop,
              items: items,
              payments: payments,
              loadingItems: loadingItems,
              loadingPayments: loadingPayments,
              monthSpent: monthSpent,
              itemsTotal: itemsTotal,
              paymentsTotal: paymentsTotal,
              itemCategoryFilter: itemCategoryFilter,
              itemSortField: itemSortField,
              itemAscending: itemAscending,
              paymentMethodFilter: paymentMethodFilter,
              paymentSortField: paymentSortField,
              paymentAscending: paymentAscending,
              categories: categories,
              onEdit: () => _editShop(context, shop),
              onAddItem: () => _addItem(context, shop.id),
              onAddPayment: () => _addPayment(context, shop.id),
            ),
        };
      },
    );
  }

  Future<void> _editShop(BuildContext context, Shop shop) async {
    final saved = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => AddEditShopScreen(shop: shop),
      ),
    );
    if (saved == true && context.mounted) {
      Navigator.pop(context, true);
    }
  }

  Future<void> _addItem(BuildContext context, String shopId) async {
    final saved = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => AddItemScreen(shopId: shopId),
      ),
    );
    if (saved == true && context.mounted) {
      context.read<ShopDetailBloc>().add(ItemAdded());
    }
  }

  Future<void> _addPayment(BuildContext context, String shopId) async {
    final saved = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => AddPaymentScreen(shopId: shopId),
      ),
    );
    if (saved == true && context.mounted) {
      context.read<ShopDetailBloc>().add(PaymentAdded());
    }
  }
}

// ══════════════════════════════════════════════════════════════════════════
// Shop Detail View (pure UI, receives all data)
// ══════════════════════════════════════════════════════════════════════════

class _ShopDetailView extends StatelessWidget {
  final TabController tabController;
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
  final VoidCallback onEdit;
  final VoidCallback onAddItem;
  final VoidCallback onAddPayment;

  const _ShopDetailView({
    required this.tabController,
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
    required this.onEdit,
    required this.onAddItem,
    required this.onAddPayment,
  });

  double get _budgetRatio =>
      shop.monthlyLimit > 0 ? monthSpent / shop.monthlyLimit : 0;

  Color _limitColor(BuildContext context) {
    if (shop.monthlyLimit <= 0) return Colors.grey;
    if (_budgetRatio >= 1) return Colors.redAccent;
    if (_budgetRatio >= 0.8) return Colors.orangeAccent;
    return Colors.greenAccent;
  }

  @override
  Widget build(BuildContext context) {
    final cf = NumberFormat.currency(symbol: '\$', decimalDigits: 2);

    return Scaffold(
      appBar: AppBar(title: Text(shop.name)),
      body: Column(
        children: [
          // ─── Sticky header card ───────────────────────────
          _ShopHeaderCard(
            shop: shop,
            monthSpent: monthSpent,
            itemsTotal: itemsTotal,
            paymentsTotal: paymentsTotal,
            itemsCount: items.length,
            budgetRatio: _budgetRatio,
            limitColor: _limitColor(context),
            cf: cf,
            onEdit: onEdit,
          ),

          // ─── Tab bar ──────────────────────────────────────
          TabBar(
            controller: tabController,
            tabs: const [
              Tab(icon: Icon(Icons.shopping_bag), text: 'Items'),
              Tab(icon: Icon(Icons.payments), text: 'Payments'),
            ],
          ),

          // ─── Tab content ──────────────────────────────────
          Expanded(
            child: TabBarView(
              controller: tabController,
              children: [
                _ItemsTab(
                  items: items,
                  loading: loadingItems,
                  categories: categories,
                  categoryFilter: itemCategoryFilter,
                  sortField: itemSortField,
                  ascending: itemAscending,
                  shopId: shop.id,
                ),
                _PaymentsTab(
                  payments: payments,
                  loading: loadingPayments,
                  methodFilter: paymentMethodFilter,
                  sortField: paymentSortField,
                  ascending: paymentAscending,
                  shopId: shop.id,
                ),
              ],
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: tabController.index == 0 ? onAddItem : onAddPayment,
        child: Icon(tabController.index == 0
            ? Icons.add_shopping_cart
            : Icons.add),
      ),
    );
  }
}

// ══════════════════════════════════════════════════════════════════════════
// Items Tab
// ══════════════════════════════════════════════════════════════════════════

class _ItemsTab extends StatelessWidget {
  final List<GroceryItem> items;
  final bool loading;
  final List<String> categories;
  final String categoryFilter;
  final String sortField;
  final bool ascending;
  final String shopId;

  const _ItemsTab({
    required this.items,
    required this.loading,
    required this.categories,
    required this.categoryFilter,
    required this.sortField,
    required this.ascending,
    required this.shopId,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cf = NumberFormat.currency(symbol: '\$', decimalDigits: 2);
    final df = DateFormat('MMM dd, yyyy');

    if (loading) return const Center(child: CircularProgressIndicator());

    return Column(
      children: [
        // Filter bar
        Padding(
          padding: const EdgeInsets.all(8),
          child: Row(
            children: [
              Expanded(
                child: DropdownButtonFormField<String>(
                  value: categoryFilter.isEmpty ? null : categoryFilter,
                  decoration: const InputDecoration(
                    labelText: 'Category',
                    border: OutlineInputBorder(),
                    contentPadding:
                        EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    isDense: true,
                  ),
                  items: [
                    const DropdownMenuItem(
                        value: null, child: Text('All Categories')),
                    ...categories.map(
                        (c) => DropdownMenuItem(value: c, child: Text(c))),
                  ],
                  onChanged: (v) => context
                      .read<ShopDetailBloc>()
                      .add(SetItemCategoryFilter(v ?? '')),
                ),
              ),
              const SizedBox(width: 8),
              PopupMenuButton<String>(
                icon: const Icon(Icons.sort),
                onSelected: (field) =>
                    context.read<ShopDetailBloc>().add(SetItemSort(field)),
                itemBuilder: (_) => [
                  CheckedPopupMenuItem(
                    value: '-purchased_date',
                    checked: sortField == '-purchased_date',
                    child: const Text('Date'),
                  ),
                  CheckedPopupMenuItem(
                    value: 'name',
                    checked: sortField == 'name',
                    child: const Text('Name'),
                  ),
                  CheckedPopupMenuItem(
                    value: 'price',
                    checked: sortField == 'price',
                    child: const Text('Price'),
                  ),
                  CheckedPopupMenuItem(
                    value: 'category',
                    checked: sortField == 'category',
                    child: const Text('Category'),
                  ),
                ],
              ),
            ],
          ),
        ),
        // Items list
        Expanded(
          child: items.isEmpty
              ? Center(
                  child: Text('No items yet',
                      style: TextStyle(
                          color: theme.colorScheme.onSurfaceVariant)),
                )
              : RefreshIndicator(
                  onRefresh: () async => context
                      .read<ShopDetailBloc>()
                      .add(RefreshShopDetail()),
                  child: ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    itemCount: items.length,
                    itemBuilder: (_, i) {
                      final item = items[i];
                      return Card(
                        margin: const EdgeInsets.symmetric(vertical: 3),
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor:
                                theme.colorScheme.secondaryContainer,
                            child: Text(
                              '${item.quantity.toInt()}x',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: theme.colorScheme.secondary,
                              ),
                            ),
                          ),
                          title: Text(item.name,
                              style: const TextStyle(
                                  fontWeight: FontWeight.w600)),
                          subtitle: Text(
                            '${cf.format(item.price)} each • ${df.format(item.purchasedDate)}${item.category != null ? ' • ${item.category}' : ''}',
                            style: theme.textTheme.bodySmall,
                          ),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                cf.format(item.totalPrice),
                                style: theme.textTheme.titleSmall
                                    ?.copyWith(fontWeight: FontWeight.bold),
                              ),
                              const SizedBox(width: 4),
                              IconButton(
                                icon: const Icon(Icons.edit_outlined,
                                    size: 18),
                                onPressed: () async {
                                  final saved = await Navigator.push<bool>(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => AddItemScreen(
                                        shopId: shopId,
                                        item: item,
                                      ),
                                    ),
                                  );
                                  if (saved == true && context.mounted) {
                                    context
                                        .read<ShopDetailBloc>()
                                        .add(ItemAdded());
                                  }
                                },
                              ),
                              IconButton(
                                icon: const Icon(Icons.delete_outline,
                                    size: 18, color: Colors.red),
                                onPressed: () =>
                                    _deleteItem(context, item),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
        ),
      ],
    );
  }

  Future<void> _deleteItem(BuildContext context, GroceryItem item) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Item'),
        content: Text('Delete "${item.name}"?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancel')),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: FilledButton.styleFrom(
                backgroundColor: Theme.of(context).colorScheme.error),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirm == true && context.mounted) {
      context.read<ShopDetailBloc>().add(DeleteItemEvent(item));
    }
  }
}

// ══════════════════════════════════════════════════════════════════════════
// Payments Tab
// ══════════════════════════════════════════════════════════════════════════

class _PaymentsTab extends StatelessWidget {
  final List<Payment> payments;
  final bool loading;
  final String methodFilter;
  final String sortField;
  final bool ascending;
  final String shopId;

  const _PaymentsTab({
    required this.payments,
    required this.loading,
    required this.methodFilter,
    required this.sortField,
    required this.ascending,
    required this.shopId,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cf = NumberFormat.currency(symbol: '\$', decimalDigits: 2);
    final df = DateFormat('MMM dd, yyyy');

    if (loading) return const Center(child: CircularProgressIndicator());

    return Column(
      children: [
        // Filter bar
        Padding(
          padding: const EdgeInsets.all(8),
          child: Row(
            children: [
              Expanded(
                child: DropdownButtonFormField<String>(
                  value: methodFilter.isEmpty ? null : methodFilter,
                  decoration: const InputDecoration(
                    labelText: 'Method',
                    border: OutlineInputBorder(),
                    contentPadding:
                        EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    isDense: true,
                  ),
                  items: [
                    const DropdownMenuItem(
                        value: null, child: Text('All Methods')),
                    ...Payment.paymentMethods.map(
                        (m) => DropdownMenuItem(value: m, child: Text(m))),
                  ],
                  onChanged: (v) => context
                      .read<ShopDetailBloc>()
                      .add(SetPaymentMethodFilter(v ?? '')),
                ),
              ),
              const SizedBox(width: 8),
              PopupMenuButton<String>(
                icon: const Icon(Icons.sort),
                onSelected: (field) =>
                    context.read<ShopDetailBloc>().add(SetPaymentSort(field)),
                itemBuilder: (_) => [
                  CheckedPopupMenuItem(
                    value: '-payment_date',
                    checked: sortField == '-payment_date',
                    child: const Text('Date'),
                  ),
                  CheckedPopupMenuItem(
                    value: 'amount',
                    checked: sortField == 'amount',
                    child: const Text('Amount'),
                  ),
                  CheckedPopupMenuItem(
                    value: 'payment_method',
                    checked: sortField == 'payment_method',
                    child: const Text('Method'),
                  ),
                ],
              ),
            ],
          ),
        ),
        // Payments list
        Expanded(
          child: payments.isEmpty
              ? Center(
                  child: Text('No payments yet',
                      style: TextStyle(
                          color: theme.colorScheme.onSurfaceVariant)),
                )
              : RefreshIndicator(
                  onRefresh: () async => context
                      .read<ShopDetailBloc>()
                      .add(RefreshShopDetail()),
                  child: ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    itemCount: payments.length,
                    itemBuilder: (_, i) {
                      final payment = payments[i];
                      return Card(
                        margin: const EdgeInsets.symmetric(vertical: 3),
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor:
                                theme.colorScheme.primaryContainer,
                            child: Icon(Icons.payment,
                                color: theme.colorScheme.primary, size: 20),
                          ),
                          title: Text(
                            cf.format(payment.amount),
                            style: const TextStyle(
                                fontWeight: FontWeight.w600),
                          ),
                          subtitle: Text(
                            '${payment.paymentMethod} • ${df.format(payment.paymentDate)}${payment.note != null ? ' • ${payment.note}' : ''}',
                            style: theme.textTheme.bodySmall,
                          ),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                icon: const Icon(
                                    Icons.edit_outlined, size: 18),
                                onPressed: () async {
                                  final saved = await Navigator.push<bool>(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => AddPaymentScreen(
                                        shopId: shopId,
                                        payment: payment,
                                      ),
                                    ),
                                  );
                                  if (saved == true && context.mounted) {
                                    context
                                        .read<ShopDetailBloc>()
                                        .add(PaymentAdded());
                                  }
                                },
                              ),
                              IconButton(
                                icon: const Icon(Icons.delete_outline,
                                    size: 18, color: Colors.red),
                                onPressed: () =>
                                    _deletePayment(context, payment),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
        ),
      ],
    );
  }

  Future<void> _deletePayment(
      BuildContext context, Payment payment) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Payment'),
        content: Text(
            'Delete payment of \$${payment.amount.toStringAsFixed(2)}?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancel')),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: FilledButton.styleFrom(
                backgroundColor: Theme.of(context).colorScheme.error),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirm == true && context.mounted) {
      context.read<ShopDetailBloc>().add(DeletePaymentEvent(payment));
    }
  }
}

// ══════════════════════════════════════════════════════════════════════════
// Sticky header card
// ══════════════════════════════════════════════════════════════════════════

class _ShopHeaderCard extends StatelessWidget {
  final Shop shop;
  final double monthSpent;
  final double itemsTotal;
  final double paymentsTotal;
  final int itemsCount;
  final double budgetRatio;
  final Color limitColor;
  final NumberFormat cf;
  final VoidCallback onEdit;

  const _ShopHeaderCard({
    required this.shop,
    required this.monthSpent,
    required this.itemsTotal,
    required this.paymentsTotal,
    required this.itemsCount,
    required this.budgetRatio,
    required this.limitColor,
    required this.cf,
    required this.onEdit,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return GlassCard(
      margin: const EdgeInsets.fromLTRB(12, 12, 12, 0),
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Row 1: Shop name + edit icon
          Row(
            children: [
              Expanded(
                child: Text(
                  shop.name,
                  style: theme.textTheme.titleLarge
                      ?.copyWith(fontWeight: FontWeight.bold),
                ),
              ),
              IconButton(
                icon: const Icon(Icons.edit_outlined, size: 20),
                onPressed: onEdit,
                tooltip: 'Edit shop',
              ),
            ],
          ),

          if (shop.description != null && shop.description!.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Text(shop.description!,
                  style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant)),
            ),

          // Row 2: Summary chips
          const SizedBox(height: 4),
          Row(
            children: [
              _Stat(label: 'Items', value: '$itemsCount'),
              const SizedBox(width: 16),
              _Stat(label: 'Items Total', value: cf.format(itemsTotal)),
              const SizedBox(width: 16),
              _Stat(label: 'Payments', value: cf.format(paymentsTotal)),
            ],
          ),

          const SizedBox(height: 10),

          // Row 3: Budget bar
          Row(
            children: [
              Icon(Icons.account_balance_wallet_outlined,
                  size: 16, color: limitColor),
              const SizedBox(width: 6),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Monthly spent',
                            style: theme.textTheme.labelSmall?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant)),
                        Text(
                          '${cf.format(monthSpent)}${shop.monthlyLimit > 0 ? ' / ${cf.format(shop.monthlyLimit)}' : ''}',
                          style: theme.textTheme.labelMedium
                              ?.copyWith(fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    if (shop.monthlyLimit > 0)
                      ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: LinearProgressIndicator(
                          value: budgetRatio.clamp(0.0, 1.0),
                          backgroundColor:
                              theme.colorScheme.surfaceContainerHighest,
                          color: limitColor,
                          minHeight: 6,
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  final String label;
  final String value;

  const _Stat({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: theme.textTheme.labelSmall
                ?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
        const SizedBox(height: 2),
        Text(value,
            style: theme.textTheme.titleSmall
                ?.copyWith(fontWeight: FontWeight.w600)),
      ],
    );
  }
}
