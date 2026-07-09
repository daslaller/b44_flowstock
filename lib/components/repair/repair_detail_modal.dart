import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../constants/app_constants.dart';
import '../../models/models.dart';
import '../../providers/app_providers.dart';
import '../../theme/app_colors.dart';
import '../../widgets/inline_edit_field.dart';
import '../../widgets/status_badges.dart';
import '../../widgets/ui/rx_widgets.dart';
import 'job_comments.dart';
import 'job_line_items.dart';

const _priorities = ['low', 'medium', 'high', 'urgent'];

const _priorityColors = {
  'low': (AppColors.green100, AppColors.green700),
  'medium': (AppColors.yellow100, AppColors.yellow700),
  'high': (AppColors.orange100, AppColors.orange700),
  'urgent': (AppColors.red100, AppColors.red700),
};

class RepairDetailModal extends ConsumerStatefulWidget {
  const RepairDetailModal({super.key, required this.job, required this.onClose, this.onChanged});
  final RepairJob job;
  final VoidCallback onClose;
  final VoidCallback? onChanged;

  @override
  ConsumerState<RepairDetailModal> createState() => _RepairDetailModalState();
}

class _RepairDetailModalState extends ConsumerState<RepairDetailModal> {
  late RepairJob _job;
  Customer? _customer;
  Asset? _asset;

  @override
  void initState() {
    super.initState();
    _job = widget.job;
    _loadExtras();
  }

  Future<void> _loadExtras() async {
    final service = ref.read(entityServiceProvider);
    if (widget.job.customerId != null) {
      final cs = await service.listCustomers();
      setState(() => _customer = cs.cast<Customer?>().firstWhere((c) => c?.id == widget.job.customerId, orElse: () => null));
    }
    if (widget.job.assetId != null) {
      final as = await service.listAssets();
      setState(() => _asset = as.cast<Asset?>().firstWhere((a) => a?.id == widget.job.assetId, orElse: () => null));
    }
  }

