import 'dart:math';

import 'package:uuid/uuid.dart';

import '../models/models.dart';

const _uuid = Uuid();

/// In-memory store mirroring Base44 entity CRUD — seeded with demo data.
class MockStore {
  MockStore._();
  static final instance = MockStore._();

  final AppUser demoUser = AppUser(
    id: 'user-1',
    email: 'demo@repairx.app',
    fullName: 'Alex Technician',
  );

  final List<Company> companies = [];
  final List<UserCompany> userCompanies = [];
  final List<RepairJob> repairJobs = [];
  final List<InventoryItem> inventoryItems = [];
  final List<SerialNumber> serialNumbers = [];
  final List<Customer> customers = [];
  final List<Asset> assets = [];
  final List<PurchaseOrder> purchaseOrders = [];
  final List<CannedMessage> cannedMessages = [];
  final List<CustomerPurchase> customerPurchases = [];
  final List<Supplier> suppliers = [];
  final List<Comment> comments = [];
  final List<AppUser> users = [];

  bool seeded = false;

  void seed() {
    if (seeded) return;
    seeded = true;

    final company = Company(
      id: 'co-1',
      name: 'FixIt Pro',
      email: 'shop@fixitpro.com',
      ownerId: demoUser.id,
      joinCode: 'FX7K2M',
    );
    companies.add(company);
    userCompanies.add(UserCompany(
      id: 'uc-1',
      userId: demoUser.id,
      companyId: company.id,
      role: 'super_admin',
      status: 'active',
      userEmail: demoUser.email,
      userName: demoUser.fullName,
    ));
    users.add(demoUser);
    users.add(AppUser(id: 'user-2', email: 'tech@fixitpro.com', fullName: 'Sam Tech'));

    inventoryItems.addAll([
      InventoryItem(
        id: 'inv-1',
        name: 'iPhone 15 Pro Screen',
        sku: 'IP15P-SCR',
        itemType: 'part',
        category: 'spare_parts',
        description: 'Original OLED display assembly',
        currentStock: 3,
        minStockLevel: 5,
        unitCost: 89,
        salePrice: 149,
      ),
      InventoryItem(
        id: 'inv-2',
        name: 'Screen Replacement Labor',
        sku: 'SVC-SCR',
        itemType: 'service',
        category: 'other',
        description: 'Standard screen replacement service',
        salePrice: 49,
        estimatedDurationMinutes: 45,
      ),
      InventoryItem(
        id: 'inv-3',
        name: 'iPhone Screen Repair Bundle',
        sku: 'RPR-SCR-IP',
        itemType: 'repair',
        category: 'spare_parts',
        description: 'Part + service bundle',
        salePrice: 189,
        componentPartId: 'inv-1',
        componentServiceId: 'inv-2',
        partPriceShare: 130,
        servicePriceShare: 59,
      ),
      InventoryItem(
        id: 'inv-4',
        name: 'Samsung S24 Battery',
        sku: 'S24-BAT',
        itemType: 'part',
        category: 'spare_parts',
        description: 'OEM battery module',
        currentStock: 1,
        minStockLevel: 3,
        unitCost: 35,
        salePrice: 69,
      ),
    ]);

    repairJobs.addAll([
      RepairJob(
        id: 'job-1',
        companyId: company.id,
        title: 'iPhone 15 Pro screen replacement',
        customerName: 'John Smith',
        customerContact: '0766666666',
        deviceType: 'Phone',
        deviceModel: 'iPhone 15 Pro',
        issueDescription: 'Cracked screen, touch works on lower half',
        status: 'in_repair',
        priority: 'high',
        assignee: 'tech@fixitpro.com',
        estimatedDurationMinutes: 45,
        tags: ['screen', 'original parts'],
        lineItems: [
          LineItem(itemId: 'inv-3', itemName: 'iPhone Screen Repair Bundle', itemType: 'repair', sku: 'RPR-SCR-IP', qty: 1, unitPrice: 189, partPriceShare: 130, servicePriceShare: 59),
        ],
        createdDate: DateTime.now().subtract(const Duration(hours: 5)),
      ),
      RepairJob(
        id: 'job-2',
        companyId: company.id,
        title: 'Samsung S24 battery swap',
        customerName: 'Lars R. Heidtmann',
        deviceType: 'Phone',
        deviceModel: 'Samsung Galaxy S24',
        status: 'waiting_parts',
        priority: 'medium',
        autoNotify: true,
        createdDate: DateTime.now().subtract(const Duration(days: 1)),
      ),
      RepairJob(
        id: 'job-3',
        companyId: company.id,
        title: 'MacBook Pro keyboard repair',
        customerName: 'Maria Garcia',
        deviceType: 'Laptop',
        deviceModel: 'MacBook Pro 14"',
        status: 'diagnosis',
        priority: 'low',
        createdDate: DateTime.now().subtract(const Duration(days: 2)),
      ),
    ]);

    purchaseOrders.add(PurchaseOrder(
      id: 'po-1',
      supplier: 'Acme Parts Co.',
      poNumber: 'PO-2024-001',
      orderDate: '2024-03-01',
      expectedDate: '2024-03-10',
      status: 'sent',
      totalAmount: 450,
      items: [
        POLineItem(itemName: 'iPhone 15 Pro Screen', sku: 'IP15P-SCR', quantity: 5, unitCost: 89, totalCost: 445, inventoryItemId: 'inv-1'),
      ],
    ));

    cannedMessages.add(CannedMessage(
      id: 'cm-1',
      name: 'Parts Arrived Notice',
      trigger: 'parts_arrived',
      subject: 'Your repair parts have arrived!',
      body: 'Hi {{customer_name}}, great news! The parts for your {{device_model}} have arrived.',
      isActive: true,
    ));

    suppliers.add(Supplier(
      id: 'sup-1',
      companyId: company.id,
      name: 'Acme Parts Co.',
      contactName: 'Jane Supplier',
      email: 'orders@acme.com',
      phone: '+1 555 0100',
      website: 'acme.com',
    ));
  }

  String newId() => _uuid.v4();
}

String generateJoinCode() {
  const chars = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789';
  final r = Random();
  return List.generate(6, (_) => chars[r.nextInt(chars.length)]).join();
}

String buildSerial(String sku, int seq) {
  final base = (sku.isEmpty ? 'ITEM' : sku.toUpperCase().replaceAll(RegExp(r'[^A-Z0-9]'), ''));
  final trimmed = base.length > 6 ? base.substring(0, 6) : base;
  return '${trimmed.isEmpty ? 'ITEM' : trimmed}-${seq.toString().padLeft(4, '0')}';
}
