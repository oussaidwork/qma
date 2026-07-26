import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../services/pocketbase_service.dart';
import '../models/shop.dart';
import '../models/item.dart';
import '../models/payment.dart';
import '../auth_gate.dart';
import 'shop_detail_screen.dart';
import 'add_edit_shop_screen.dart';
import 'add_item_screen.dart';
import 'add_payment_screen.dart';
import '../widgets/item_tile.dart';
import '../widgets/payment_tile.dart';
import '../theme.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _pb = PocketBaseService();
  int _currentTab = 0;

  // Dashboard data
  double _totalMonthSpent = 0;
  int _totalShops = 0;
  int _shopsOverLimit = 0;
  double _totalItemsToday = 0;
  List<GroceryItem> _recentItems = [];
  List<Payment> _recentPayments = [];
  bool _loading = true;

  // FAB
  bool _fabExpanded = false;

  // Keys to keep tab states alive
  final _dashboardKey = GlobalKey<_DashboardTabState>();
  final _shopsKey = GlobalKey<_ShopsTabState>();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadData());
  }

  void _refreshAll() {
    _dashboardKey.currentState?.load();
    _shopsKey.currentState?.load();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _loading = true);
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
      final startOfMonth = DateTime(DateTime.now().year, DateTime.now().month, 1);
      final allItems = await _pb.getItems();
      for (final item in allItems) {
        if (item.purchasedDate.isAfter(startOfMonth)) totalItems += item.quantity;
      }

      final items = await _pb.getItems(sortField: '-created');
      final payments = await _pb.getPayments(sortField: '-created');

      if (mounted) {
        setState(() {
          _totalMonthSpent = totalMonthSpent;
          _totalShops = shops.length;
          _shopsOverLimit = shopsOver;
          _totalItemsToday = totalItems;
          _recentItems = items.take(5).toList();
          _recentPayments = payments.take(5).toList();
          _loading = false;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _toggleFab() => setState(() => _fabExpanded = !_fabExpanded);

  Future<void> _addShop() async {
    _toggleFab();
    final saved = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => const AddEditShopScreen()),
    );
    if (saved == true) _refreshAll();
  }

  Future<Shop?> _pickShop() async {
    final shops = await _pb.getShops();
    if (shops.isEmpty) {
      if (!mounted) return null;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Create a shop first')),
      );
      return null;
    }
    if (!mounted) return null;
    if (shops.length == 1) return shops.first;

    final result = await showModalBottomSheet<Shop>(
      // ignore: use_build_context_synchronously
      context: context,
      builder: (ctx) => _ShopPickerSheet(shops: shops),
    );
    return result;
  }

  Future<void> _addItem() async {
    _toggleFab();
    final shop = await _pickShop();
    if (shop == null) return;
    if (!mounted) return;
    final saved = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => AddItemScreen(shopId: shop.id)),
    );
    if (saved == true) _refreshAll();
  }

  Future<void> _addPayment() async {
    _toggleFab();
    final shop = await _pickShop();
    if (shop == null) return;
    if (!mounted) return;
    final saved = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => AddPaymentScreen(shopId: shop.id)),
    );
    if (saved == true) _refreshAll();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('QMA'),
        actions: [
          IconButton(icon: const Icon(Icons.refresh), onPressed: _refreshAll),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await _pb.logout();
              if (context.mounted) {
                Navigator.of(context).pushAndRemoveUntil(
                  MaterialPageRoute(builder: (_) => const AuthGate()),
                  (_) => false,
                );
              }
            },
          ),
        ],
      ),
      body: IndexedStack(
        index: _currentTab,
        children: [
          _DashboardTab(
            key: _dashboardKey,
            loading: _loading,
            totalMonthSpent: _totalMonthSpent,
            totalShops: _totalShops,
            shopsOverLimit: _shopsOverLimit,
            totalItemsToday: _totalItemsToday,
            recentItems: _recentItems,
            recentPayments: _recentPayments,
            onRefresh: _loadData,
          ),
          _ShopsTab(key: _shopsKey),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentTab,
        onDestinationSelected: (i) => setState(() => _currentTab = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.dashboard_outlined), selectedIcon: Icon(Icons.dashboard), label: 'Dashboard'),
          NavigationDestination(icon: Icon(Icons.store_outlined), selectedIcon: Icon(Icons.store), label: 'Shops'),
        ],
      ),
      floatingActionButton: _ExpandableFab(
        expanded: _fabExpanded,
        onToggle: _toggleFab,
        onAddShop: _addShop,
        onAddItem: _addItem,
        onAddPayment: _addPayment,
      ),
    );
  }
}

