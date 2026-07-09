import '../models/models.dart';
import 'mock_store.dart';

/// Entity service layer — mirrors @base44/sdk entity API.
class EntityService {
  EntityService(this._store);
  final MockStore _store;

  Future<AppUser> me() async {
    await Future<void>.delayed(const Duration(milliseconds: 100));
    return _store.demoUser;
  }

  // ── RepairJob ──
  Future<List<RepairJob>> listRepairJobs({String? sort, int? limit}) async {
    await Future<void>.delayed(const Duration(milliseconds: 80));
    var list = List<RepairJob>.from(_store.repairJobs);
    if (sort == '-created_date' || sort == '-updated_date') {
      list.sort((a, b) => b.createdDate.compareTo(a.createdDate));
    }
    if (limit != null && list.length > limit) list = list.sublist(0, limit);
    return list;
  }

  Future<RepairJob> createRepairJob(Map<String, dynamic> data) async {
    final job = RepairJob.fromJson({...data, 'id': _store.newId()});
    _store.repairJobs.insert(0, job);
    return job;
  }

  Future<RepairJob> updateRepairJob(String id, Map<String, dynamic> patch) async {
    final idx = _store.repairJobs.indexWhere((j) => j.id == id);
    if (idx < 0) throw StateError('Job not found');
    final updated = _store.repairJobs[idx].copyWith(patch: patch);
    updated.updatedDate = DateTime.now();
    _store.repairJobs[idx] = updated;
    return updated;
  }

  Future<void> deleteRepairJob(String id) async {
    _store.repairJobs.removeWhere((j) => j.id == id);
  }

  Future<List<RepairJob>> filterRepairJobs(Map<String, dynamic> filter) async {
    return _store.repairJobs.where((j) {
      for (final e in filter.entries) {
        final v = j.toJson()[e.key];
        if (v != e.value) return false;
      }
      return true;
    }).toList();
  }

  // ── InventoryItem ──
  Future<List<InventoryItem>> listInventory({String? sort}) async {
    await Future<void>.delayed(const Duration(milliseconds: 80));
    final list = List<InventoryItem>.from(_store.inventoryItems);
    if (sort == '-created_date') {
      list.sort((a, b) => b.createdDate.compareTo(a.createdDate));
    }
    return list;
  }

  Future<InventoryItem> createInventory(Map<String, dynamic> data) async {
    final item = InventoryItem.fromJson({...data, 'id': _store.newId()});
    _store.inventoryItems.add(item);
    return item;
  }

  Future<InventoryItem> updateInventory(String id, Map<String, dynamic> patch) async {
    final idx = _store.inventoryItems.indexWhere((i) => i.id == id);
    if (idx < 0) throw StateError('Item not found');
    final m = _store.inventoryItems[idx].toJson()..addAll(patch);
    _store.inventoryItems[idx] = InventoryItem.fromJson(m);
    return _store.inventoryItems[idx];
  }

  // ── SerialNumber ──
  Future<List<SerialNumber>> filterSerials(Map<String, dynamic> filter) async {
    return _store.serialNumbers.where((s) {
      for (final e in filter.entries) {
        if (s.toJson()[e.key] != e.value) return false;
      }
      return true;
    }).toList();
  }

  Future<void> createSerial(Map<String, dynamic> data) async {
    _store.serialNumbers.add(SerialNumber(
      id: _store.newId(),
      serialNumber: data['serial_number'] as String,
      inventoryItemId: data['inventory_item_id'] as String,
      status: data['status'] as String? ?? 'in_stock',
      customSerial: data['custom_serial'] as bool? ?? false,
    ));
  }

  Future<void> bulkCreateSerials(List<Map<String, dynamic>> items) async {
    for (final data in items) {
      await createSerial(data);
    }
  }

  Future<void> deleteSerial(String id) async {
    _store.serialNumbers.removeWhere((s) => s.id == id);
  }

  // ── Customer / Asset ──
  Future<List<Customer>> filterCustomers(Map<String, dynamic> filter) async {
    return _store.customers.where((c) {
      for (final e in filter.entries) {
        if (c.toJson()[e.key] != e.value) return false;
      }
      return true;
    }).toList();
  }

  Future<List<Customer>> listCustomers() async => List.from(_store.customers);

  Future<Customer> createCustomer(Map<String, dynamic> data) async {
    final c = Customer(
      id: _store.newId(),
      companyId: data['company_id'] as String?,
      name: data['name'] as String? ?? '',
      email: data['email'] as String? ?? '',
      phone: data['phone'] as String? ?? '',
    );
    _store.customers.add(c);
    return c;
  }

  Future<Customer> updateCustomer(String id, Map<String, dynamic> patch) async {
    final idx = _store.customers.indexWhere((c) => c.id == id);
    final m = _store.customers[idx].toJson()..addAll(patch);
    _store.customers[idx] = Customer(
      id: m['id'] as String,
      companyId: m['company_id'] as String?,
      name: m['name'] as String? ?? '',
      email: m['email'] as String? ?? '',
      phone: m['phone'] as String? ?? '',
    );
    return _store.customers[idx];
  }

