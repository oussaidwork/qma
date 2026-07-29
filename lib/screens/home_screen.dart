import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import '../services/pocketbase_service.dart';
import '../models/shop.dart';
import '../models/activity_item.dart';
import '../auth_gate.dart';
import 'shop_detail_screen.dart';
import 'add_edit_shop_screen.dart';
import 'add_item_screen.dart';
import 'add_payment_screen.dart';
import '../widgets/item_tile.dart';
import '../widgets/payment_tile.dart';
import '../theme.dart';
import '../bloc/dashboard_bloc.dart';
import '../bloc/shops_bloc.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _pb = PocketBaseService();
  int _currentTab = 0;
  bool _fabExpanded = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('QMA'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              context.read<DashboardBloc>().add(RefreshDashboard());
              context.read<ShopsBloc>().add(RefreshShops());
            },
          ),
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
        children: const [
          _DashboardTab(),
          _ShopsTab(),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentTab,
        onDestinationSelected: (i) => setState(() => _currentTab = i),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.dashboard_outlined),
            selectedIcon: Icon(Icons.dashboard),
            label: 'Dashboard',
          ),
          NavigationDestination(
            icon: Icon(Icons.store_outlined),
            selectedIcon: Icon(Icons.store),
            label: 'Shops',
          ),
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

  void _toggleFab() => setState(() => _fabExpanded = !_fabExpanded);

  Future<void> _addShop() async {
    _toggleFab();
    final saved = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => const AddEditShopScreen()),
    );
    if (saved == true) {
      context.read<DashboardBloc>().add(RefreshDashboard());
      context.read<ShopsBloc>().add(RefreshShops());
    }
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
    if (saved == true) {
      context.read<DashboardBloc>().add(RefreshDashboard());
      context.read<ShopsBloc>().add(RefreshShops());
    }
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
    if (saved == true) {
      context.read<DashboardBloc>().add(RefreshDashboard());
      context.read<ShopsBloc>().add(RefreshShops());
    }
  }
}

// ══════════════════════════════════════════════════════════════════════════
// Dashboard Tab
// ══════════════════════════════════════════════════════════════════════════

class _DashboardTab extends StatelessWidget {
  const _DashboardTab();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<DashboardBloc, DashboardState>(
      builder: (context, state) {
        return switch (state) {
          DashboardLoading() =>
            const Center(child: CircularProgressIndicator()),
          DashboardInitial() =>
            const Center(child: CircularProgressIndicator()),
          DashboardError(:final message) =>
            Center(child: Text('Error: $message')),
          DashboardLoaded(
            :final totalMonthSpent,
            :final totalShops,
            :final shopsOverLimit,
            :final totalItemsToday,
            :final recentActivity,
          ) =>
            _DashboardView(
              totalMonthSpent: totalMonthSpent,
              totalShops: totalShops,
              shopsOverLimit: shopsOverLimit,
              totalItemsToday: totalItemsToday,
              recentActivity: recentActivity,
              onRefresh: () =>
                  context.read<DashboardBloc>().add(RefreshDashboard()),
            ),
        };
      },
    );
  }
}

class _DashboardView extends StatelessWidget {
  final double totalMonthSpent;
  final int totalShops;
  final int shopsOverLimit;
  final double totalItemsToday;
  final List<ActivityItem> recentActivity;
  final VoidCallback onRefresh;

  const _DashboardView({
    required this.totalMonthSpent,
    required this.totalShops,
    required this.shopsOverLimit,
    required this.totalItemsToday,
    required this.recentActivity,
    required this.onRefresh,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cf = NumberFormat.currency(symbol: '\$', decimalDigits: 2);

    return RefreshIndicator(
      onRefresh: () async => onRefresh(),
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text('Overview',
              style: theme.textTheme.titleLarge
                  ?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 1.5,
            children: [
              GlassCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text('Spent This Month',
                        style: theme.textTheme.bodySmall
                            ?.copyWith(fontWeight: FontWeight.w500)),
                    const SizedBox(height: 4),
                    Text(cf.format(totalMonthSpent),
                        style: theme.textTheme.headlineSmall?.copyWith(
                            color: theme.colorScheme.primary,
                            fontWeight: FontWeight.w700)),
                  ],
                ),
              ),
              GlassCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text('Shops',
                        style: theme.textTheme.bodySmall
                            ?.copyWith(fontWeight: FontWeight.w500)),
                    const SizedBox(height: 4),
                    Text('$totalShops',
                        style: theme.textTheme.headlineSmall
                            ?.copyWith(fontWeight: FontWeight.w700)),
                  ],
                ),
              ),
              GlassCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text('Items This Month',
                        style: theme.textTheme.bodySmall
                            ?.copyWith(fontWeight: FontWeight.w500)),
                    const SizedBox(height: 4),
                    Text(totalItemsToday.toStringAsFixed(0),
                        style: theme.textTheme.headlineSmall
                            ?.copyWith(fontWeight: FontWeight.w700)),
                  ],
                ),
              ),
              GlassCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text('Over Limit',
                        style: theme.textTheme.bodySmall
                            ?.copyWith(fontWeight: FontWeight.w500)),
                    const SizedBox(height: 4),
                    Text('$shopsOverLimit',
                        style: theme.textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                            color: shopsOverLimit > 0
                                ? theme.colorScheme.error
                                : null)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),

          // Recent Activity
          Row(
            children: [
              Icon(Icons.history, size: 20, color: theme.colorScheme.secondary),
              const SizedBox(width: 6),
              Text('Recent Activity',
                  style: theme.textTheme.titleLarge
                      ?.copyWith(fontWeight: FontWeight.bold)),
            ],
          ),
          const SizedBox(height: 8),
          if (recentActivity.isEmpty)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Center(
                  child: Text('No activity yet',
                      style:
                          TextStyle(color: theme.colorScheme.onSurfaceVariant)),
                ),
              ),
            )
          else
            ...recentActivity.map((a) {
              return switch (a) {
                ItemActivity(:final item, :final shopName) =>
                  ItemTile(item: item, shopName: shopName, showActions: false),
                PaymentActivity(:final payment, :final shopName) => PaymentTile(
                    payment: payment, shopName: shopName, showActions: false),
              };
            }),
        ],
      ),
    );
  }
}

