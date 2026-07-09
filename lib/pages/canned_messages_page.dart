import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../constants/app_constants.dart';
import '../models/models.dart';
import '../providers/app_providers.dart';
import '../theme/app_colors.dart';
import '../widgets/ui/rx_widgets.dart';
import '../widgets/variable_textarea.dart';

class CannedMessagesPage extends ConsumerStatefulWidget {
  const CannedMessagesPage({super.key});

  @override
  ConsumerState<CannedMessagesPage> createState() => _CannedMessagesPageState();
}

class _CannedMessagesPageState extends ConsumerState<CannedMessagesPage> {
  List<CannedMessage> _messages = [];
  bool _isLoading = true;
  bool _modalOpen = false;
  CannedMessage? _editing;
  bool _isSaving = false;

  final _nameCtrl = TextEditingController();
  final _subjectCtrl = TextEditingController();
  final _bodyCtrl = TextEditingController();
  String _trigger = 'custom';
  bool _isActive = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _subjectCtrl.dispose();
    _bodyCtrl.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() => _isLoading = true);
    final list = await ref.read(entityServiceProvider).listCannedMessages(sort: '-created_date');
    setState(() { _messages = list; _isLoading = false; });
  }

  void _openNew() {
    _editing = null;
    _nameCtrl.clear();
    _subjectCtrl.clear();
    _bodyCtrl.clear();
    _trigger = 'custom';
    _isActive = true;
    setState(() => _modalOpen = true);
  }

  void _openEdit(CannedMessage m) {
    _editing = m;
    _nameCtrl.text = m.name;
    _subjectCtrl.text = m.subject;
    _bodyCtrl.text = m.body;
    _trigger = m.trigger;
    _isActive = m.isActive;
    setState(() => _modalOpen = true);
  }

  Future<void> _save() async {
    if (_nameCtrl.text.isEmpty || _bodyCtrl.text.isEmpty) return;
    setState(() => _isSaving = true);
    final payload = {'name': _nameCtrl.text, 'trigger': _trigger, 'subject': _subjectCtrl.text, 'body': _bodyCtrl.text, 'is_active': _isActive};
    final service = ref.read(entityServiceProvider);
    if (_editing != null) {
      await service.updateCannedMessage(_editing!.id, payload);
    } else {
      await service.createCannedMessage(payload);
    }
    setState(() { _isSaving = false; _modalOpen = false; });
    _load();
  }

  Future<void> _delete(String id) async {
    await ref.read(entityServiceProvider).deleteCannedMessage(id);
    _load();
  }

  String _triggerLabel(String t) => cannedTriggers.cast<(String, String)?>().firstWhere((x) => x!.$1 == t, orElse: () => ('custom', t))!.$2;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        PageScaffold(
          maxWidth: 896,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Canned Messages', style: TextStyle(fontSize: 28, fontWeight: FontWeight.w700)),
                      Text('Reusable notification templates with dynamic variables.', style: TextStyle(color: AppColors.slate500)),
                    ],
                  ),
                  RxButton(label: 'New Template', icon: const Icon(LucideIcons.plus, size: 16, color: Colors.white), onPressed: _openNew),
                ],
              ),
              const SizedBox(height: 16),
              RxCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Available Variables', style: TextStyle(fontSize: 14, color: AppColors.slate600, fontWeight: FontWeight.w500)),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: cannedVariables.map((v) => Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(color: AppColors.slate100, borderRadius: BorderRadius.circular(4)),
                            child: Text('{{${v.key}}}', style: const TextStyle(fontFamily: 'monospace', fontSize: 12)),
                          )).toList(),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              if (_isLoading)
                const Center(child: CircularProgressIndicator())
              else if (_messages.isEmpty)
                const Center(child: Padding(padding: EdgeInsets.all(48), child: Text('No templates yet.')))
              else
                for (final m in _messages)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: RxCard(
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Text(m.name, style: const TextStyle(fontWeight: FontWeight.w600)),
                                    const SizedBox(width: 8),
                                    RxBadge(label: _triggerLabel(m.trigger), bgColor: AppColors.blue50, fgColor: AppColors.blue700),
                                  ],
                                ),
                                if (m.subject.isNotEmpty) Text('Subject: ${m.subject}', style: const TextStyle(fontSize: 12, color: AppColors.slate400)),
                                Text(m.body, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontFamily: 'monospace', fontSize: 14)),
                              ],
                            ),
                          ),
                          IconButton(icon: const Icon(LucideIcons.pencil, size: 16), onPressed: () => _openEdit(m)),
                          IconButton(icon: const Icon(LucideIcons.trash2, size: 16, color: AppColors.red400), onPressed: () => _delete(m.id)),
                        ],
                      ),
                    ),
                  ),
            ],
          ),
        ),
        if (_modalOpen)
          Dialog(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 640, maxHeight: 560),
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(_editing == null ? 'New Canned Message' : 'Edit Template', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
                    const SizedBox(height: 16),
                    Expanded(
                      child: SingleChildScrollView(
                        child: Column(
                          children: [
                            Row(children: [
                              Expanded(child: RxInput(controller: _nameCtrl, hint: 'Template Name')),
                              const SizedBox(width: 12),
                              Expanded(
                                child: DropdownButtonFormField<String>(
                                  value: _trigger,
                                  items: cannedTriggers.map((t) => DropdownMenuItem(value: t.$1, child: Text(t.$2))).toList(),
                                  onChanged: (v) => setState(() => _trigger = v ?? 'custom'),
                                ),
                              ),
                            ]),
                            const SizedBox(height: 12),
                            RxInput(controller: _subjectCtrl, hint: 'Subject (optional)'),
                            const SizedBox(height: 12),
                            VariableTextarea(
                              controller: _bodyCtrl,
                              value: _bodyCtrl.text,
                              onChanged: (v) => _bodyCtrl.text = v,
                              variables: cannedVariables,
                              rows: 6,
                              dropPosition: 'down',
                              placeholder: 'Hi {{customer_name}}…',
                            ),
                            Row(children: [
                              RxSwitch(value: _isActive, onChanged: (v) => setState(() => _isActive = v)),
                              const SizedBox(width: 8),
                              const Text('Active'),
                            ]),
                          ],
                        ),
                      ),
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        RxButton(label: 'Cancel', variant: RxButtonVariant.outline, onPressed: () => setState(() => _modalOpen = false)),
                        const SizedBox(width: 8),
                        RxButton(label: _isSaving ? 'Saving…' : 'Save Template', onPressed: _isSaving ? null : _save),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}
