import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../components/kanban/kanban_column.dart';
import '../components/kanban/repair_job_form_modal.dart';
import '../constants/app_constants.dart';
import '../models/models.dart';
import '../providers/app_providers.dart';
import '../theme/app_colors.dart';
import '../widgets/ui/rx_widgets.dart';

class KanbanPage extends ConsumerStatefulWidget {
  const KanbanPage({super.key});

  @override
  ConsumerState<KanbanPage> createState() => _KanbanPageState();
}

class _KanbanPageState extends ConsumerState<KanbanPage> {
  final Map<String, List<RepairJob>> _columns = {};
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadKanbanData();
  }

  Future<void> _loadKanbanData() async {
    setState(() => _isLoading = true);
    final jobs = await ref.read(entityServiceProvider).listRepairJobs(sort: '-updated_date');
    final newColumns = <String, List<RepairJob>>{};
    for (final col in kanbanColumns) {
      newColumns[col.$1] = [];
    }
    for (final job in jobs) {
      newColumns.putIfAbsent(job.status, () => []).add(job);
    }
    setState(() {
      _columns
        ..clear()
        ..addAll(newColumns);
      _isLoading = false;
    });
  }

  Future<void> _handleDrop(RepairJob job, String targetColumnId) async {
    if (job.status == targetColumnId) return;
    setState(() {
      _columns[job.status]?.removeWhere((j) => j.id == job.id);
      final updated = job.copyWith(patch: {'status': targetColumnId});
      _columns.putIfAbsent(targetColumnId, () => []).add(updated);
    });
    try {
      await ref.read(entityServiceProvider).updateRepairJob(job.id, {'status': targetColumnId});
    } catch (_) {
      _loadKanbanData();
    }
  }

  Future<void> _deleteJob(String jobId) async {
    setState(() {
      for (final col in _columns.values) {
        col.removeWhere((j) => j.id == jobId);
      }
    });
    await ref.read(entityServiceProvider).deleteRepairJob(jobId);
  }

  void _openNewJobModal([String status = 'intake']) {
    showDialog<void>(
      context: context,
      builder: (ctx) => RepairJobFormModal(
        isOpen: true,
        defaultStatus: status,
        onClose: () => Navigator.pop(ctx),
        onSave: () {
          Navigator.pop(ctx);
          _loadKanbanData();
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<int>(refreshTickProvider, (_, __) => _loadKanbanData());
    return PageScaffold(
      maxWidth: 1600,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Repair Board', style: TextStyle(fontSize: 28, fontWeight: FontWeight.w700)),
                  Text('Drag cards across columns to update status.', style: TextStyle(color: AppColors.slate500)),
                ],
              ),
              RxButton(
                label: 'New Repair Job',
                icon: const Icon(LucideIcons.plus, size: 16, color: Colors.white),
                onPressed: () => _openNewJobModal(),
              ),
            ],
          ),
          const SizedBox(height: 24),
          SizedBox(
            height: MediaQuery.sizeOf(context).height - 200,
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (final col in kanbanColumns)
                    Padding(
                      padding: const EdgeInsets.only(right: 16),
                      child: SizedBox(
                        height: MediaQuery.sizeOf(context).height - 220,
                        child: KanbanColumn(
                          columnId: col.$1,
                          title: col.$2,
                          headerColor: Color(col.$3),
                          tickets: _columns[col.$1] ?? [],
                          isLoading: _isLoading,
                          onCardClick: (job) => ref.read(repairModalProvider.notifier).openRepair(job),
                          onAddCard: () => _openNewJobModal(col.$1),
                          onDeleteCard: _deleteJob,
                          onAcceptJob: (job) => _handleDrop(job, col.$1),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
