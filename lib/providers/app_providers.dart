import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/models.dart';
import '../services/entity_service.dart';
import '../services/mock_store.dart';

final entityServiceProvider = Provider<EntityService>((ref) {
  MockStore.instance.seed();
  return entityService;
});

class CompanyState {
  const CompanyState({
    this.currentUser,
    this.activeCompany,
    this.userCompanies = const [],
    this.isLoading = true,
  });

  final AppUser? currentUser;
  final Company? activeCompany;
  final List<Company> userCompanies;
  final bool isLoading;

  CompanyState copyWith({
    AppUser? currentUser,
    Company? activeCompany,
    List<Company>? userCompanies,
    bool? isLoading,
    bool clearCompany = false,
  }) =>
      CompanyState(
        currentUser: currentUser ?? this.currentUser,
        activeCompany: clearCompany ? null : (activeCompany ?? this.activeCompany),
        userCompanies: userCompanies ?? this.userCompanies,
        isLoading: isLoading ?? this.isLoading,
      );
}

class CompanyNotifier extends StateNotifier<CompanyState> {
  CompanyNotifier(this._service) : super(const CompanyState()) {
    init();
  }

  final EntityService _service;

  Future<void> init() async {
    state = state.copyWith(isLoading: true);
    try {
      final user = await _service.me();
      final memberships = await _service.filterUserCompanies({
        'user_id': user.id,
        'status': 'active',
      });
      if (memberships.isEmpty) {
        state = CompanyState(currentUser: user, isLoading: false);
        return;
      }
      final companyIds = memberships.map((m) => m.companyId).toSet();
      final allCompanies = await _service.listCompanies();
      final myCompanies = allCompanies.where((c) => companyIds.contains(c.id)).toList();
      final prefs = await SharedPreferences.getInstance();
      final savedId = prefs.getString('repairx_active_company');
      final toActivate = myCompanies.cast<Company?>().firstWhere(
            (c) => c!.id == savedId,
            orElse: () => myCompanies.isNotEmpty ? myCompanies.first : null,
          );
      if (toActivate != null) {
        await prefs.setString('repairx_active_company', toActivate.id);
      }
      state = CompanyState(
        currentUser: user,
        activeCompany: toActivate,
        userCompanies: myCompanies,
        isLoading: false,
      );
    } catch (_) {
      state = state.copyWith(isLoading: false);
    }
  }

  Future<void> refreshCompanies() => init();

  Future<void> switchCompany(Company company) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('repairx_active_company', company.id);
    state = state.copyWith(activeCompany: company);
  }
}

final companyProvider = StateNotifierProvider<CompanyNotifier, CompanyState>((ref) {
  return CompanyNotifier(ref.watch(entityServiceProvider));
});

class RepairModalState {
  const RepairModalState({this.activeJob, this.refreshTick = 0});
  final RepairJob? activeJob;
  final int refreshTick;
}

class RepairModalNotifier extends StateNotifier<RepairModalState> {
  RepairModalNotifier() : super(const RepairModalState());

  void openRepair(RepairJob job) => state = RepairModalState(activeJob: job, refreshTick: state.refreshTick);
  void closeRepair() => state = RepairModalState(refreshTick: state.refreshTick);
  void bump() => state = RepairModalState(activeJob: state.activeJob, refreshTick: state.refreshTick + 1);
}

final repairModalProvider = StateNotifierProvider<RepairModalNotifier, RepairModalState>((ref) {
  return RepairModalNotifier();
});

final refreshTickProvider = Provider<int>((ref) => ref.watch(repairModalProvider).refreshTick);
