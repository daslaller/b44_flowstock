import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../models/models.dart';
import '../providers/app_providers.dart';
import '../theme/app_colors.dart';
import '../widgets/ui/rx_widgets.dart';

String _generateJoinCode() {
  const chars = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789';
  final r = Random();
  return List.generate(6, (_) => chars[r.nextInt(chars.length)]).join();
}

class OnboardingPage extends ConsumerStatefulWidget {
  const OnboardingPage({super.key});

  @override
  ConsumerState<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends ConsumerState<OnboardingPage> with SingleTickerProviderStateMixin {
  late TabController _tabs;
  bool _isLoading = false;
  String _error = '';
  final _companyNameCtrl = TextEditingController();
  final _companyEmailCtrl = TextEditingController();
  final _joinCodeCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _tabs = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabs.dispose();
    _companyNameCtrl.dispose();
    _companyEmailCtrl.dispose();
    _joinCodeCtrl.dispose();
    super.dispose();
  }

  Future<void> _createCompany() async {
    setState(() { _isLoading = true; _error = ''; });
    final user = ref.read(companyProvider).currentUser;
    if (user == null) return;
    try {
      final service = ref.read(entityServiceProvider);
      final company = await service.createCompany({
        'name': _companyNameCtrl.text,
        'email': _companyEmailCtrl.text,
        'owner_id': user.id,
        'join_code': _generateJoinCode(),
      });
      await service.createUserCompany({
        'user_id': user.id,
        'company_id': company.id,
        'role': 'super_admin',
        'status': 'active',
        'user_email': user.email,
        'user_name': user.fullName,
      });
      await ref.read(companyProvider.notifier).refreshCompanies();
    } catch (_) {
      setState(() => _error = 'Failed to create company. Please try again.');
    }
    setState(() => _isLoading = false);
  }

  Future<void> _joinCompany() async {
    setState(() { _isLoading = true; _error = ''; });
    final user = ref.read(companyProvider).currentUser;
    if (user == null) return;
    try {
      final service = ref.read(entityServiceProvider);
      final all = await service.listCompanies();
      final code = _joinCodeCtrl.text.toUpperCase().trim();
      Company? match;
      for (final c in all) {
        if (c.joinCode == code) {
          match = c;
          break;
        }
      }
      if (match == null) {
        setState(() { _error = 'Invalid join code. Please check and try again.'; _isLoading = false; });
        return;
      }
      await service.createUserCompany({
        'user_id': user.id,
        'company_id': match.id,
        'role': 'technician',
        'status': 'pending',
        'user_email': user.email,
        'user_name': user.fullName,
      });
      setState(() => _error = 'Join request sent! An admin needs to approve your request.');
    } catch (_) {
      setState(() => _error = 'Failed to send join request. Please try again.');
    }
    setState(() => _isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(companyProvider).currentUser;
    final firstName = user?.fullName.split(' ').first ?? 'there';

    return Scaffold(
      body: Container(
        width: double.infinity,
        decoration: const BoxDecoration(gradient: AppColors.onboardingGradient),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 448),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 64,
                    height: 64,
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(colors: [AppColors.blue400, AppColors.purple500]),
                      borderRadius: BorderRadius.all(Radius.circular(16)),
                    ),
                    child: const Icon(LucideIcons.zap, color: Colors.white, size: 36),
                  ),
                  const SizedBox(height: 16),
                  const Text('RepairX', style: TextStyle(fontSize: 36, fontWeight: FontWeight.w700, color: Colors.white)),
                  Text('Welcome, $firstName. Let\'s get you set up.', style: const TextStyle(color: AppColors.blue200)),
                  const SizedBox(height: 32),
                  TabBar(
                    controller: _tabs,
                    labelColor: AppColors.slate900,
                    unselectedLabelColor: Colors.white70,
                    indicatorColor: Colors.white,
                    tabs: const [
                      Tab(text: 'Create Company'),
                      Tab(text: 'Join Company'),
                    ],
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    height: 320,
                    child: TabBarView(
                      controller: _tabs,
                      children: [
                        _CreateTab(
                          companyNameCtrl: _companyNameCtrl,
                          companyEmailCtrl: _companyEmailCtrl,
                          error: _error,
                          isLoading: _isLoading,
                          onSubmit: _createCompany,
                        ),
                        _JoinTab(
                          joinCodeCtrl: _joinCodeCtrl,
                          error: _error,
                          isLoading: _isLoading,
                          onSubmit: _joinCompany,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _CreateTab extends StatelessWidget {
  const _CreateTab({required this.companyNameCtrl, required this.companyEmailCtrl, required this.error, required this.isLoading, required this.onSubmit});
  final TextEditingController companyNameCtrl;
  final TextEditingController companyEmailCtrl;
  final String error;
  final bool isLoading;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) {
    return RxCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text('Create your repair shop', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: Colors.white)),
          const Text('You\'ll be the super admin.', style: TextStyle(color: AppColors.blue200)),
          const SizedBox(height: 16),
          RxInput(controller: companyNameCtrl, hint: 'Shop / Company Name'),
          const SizedBox(height: 12),
          RxInput(controller: companyEmailCtrl, hint: 'Business Email', keyboardType: TextInputType.emailAddress),
          if (error.isNotEmpty) Padding(padding: const EdgeInsets.only(top: 8), child: Text(error, style: const TextStyle(color: AppColors.red400))),
          const SizedBox(height: 16),
          RxButton(
            label: isLoading ? 'Creating…' : 'Create Company',
            gradient: const LinearGradient(colors: [AppColors.blue500, AppColors.purple500]),
            onPressed: isLoading ? null : onSubmit,
          ),
        ],
      ),
    );
  }
}

class _JoinTab extends StatelessWidget {
  const _JoinTab({required this.joinCodeCtrl, required this.error, required this.isLoading, required this.onSubmit});
  final TextEditingController joinCodeCtrl;
  final String error;
  final bool isLoading;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) {
    final isSuccess = error.contains('sent');
    return RxCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text('Join an existing company', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: Colors.white)),
          const Text('Ask your admin for the 6-character join code.', style: TextStyle(color: AppColors.blue200)),
          const SizedBox(height: 16),
          RxInput(controller: joinCodeCtrl, hint: 'AB12CD', textAlign: TextAlign.center, maxLength: 6),
          if (error.isNotEmpty) Padding(padding: const EdgeInsets.only(top: 8), child: Text(error, style: TextStyle(color: isSuccess ? Colors.greenAccent : AppColors.red400))),
          const SizedBox(height: 16),
          RxButton(
            label: isLoading ? 'Sending…' : 'Request to Join',
            gradient: const LinearGradient(colors: [AppColors.blue500, AppColors.purple500]),
            onPressed: isLoading ? null : onSubmit,
          ),
        ],
      ),
    );
  }
}
