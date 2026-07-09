import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../components/inventory/inventory_list.dart';
import '../components/inventory/item_form.dart';
import '../models/models.dart';
import '../providers/app_providers.dart';
import '../theme/app_colors.dart';
import '../widgets/ui/rx_widgets.dart';

class InventoryPage extends ConsumerStatefulWidget {
  const InventoryPage({super.key});

  @override
  ConsumerState<InventoryPage> createState() => _InventoryPageState();
}

class _InventoryPageState extends ConsumerState<InventoryPage> {
  List<InventoryItem> _items = [];
  List<InventoryItem> _filtered = [];
  bool _isLoading = true;
  String _search = '';
  String _typeFilter = 'all';
  String _viewMode = 'grid';

  @override
  void initState() {
    super.initState();
    _loadItems();
  }

  Future<void> _loadItems() async {
    setState(() => _isLoading = true);
    final list = await ref.read(entityServiceProvider).listInventory(sort: '-created_date');
    setState(() {
      _items = list;
      _applyFilter();
      _isLoading = false;
    });
  }

  void _applyFilter() {
    _filtered = _items.where((item) {
      final q = _search.toLowerCase();
      final matchesSearch = item.name.toLowerCase().contains(q) || item.sku.toLowerCase().contains(q);
      final matchesType = _typeFilter == 'all' || item.itemType == _typeFilter;
      return matchesSearch && matchesType;
    }).toList();
  }

  void _openSheet([InventoryItem? item]) {
    showDialog<void>(
      context: context,
      builder: (ctx) => Dialog(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 640, maxHeight: 640),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(item == null ? 'Add New Inventory Item' : 'Edit Inventory Item', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700)),
                const SizedBox(height: 8),
                Text(item == null ? 'Fill in the details for the new item.' : 'Update the details for this item.', style: const TextStyle(color: AppColors.slate500)),
                const SizedBox(height: 16),
                Expanded(child: ItemForm(item: item, onSave: () { Navigator.pop(ctx); _loadItems(); })),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return PageScaffold(
      maxWidth: 1280,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Inventory Management', style: TextStyle(fontSize: 32, fontWeight: FontWeight.w700)),
                  Text('Track parts, components, and products.', style: TextStyle(color: AppColors.slate600)),
                ],
              ),
              RxButton(
                label: 'Add New Item',
                gradient: const LinearGradient(colors: [AppColors.blue500, AppColors.blue600]),
                icon: const Icon(LucideIcons.plus, size: 16, color: Colors.white),
                onPressed: () => _openSheet(),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 8,
            children: ['all', 'part', 'service', 'repair'].map((t) {
              final selected = _typeFilter == t;
              return InkWell(
                onTap: () => setState(() { _typeFilter = t; _applyFilter(); }),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: selected ? AppColors.blue600 : Colors.white,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: AppColors.slate200),
                  ),
                  child: Text(t, style: TextStyle(color: selected ? Colors.white : AppColors.slate600, fontWeight: FontWeight.w500)),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: RxInput(
                  hint: 'Search by name or SKU...',
                  prefix: const Icon(LucideIcons.search, size: 18, color: AppColors.slate400),
                  onChanged: (v) => setState(() { _search = v; _applyFilter(); }),
                ),
              ),
              const SizedBox(width: 12),
              Container(
                decoration: BoxDecoration(color: AppColors.slate200, borderRadius: BorderRadius.circular(8)),
                child: Row(
                  children: [
                    IconButton(
                      icon: Icon(LucideIcons.layoutGrid, color: _viewMode == 'grid' ? AppColors.foreground : AppColors.slate500),
                      onPressed: () => setState(() => _viewMode = 'grid'),
                    ),
                    IconButton(
                      icon: Icon(LucideIcons.list, color: _viewMode == 'list' ? AppColors.foreground : AppColors.slate500),
                      onPressed: () => setState(() => _viewMode = 'list'),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          if (_isLoading)
            GridView.count(
              crossAxisCount: 4,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              children: List.generate(8, (_) => const Padding(padding: EdgeInsets.all(8), child: RxSkeleton(width: double.infinity, height: 256))),
            )
          else
            InventoryList(items: _filtered, onEdit: _openSheet, onDataChange: _loadItems, viewMode: _viewMode),
        ],
      ),
    );
  }
}