// ══════════════════════════════════════════════════════════════════════════
// Dashboard Tab
// ══════════════════════════════════════════════════════════════════════════

class _DashboardTab extends StatefulWidget {
  final bool loading;
  final double totalMonthSpent;
  final int totalShops;
  final int shopsOverLimit;
  final double totalItemsToday;
  final List<GroceryItem> recentItems;
  final List<Payment> recentPayments;
  final VoidCallback onRefresh;

  const _DashboardTab({
    super.key,
    required this.loading,
    required this.totalMonthSpent,
    required this.totalShops,
    required this.shopsOverLimit,
    required this.totalItemsToday,
    required this.recentItems,
    required this.recentPayments,
    required this.onRefresh,
  });

  @override
  State<_DashboardTab> createState() => _DashboardTabState();
}

class _DashboardTabState extends State<_DashboardTab> {
  void load() => setState(() {});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cf = NumberFormat.currency(symbol: '\$', decimalDigits: 2);

    if (widget.loading) return const Center(child: CircularProgressIndicator());

    return RefreshIndicator(
      onRefresh: () async => widget.onRefresh(),
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text('Overview',
              style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 1.5,
            children: [
              GlassCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.center, children: [
                Text('Spent This Month', style: theme.textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w500)),
                const SizedBox(height: 4),
                Text(cf.format(widget.totalMonthSpent),
                    style: theme.textTheme.headlineSmall?.copyWith(color: theme.colorScheme.primary, fontWeight: FontWeight.w700)),
              ])),
              GlassCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.center, children: [
                Text('Shops', style: theme.textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w500)),
                const SizedBox(height: 4),
                Text('${widget.totalShops}', style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700)),
              ])),
              GlassCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.center, children: [
                Text('Items This Month', style: theme.textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w500)),
                const SizedBox(height: 4),
                Text(widget.totalItemsToday.toStringAsFixed(0), style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700)),
              ])),
              GlassCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.center, children: [
                Text('Over Limit', style: theme.textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w500)),
                const SizedBox(height: 4),
                Text('${widget.shopsOverLimit}',
                    style: theme.textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: widget.shopsOverLimit > 0 ? theme.colorScheme.error : null)),
              ])),
            ],
          ),
          const SizedBox(height: 24),

          // Recent Items
          Row(
            children: [
              Icon(Icons.shopping_bag, size: 20, color: theme.colorScheme.secondary),
              const SizedBox(width: 6),
              Text('Recent Items',
                  style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
            ],
          ),
          const SizedBox(height: 8),
          if (widget.recentItems.isEmpty)
            Card(child: Padding(
              padding: const EdgeInsets.all(24),
              child: Center(child: Text('No items yet', style: TextStyle(color: theme.colorScheme.onSurfaceVariant))),
            ))
          else
            ...widget.recentItems.map((item) => ItemTile(item: item, showActions: false)),
          const SizedBox(height: 20),

          // Recent Payments
          Row(
            children: [
              Icon(Icons.payment, size: 20, color: theme.colorScheme.primary),
              const SizedBox(width: 6),
              Text('Recent Payments',
                  style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
            ],
          ),
          const SizedBox(height: 8),
          if (widget.recentPayments.isEmpty)
            Card(child: Padding(
              padding: const EdgeInsets.all(24),
              child: Center(child: Text('No payments yet', style: TextStyle(color: theme.colorScheme.onSurfaceVariant))),
            ))
          else
            ...widget.recentPayments.map((p) => PaymentTile(payment: p, showActions: false)),
        ],
      ),
    );
  }
}

// ══════════════════════════════════════════════════════════════════
// Shops Tab (embedded, no Scaffold)
// ══════════════════════════════════════════════════════════════════════════

