import 'package:flutter/material.dart';
import '../models/shop.dart';
import '../services/pocketbase_service.dart';

class AddEditShopScreen extends StatefulWidget {
  final Shop? shop;

  const AddEditShopScreen({super.key, this.shop});

  @override
  State<AddEditShopScreen> createState() => _AddEditShopScreenState();
}

class _AddEditShopScreenState extends State<AddEditShopScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _limitCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  bool _loading = false;
  final _pb = PocketBaseService();

  bool get _isEditing => widget.shop != null;

  @override
  void initState() {
    super.initState();
    if (widget.shop != null) {
      _nameCtrl.text = widget.shop!.name;
      _limitCtrl.text = widget.shop!.monthlyLimit > 0
          ? widget.shop!.monthlyLimit.toStringAsFixed(0)
          : '';
      _descCtrl.text = widget.shop!.description ?? '';
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _limitCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);

    try {
      final shopData = Shop(
        id: widget.shop?.id ?? '',
        name: _nameCtrl.text.trim(),
        monthlyLimit: double.tryParse(_limitCtrl.text) ?? 0,
        description: _descCtrl.text.trim().isEmpty ? null : _descCtrl.text.trim(),
        created: widget.shop?.created ?? DateTime.now(),
        updated: DateTime.now(),
      );

      if (_isEditing) {
        await _pb.updateShop(widget.shop!.id, shopData);
      } else {
        await _pb.createShop(shopData);
      }
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit Shop' : 'Add Shop'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: _nameCtrl,
                decoration: const InputDecoration(
                  labelText: 'Shop Name *',
                  prefixIcon: Icon(Icons.store),
                  border: OutlineInputBorder(),
                ),
                validator: (v) =>
                    v == null || v.trim().isEmpty ? 'Required' : null,
                textCapitalization: TextCapitalization.words,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _limitCtrl,
                decoration: const InputDecoration(
                  labelText: 'Monthly Limit (\$)',
                  prefixIcon: Icon(Icons.attach_money),
                  border: OutlineInputBorder(),
                  helperText: 'Leave empty for no limit',
                ),
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _descCtrl,
                decoration: const InputDecoration(
                  labelText: 'Description (optional)',
                  prefixIcon: Icon(Icons.description),
                  border: OutlineInputBorder(),
                ),
                maxLines: 3,
                textCapitalization: TextCapitalization.sentences,
              ),
              const SizedBox(height: 32),
              FilledButton(
                onPressed: _loading ? null : _save,
                style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(48)),
                child: _loading
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Text(_isEditing ? 'Update Shop' : 'Add Shop'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
