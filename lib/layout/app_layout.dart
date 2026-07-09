import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../providers/app_providers.dart';
import '../theme/app_colors.dart';

class NavItem {
  const NavItem(this.label, this.path, this.icon);
  final String label;
  final String path;
  final IconData icon;
}

const navItems = [
  NavItem('Dashboard', '/', LucideIcons.layoutDashboard),
  NavItem('Repairs', '/kanban', LucideIcons.wrench),
  NavItem('Inventory', '/inventory', LucideIcons.package),
  NavItem('Purchase Orders', '/purchase-orders', LucideIcons.shoppingCart),
  NavItem('Canned Messages', '/canned-messages', LucideIcons.messageSquare),
  NavItem('Customer Purchases', '/customer-purchases', LucideIcons.smartphone),
  NavItem('Settings', '/settings', LucideIcons.settings),
];

class AppLayout extends ConsumerStatefulWidget {
  const AppLayout({super.key, required this.child});
  final Widget child;

  @override
  ConsumerState<AppLayout> createState() => _AppLayoutState();
}

class _AppLayoutState extends ConsumerState<AppLayout> {
  bool sidebarOpen = false;

  @override
  Widget build(BuildContext context) {
    final company = ref.watch(companyProvider).activeCompany;
    final location = GoRouterState.of(context).uri.path;
    final isDesktop = MediaQuery.sizeOf(context).width >= 1024;

    return Scaffold(
      backgroundColor: AppColors.slate50,
      body: Stack(
        children: [
          Row(
            children: [
              if (isDesktop)
                _Sidebar(
                  company: company,
                  location: location,
                  visible: true,
                  onNavigate: () {},
                ),
              Expanded(
                child: Column(
                  children: [
                    if (!isDesktop)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                        decoration: const BoxDecoration(
                          color: Colors.white,
                          border: Border(bottom: BorderSide(color: AppColors.slate200)),
                        ),
                        child: Row(
                          children: [
                            IconButton(
                              onPressed: () => setState(() => sidebarOpen = true),
                              icon: const Icon(LucideIcons.menu, size: 20, color: AppColors.slate600),
                            ),
                            const SizedBox(width: 8),
                            Container(
                              width: 24,
                              height: 24,
                              decoration: BoxDecoration(
                                color: AppColors.blue500,
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: const Icon(LucideIcons.wrench, size: 12, color: Colors.white),
                            ),
                            const SizedBox(width: 8),
                            const Text('RepairX', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16, color: AppColors.slate800)),
                          ],
                        ),
                      ),
                    Expanded(child: widget.child),
                  ],
                ),
              ),
            ],
          ),
          if (!isDesktop && sidebarOpen) ...[
            Positioned.fill(
              child: GestureDetector(
                onTap: () => setState(() => sidebarOpen = false),
                child: Container(color: Colors.black.withValues(alpha: 0.4)),
              ),
            ),
            Positioned(
              left: 0,
              top: 0,
              bottom: 0,
              child: _Sidebar(
                company: company,
                location: location,
                visible: true,
                onNavigate: () => setState(() => sidebarOpen = false),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _Sidebar extends StatelessWidget {
  const _Sidebar({
    required this.company,
    required this.location,
    required this.visible,
    required this.onNavigate,
  });

  final dynamic company;
  final String location;
  final bool visible;
  final VoidCallback onNavigate;

  bool _isActive(String path) {
    if (path == '/') return location == '/';
    return location.startsWith(path);
  }

  @override
  Widget build(BuildContext context) {
    final width = 240.0;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      width: visible ? width : 0,
      clipBehavior: Clip.hardEdge,
      decoration: const BoxDecoration(color: AppColors.sidebarBg),
      child: visible
          ? SizedBox(
              width: width,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
                    child: Row(
                      children: [
                        Container(
                          width: 28,
                          height: 28,
                          decoration: BoxDecoration(
                            color: AppColors.blue500,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Icon(LucideIcons.wrench, size: 16, color: Colors.white),
                        ),
                        const SizedBox(width: 8),
                        const Text('RepairX', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 18)),
                      ],
                    ),
                  ),
                  const Divider(color: AppColors.slate700, height: 1),
                  if (company != null)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('SHOP', style: TextStyle(color: AppColors.slate400, fontSize: 10, letterSpacing: 1.2, fontWeight: FontWeight.w500)),
                          const SizedBox(height: 4),
                          Text(company.name, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 14), overflow: TextOverflow.ellipsis),
                        ],
                      ),
                    ),
                  const Divider(color: AppColors.slate700, height: 1),
                  Expanded(
                    child: ListView(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
                      children: [
                        for (final item in navItems)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 4),
                            child: Material(
                              color: _isActive(item.path) ? AppColors.blue600 : Colors.transparent,
                              borderRadius: BorderRadius.circular(8),
                              child: InkWell(
                                onTap: () {
                                  context.go(item.path);
                                  onNavigate();
                                },
                                borderRadius: BorderRadius.circular(8),
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                                  child: Row(
                                    children: [
                                      Icon(item.icon, size: 16, color: _isActive(item.path) ? Colors.white : AppColors.slate400),
                                      const SizedBox(width: 12),
                                      Text(
                                        item.label,
                                        style: TextStyle(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w500,
                                          color: _isActive(item.path) ? Colors.white : AppColors.slate400,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  const Divider(color: AppColors.slate700, height: 1),
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: TextButton.icon(
                      onPressed: () {},
                      icon: const Icon(LucideIcons.logOut, size: 16, color: AppColors.slate400),
                      label: const Text('Sign out', style: TextStyle(color: AppColors.slate400, fontSize: 14)),
                      style: TextButton.styleFrom(alignment: Alignment.centerLeft),
                    ),
                  ),
                ],
              ),
            )
          : const SizedBox.shrink(),
    );
  }
}
