import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../constants/app_constants.dart';
import '../models/models.dart';
import '../providers/app_providers.dart';
import '../theme/app_colors.dart';
import '../widgets/status_badges.dart';
import '../widgets/ui/rx_widgets.dart';

class DashboardPage extends ConsumerStatefulWidget {
  const DashboardPage({super.key});

  @override
  ConsumerState<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends ConsumerState<DashboardPage> {
  List<RepairJob> _jobs = [];
  List<InventoryItem> _inventory = [];
  bool _isLoading = true;
  final _quickIntakeCtrl = TextEditingController();
  bool _isParsing = false;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  @override
  void dispose() {
    _quickIntakeCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    final company = ref.read(companyProvider).activeCompany;
    if (company == null) return;
    setState(() => _isLoading = true);
    final service = ref.read(entityServiceProvider);
    final results = await Future.wait([
      service.listRepairJobs(sort: '-created_date', limit: 30),
      service.listInventory(),
    ]);
    setState(() {
      _jobs = results[0] as List<RepairJob>;
      _inventory = results[1] as List<InventoryItem>;
      _isLoading = false;
    });
  }

  Future<void> _quickIntake() async {
    if (_quickIntakeCtrl.text.trim().isEmpty) return;
    setState(() => _isParsing = true);
    final input = _quickIntakeCtrl.text;
    final result = await ref
        .read(entityServiceProvider)
        .invokeLLM(
          prompt:
              'Parse this repair request: "$input". Extract customer_name, device_model, brand, device_type, service_title, issue_description, estimated_duration_minutes, tags, suggested_price_note.',
        );
    setState(() => _isParsing = false);
    if (!mounted) return;
    context.push(
      '/repair/new',
      extra: {'parsed': ParsedIntake.fromJson(result), 'rawInput': input},
    );
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<int>(refreshTickProvider, (prev, next) {
      if (prev != next) _loadData();
    });
    final company = ref.watch(companyProvider).activeCompany;

    if (_isLoading) {
      return PageScaffold(
        child: Column(
          children: [
            Row(
              children: List.generate(
                4,
                (_) => const Expanded(
                  child: Padding(
                    padding: EdgeInsets.all(8),
                    child: RxSkeleton(width: double.infinity, height: 112),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 24),
            const RxSkeleton(width: double.infinity, height: 256),
          ],
        ),
      );
    }

    final activeJobs = _jobs
        .where((j) => !['collected', 'cancelled'].contains(j.status))
        .toList();
    final completedJobs = _jobs.where((j) => j.status == 'collected').length;
    final lowStock = _inventory
        .where((i) => i.currentStock <= i.minStockLevel)
        .toList();
    final inventoryValue = _inventory.fold<num>(
      0,
      (s, i) => s + i.currentStock * i.unitCost,
    );
    final completionRate = _jobs.isEmpty
        ? '0'
        : (completedJobs / _jobs.length * 100).toStringAsFixed(1);

    return PageScaffold(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Dashboard', style: Theme.of(context).textTheme.headlineMedium),
          Text(
            '${company?.name ?? ''} · ${DateFormat('EEEE, MMM d').format(DateTime.now())}',
            style: const TextStyle(color: AppColors.slate500, fontSize: 14),
          ),
          const SizedBox(height: 24),
          _QuickIntakeCard(
            controller: _quickIntakeCtrl,
            isParsing: _isParsing,
            onSubmit: _quickIntake,
          ),
          const SizedBox(height: 24),
          LayoutBuilder(
            builder: (context, c) {
              final cols = c.maxWidth >= 1024 ? 4 : 2;
              return GridView.count(
                crossAxisCount: cols,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: 16,
                crossAxisSpacing: 16,
                childAspectRatio: 1.6,
                children: [
                  _MetricCard(
                    title: 'Active Jobs',
                    value: '${activeJobs.length}',
                    sub: '$completionRate% completion rate',
                    icon: LucideIcons.wrench,
                    gradient: const [AppColors.blue500, AppColors.blue600],
                  ),
                  _MetricCard(
                    title: 'Completed',
                    value: '$completedJobs',
                    sub: 'All time',
                    icon: LucideIcons.checkCircle,
                    gradient: const [AppColors.green500, AppColors.green600],
                  ),
                  _MetricCard(
                    title: 'Inventory Value',
                    value: '\$${inventoryValue.toStringAsFixed(0)}',
                    sub: '${_inventory.length} items',
                    icon: LucideIcons.dollarSign,
                    gradient: const [AppColors.purple500, AppColors.purple600],
                  ),
                  _MetricCard(
                    title: 'Low Stock',
                    value: '${lowStock.length}',
                    sub: lowStock.isNotEmpty ? 'Needs attention' : 'All good',
                    icon: LucideIcons.alertTriangle,
                    gradient: lowStock.isNotEmpty
                        ? const [AppColors.red500, AppColors.red600]
                        : const [AppColors.slate400, AppColors.slate500],
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: 24),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                flex: 2,
                child: RxCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Row(
                            children: [
                              Icon(
                                LucideIcons.clock,
                                size: 16,
                                color: AppColors.blue500,
                              ),
                              SizedBox(width: 8),
                              Text(
                                'Recent Repairs',
                                style: TextStyle(fontWeight: FontWeight.w700),
                              ),
                            ],
                          ),
                          RxButton(
                            label: 'View all →',
                            variant: RxButtonVariant.ghost,
                            size: RxButtonSize.sm,
                            onPressed: () => context.go('/kanban'),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      if (_jobs.isEmpty)
                        Column(
                          children: [
                            const Icon(
                              LucideIcons.wrench,
                              size: 40,
                              color: AppColors.slate400,
                            ),
                            const SizedBox(height: 12),
                            const Text('No repairs yet'),
                            RxButton(
                              label: 'Create first repair',
                              size: RxButtonSize.sm,
                              onPressed: () => context.push('/repair/new'),
                            ),
                          ],
                        )
                      else
                        for (final job in _jobs.take(8))
                          InkWell(
                            onTap: () => ref
                                .read(repairModalProvider.notifier)
                                .openRepair(job),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(vertical: 10),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          job.title,
                                          style: const TextStyle(
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                        Text(
                                          '${job.customerName.isEmpty ? '—' : job.customerName} · ${DateFormat.yMMMd().add_jm().format(job.createdDate)}',
                                          style: const TextStyle(
                                            fontSize: 12,
                                            color: AppColors.slate400,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  RepairStatusBadge(status: job.status),
                                ],
                              ),
                            ),
                          ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 24),
              Expanded(
                child: Column(
                  children: [
                    RxCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          const Row(
                            children: [
                              Icon(
                                LucideIcons.trendingUp,
                                size: 16,
                                color: AppColors.purple500,
                              ),
                              SizedBox(width: 8),
                              Text(
                                'Job Pipeline',
                                style: TextStyle(fontWeight: FontWeight.w700),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          for (final e in repairStatusConfig.entries.take(6))
                            Padding(
                              padding: const EdgeInsets.symmetric(vertical: 4),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(e.value.label),
                                  RepairStatusBadge(status: e.key),
                                ],
                              ),
                            ),
                        ],
                      ),
                    ),
                    if (lowStock.isNotEmpty) ...[
                      const SizedBox(height: 16),
                      RxCard(
                        borderColor: AppColors.red100,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Text(
                              'Low Stock (${lowStock.length})',
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                                color: AppColors.red700,
                              ),
                            ),
                            for (final item in lowStock.take(4))
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 4,
                                ),
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Expanded(
                                      child: Text(
                                        item.name,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                    RxBadge(
                                      label: '${item.currentStock}',
                                      bgColor: AppColors.destructive,
                                      fgColor: Colors.white,
                                    ),
                                  ],
                                ),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _QuickIntakeCard extends StatelessWidget {
  const _QuickIntakeCard({
    required this.controller,
    required this.isParsing,
    required this.onSubmit,
  });
  final TextEditingController controller;
  final bool isParsing;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: AppColors.quickIntakeGradient,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Row(
            children: [
              Icon(LucideIcons.zap, size: 12, color: AppColors.blue100),
              SizedBox(width: 4),
              Text(
                'Quick Intake — type the repair and hit Enter',
                style: TextStyle(fontSize: 12, color: AppColors.blue100),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: RxInput(
                  controller: controller,
                  hint: 'e.g. John Smith — iPhone 15 Pro screen replacement',
                  fillColor: Colors.white.withValues(alpha: 0.1),
                  enabled: !isParsing,
                  onSubmitted: (_) => onSubmit(),
                ),
              ),
              const SizedBox(width: 8),
              RxButton(
                onPressed: isParsing || controller.text.trim().isEmpty
                    ? null
                    : onSubmit,
                bgColor: Colors.white,
                fgColor: AppColors.blue700,
                size: RxButtonSize.lg,
                icon: isParsing
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: AppColors.blue700,
                        ),
                      )
                    : const Icon(LucideIcons.zap, size: 16, color: AppColors.blue700),
                label: isParsing ? null : 'Go',
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({required this.title, required this.value, required this.sub, required this.icon, required this.gradient});
  final String title;
  final String value;
  final String sub;
  final IconData icon;
  final List<Color> gradient;

  @override
  Widget build(BuildContext context) {
    return RxCard(
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: const TextStyle(fontSize: 14, color: AppColors.slate500, fontWeight: FontWeight.w500)),
              Text(value, style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w700)),
              Text(sub, style: const TextStyle(fontSize: 12, color: AppColors.slate400)),
            ],
          ),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              gradient: LinearGradient(colors: gradient),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: Colors.white, size: 20),
          ),
        ],
      ),
    );
  }
}
