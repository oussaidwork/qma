import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../services/pocketbase_service.dart';
import '../models/shop.dart';
import '../models/item.dart';
import '../models/payment.dart';
import 'add_item_screen.dart';
import 'add_payment_screen.dart';

class ShopDetailScreen extends StatefulWidget {
  final Shop shop;

  const ShopDetailScreen({super.key, required this.shop});

  @override
  State<ShopDetailScreen> createState() => _ShopDetailScreenState();
}

class _ShopDetailScreenState extends State<ShopDetailScreen>
    with SingleTickerProviderStateMixin {
  final _pb = PocketBaseService();
  late TabController _tabController;
  List<GroceryItem> _items = [];
  List<Payment> _payments = [];
  bool _loadingItems = true;
  bool _loadingPayments = true;
  double _monthSpent = 0;

  // Filters
  String _itemCategoryFilter = '';
  String _paymentMethodFilter = '';
  String _itemSortField = '-purchased_date';
  bool _itemAscending = false;
  String _paymentSortField = '-payment_date';
  bool _paymentAscending = false;
  List<String> _categories = [];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _tabController.addListener(() {
      if (!_tabController.indexIsChanging) setState(() {});
    });
    _loadAll();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadAll() async {
    await Future.wait([
      _loadItems(),
      _loadPayments(),
      _loadMonthlySpent(),
      _loadCategories(),
    ]);
  }

  Future<void> _loadItems() async {
    try {
      final items = await _pb.getItems(
        shopId: widget.shop.id,
        category: _itemCategoryFilter,
        sortField: _itemSortField,
        ascending: _itemAscending,
      );
      if (mounted) setState(() { _items = items; _loadingItems = false; });
    } catch (_) {
      if (mounted) setState(() => _loadingItems = false);
    }
  }

  Future<void> _loadPayments() async {
    try {
      final payments = await _pb.getPayments(
        shopId: widget.shop.id,
        paymentMethod: _paymentMethodFilter,
        sortField: _paymentSortField,
        ascending: _paymentAscending,
      );
      if (mounted) setState(() { _payments = payments; _loadingPayments = false; });
    } catch (_) {
      if (mounted) setState(() => _loadingPayments = false);
    }
  }

  Future<void> _loadMonthlySpent() async {
    try {
      final spent = await _pb.getTotalSpentThisMonth(shopId: widget.shop.id);
      if (mounted) setState(() => _monthSpent = spent);
    } catch (_) {}
  }

  Future<void> _loadCategories() async {
    try {
      final cats = await _pb.getCategories();
      if (mounted) setState(() => _categories = cats);
    } catch (_) {}
  }

  Color _limitColor() {
    if (widget.shop.monthlyLimit <= 0) return Colors.grey;
    final ratio = _monthSpent / widget.shop.monthlyLimit;
    if (ratio >= 1) return Colors.red;
    if (ratio >= 0.8) return Colors.orange;
    return Colors.green;
  }

  Future<void> _deleteItem(GroceryItem item) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Item'),
        content: Text('Delete "${item.name}"?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: FilledButton.styleFrom(backgroundColor: Theme.of(context).colorScheme.error),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirm == true) {
      await _pb.deleteItem(item.id);
      _loadItems();
      _loadMonthlySpent();
    }
  }

  Future<void> _deletePayment(Payment payment) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Payment'),
        content: Text('Delete payment of \$${payment.amount.toStringAsFixed(2)}?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: FilledButton.styleFrom(backgroundColor: Theme.of(context).colorScheme.error),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirm == true) {
      await _pb.deletePayment(payment.id);
      _loadPayments();
      _loadMonthlySpent();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final currencyFormat = NumberFormat.currency(symbol: '\$', decimalDigits: 2);

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.shop.name),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(icon: Icon(Icons.shopping_bag), text: 'Items'),
            Tab(icon: Icon(Icons.payments), text: 'Payments'),
          ],
        ),
      ),
      body: Column(
        children: [
          // ─── Shop info bar ────────────────────────────────
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            color: theme.colorScheme.surfaceContainerHighest.withOpacity(0.3),
            child: Row(
              children: [
                if (widget.shop.description != null) ...[
                  Expanded(
                    child: Text(widget.shop.description!,
                        style: theme.textTheme.bodySmall),
                  ),
                  const SizedBox(width: 12),
                ],
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text('Monthly Spent',
                        style: theme.textTheme.labelSmall
                            ?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
                    Text(
                      currencyFormat.format(_monthSpent),
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: _limitColor(),
                      ),
                    ),
                    if (widget.shop.monthlyLimit > 0)
                      Text(
                        'Limit: ${currencyFormat.format(widget.shop.monthlyLimit)}',
                        style: theme.textTheme.labelSmall,
                      ),
                  ],
                ),
              ],
            ),
          ),
          // ─── Tab content ──────────────────────────────────
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildItemsTab(theme, currencyFormat),
                _buildPaymentsTab(theme, currencyFormat),
              ],
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          if (_tabController.index == 0) {
            final saved = await Navigator.push<bool>(
              context,
              MaterialPageRoute(
                builder: (_) => AddItemScreen(shopId: widget.shop.id),
              ),
            );
            if (saved == true) { _loadItems(); _loadMonthlySpent(); }
          } else {
            final saved = await Navigator.push<bool>(
              context,
              MaterialPageRoute(
                builder: (_) => AddPaymentScreen(shopId: widget.shop.id),
              ),
            );
            if (saved == true) { _loadPayments(); _loadMonthlySpent(); }
          }
        },
        child: Icon(_tabController.index == 0 ? Icons.add_shopping_cart : Icons.add),
      ),
    );
  }

  Widget _buildItemsTab(ThemeData theme, NumberFormat currencyFormat) {
    if (_loadingItems) return const Center(child: CircularProgressIndicator());

    return Column(
      children: [
        // Filter bar
        Padding(
          padding: const EdgeInsets.all(8),
          child: Row(
            children: [
              Expanded(
                child: DropdownButtonFormField<String>(
                  value: _itemCategoryFilter.isEmpty ? null : _itemCategoryFilter,
                  decoration: const InputDecoration(
                    labelText: 'Category',
                    border: OutlineInputBorder(),
                    contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    isDense: true,
                  ),
                  items: [
                    const DropdownMenuItem(value: null, child: Text('All Categories')),
                    ..._categories.map((c) => DropdownMenuItem(value: c, child: Text(c))),
                  ],
                  onChanged: (v) {
                    setState(() => _itemCategoryFilter = v ?? '');
                    _loadItems();
                  },
                ),
              ),
              const SizedBox(width: 8),
              PopupMenuButton<String>(
                icon: const Icon(Icons.sort),
                onSelected: (field) {
                  if (_itemSortField == field) {
                    _itemAscending = !_itemAscending;
                  } else {
                    _itemSortField = field;
                    _itemAscending = field == 'name';
                  }
                  _loadItems();
                },
                itemBuilder: (_) => [
                  CheckedPopupMenuItem(
                    value: '-purchased_date',
                    checked: _itemSortField == '-purchased_date',
                    child: const Text('Date'),
                  ),
                  CheckedPopupMenuItem(
                    value: 'name',
                    checked: _itemSortField == 'name',
                    child: const Text('Name'),
                  ),
                  CheckedPopupMenuItem(
                    value: 'price',
                    checked: _itemSortField == 'price',
                    child: const Text('Price'),
                  ),
                  CheckedPopupMenuItem(
                    value: 'category',
                    checked: _itemSortField == 'category',
                    child: const Text('Category'),
                  ),
                ],
              ),
            ],
          ),
        ),
        // Items list
        Expanded(
          child: _items.isEmpty
              ? Center(
                  child: Text('No items yet',
                      style: TextStyle(color: theme.colorScheme.onSurfaceVariant)),
                )
              : RefreshIndicator(
                  onRefresh: _loadItems,
                  child: ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    itemCount: _items.length,
                    itemBuilder: (_, i) {
                      final item = _items[i];
                      final dateFormat = DateFormat('MMM dd, yyyy');
                      return Card(
                        margin: const EdgeInsets.symmetric(vertical: 3),
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor: theme.colorScheme.secondaryContainer,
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
                              style: const TextStyle(fontWeight: FontWeight.w600)),
                          subtitle: Text(
                            '${currencyFormat.format(item.price)} each • ${dateFormat.format(item.purchasedDate)}${item.category != null ? ' • ${item.category}' : ''}',
                            style: theme.textTheme.bodySmall,
                          ),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                currencyFormat.format(item.totalPrice),
                                style: theme.textTheme.titleSmall
                                    ?.copyWith(fontWeight: FontWeight.bold),
                              ),
                              const SizedBox(width: 4),
                              IconButton(
                                icon:
                                    const Icon(Icons.edit_outlined, size: 18),
                                onPressed: () async {
                                  final saved = await Navigator.push<bool>(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => AddItemScreen(
                                        shopId: widget.shop.id,
                                        item: item,
                                      ),
                                    ),
                                  );
                                  if (saved == true) {
                                    _loadItems();
                                    _loadMonthlySpent();
                                  }
                                },
                              ),
                              IconButton(
                                icon: const Icon(Icons.delete_outline,
                                    size: 18, color: Colors.red),
                                onPressed: () => _deleteItem(item),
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

  Widget _buildPaymentsTab(ThemeData theme, NumberFormat currencyFormat) {
    if (_loadingPayments) return const Center(child: CircularProgressIndicator());

    return Column(
      children: [
        // Filter bar
        Padding(
          padding: const EdgeInsets.all(8),
          child: Row(
            children: [
              Expanded(
                child: DropdownButtonFormField<String>(
                  value: _paymentMethodFilter.isEmpty ? null : _paymentMethodFilter,
                  decoration: const InputDecoration(
                    labelText: 'Method',
                    border: OutlineInputBorder(),
                    contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    isDense: true,
                  ),
                  items: [
                    const DropdownMenuItem(value: null, child: Text('All Methods')),
                    ...Payment.paymentMethods
                        .map((m) => DropdownMenuItem(value: m, child: Text(m))),
                  ],
                  onChanged: (v) {
                    setState(() => _paymentMethodFilter = v ?? '');
                    _loadPayments();
                  },
                ),
              ),
              const SizedBox(width: 8),
              PopupMenuButton<String>(
                icon: const Icon(Icons.sort),
                onSelected: (field) {
                  if (_paymentSortField == field) {
                    _paymentAscending = !_paymentAscending;
                  } else {
                    _paymentSortField = field;
                    _paymentAscending = field == 'payment_method';
                  }
                  _loadPayments();
                },
                itemBuilder: (_) => [
                  CheckedPopupMenuItem(
                    value: '-payment_date',
                    checked: _paymentSortField == '-payment_date',
                    child: const Text('Date'),
                  ),
                  CheckedPopupMenuItem(
                    value: 'amount',
                    checked: _paymentSortField == 'amount',
                    child: const Text('Amount'),
                  ),
                  CheckedPopupMenuItem(
                    value: 'payment_method',
                    checked: _paymentSortField == 'payment_method',
                    child: const Text('Method'),
                  ),
                ],
              ),
            ],
          ),
        ),
        // Payments list
        Expanded(
          child: _payments.isEmpty
              ? Center(
                  child: Text('No payments yet',
                      style: TextStyle(color: theme.colorScheme.onSurfaceVariant)),
                )
              : RefreshIndicator(
                  onRefresh: _loadPayments,
                  child: ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    itemCount: _payments.length,
                    itemBuilder: (_, i) {
                      final payment = _payments[i];
                      final dateFormat = DateFormat('MMM dd, yyyy');
                      return Card(
                        margin: const EdgeInsets.symmetric(vertical: 3),
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor: theme.colorScheme.primaryContainer,
                            child: Icon(Icons.payment,
                                color: theme.colorScheme.primary, size: 20),
                          ),
                          title: Text(
                            currencyFormat.format(payment.amount),
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                          subtitle: Text(
                            '${payment.paymentMethod} • ${dateFormat.format(payment.paymentDate)}${payment.note != null ? ' • ${payment.note}' : ''}',
                            style: theme.textTheme.bodySmall,
                          ),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                icon:
                                    const Icon(Icons.edit_outlined, size: 18),
                                onPressed: () async {
                                  final saved = await Navigator.push<bool>(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => AddPaymentScreen(
                                        shopId: widget.shop.id,
                                        payment: payment,
                                      ),
                                    ),
                                  );
                                  if (saved == true) {
                                    _loadPayments();
                                    _loadMonthlySpent();
                                  }
                                },
                              ),
                              IconButton(
                                icon: const Icon(Icons.delete_outline,
                                    size: 18, color: Colors.red),
                                onPressed: () => _deletePayment(payment),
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
}
