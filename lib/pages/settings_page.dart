import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../components/settings/supplier_manager.dart';
import '../theme/app_colors.dart';
import '../widgets/ui/rx_widgets.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return PageScaffold(
      maxWidth: 896,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(color: AppColors.blue600, borderRadius: BorderRadius.circular(12)),
                child: const Icon(LucideIcons.settings, color: Colors.white, size: 20),
              ),
              const SizedBox(width: 12),
              const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Settings', style: TextStyle(fontSize: 28, fontWeight: FontWeight.w700)),
                  Text('Manage suppliers and shop configuration.', style: TextStyle(color: AppColors.slate500)),
                ],
              ),
            ],
          ),
          const SizedBox(height: 24),
          const SupplierManager(),
        ],
      ),
    );
  }
}