  Future<List<Asset>> filterAssets(Map<String, dynamic> filter) async {
    return _store.assets.where((a) {
      for (final e in filter.entries) {
        if (a.toJson()[e.key] != e.value) return false;
      }
      return true;
    }).toList();
  }

  Future<List<Asset>> listAssets() async => List.from(_store.assets);

  Future<Asset> createAsset(Map<String, dynamic> data) async {
    final a = Asset(
      id: _store.newId(),
      companyId: data['company_id'] as String?,
      customerId: data['customer_id'] as String?,
      model: data['model'] as String? ?? '',
      brand: data['brand'] as String? ?? '',
      deviceType: data['device_type'] as String? ?? 'Other',
      serialNumber: data['serial_number'] as String? ?? '',
      condition: data['condition'] as String? ?? 'fair',
    );
    _store.assets.add(a);
    return a;
  }

  Future<Asset> updateAsset(String id, Map<String, dynamic> patch) async {
    final idx = _store.assets.indexWhere((a) => a.id == id);
    final m = _store.assets[idx].toJson()..addAll(patch);
    _store.assets[idx] = Asset(
      id: m['id'] as String,
      companyId: m['company_id'] as String?,
      customerId: m['customer_id'] as String?,
      model: m['model'] as String? ?? '',
      brand: m['brand'] as String? ?? '',
      deviceType: m['device_type'] as String? ?? 'Other',
      serialNumber: m['serial_number'] as String? ?? '',
      condition: m['condition'] as String? ?? 'fair',
    );
    return _store.assets[idx];
  }

  // ── Company ──
  Future<List<Company>> listCompanies() async => List.from(_store.companies);

  Future<Company> createCompany(Map<String, dynamic> data) async {
    final c = Company.fromJson({...data, 'id': _store.newId()});
    _store.companies.add(c);
    return c;
  }

  Future<List<UserCompany>> filterUserCompanies(Map<String, dynamic> filter) async {
    return _store.userCompanies.where((uc) {
      for (final e in filter.entries) {
        if (uc.toJson()[e.key] != e.value) return false;
      }
      return true;
    }).toList();
  }

  Future<UserCompany> createUserCompany(Map<String, dynamic> data) async {
    final uc = UserCompany(
      id: _store.newId(),
      userId: data['user_id'] as String,
      companyId: data['company_id'] as String,
      role: data['role'] as String? ?? 'technician',
      status: data['status'] as String? ?? 'active',
      userEmail: data['user_email'] as String? ?? '',
      userName: data['user_name'] as String? ?? '',
    );
    _store.userCompanies.add(uc);
    return uc;
  }

  // ── PurchaseOrder ──
  Future<List<PurchaseOrder>> listPurchaseOrders({String? sort}) async {
    final list = List<PurchaseOrder>.from(_store.purchaseOrders);
    if (sort == '-created_date') {
      list.sort((a, b) => b.createdDate.compareTo(a.createdDate));
    }
    return list;
  }

  Future<PurchaseOrder> createPurchaseOrder(Map<String, dynamic> data) async {
    final po = PurchaseOrder.fromJson({...data, 'id': _store.newId()});
    _store.purchaseOrders.insert(0, po);
    return po;
  }

  Future<PurchaseOrder> updatePurchaseOrder(String id, Map<String, dynamic> patch) async {
    final idx = _store.purchaseOrders.indexWhere((p) => p.id == id);
    final m = _store.purchaseOrders[idx].toJson()..addAll(patch);
    _store.purchaseOrders[idx] = PurchaseOrder.fromJson(m);
    return _store.purchaseOrders[idx];
  }

  // ── CannedMessage ──
  Future<List<CannedMessage>> listCannedMessages({String? sort}) async {
    final list = List<CannedMessage>.from(_store.cannedMessages);
    if (sort == '-created_date') {
      list.sort((a, b) => b.createdDate.compareTo(a.createdDate));
    }
    return list;
  }

  Future<CannedMessage> createCannedMessage(Map<String, dynamic> data) async {
    final m = CannedMessage.fromJson({...data, 'id': _store.newId()});
    _store.cannedMessages.add(m);
    return m;
  }

  Future<CannedMessage> updateCannedMessage(String id, Map<String, dynamic> patch) async {
    final idx = _store.cannedMessages.indexWhere((m) => m.id == id);
    final m = _store.cannedMessages[idx].toJson()..addAll(patch);
    _store.cannedMessages[idx] = CannedMessage.fromJson(m);
    return _store.cannedMessages[idx];
  }

  Future<void> deleteCannedMessage(String id) async {
    _store.cannedMessages.removeWhere((m) => m.id == id);
  }

  Future<List<CannedMessage>> filterCannedMessages(Map<String, dynamic> filter) async {
    return _store.cannedMessages.where((m) {
      for (final e in filter.entries) {
        if (m.toJson()[e.key] != e.value) return false;
      }
      return true;
    }).toList();
  }

