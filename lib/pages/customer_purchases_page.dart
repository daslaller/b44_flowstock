import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../components/purchase/purchase_form_modal.dart';
import '../constants/app_constants.dart';
import '../models/models.dart';
import '../providers/app_providers.dart';
import '../theme/app_colors.dart';
import '../widgets/status_badges.dart';
import '../widgets/ui/rx_widgets.dart';

class CustomerPurchasesPage extends ConsumerStatefulWidget {
  const CustomerPurchasesPage({super.key});

  @override
  ConsumerState<CustomerPurchasesPage> createState() => _CustomerPurchasesPageState();
}

class _CustomerPurchasesPageState extends ConsumerState<CustomerPurchasesPage> {
  List<CustomerPurchase> _purchases = [];
  List<CustomerPurchase> _filtered = [];
  bool _isLoading = true;
  bool _modalOpen = false;
  CustomerPurchase? _editing;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final company = ref.read(companyProvider).activeCompany;
    if (company == null) return;
    setState(() => _isLoading = true);
    final data = await ref.read(entityServiceProvider).listCustomerPurchases(sort: '-created_date');
    setState(() { _purchases = data; _filtered = data; _isLoading = false; });
  }

  void _search(String q) {
    final lower = q.toLowerCase();
    setState(() {
      _filtered = _purchases.where((p) =>
          p.customerName.toLowerCase().contains(lower) ||
          p.deviceModel.toLowerCase().contains(lower) ||
          p.serialNumber.toLowerCase().contains(lower)).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    final statusCounts = <String, int>{};
    for (final p in _purchases) {
      statusCounts[p.status] = (statusCounts[p.status] ?? 0) + 1;
    }
    final lostGoods = _purchases.where((p) => p.isLostGoods).length;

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
                      Text('Customer Purchases', style: TextStyle(fontSize: 28, fontWeight: FontWeight.w700)),
                      Text('Trade-in assessments and device buybacks.', style: TextStyle(color: AppColors.slate500)),
                    ],
                  ),
                  RxButton(label: 'New Trade-In', icon: const Icon(LucideIcons.plus, size: 16, color: Colors.white), onPressed: () => setState(() { _editing = null; _modalOpen = true; })),
                ],
              ),
              const SizedBox(height: 16),
              Wrap(
                spacing: 8,
                children: [
                  for (final e in purchaseStatusConfig.entries)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                      decoration: BoxDecoration(color: Color(e.value.$2), borderRadius: BorderRadius.circular(999)),
                      child: Text('${e.value.$1}: ${statusCounts[e.key] ?? 0}', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Color(e.value.$3))),
                    ),
                  if (lostGoods > 0)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                      decoration: BoxDecoration(color: AppColors.amber100, borderRadius: BorderRadius.circular(999)),
                      child: Text('Lost Goods: $lostGoods', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.amber800)),
                    ),
                ],
              ),
              const SizedBox(height: 16),
              RxInput(hint: 'Search by customer, device, or serial…', prefix: const Icon(LucideIcons.search, size: 16), onChanged: _search),
              const SizedBox(height: 16),
              RxCard(
                padding: EdgeInsets.zero,
                child: _isLoading
                    ? const Padding(padding: EdgeInsets.all(48), child: Center(child: CircularProgressIndicator()))
                    : _filtered.isEmpty
                        ? const Padding(padding: EdgeInsets.all(48), child: Center(child: Text('No trade-ins yet.')))
                        : SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: DataTable(
                              columns: const [
                                DataColumn(label: Text('Customer')),
                                DataColumn(label: Text('Device')),
                                DataColumn(label: Text('Offer')),
                                DataColumn(label: Text('Status')),
                                DataColumn(label: Text('Created')),
                              ],
                              rows: _filtered.map((p) {
                                return DataRow(
                                  onSelectChanged: (_) => setState(() { _editing = p; _modalOpen = true; }),
                                  cells: [
                                    DataCell(Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        Text(p.customerName.isEmpty ? '—' : p.customerName),
                                        Text(p.customerContact, style: const TextStyle(fontSize: 12, color: AppColors.slate400)),
                                      ],
                                    )),
                                    DataCell(Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        Text(p.deviceModel.isEmpty ? '—' : p.deviceModel),
                                        Text('${p.brand} ${p.deviceType}', style: const TextStyle(fontSize: 12, color: AppColors.slate400)),
                                      ],
                                    )),
                                    DataCell(Text(p.offerPrice == null ? '—' : '€${p.offerPrice!.toStringAsFixed(0)}')),
                                    DataCell(PurchaseStatusBadge(status: p.status)),
                                    DataCell(Text(DateFormat.yMMMd().format(p.createdDate))),
                                  ],
                                );
                              }).toList(),
                            ),
                          ),
              ),
            ],
          ),
        ),
        PurchaseFormModal(
          isOpen: _modalOpen,
          purchase: _editing,
          onClose: () => setState(() => _modalOpen = false),
          onSave: () { setState(() => _modalOpen = false); _load(); },
        ),
      ],
    );
  }
}