class _ShopsTab extends StatefulWidget {
  const _ShopsTab({super.key});

  @override
  State<_ShopsTab> createState() => _ShopsTabState();
}

class _ShopsTabState extends State<_ShopsTab> {
  final _pb = PocketBaseService();
  List<Shop> _shops = [];
  List<Shop> _filtered = [];
  bool _loading = true;
  String _searchQuery = '';
  String _sortField = 'name';
  bool _ascending = true;

  @override
  void initState() { super.initState(); _loadShops(); }

  Future<void> _loadShops() async {
    setState(() => _loading = true);
    try {
      final shops = await _pb.getShops(sortField: _sortField, ascending: _ascending);
      if (mounted) setState(() { _shops = shops; _applyFilter(); _loading = false; });
    } catch (e) { if (mounted) setState(() => _loading = false); }
  }

  void load() => _loadShops();

  void _applyFilter() {
    if (_searchQuery.isEmpty) { _filtered = List.from(_shops); return; }
    final q = _searchQuery.toLowerCase();
    _filtered = _shops.where((s) => s.name.toLowerCase().contains(q)).toList();
  }

  void _onSearch(String q) { setState(() { _searchQuery = q; _applyFilter(); }); }

  void _changeSort(String field) {
    if (_sortField == field) { _ascending = !_ascending; } else { _sortField = field; _ascending = true; }
    _loadShops();
  }

  Future<void> _deleteShop(Shop shop) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Shop'),
        content: Text('Delete "${shop.name}"? Items & payments will also be removed.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true),
            style: FilledButton.styleFrom(backgroundColor: Theme.of(context).colorScheme.error),
            child: const Text('Delete')),
        ],
      ),
    );
    if (confirm == true) { await _pb.deleteShop(shop.id); _loadShops(); }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
          child: Row(
            children: [
              Expanded(child: TextField(
                decoration: InputDecoration(
                  hintText: 'Search shops...', prefixIcon: const Icon(Icons.search),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  contentPadding: const EdgeInsets.symmetric(vertical: 0), filled: true,
                  fillColor: theme.colorScheme.surfaceContainerHighest.withOpacity(0.3),
                ),
                onChanged: _onSearch,
              )),
              const SizedBox(width: 4),
              PopupMenuButton<String>(
                icon: const Icon(Icons.sort), onSelected: _changeSort,
                itemBuilder: (_) => [
                  const CheckedPopupMenuItem(value: 'name', child: Text('Name')),
                  const CheckedPopupMenuItem(value: 'created', child: Text('Date Added')),
                  const CheckedPopupMenuItem(value: 'monthly_limit', child: Text('Monthly Limit')),
                ],
              ),
              IconButton(
                icon: Icon(_ascending ? Icons.arrow_upward : Icons.arrow_downward),
                onPressed: () { setState(() => _ascending = !_ascending); _loadShops(); },
              ),
            ],
          ),
        ),
        Expanded(
          child: _loading
              ? const Center(child: CircularProgressIndicator())
              : _filtered.isEmpty
                  ? Center(child: Text('No shops found', style: TextStyle(color: theme.colorScheme.onSurfaceVariant)))
                  : RefreshIndicator(
                      onRefresh: _loadShops,
                      child: ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                        itemCount: _filtered.length,
                        itemBuilder: (_, i) => Card(
                          margin: const EdgeInsets.symmetric(vertical: 4),
                          child: ListTile(
                            leading: CircleAvatar(
                              backgroundColor: theme.colorScheme.primaryContainer,
                              child: Icon(Icons.store, color: theme.colorScheme.primary),
                            ),
                            title: Text(_filtered[i].name, style: const TextStyle(fontWeight: FontWeight.w600)),
                            subtitle: _filtered[i].monthlyLimit > 0
                                ? Text('Monthly limit: \$${_filtered[i].monthlyLimit.toStringAsFixed(0)}')
                                : const Text('No limit set'),
                            trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                              IconButton(icon: const Icon(Icons.edit_outlined, size: 20),
                                onPressed: () async {
                                  final updated = await Navigator.push<bool>(context,
                                    MaterialPageRoute(builder: (_) => AddEditShopScreen(shop: _filtered[i])));
                                  if (updated == true) _loadShops();
                                }),
                              IconButton(icon: const Icon(Icons.delete_outline, size: 20, color: Colors.red),
                                onPressed: () => _deleteShop(_filtered[i])),
                            ]),
                            onTap: () async {
                              await Navigator.push(context,
                                MaterialPageRoute(builder: (_) => ShopDetailScreen(shop: _filtered[i])));
                              _loadShops();
                            },
                          ),
                        ),
                      ),
                    ),
        ),
      ],
    );
  }
}