  // ── CustomerPurchase ──
  Future<List<CustomerPurchase>> listCustomerPurchases({String? sort}) async {
    final list = List<CustomerPurchase>.from(_store.customerPurchases);
    if (sort == '-created_date') {
      list.sort((a, b) => b.createdDate.compareTo(a.createdDate));
    }
    return list;
  }

  Future<CustomerPurchase> createCustomerPurchase(Map<String, dynamic> data) async {
    final p = CustomerPurchase.fromJson({...data, 'id': _store.newId()});
    _store.customerPurchases.insert(0, p);
    return p;
  }

  Future<CustomerPurchase> updateCustomerPurchase(String id, Map<String, dynamic> patch) async {
    final idx = _store.customerPurchases.indexWhere((p) => p.id == id);
    final m = _store.customerPurchases[idx].toJson()..addAll(patch);
    _store.customerPurchases[idx] = CustomerPurchase.fromJson(m);
    return _store.customerPurchases[idx];
  }

  // ── Supplier ──
  Future<List<Supplier>> listSuppliers({String? sort}) async {
    final list = List<Supplier>.from(_store.suppliers);
    if (sort == '-created_date') {
      list.sort((a, b) => b.createdDate.compareTo(a.createdDate));
    }
    return list;
  }

  Future<Supplier> createSupplier(Map<String, dynamic> data) async {
    final s = Supplier.fromJson({...data, 'id': _store.newId()});
    _store.suppliers.add(s);
    return s;
  }

  Future<Supplier> updateSupplier(String id, Map<String, dynamic> patch) async {
    final idx = _store.suppliers.indexWhere((s) => s.id == id);
    final m = _store.suppliers[idx].toJson()..addAll(patch);
    _store.suppliers[idx] = Supplier.fromJson(m);
    return _store.suppliers[idx];
  }

  Future<void> deleteSupplier(String id) async {
    _store.suppliers.removeWhere((s) => s.id == id);
  }

  // ── Comment ──
  Future<List<Comment>> filterComments(Map<String, dynamic> filter, [String? sort]) async {
    var list = _store.comments.where((c) {
      for (final e in filter.entries) {
        if (c.toJson()[e.key] != e.value) return false;
      }
      return true;
    }).toList();
    if (sort == 'created_date') {
      list.sort((a, b) => a.createdDate.compareTo(b.createdDate));
    }
    return list;
  }

  Future<Comment> createComment(Map<String, dynamic> data) async {
    final c = Comment.fromJson({...data, 'id': _store.newId()});
    _store.comments.add(c);
    return c;
  }

  Future<void> deleteComment(String id) async {
    _store.comments.removeWhere((c) => c.id == id);
  }

  Future<List<AppUser>> listUsers() async => List.from(_store.users);

  // ── AI mock ──
  Future<Map<String, dynamic>> invokeLLM({
    required String prompt,
    Map<String, dynamic>? responseJsonSchema,
    List<String>? fileUrls,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 800));
    final lower = prompt.toLowerCase();
    if (lower.contains('parse this repair') || lower.contains('intake assistant')) {
      return {
        'customer_name': 'John Smith',
        'device_model': 'iPhone 15 Pro',
        'brand': 'Apple',
        'device_type': 'Phone',
        'service_title': 'Screen Replacement - Original',
        'issue_description': 'Cracked screen, touch partially working',
        'estimated_duration_minutes': 45,
        'tags': ['screen', 'original parts'],
        'suggested_price_note': 'Typical range \$149–\$189 for OEM screen',
      };
    }
    if (lower.contains('trade-in assessor')) {
      return {
        'device_model': 'iPhone 15 Pro Max',
        'brand': 'Apple',
        'device_type': 'Phone',
        'ai_assessment': 'Good overall condition with minor screen wear. Battery health appears normal.',
        'ai_estimated_value': 320,
        'ai_estimated_resale': 450,
        'tags': ['trade-in', 'resale'],
      };
    }
    if (lower.contains('purchase order parser')) {
      return {
        'supplier': 'Acme Parts Co.',
        'supplier_contact': 'orders@acme.com',
        'po_number': 'PO-AI-${DateTime.now().millisecondsSinceEpoch}',
        'order_date': DateTime.now().toIso8601String().substring(0, 10),
        'items': [
          {'item_name': 'iPhone 15 Pro Screen', 'sku': 'IP15P-SCR', 'quantity': 3, 'unit_cost': 89, 'total_cost': 267},
        ],
      };
    }
    if (lower.contains('splitting a repair bundle')) {
      return {'part_price_share': 130, 'service_price_share': 59};
    }
    return {};
  }

  Future<Map<String, dynamic>> uploadFile({required dynamic file}) async {
    await Future<void>.delayed(const Duration(milliseconds: 300));
    return {'file_url': 'mock://uploaded-file'};
  }

  Future<void> sendEmail({required String to, required String subject, required String body}) async {
    await Future<void>.delayed(const Duration(milliseconds: 200));
  }
}

final entityService = EntityService(MockStore.instance);
