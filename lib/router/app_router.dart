import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../components/repair/repair_detail_modal.dart';
import '../layout/app_layout.dart';
import '../models/models.dart';
import '../pages/canned_messages_page.dart';
import '../pages/customer_purchases_page.dart';
import '../pages/dashboard_page.dart';
import '../pages/inventory_page.dart';
import '../pages/kanban_page.dart';
import '../pages/onboarding_page.dart';
import '../pages/purchase_orders_page.dart';
import '../pages/repair_intake_page.dart';
import '../pages/settings_page.dart';
import '../providers/app_providers.dart';

final _rootNavigatorKey = GlobalKey<NavigatorState>();
final _shellNavigatorKey = GlobalKey<NavigatorState>();

final goRouterProvider = Provider<GoRouter>((ref) {
  final refresh = _RouterRefresh(ref);

  return GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: '/',
    refreshListenable: refresh,
    redirect: (context, state) {
      final companyState = ref.read(companyProvider);
      if (companyState.isLoading) return null;
      if (companyState.currentUser != null && companyState.activeCompany == null) {
        if (state.matchedLocation != '/onboarding') return '/onboarding';
      }
      if (companyState.activeCompany != null && state.matchedLocation == '/onboarding') {
        return '/';
      }
      return null;
    },
    routes: [
      GoRoute(
        path: '/onboarding',
        parentNavigatorKey: _rootNavigatorKey,
        builder: (_, __) => const OnboardingPage(),
      ),
      ShellRoute(
        navigatorKey: _shellNavigatorKey,
        builder: (context, state, child) => AppShell(child: child),
        routes: [
          GoRoute(path: '/', builder: (_, __) => const DashboardPage()),
          GoRoute(path: '/kanban', builder: (_, __) => const KanbanPage()),
          GoRoute(path: '/Kanban', redirect: (_, __) => '/kanban'),
          GoRoute(path: '/inventory', builder: (_, __) => const InventoryPage()),
          GoRoute(path: '/Inventory', redirect: (_, __) => '/inventory'),
          GoRoute(path: '/purchase-orders', builder: (_, __) => const PurchaseOrdersPage()),
          GoRoute(path: '/PurchaseOrders', redirect: (_, __) => '/purchase-orders'),
          GoRoute(path: '/canned-messages', builder: (_, __) => const CannedMessagesPage()),
          GoRoute(path: '/CannedMessages', redirect: (_, __) => '/canned-messages'),
          GoRoute(path: '/customer-purchases', builder: (_, __) => const CustomerPurchasesPage()),
          GoRoute(path: '/CustomerPurchases', redirect: (_, __) => '/customer-purchases'),
          GoRoute(path: '/settings', builder: (_, __) => const SettingsPage()),
          GoRoute(path: '/Settings', redirect: (_, __) => '/settings'),
          GoRoute(
            path: '/repair/new',
            builder: (_, state) {
              final extra = state.extra;
              ParsedIntake? parsed;
              String? rawInput;
              if (extra is Map) {
                parsed = extra['parsed'] as ParsedIntake?;
                rawInput = extra['rawInput'] as String?;
              }
              return RepairIntakePage(initialParsed: parsed, rawInput: rawInput);
            },
          ),
        ],
      ),
    ],
  );
});

class AppShell extends ConsumerWidget {
  const AppShell({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final companyState = ref.watch(companyProvider);
    final modalState = ref.watch(repairModalProvider);

    if (companyState.isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Stack(
      children: [
        AppLayout(child: child),
        if (modalState.activeJob != null)
          Material(
            color: Colors.black54,
            child: Center(
              child: RepairDetailModal(
                job: modalState.activeJob!,
                onClose: () => ref.read(repairModalProvider.notifier).closeRepair(),
                onChanged: () => ref.read(repairModalProvider.notifier).bump(),
              ),
            ),
          ),
      ],
    );
  }
}

class _RouterRefresh extends ChangeNotifier {
  _RouterRefresh(this.ref) {
    ref.listen<CompanyState>(companyProvider, (_, __) => notifyListeners());
  }
  final Ref ref;
}
