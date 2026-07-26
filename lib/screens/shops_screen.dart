import 'package:flutter/material.dart';
import '../services/pocketbase_service.dart';
import '../models/shop.dart';
import 'shop_detail_screen.dart';
import 'add_edit_shop_screen.dart';

class ShopsScreen extends StatefulWidget {
  const ShopsScreen({super.key});

  @override
  State<ShopsScreen> createState() => _ShopsScreenState();
}

class _ShopsScreenState extends State<ShopsScreen> {
  final _pb = PocketBaseService();
  List<Shop> _shops = [];
  List<Shop> _filtered = [];
  bool _loading = true;
  String _searchQuery = '';
  String _sortField = 'name';
  bool _ascending = true;

  @override
  void initState() {
    super.initState();
    _loadShops();
  }

  Future<void> _loadShops() async {
    setState(() => _loading = true);
    try {
      final shops = await _pb.getShops(sortField: _sortField, ascending: _ascending);
      if (mounted) {
        setState(() {
          _shops = shops;
          _applyFilter();
          _loading = false;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _applyFilter() {
    if (_searchQuery.isEmpty) {
      _filtered = List.from(_shops);
    } else {
      final q = _searchQuery.toLowerCase();
      _filtered = _shops
          .where((s) => s.name.toLowerCase().contains(q))
          .toList();
    }
  }

  void _onSearch(String query) {
    setState(() {
      _searchQuery = query;
      _applyFilter();
    });
  }

  void _changeSort(String field) {
    if (_sortField == field) {
      _ascending = !_ascending;
    } else {
      _sortField = field;
      _ascending = true;
    }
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
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: FilledButton.styleFrom(backgroundColor: Theme.of(context).colorScheme.error),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirm == true) {
      await _pb.deleteShop(shop.id);
      _loadShops();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Shops'),
        actions: [
          PopupMenuButton<String>(
            icon: const Icon(Icons.sort),
            onSelected: _changeSort,
            itemBuilder: (_) => [
              CheckedPopupMenuItem(
                value: 'name',
                checked: _sortField == 'name',
                child: const Text('Name'),
              ),
              CheckedPopupMenuItem(
                value: 'created',
                checked: _sortField == 'created',
                child: const Text('Date Added'),
              ),
              CheckedPopupMenuItem(
                value: 'monthly_limit',
                checked: _sortField == 'monthly_limit',
                child: const Text('Monthly Limit'),
              ),
            ],
          ),
          IconButton(
            icon: Icon(_ascending ? Icons.arrow_upward : Icons.arrow_downward),
            onPressed: () {
              setState(() => _ascending = !_ascending);
              _loadShops();
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // Search
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
            child: TextField(
              decoration: InputDecoration(
                hintText: 'Search shops...',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12)),
                contentPadding: const EdgeInsets.symmetric(vertical: 0),
                filled: true,
                fillColor: theme.colorScheme.surfaceContainerHighest.withOpacity(0.3),
              ),
              onChanged: _onSearch,
            ),
          ),
          // Loading / List
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : _filtered.isEmpty
                    ? Center(
                        child: Text('No shops found',
                            style: TextStyle(
                                color: theme.colorScheme.onSurfaceVariant)))
                    : RefreshIndicator(
                        onRefresh: _loadShops,
                        child: ListView.builder(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 4),
                          itemCount: _filtered.length,
                          itemBuilder: (_, i) => Card(
                            margin: const EdgeInsets.symmetric(vertical: 4),
                            child: ListTile(
                              leading: CircleAvatar(
                                backgroundColor:
                                    theme.colorScheme.primaryContainer,
                                child: Icon(Icons.store,
                                    color: theme.colorScheme.primary),
                              ),
                              title: Text(_filtered[i].name,
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w600)),
                              subtitle: _filtered[i].monthlyLimit > 0
                                  ? Text(
                                      'Monthly limit: \$${_filtered[i].monthlyLimit.toStringAsFixed(0)}')
                                  : const Text('No limit set'),
                              trailing: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  IconButton(
                                    icon: const Icon(Icons.edit_outlined,
                                        size: 20),
                                    onPressed: () async {
                                      final updated = await Navigator.push<bool>(
                                        context,
                                        MaterialPageRoute(
                                          builder: (_) => AddEditShopScreen(
                                              shop: _filtered[i]),
                                        ),
                                      );
                                      if (updated == true) _loadShops();
                                    },
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.delete_outline,
                                        size: 20, color: Colors.red),
                                    onPressed: () =>
                                        _deleteShop(_filtered[i]),
                                  ),
                                ],
                              ),
                              onTap: () async {
                                await Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) =>
                                        ShopDetailScreen(shop: _filtered[i]),
                                  ),
                                );
                                _loadShops();
                              },
                            ),
                          ),
                        ),
                      ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          final saved = await Navigator.push<bool>(
            context,
            MaterialPageRoute(builder: (_) => const AddEditShopScreen()),
          );
          if (saved == true) _loadShops();
        },
        icon: const Icon(Icons.add),
        label: const Text('Add Shop'),
      ),
    );
  }
}