// ══════════════════════════════════════════════════════════════════════════
// Expandable FAB  (animated via AnimatedScale/AnimatedOpacity - no controllers)
// ══════════════════════════════════════════════════════════════════════════

class _ExpandableFab extends StatelessWidget {
  final bool expanded;
  final VoidCallback onToggle;
  final VoidCallback onAddShop;
  final VoidCallback onAddItem;
  final VoidCallback onAddPayment;

  const _ExpandableFab({
    required this.expanded,
    required this.onToggle,
    required this.onAddShop,
    required this.onAddItem,
    required this.onAddPayment,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        _FabMini(expanded: expanded, label: 'Payment',
          icon: Icons.payment, color: theme.colorScheme.primary, onPressed: onAddPayment),
        const SizedBox(height: 8),
        _FabMini(expanded: expanded, label: 'Item',
          icon: Icons.shopping_bag, color: theme.colorScheme.secondary, onPressed: onAddItem),
        const SizedBox(height: 8),
        _FabMini(expanded: expanded, label: 'Shop',
          icon: Icons.store, color: theme.colorScheme.tertiary, onPressed: onAddShop),
        const SizedBox(height: 12),
        FloatingActionButton(
          onPressed: onToggle,
          heroTag: 'main_fab',
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 200),
            child: Icon(expanded ? Icons.close : Icons.add, key: ValueKey(expanded)),
          ),
        ),
      ],
    );
  }
}

class _FabMini extends StatelessWidget {
  final bool expanded;
  final String label;
  final IconData icon;
  final Color color;
  final VoidCallback onPressed;

  const _FabMini({
    required this.expanded,
    required this.label,
    required this.icon,
    required this.color,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AnimatedOpacity(
      opacity: expanded ? 1.0 : 0.0,
      duration: const Duration(milliseconds: 150),
      child: AnimatedScale(
        scale: expanded ? 1.0 : 0.0,
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOutBack,
        child: IgnorePointer(
          ignoring: !expanded,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              AnimatedOpacity(
                opacity: expanded ? 1.0 : 0.0,
                duration: const Duration(milliseconds: 100),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(8),
                    boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.15), blurRadius: 4, offset: const Offset(0, 2))],
                  ),
                  child: Text(label, style: theme.textTheme.labelMedium?.copyWith(fontWeight: FontWeight.w600)),
                ),
              ),
              const SizedBox(width: 8),
              FloatingActionButton.small(
                heroTag: 'fab_$label',
                backgroundColor: color,
                onPressed: onPressed,
                child: Icon(icon, color: Colors.white, size: 20),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ══════════════════════════════════════════════════════════════════════════
// Shop Picker Sheet
// ══════════════════════════════════════════════════════════════════════════

class _ShopPickerSheet extends StatelessWidget {
  final List<Shop> shops;
  const _ShopPickerSheet({required this.shops});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text('Select a shop',
                  style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
            ),
            const SizedBox(height: 8),
            ConstrainedBox(
              constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.4),
              child: ListView.separated(
                shrinkWrap: true,
                itemCount: shops.length,
                separatorBuilder: (_, __) => const Divider(height: 1),
                itemBuilder: (_, i) => ListTile(
                  leading: CircleAvatar(
                    backgroundColor: theme.colorScheme.primaryContainer,
                    child: Icon(Icons.store, color: theme.colorScheme.primary, size: 20),
                  ),
                  title: Text(shops[i].name),
                  subtitle: shops[i].monthlyLimit > 0
                      ? Text('Limit: \$${shops[i].monthlyLimit.toStringAsFixed(0)}')
                      : null,
                  onTap: () => Navigator.pop(context, shops[i]),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}


