import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../models/models.dart';
import '../../providers/app_providers.dart';
import '../../theme/app_colors.dart';
import '../../widgets/ui/rx_widgets.dart';

class SupplierManager extends ConsumerStatefulWidget {
  const SupplierManager({super.key});

  @override
  ConsumerState<SupplierManager> createState() => _SupplierManagerState();
}

class _SupplierManagerState extends ConsumerState<SupplierManager> {
  List<Supplier> _suppliers = [];
  bool _isLoading = true;
  bool _isSaving = false;
  Supplier? _editing;

  final _nameCtrl = TextEditingController();
  final _contactNameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _websiteCtrl = TextEditingController();
  final _addressCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();
  bool _isActive = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _contactNameCtrl.dispose();
    _emailCtrl.dispose();
    _phoneCtrl.dispose();
    _websiteCtrl.dispose();
    _addressCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final company = ref.read(companyProvider).activeCompany;
    if (company == null) return;
    setState(() => _isLoading = true);
    final list = await ref.read(entityServiceProvider).listSuppliers(sort: '-created_date');
    setState(() {
      _suppliers = list;
      _isLoading = false;
    });
  }

  void _openNew() {
    _editing = null;
    _nameCtrl.clear();
    _contactNameCtrl.clear();
    _emailCtrl.clear();
    _phoneCtrl.clear();
    _websiteCtrl.clear();
    _addressCtrl.clear();
    _notesCtrl.clear();
    _isActive = true;
    _showFormDialog();
  }

  void _openEdit(Supplier s) {
    _editing = s;
    _nameCtrl.text = s.name;
    _contactNameCtrl.text = s.contactName;
    _emailCtrl.text = s.email;
    _phoneCtrl.text = s.phone;
    _websiteCtrl.text = s.website;
    _addressCtrl.text = s.address;
    _notesCtrl.text = s.notes;
    _isActive = s.isActive;
    _showFormDialog();
  }

  void _showFormDialog() {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(_editing == null ? 'New Supplier' : 'Edit Supplier'),
        content: SizedBox(
          width: 480,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                RxInput(controller: _nameCtrl, hint: 'Supplier Name *'),
                Row(children: [
                  Expanded(child: RxInput(controller: _contactNameCtrl, hint: 'Contact Name')),
                  const SizedBox(width: 12),
                  Expanded(child: RxInput(controller: _phoneCtrl, hint: 'Phone')),
                ]),
                Row(children: [
                  Expanded(child: RxInput(controller: _emailCtrl, hint: 'Email')),
                  const SizedBox(width: 12),
                  Expanded(child: RxInput(controller: _websiteCtrl, hint: 'Website')),
                ]),
                RxInput(controller: _addressCtrl, hint: 'Address'),
                RxInput(controller: _notesCtrl, hint: 'Notes', maxLines: 2),
                Row(children: [
                  RxSwitch(value: _isActive, onChanged: (v) => setState(() => _isActive = v)),
                  const SizedBox(width: 8),
                  const Text('Active'),
                ]),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          TextButton(
            onPressed: _isSaving
                ? null
                : () async {
                    await _save();
                    if (ctx.mounted) Navigator.pop(ctx);
                  },
            child: Text(_isSaving ? 'Saving…' : 'Save Supplier'),
          ),
        ],
      ),
    );
  }

  Future<void> _save() async {
    if (_nameCtrl.text.isEmpty) return;
    setState(() => _isSaving = true);
    final company = ref.read(companyProvider).activeCompany;
    final payload = {
      'company_id': company?.id,
      'name': _nameCtrl.text,
      'contact_name': _contactNameCtrl.text,
      'email': _emailCtrl.text,
      'phone': _phoneCtrl.text,
      'website': _websiteCtrl.text,
      'address': _addressCtrl.text,
      'notes': _notesCtrl.text,
      'is_active': _isActive,
    };
    final service = ref.read(entityServiceProvider);
    if (_editing != null) {
      await service.updateSupplier(_editing!.id, payload);
    } else {
      await service.createSupplier(payload);
    }
    setState(() => _isSaving = false);
    _load();
  }

  Future<void> _delete(String id) async {
    await ref.read(entityServiceProvider).deleteSupplier(id);
    _load();
  }

  @override
  Widget build(BuildContext context) {
    return RxCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Row(
                children: [
                  Icon(LucideIcons.truck, size: 16, color: AppColors.blue500),
                  SizedBox(width: 8),
                  Text('Suppliers', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                ],
              ),
              RxButton(label: 'Add Supplier', size: RxButtonSize.sm, icon: const Icon(LucideIcons.plus, size: 14, color: Colors.white), onPressed: _openNew),
            ],
          ),
          const SizedBox(height: 16),
          if (_isLoading)
            Column(children: List.generate(3, (_) => const Padding(padding: EdgeInsets.only(bottom: 8), child: RxSkeleton(width: double.infinity, height: 64))))
          else if (_suppliers.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 40),
              child: Column(children: [
                Icon(LucideIcons.truck, size: 40, color: AppColors.slate400),
                SizedBox(height: 12),
                Text('No suppliers yet.', style: TextStyle(color: AppColors.slate400)),
              ]),
            )
          else
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, crossAxisSpacing: 12, mainAxisSpacing: 12, childAspectRatio: 1.8),
              itemCount: _suppliers.length,
              itemBuilder: (context, i) {
                final s = _suppliers[i];
                return Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(border: Border.all(color: AppColors.slate200), borderRadius: BorderRadius.circular(12)),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(child: Text(s.name, style: const TextStyle(fontWeight: FontWeight.w600), overflow: TextOverflow.ellipsis)),
                          IconButton(icon: const Icon(LucideIcons.pencil, size: 14), onPressed: () => _openEdit(s)),
                          IconButton(icon: const Icon(LucideIcons.trash2, size: 14, color: AppColors.red400), onPressed: () => _delete(s.id)),
                        ],
                      ),
                      if (s.contactName.isNotEmpty) Text(s.contactName, style: const TextStyle(fontSize: 12, color: AppColors.slate400)),
                      if (s.email.isNotEmpty) Text(s.email, style: const TextStyle(fontSize: 12, color: AppColors.slate500)),
                      if (s.phone.isNotEmpty) Text(s.phone, style: const TextStyle(fontSize: 12, color: AppColors.slate500)),
                      if (!s.isActive) const RxBadge(label: 'Inactive', outline: true),
                    ],
                  ),
                );
              },
            ),
        ],
      ),
    );
  }
}
