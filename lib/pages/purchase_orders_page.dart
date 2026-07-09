import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../components/po/po_form_modal.dart';
import '../models/models.dart';
import '../providers/app_providers.dart';
import '../theme/app_colors.dart';
import '../widgets/status_badges.dart';
import '../widgets/ui/rx_widgets.dart';

class PurchaseOrdersPage extends ConsumerStatefulWidget {
  const PurchaseOrdersPage({super.key});

  @override
  ConsumerState<PurchaseOrdersPage> createState() => _PurchaseOrdersPageState();
}

class _PurchaseOrdersPageState extends ConsumerState<PurchaseOrdersPage> {
  List<PurchaseOrder> _pos = [];
  List<PurchaseOrder> _filtered = [];
  bool _isLoading = true;
  bool _modalOpen = false;
  PurchaseOrder? _editing;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _isLoading = true);
    final data = await ref.read(entityServiceProvider).listPurchaseOrders(sort: '-created_date');
    setState(() {
      _pos = data;
      _filtered = data;
      _isLoading = false;
    });
  }

  void _filter(String q) {
    final lower = q.toLowerCase();
    setState(() {
      _filtered = _pos.where((p) => p.poNumber.toLowerCase().contains(lower) || p.supplier.toLowerCase().contains(lower)).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    final statusCounts = <String, int>{};
    for (final p in _pos) {
      statusCounts[p.status] = (statusCounts[p.status] ?? 0) + 1;
    }

    return Stack(
      children: [
        PageScaffold(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Purchase Orders', style: TextStyle(fontSize: 28, fontWeight: FontWeight.w700)),
                      Text('Manage supplier orders and receive stock.', style: TextStyle(color: AppColors.slate500)),
                    ],
                  ),
                  RxButton(label: 'New PO', icon: const Icon(LucideIcons.plus, size: 16, color: Colors.white), onPressed: () => setState(() { _editing = null; _modalOpen = true; })),
                ],
              ),
              const SizedBox(height: 16),
              Wrap(
                spacing: 8,
                children: ['draft', 'sent', 'shipped', 'received'].map((s) {
                  return Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                    decoration: BoxDecoration(color: AppColors.slate100, borderRadius: BorderRadius.circular(999)),
                    child: Text('${s[0].toUpperCase()}${s.substring(1)}: ${statusCounts[s] ?? 0}', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
                  );
                }).toList(),
              ),
              const SizedBox(height: 16),
              RxInput(hint: 'Search by PO number or supplier…', prefix: const Icon(LucideIcons.search, size: 16, color: AppColors.slate400), onChanged: _filter),
              const SizedBox(height: 16),
              RxCard(
                padding: EdgeInsets.zero,
                child: _isLoading
                    ? const Padding(padding: EdgeInsets.all(24), child: Center(child: CircularProgressIndicator()))
                    : _filtered.isEmpty
                        ? const Padding(padding: EdgeInsets.all(48), child: Center(child: Text('No purchase orders yet.')))
                        : SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: DataTable(
                              columns: const [
                                DataColumn(label: Text('PO #')),
                                DataColumn(label: Text('Supplier')),
                                DataColumn(label: Text('Date')),
                                DataColumn(label: Text('Total')),
                                DataColumn(label: Text('Status')),
                              ],
                              rows: _filtered.map((po) {
                                return DataRow(
                                  onSelectChanged: (_) => setState(() { _editing = po; _modalOpen = true; }),
                                  cells: [
                                    DataCell(Text(po.poNumber.isNotEmpty ? po.poNumber : '#${po.id.substring(po.id.length - 6).toUpperCase()}')),
                                    DataCell(Text(po.supplier)),
                                    DataCell(Text(po.orderDate.isNotEmpty ? DateFormat('MMM d, yyyy').format(DateTime.tryParse(po.orderDate) ?? DateTime.now()) : '—')),
                                    DataCell(Text('\$${po.totalAmount.toStringAsFixed(2)}')),
                                    DataCell(POStatusBadge(status: po.status)),
                                  ],
                                );
                              }).toList(),
                            ),
                          ),
              ),
            ],
          ),
        ),
        POFormModal(
          isOpen: _modalOpen,
          po: _editing,
          onClose: () => setState(() => _modalOpen = false),
          onSave: () { setState(() => _modalOpen = false); _load(); },
        ),
      ],
    );
  }
}