  Future<void> _update(Map<String, dynamic> patch) async {
    await ref.read(entityServiceProvider).updateRepairJob(_job.id, patch);
    setState(() => _job = _job.copyWith(patch: patch));
    ref.read(repairModalProvider.notifier).bump();
    widget.onChanged?.call();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      insetPadding: const EdgeInsets.all(16),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 896, maxHeight: 720),
        child: Column(
          children: [
            Align(
              alignment: Alignment.centerRight,
              child: IconButton(icon: const Icon(LucideIcons.x), onPressed: widget.onClose),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Row(
                      children: [
                        Icon(LucideIcons.wrench, size: 12, color: AppColors.slate400),
                        SizedBox(width: 4),
                        Text('Ticket', style: TextStyle(fontSize: 12, color: AppColors.slate400)),
                      ],
                    ),
                    InlineEditField(
                      value: _job.title,
                      onSave: (v) => _update({'title': v}),
                      placeholder: 'Untitled',
                      className: 'text-2xl font-bold',
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      children: [
                        RepairStatusBadge(status: _job.status),
                        RxBadge(
                          label: _job.priority,
                          bgColor: Color((_priorityColors[_job.priority] ?? _priorityColors['medium']!).$1.value),
                          fgColor: Color((_priorityColors[_job.priority] ?? _priorityColors['medium']!).$2.value),
                        ),
                        for (final t in _job.tags) RxBadge(label: t, outline: true),
                      ],
                    ),
                    const SizedBox(height: 16),
                    _statusFlow(),
                    const SizedBox(height: 16),
                    _schedulingCard(),
                    const SizedBox(height: 16),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(child: _customerCard()),
                        const SizedBox(width: 16),
                        Expanded(child: _deviceCard()),
                      ],
                    ),
                    const SizedBox(height: 16),
                    JobLineItems(job: _job, onUpdate: (j) => setState(() => _job = j)),
                    const SizedBox(height: 16),
                    _detailsCard(),
                    const SizedBox(height: 16),
                    RxCard(child: JobComments(jobId: _job.id)),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _statusFlow() {
    return RxCard(
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: repairStatusConfig.entries.map((e) {
          final selected = _job.status == e.key;
          final cfg = e.value;
          return InkWell(
            onTap: () => _update({'status': e.key}),
            borderRadius: BorderRadius.circular(999),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: selected ? Color(cfg.bg.color) : AppColors.slate50,
                borderRadius: BorderRadius.circular(999),
                border: Border.all(color: selected ? Color(cfg.fg.color) : AppColors.slate200),
              ),
              child: Text(
                cfg.label,
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, color: selected ? Color(cfg.fg.color) : AppColors.slate500),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _schedulingCard() {
    return RxCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 8,
            children: [
              const Text('Priority', style: TextStyle(fontSize: 12, color: AppColors.slate400)),
              for (final p in _priorities)
                InkWell(
                  onTap: () => _update({'priority': p}),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: _job.priority == p ? (_priorityColors[p]!.$1) : AppColors.slate50,
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(color: _job.priority == p ? (_priorityColors[p]!.$2) : AppColors.slate200),
                    ),
                    child: Text(p, style: TextStyle(fontSize: 12, color: _job.priority == p ? _priorityColors[p]!.$2 : AppColors.slate500)),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Estimated (min)', style: TextStyle(fontSize: 12, color: AppColors.slate400)),
                    InlineEditField(
                      type: 'number',
                      value: _job.estimatedDurationMinutes,
                      onSave: (v) => _update({'estimated_duration_minutes': int.tryParse(v.toString()) ?? 0}),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Due date', style: TextStyle(fontSize: 12, color: AppColors.slate400)),
                    InlineEditField(
                      type: 'datetime-local',
                      value: _job.dueDate != null && _job.dueDate!.length >= 16 ? _job.dueDate!.substring(0, 16) : (_job.dueDate ?? ''),
                      onSave: (v) => _update({'due_date': v}),
                      display: (v) => Text(
                        v != null && v.toString().isNotEmpty
                            ? DateFormat('MMM d, h:mm a').format(DateTime.tryParse(v.toString()) ?? DateTime.now())
                            : '—',
                        style: TextStyle(color: v == null || v.toString().isEmpty ? AppColors.slate400 : AppColors.foreground, fontStyle: v == null || v.toString().isEmpty ? FontStyle.italic : null),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Text('Assignee', style: TextStyle(fontSize: 12, color: AppColors.slate400)),
          InlineEditField(value: _job.assignee, onSave: (v) => _update({'assignee': v}), placeholder: 'Unassigned'),
        ],
      ),
    );
  }

  Widget _customerCard() {
    return RxCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(children: [Icon(LucideIcons.user, size: 16, color: AppColors.blue500), SizedBox(width: 8), Text('Customer', style: TextStyle(fontWeight: FontWeight.w600))]),
          InlineEditField(value: _job.customerName.isNotEmpty ? _job.customerName : _customer?.name, onSave: (v) => _update({'customer_name': v}), placeholder: 'No name'),
          InlineEditField(value: _job.customerContact.isNotEmpty ? _job.customerContact : (_customer?.phone ?? _customer?.email), onSave: (v) => _update({'customer_contact': v}), placeholder: 'No contact'),
        ],
      ),
    );
  }

  Widget _deviceCard() {
    return RxCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(children: [Icon(LucideIcons.smartphone, size: 16, color: AppColors.purple500), SizedBox(width: 8), Text('Device', style: TextStyle(fontWeight: FontWeight.w600))]),
          InlineEditField(value: _job.deviceModel.isNotEmpty ? _job.deviceModel : _asset?.model, onSave: (v) => _update({'device_model': v}), placeholder: 'No model'),
          InlineEditField(value: _job.deviceType.isNotEmpty ? _job.deviceType : _asset?.deviceType, onSave: (v) => _update({'device_type': v}), placeholder: 'No type'),
          if (_asset != null)
            InlineEditField(
              value: _asset!.serialNumber,
              onSave: (v) async {
                await ref.read(entityServiceProvider).updateAsset(_asset!.id, {'serial_number': v});
                setState(() => _asset = Asset(
                      id: _asset!.id,
                      companyId: _asset!.companyId,
                      customerId: _asset!.customerId,
                      model: _asset!.model,
                      brand: _asset!.brand,
                      deviceType: _asset!.deviceType,
                      serialNumber: v.toString(),
                      condition: _asset!.condition,
                    ));
                widget.onChanged?.call();
              },
              display: (v) => Text('SN: ${v ?? '—'}', style: const TextStyle(fontSize: 12, fontFamily: 'monospace', color: AppColors.slate400)),
            ),
        ],
      ),
    );
  }

  Widget _detailsCard() {
    return RxCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(children: [Icon(LucideIcons.wrench, size: 16, color: AppColors.orange500), SizedBox(width: 8), Text('Repair Details', style: TextStyle(fontWeight: FontWeight.w600))]),
          const Text('Issue Description', style: TextStyle(fontSize: 12, color: AppColors.slate400)),
          InlineEditField(multiline: true, value: _job.issueDescription, onSave: (v) => _update({'issue_description': v}), placeholder: 'No issue noted'),
          const SizedBox(height: 8),
          const Text('Internal Notes', style: TextStyle(fontSize: 12, color: AppColors.slate400)),
          InlineEditField(multiline: true, value: _job.notes, onSave: (v) => _update({'notes': v}), placeholder: 'No internal notes'),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: AppColors.blue50, borderRadius: BorderRadius.circular(8)),
            child: Row(
              children: [
                RxSwitch(value: _job.autoNotify, onChanged: (v) => _update({'auto_notify': v})),
                const SizedBox(width: 12),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Auto-notify customer', style: TextStyle(fontWeight: FontWeight.w500)),
                      Text('Send a canned message when ordered parts arrive.', style: TextStyle(fontSize: 12, color: AppColors.slate500)),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