// ══════════════════════════════════════════════════════════════════════════
// Shops Tab
// ══════════════════════════════════════════════════════════════════════════

class _ShopsTab extends StatelessWidget {
  const _ShopsTab();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ShopsBloc, ShopsState>(
      builder: (context, state) {
        return switch (state) {
          ShopsInitial() => const Center(child: CircularProgressIndicator()),
          ShopsLoading() => const Center(child: CircularProgressIndicator()),
          ShopsError(:final message) => Center(child: Text('Error: $message')),
          ShopsLoaded(
            :final filteredShops,
            :final searchQuery,
            :final sortField,
            :final ascending,
            :final selectedPeriod,
            :final totalItemsAmount,
            :final totalPaymentsAmount,
            :final shopTotals,
            :final loadingSummary,
          ) =>
            _ShopsView(
              filteredShops: filteredShops,
              searchQuery: searchQuery,
              sortField: sortField,
              ascending: ascending,
              selectedPeriod: selectedPeriod,
              totalItemsAmount: totalItemsAmount,
              totalPaymentsAmount: totalPaymentsAmount,
              shopTotals: shopTotals,
              loadingSummary: loadingSummary,
            ),
        };
      },
    );
  }
}

class _ShopsView extends StatelessWidget {
  final List<Shop> filteredShops;
  final String searchQuery;
  final String sortField;
  final bool ascending;
  final TimePeriod selectedPeriod;
  final double totalItemsAmount;
  final double totalPaymentsAmount;
  final Map<String, double> shopTotals;
  final bool loadingSummary;

