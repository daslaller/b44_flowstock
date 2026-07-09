import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../models/models.dart';
import '../providers/app_providers.dart';
import '../theme/app_colors.dart';
import '../widgets/ui/rx_widgets.dart';

class RepairIntakePage extends ConsumerStatefulWidget {
  const RepairIntakePage({super.key, this.initialParsed, this.rawInput});
  final ParsedIntake? initialParsed;
  final String? rawInput;

  @override
  ConsumerState<RepairIntakePage> createState() => _RepairIntakePageState();
}

class _RepairIntakePageState extends ConsumerState<RepairIntakePage> {
  late int _step;
  late TextEditingController _rawCtrl;
  ParsedIntake? _parsed;
  bool _isParsing = false;
  bool _isSaving = false;
  final _contactCtrl = TextEditingController();
  final _extraNotesCtrl = TextEditingController();
  final _dueDateCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _parsed = widget.initialParsed;
    _step = _parsed != null ? 2 : 1;
    _rawCtrl = TextEditingController(text: widget.rawInput ?? '');
  }

  @override
  void dispose() {
    _rawCtrl.dispose();
    _contactCtrl.dispose();
    _extraNotesCtrl.dispose();
    _dueDateCtrl.dispose();
    super.dispose();
  }

  Future<void> _parse() async {
    if (_rawCtrl.text.trim().isEmpty) return;
    setState(() => _isParsing = true);
    final result = await ref.read(entityServiceProvider).invokeLLM(
          prompt: 'You are a repair shop intake assistant. Parse: "${_rawCtrl.text}"',
        );
    setState(() {
      _parsed = ParsedIntake.fromJson(result);
      _step = 2;
      _isParsing = false;
    });
  }

  Future<void> _save() async {
    if (_parsed == null) return;
    setState(() => _isSaving = true);
    final company = ref.read(companyProvider).activeCompany;
    final service = ref.read(entityServiceProvider);
    Customer? customer;
    if (_parsed!.customerName.isNotEmpty && company != null) {
      final existing = await service.filterCustomers({'company_id': company.id, 'name': _parsed!.customerName});
      if (existing.isNotEmpty) {
        customer = existing.first;
      } else {
        customer = await service.createCustomer({
          'company_id': company.id,
          'name': _parsed!.customerName,
          if (_contactCtrl.text.contains('@')) 'email': _contactCtrl.text else 'phone': _contactCtrl.text,
        });
      }
    }
    Asset? asset;
    if (customer != null && _parsed!.deviceModel.isNotEmpty) {
      final assets = await service.filterAssets({'customer_id': customer.id});
      asset = assets.cast<Asset?>().firstWhere(
            (a) => a != null && a.model.toLowerCase().contains(_parsed!.deviceModel.toLowerCase()),
            orElse: () => null,
          );
      asset ??= await service.createAsset({
        'company_id': company!.id,
        'customer_id': customer.id,
        'model': _parsed!.deviceModel,
        'brand': _parsed!.brand,
        'device_type': _parsed!.deviceType,
      });
    }
    final job = await service.createRepairJob({
      'company_id': company?.id,
      'customer_id': customer?.id,
      'asset_id': asset?.id,
      'title': _parsed!.serviceTitle.isNotEmpty ? _parsed!.serviceTitle : _rawCtrl.text,
      'customer_name': _parsed!.customerName,
      'customer_contact': _contactCtrl.text,
      'device_type': _parsed!.deviceType,
      'device_model': _parsed!.deviceModel,
      'issue_description': _extraNotesCtrl.text.isNotEmpty ? _extraNotesCtrl.text : _parsed!.issueDescription,
      'status': 'intake',
      'priority': 'medium',
      'estimated_duration_minutes': _parsed!.estimatedDurationMinutes,
      'due_date': _dueDateCtrl.text.isEmpty ? null : _dueDateCtrl.text,
      'ai_parsed': true,
      'intake_raw': _rawCtrl.text,
      'tags': _parsed!.tags,
    });
    setState(() => _isSaving = false);
    if (!mounted) return;
    context.go('/kanban');
    ref.read(repairModalProvider.notifier).openRepair(job);
  }

  @override
  Widget build(BuildContext context) {
    return PageScaffold(
      maxWidth: 672,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text('New Repair', style: TextStyle(fontSize: 28, fontWeight: FontWeight.w700)),
          const Text('Fast intake — just type what the customer says.', style: TextStyle(color: AppColors.slate500)),
          const SizedBox(height: 24),
          Row(
            children: [
              for (var i = 0; i < 3; i++) ...[
                _StepChip(label: ['Intake', 'Review', 'Details'][i], step: i + 1, current: _step),
                if (i < 2) const Expanded(child: Divider()),
              ],
            ],
          ),
          const SizedBox(height: 24),
          if (_step == 1) _step1(),
          if (_step == 2 && _parsed != null) _step2(),
          if (_step == 3) _step3(),
        ],
      ),
    );
  }

  Widget _step1() => RxCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text('What\'s the repair?', style: TextStyle(fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            RxInput(controller: _rawCtrl, hint: 'Customer name and repair description…', maxLines: 4),
            const SizedBox(height: 16),
            RxButton(
              label: _isParsing ? 'Parsing with AI...' : 'Parse & Continue',
              gradient: const LinearGradient(colors: [AppColors.blue500, AppColors.purple600]),
              onPressed: _isParsing || _rawCtrl.text.trim().isEmpty ? null : _parse,
            ),
          ],
        ),
      );

  Widget _step2() {
    final p = _parsed!;
    return RxCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('AI Parsed — Review & Edit', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 18)),
              RxButton(label: 'Edit input', variant: RxButtonVariant.ghost, size: RxButtonSize.sm, onPressed: () => setState(() => _step = 1)),
            ],
          ),
          const SizedBox(height: 16),
          _parsedField('Customer', p.customerName, (v) => setState(() => _parsed = ParsedIntake(customerName: v, deviceModel: p.deviceModel, brand: p.brand, deviceType: p.deviceType, serviceTitle: p.serviceTitle, issueDescription: p.issueDescription, estimatedDurationMinutes: p.estimatedDurationMinutes, tags: p.tags, suggestedPriceNote: p.suggestedPriceNote))),
          _parsedField('Service', p.serviceTitle, (v) => setState(() => _parsed = ParsedIntake(customerName: p.customerName, deviceModel: p.deviceModel, brand: p.brand, deviceType: p.deviceType, serviceTitle: v, issueDescription: p.issueDescription, estimatedDurationMinutes: p.estimatedDurationMinutes, tags: p.tags, suggestedPriceNote: p.suggestedPriceNote))),
          if (p.suggestedPriceNote.isNotEmpty)
            Container(
              padding: const EdgeInsets.all(12),
              margin: const EdgeInsets.only(top: 8),
              decoration: BoxDecoration(color: AppColors.yellow100, borderRadius: BorderRadius.circular(8)),
              child: Text('💡 ${p.suggestedPriceNote}'),
            ),
          const SizedBox(height: 16),
          RxButton(label: 'Looks good — Continue', gradient: const LinearGradient(colors: [AppColors.blue500, AppColors.purple600]), onPressed: () => setState(() => _step = 3)),
        ],
      ),
    );
  }

  Widget _step3() => RxCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text('A few more details', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 18)),
            const SizedBox(height: 16),
            RxInput(controller: _contactCtrl, hint: 'Phone or email'),
            const SizedBox(height: 12),
            RxInput(controller: _extraNotesCtrl, hint: 'Additional notes', maxLines: 3),
            const SizedBox(height: 12),
            RxInput(controller: _dueDateCtrl, hint: 'Due date (optional)'),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(child: RxButton(label: 'Back', variant: RxButtonVariant.outline, onPressed: () => setState(() => _step = 2))),
                const SizedBox(width: 12),
                Expanded(child: RxButton(label: _isSaving ? 'Creating...' : 'Create Repair Job', gradient: const LinearGradient(colors: [AppColors.blue500, AppColors.purple600]), onPressed: _isSaving ? null : _save)),
              ],
            ),
          ],
        ),
      );

  Widget _parsedField(String label, String value, ValueChanged<String> onChanged) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(color: AppColors.slate50, borderRadius: BorderRadius.circular(12), border: Border.all(color: AppColors.slate100)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: const TextStyle(fontSize: 12, color: AppColors.slate400)),
            RxInput(hint: value, onChanged: onChanged),
          ],
        ),
      ),
    );
  }
}

class _StepChip extends StatelessWidget {
  const _StepChip({required this.label, required this.step, required this.current});
  final String label;
  final int step;
  final int current;

  @override
  Widget build(BuildContext context) {
    final done = current > step;
    final active = current == step;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: active ? AppColors.blue600 : (done ? AppColors.green100 : AppColors.slate100),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (done) const Icon(LucideIcons.checkCircle, size: 12, color: AppColors.green700),
          if (done) const SizedBox(width: 4),
          Text(label, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: active ? Colors.white : (done ? AppColors.green700 : AppColors.slate400))),
        ],
      ),
    );
  }
}