  const _ShopsView({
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

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cf = NumberFormat.currency(symbol: '\$', decimalDigits: 2);

    return Column(
      children: [
        // ── Summary cards ──
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
          child: Row(
            children: [
              _SummaryCard(
                icon: Icons.shopping_bag,
                label: 'Items',
                value: loadingSummary ? '...' : cf.format(totalItemsAmount),
                color: theme.colorScheme.secondary,
              ),
              const SizedBox(width: 12),
              _SummaryCard(
                icon: Icons.payment,
                label: 'Payments',
                value: loadingSummary ? '...' : cf.format(totalPaymentsAmount),
                color: theme.colorScheme.primary,
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        // ── Period filter chips ──
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            children: TimePeriod.values.map((p) {
              final selected = p == selectedPeriod;
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ChoiceChip(
                  label: Text(p.name.toUpperCase()),
                  selected: selected,
                  onSelected: (_) =>
                      context.read<ShopsBloc>().add(ChangeTimePeriod(p)),
                ),
              );
            }).toList(),
          ),
        ),
        // ── Search bar ──
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  decoration: InputDecoration(
                    hintText: 'Search shops...',
                    prefixIcon: const Icon(Icons.search),
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12)),
                    contentPadding: const EdgeInsets.symmetric(vertical: 0),
                    filled: true,
                    fillColor: theme.colorScheme.surfaceContainerHighest
                        .withOpacity(0.3),
                  ),
                  onChanged: (q) =>
                      context.read<ShopsBloc>().add(SearchShops(q)),
                ),
              ),
              const SizedBox(width: 4),
              PopupMenuButton<String>(
                icon: const Icon(Icons.sort),
                onSelected: (field) =>
                    context.read<ShopsBloc>().add(SortShops(field)),
                itemBuilder: (_) => [
                  CheckedPopupMenuItem(
                      value: 'name',
                      checked: sortField == 'name',
                      child: const Text('Name')),
                  CheckedPopupMenuItem(
                      value: 'created',
                      checked: sortField == 'created',
                      child: const Text('Date Added')),
                  CheckedPopupMenuItem(
                      value: 'monthly_limit',
                      checked: sortField == 'monthly_limit',
                      child: const Text('Monthly Limit')),
                ],
              ),
              IconButton(
                icon:
                    Icon(ascending ? Icons.arrow_upward : Icons.arrow_downward),
                onPressed: () =>
                    context.read<ShopsBloc>().add(ToggleSortDirection()),
              ),
            ],
          ),
        ),
        // ── Shop list ──
        Expanded(
          child: filteredShops.isEmpty
              ? Center(
                  child: Text('No shops found',
                      style:
                          TextStyle(color: theme.colorScheme.onSurfaceVariant)),
                )
              : RefreshIndicator(
                  onRefresh: () async =>
                      context.read<ShopsBloc>().add(RefreshShops()),
                  child: ListView.builder(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                    itemCount: filteredShops.length,
                    itemBuilder: (_, i) {
                      final shop = filteredShops[i];
                      final net = shopTotals[shop.id];
                      return Card(
                        margin: const EdgeInsets.symmetric(vertical: 4),
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor: theme.colorScheme.primaryContainer,
                            child: Icon(Icons.store,
                                color: theme.colorScheme.primary),
                          ),
                          title: Text(shop.name,
                              style:
                                  const TextStyle(fontWeight: FontWeight.w600)),
                          subtitle: Builder(builder: (_) {
                            if (net == null) {
                              return Text('No activity',
                                  style: TextStyle(
                                      color:
                                          theme.colorScheme.onSurfaceVariant));
                            }
                            final formatted = cf.format(net);
                            return Text(
                              'Total: $formatted',
                              style: TextStyle(
                                color:
                                    net >= 0 ? null : theme.colorScheme.error,
                              ),
                            );
                          }),
                          trailing:
                              Row(mainAxisSize: MainAxisSize.min, children: [
                            IconButton(
                              icon: const Icon(Icons.edit_outlined, size: 20),
                              onPressed: () async {
                                final updated = await Navigator.push<bool>(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) =>
                                        AddEditShopScreen(shop: shop),
                                  ),
                                );
                                if (updated == true) {
                                  context.read<ShopsBloc>().add(RefreshShops());
                                }
                              },
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete_outline,
                                  size: 20, color: Colors.red),
                              onPressed: () => _deleteShop(context, shop),
                            ),
                          ]),
                          onTap: () async {
                            await Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) =>
                                    ShopDetailScreen(shopId: shop.id),
                              ),
                            );
                            if (context.mounted) {
                              context.read<ShopsBloc>().add(RefreshShops());
                            }
                          },
                        ),
                      );
                    },
                  ),
                ),
        ),
      ],
    );
  }

  Future<void> _deleteShop(BuildContext context, Shop shop) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Shop'),
        content: Text(
            'Delete "${shop.name}"? Items & payments will also be removed.'),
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
    if (confirm == true) {
      if (context.mounted) {
        context.read<ShopsBloc>().add(DeleteShopEvent(shop));
      }
    }
  }
}

// ══════════════════════════════════════════════════════════════════════════
// Shared widgets
// ══════════════════════════════════════════════════════════════════════════

class _SummaryCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;

  const _SummaryCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Expanded(
      child: GlassCard(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        borderRadius: 16,
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: color.withOpacity(0.15),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: color, size: 20),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label,
                      style: theme.textTheme.bodySmall
                          ?.copyWith(fontWeight: FontWeight.w500)),
                  const SizedBox(height: 2),
                  Text(value,
                      style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700, color: color)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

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
        _FabMini(
            expanded: expanded,
            label: 'Payment',
            icon: Icons.payment,
            color: theme.colorScheme.primary,
            onPressed: onAddPayment),
        const SizedBox(height: 8),
        _FabMini(
            expanded: expanded,
            label: 'Item',
            icon: Icons.shopping_bag,
            color: theme.colorScheme.secondary,
            onPressed: onAddItem),
        const SizedBox(height: 8),
        _FabMini(
            expanded: expanded,
            label: 'Shop',
            icon: Icons.store,
            color: theme.colorScheme.tertiary,
            onPressed: onAddShop),
        const SizedBox(height: 12),
        FloatingActionButton(
          onPressed: onToggle,
          heroTag: 'main_fab',
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 200),
            child: Icon(expanded ? Icons.close : Icons.add,
                key: ValueKey(expanded)),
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
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(8),
                    boxShadow: [
                      BoxShadow(
                          color: Colors.black.withOpacity(0.15),
                          blurRadius: 4,
                          offset: const Offset(0, 2))
                    ],
                  ),
                  child: Text(label,
                      style: theme.textTheme.labelMedium
                          ?.copyWith(fontWeight: FontWeight.w600)),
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
// Shop picker bottom sheet
// ══════════════════════════════════════════════════════════════════════════

class _ShopPickerSheet extends StatelessWidget {
  final List<Shop> shops;
  const _ShopPickerSheet({required this.shops});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text('Select a shop', style: theme.textTheme.titleMedium),
          ),
          ...shops.map((s) => ListTile(
                leading: const Icon(Icons.store),
                title: Text(s.name),
                onTap: () => Navigator.pop(context, s),
              )),
        ],
      ),
    );
  }
}
