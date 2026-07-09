class AppUser {
  AppUser({
    required this.id,
    required this.email,
    this.fullName = 'Demo User',
  });

  final String id;
  final String email;
  final String fullName;

  Map<String, dynamic> toJson() => {
        'id': id,
        'email': email,
        'full_name': fullName,
      };

  factory AppUser.fromJson(Map<String, dynamic> j) => AppUser(
        id: j['id'] as String,
        email: j['email'] as String? ?? '',
        fullName: j['full_name'] as String? ?? '',
      );
}

class Company {
  Company({
    required this.id,
    required this.name,
    this.email = '',
    this.ownerId = '',
    this.joinCode = '',
  });

  final String id;
  String name;
  String email;
  String ownerId;
  String joinCode;

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'email': email,
        'owner_id': ownerId,
        'join_code': joinCode,
      };

  factory Company.fromJson(Map<String, dynamic> j) => Company(
        id: j['id'] as String,
        name: j['name'] as String? ?? '',
        email: j['email'] as String? ?? '',
        ownerId: j['owner_id'] as String? ?? '',
        joinCode: j['join_code'] as String? ?? '',
      );
}

class UserCompany {
  UserCompany({
    required this.id,
    required this.userId,
    required this.companyId,
    this.role = 'technician',
    this.status = 'active',
    this.userEmail = '',
    this.userName = '',
  });

  final String id;
  String userId;
  String companyId;
  String role;
  String status;
  String userEmail;
  String userName;

  Map<String, dynamic> toJson() => {
        'id': id,
        'user_id': userId,
        'company_id': companyId,
        'role': role,
        'status': status,
        'user_email': userEmail,
        'user_name': userName,
      };
}

class RepairJob {
  RepairJob({
    required this.id,
    required this.title,
    this.companyId,
    this.customerId,
    this.assetId,
    this.customerName = '',
    this.customerContact = '',
    this.deviceType = '',
    this.deviceModel = '',
    this.issueDescription = '',
    this.status = 'intake',
    this.priority = 'medium',
    this.assignee = '',
    this.notes = '',
    this.estimatedDurationMinutes = 60,
    this.dueDate,
    this.aiParsed = false,
    this.intakeRaw = '',
    List<String>? tags,
    List<LineItem>? lineItems,
    this.autoNotify = false,
    DateTime? createdDate,
    DateTime? updatedDate,
  })  : tags = tags ?? [],
        lineItems = lineItems ?? [],
        createdDate = createdDate ?? DateTime.now(),
        updatedDate = updatedDate ?? DateTime.now();

  final String id;
  String? companyId;
  String? customerId;
  String? assetId;
  String title;
  String customerName;
  String customerContact;
  String deviceType;
  String deviceModel;
  String issueDescription;
  String status;
  String priority;
  String assignee;
  String notes;
  int estimatedDurationMinutes;
  String? dueDate;
  bool aiParsed;
  String intakeRaw;
  List<String> tags;
  List<LineItem> lineItems;
  bool autoNotify;
  DateTime createdDate;
  DateTime updatedDate;

  Map<String, dynamic> toJson() => {
        'id': id,
        'company_id': companyId,
        'customer_id': customerId,
        'asset_id': assetId,
        'title': title,
        'customer_name': customerName,
        'customer_contact': customerContact,
        'device_type': deviceType,
        'device_model': deviceModel,
        'issue_description': issueDescription,
        'status': status,
        'priority': priority,
        'assignee': assignee,
        'notes': notes,
        'estimated_duration_minutes': estimatedDurationMinutes,
        'due_date': dueDate,
        'ai_parsed': aiParsed,
        'intake_raw': intakeRaw,
        'tags': tags,
        'line_items': lineItems.map((e) => e.toJson()).toList(),
        'auto_notify': autoNotify,
        'created_date': createdDate.toIso8601String(),
        'updated_date': updatedDate.toIso8601String(),
      };

  factory RepairJob.fromJson(Map<String, dynamic> j) => RepairJob(
        id: j['id'] as String,
        companyId: j['company_id'] as String?,
        customerId: j['customer_id'] as String?,
        assetId: j['asset_id'] as String?,
        title: j['title'] as String? ?? '',
        customerName: j['customer_name'] as String? ?? '',
        customerContact: j['customer_contact'] as String? ?? '',
        deviceType: j['device_type'] as String? ?? '',
        deviceModel: j['device_model'] as String? ?? '',
        issueDescription: j['issue_description'] as String? ?? '',
        status: j['status'] as String? ?? 'intake',
        priority: j['priority'] as String? ?? 'medium',
        assignee: j['assignee'] as String? ?? '',
        notes: j['notes'] as String? ?? '',
        estimatedDurationMinutes: (j['estimated_duration_minutes'] as num?)?.toInt() ?? 60,
        dueDate: j['due_date'] as String?,
        aiParsed: j['ai_parsed'] as bool? ?? false,
        intakeRaw: j['intake_raw'] as String? ?? '',
        tags: (j['tags'] as List?)?.cast<String>() ?? [],
        lineItems: (j['line_items'] as List?)
                ?.map((e) => LineItem.fromJson(Map<String, dynamic>.from(e as Map)))
                .toList() ??
            [],
        autoNotify: j['auto_notify'] as bool? ?? false,
        createdDate: DateTime.tryParse(j['created_date'] as String? ?? '') ?? DateTime.now(),
        updatedDate: DateTime.tryParse(j['updated_date'] as String? ?? '') ?? DateTime.now(),
      );

  RepairJob copyWith({Map<String, dynamic>? patch}) {
    final m = toJson()..addAll(patch ?? {});
    return RepairJob.fromJson(m);
  }
}

class LineItem {
  LineItem({
    this.itemId = '',
    this.itemName = '',
    this.itemType = 'part',
    this.sku = '',
    this.qty = 1,
    this.unitPrice = 0,
    this.partPriceShare,
    this.servicePriceShare,
  });

  String itemId;
  String itemName;
  String itemType;
  String sku;
  num qty;
  num unitPrice;
  num? partPriceShare;
  num? servicePriceShare;

  Map<String, dynamic> toJson() => {
        'item_id': itemId,
        'item_name': itemName,
        'item_type': itemType,
        'sku': sku,
        'qty': qty,
        'unit_price': unitPrice,
        if (partPriceShare != null) 'part_price_share': partPriceShare,
        if (servicePriceShare != null) 'service_price_share': servicePriceShare,
      };

  factory LineItem.fromJson(Map<String, dynamic> j) => LineItem(
        itemId: j['item_id'] as String? ?? '',
        itemName: j['item_name'] as String? ?? '',
        itemType: j['item_type'] as String? ?? 'part',
        sku: j['sku'] as String? ?? '',
        qty: j['qty'] as num? ?? 1,
        unitPrice: j['unit_price'] as num? ?? 0,
        partPriceShare: j['part_price_share'] as num?,
        servicePriceShare: j['service_price_share'] as num?,
      );
}

class InventoryItem {
  InventoryItem({
    required this.id,
    this.name = '',
    this.sku = '',
    this.itemType = 'part',
    this.category = 'other',
    this.description = '',
    this.currentStock = 0,
    this.minStockLevel = 10,
    this.unitCost = 0,
    this.salePrice = 0,
    this.serialMode = 'auto',
    this.requiresSerial = true,
    this.componentPartId,
    this.componentServiceId,
    this.partPriceShare,
    this.servicePriceShare,
    this.estimatedDurationMinutes,
    DateTime? createdDate,
  }) : createdDate = createdDate ?? DateTime.now();

  final String id;
  String name;
  String sku;
  String itemType;
  String category;
  String description;
  num currentStock;
  num minStockLevel;
  num unitCost;
  num salePrice;
  String serialMode;
  bool requiresSerial;
  String? componentPartId;
  String? componentServiceId;
  num? partPriceShare;
  num? servicePriceShare;
  num? estimatedDurationMinutes;
  DateTime createdDate;

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'sku': sku,
        'item_type': itemType,
        'category': category,
        'description': description,
        'current_stock': currentStock,
        'min_stock_level': minStockLevel,
        'unit_cost': unitCost,
        'sale_price': salePrice,
        'serial_mode': serialMode,
        'requires_serial': requiresSerial,
        'component_part_id': componentPartId,
        'component_service_id': componentServiceId,
        'part_price_share': partPriceShare,
        'service_price_share': servicePriceShare,
        'estimated_duration_minutes': estimatedDurationMinutes,
        'created_date': createdDate.toIso8601String(),
      };

  factory InventoryItem.fromJson(Map<String, dynamic> j) => InventoryItem(
        id: j['id'] as String,
        name: j['name'] as String? ?? '',
        sku: j['sku'] as String? ?? '',
        itemType: j['item_type'] as String? ?? 'part',
        category: j['category'] as String? ?? 'other',
        description: j['description'] as String? ?? '',
        currentStock: j['current_stock'] as num? ?? 0,
        minStockLevel: j['min_stock_level'] as num? ?? 10,
        unitCost: j['unit_cost'] as num? ?? 0,
        salePrice: j['sale_price'] as num? ?? 0,
        serialMode: j['serial_mode'] as String? ?? 'auto',
        requiresSerial: j['requires_serial'] as bool? ?? true,
        componentPartId: j['component_part_id'] as String?,
        componentServiceId: j['component_service_id'] as String?,
        partPriceShare: j['part_price_share'] as num?,
        servicePriceShare: j['service_price_share'] as num?,
        estimatedDurationMinutes: j['estimated_duration_minutes'] as num?,
        createdDate: DateTime.tryParse(j['created_date'] as String? ?? '') ?? DateTime.now(),
      );
}

class SerialNumber {
  SerialNumber({
    required this.id,
    required this.serialNumber,
    required this.inventoryItemId,
    this.status = 'in_stock',
    this.customSerial = false,
  });

  final String id;
  String serialNumber;
  String inventoryItemId;
  String status;
  bool customSerial;

  Map<String, dynamic> toJson() => {
        'id': id,
        'serial_number': serialNumber,
        'inventory_item_id': inventoryItemId,
        'status': status,
        'custom_serial': customSerial,
      };
}

class Customer {
  Customer({
    required this.id,
    this.companyId,
    this.name = '',
    this.email = '',
    this.phone = '',
  });

  final String id;
  String? companyId;
  String name;
  String email;
  String phone;

  Map<String, dynamic> toJson() => {
        'id': id,
        'company_id': companyId,
        'name': name,
        'email': email,
        'phone': phone,
      };
}

class Asset {
  Asset({
    required this.id,
    this.companyId,
    this.customerId,
    this.model = '',
    this.brand = '',
    this.deviceType = 'Other',
    this.serialNumber = '',
    this.condition = 'fair',
  });

  final String id;
  String? companyId;
  String? customerId;
  String model;
  String brand;
  String deviceType;
  String serialNumber;
  String condition;

  Map<String, dynamic> toJson() => {
        'id': id,
        'company_id': companyId,
        'customer_id': customerId,
        'model': model,
        'brand': brand,
        'device_type': deviceType,
        'serial_number': serialNumber,
        'condition': condition,
      };
}

class PurchaseOrder {
  PurchaseOrder({
    required this.id,
    this.supplier = '',
    this.supplierContact = '',
    this.poNumber = '',
    this.orderDate = '',
    this.expectedDate = '',
    this.receivedDate = '',
    this.notes = '',
    this.status = 'draft',
    List<POLineItem>? items,
    this.currency = 'USD',
    this.totalAmount = 0,
    this.aiParsed = false,
    DateTime? createdDate,
  })  : items = items ?? [],
        createdDate = createdDate ?? DateTime.now();

  final String id;
  String supplier;
  String supplierContact;
  String poNumber;
  String orderDate;
  String expectedDate;
  String receivedDate;
  String notes;
  String status;
  List<POLineItem> items;
  String currency;
  num totalAmount;
  bool aiParsed;
  DateTime createdDate;

  Map<String, dynamic> toJson() => {
        'id': id,
        'supplier': supplier,
        'supplier_contact': supplierContact,
        'po_number': poNumber,
        'order_date': orderDate,
        'expected_date': expectedDate,
        'received_date': receivedDate,
        'notes': notes,
        'status': status,
        'items': items.map((e) => e.toJson()).toList(),
        'currency': currency,
        'total_amount': totalAmount,
        'ai_parsed': aiParsed,
        'created_date': createdDate.toIso8601String(),
      };

  factory PurchaseOrder.fromJson(Map<String, dynamic> j) => PurchaseOrder(
        id: j['id'] as String,
        supplier: j['supplier'] as String? ?? '',
        supplierContact: j['supplier_contact'] as String? ?? '',
        poNumber: j['po_number'] as String? ?? '',
        orderDate: j['order_date'] as String? ?? '',
        expectedDate: j['expected_date'] as String? ?? '',
        receivedDate: j['received_date'] as String? ?? '',
        notes: j['notes'] as String? ?? '',
        status: j['status'] as String? ?? 'draft',
        items: (j['items'] as List?)
                ?.map((e) => POLineItem.fromJson(Map<String, dynamic>.from(e as Map)))
                .toList() ??
            [],
        currency: j['currency'] as String? ?? 'USD',
        totalAmount: j['total_amount'] as num? ?? 0,
        aiParsed: j['ai_parsed'] as bool? ?? false,
        createdDate: DateTime.tryParse(j['created_date'] as String? ?? '') ?? DateTime.now(),
      );
}

class POLineItem {
  POLineItem({
    this.itemName = '',
    this.sku = '',
    this.quantity = 1,
    this.unitCost = 0,
    this.totalCost = 0,
    this.inventoryItemId = '',
  });

  String itemName;
  String sku;
  num quantity;
  num unitCost;
  num totalCost;
  String inventoryItemId;

  Map<String, dynamic> toJson() => {
        'item_name': itemName,
        'sku': sku,
        'quantity': quantity,
        'unit_cost': unitCost,
        'total_cost': totalCost,
        'inventory_item_id': inventoryItemId,
      };

  factory POLineItem.fromJson(Map<String, dynamic> j) => POLineItem(
        itemName: j['item_name'] as String? ?? '',
        sku: j['sku'] as String? ?? '',
        quantity: j['quantity'] as num? ?? 1,
        unitCost: j['unit_cost'] as num? ?? 0,
        totalCost: j['total_cost'] as num? ?? 0,
        inventoryItemId: j['inventory_item_id'] as String? ?? '',
      );
}

class CannedMessage {
  CannedMessage({
    required this.id,
    this.name = '',
    this.trigger = 'custom',
    this.subject = '',
    this.body = '',
    this.isActive = true,
    DateTime? createdDate,
  }) : createdDate = createdDate ?? DateTime.now();

  final String id;
  String name;
  String trigger;
  String subject;
  String body;
  bool isActive;
  DateTime createdDate;

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'trigger': trigger,
        'subject': subject,
        'body': body,
        'is_active': isActive,
        'created_date': createdDate.toIso8601String(),
      };

  factory CannedMessage.fromJson(Map<String, dynamic> j) => CannedMessage(
        id: j['id'] as String,
        name: j['name'] as String? ?? '',
        trigger: j['trigger'] as String? ?? 'custom',
        subject: j['subject'] as String? ?? '',
        body: j['body'] as String? ?? '',
        isActive: j['is_active'] as bool? ?? true,
        createdDate: DateTime.tryParse(j['created_date'] as String? ?? '') ?? DateTime.now(),
      );
}

class CustomerPurchase {
  CustomerPurchase({
    required this.id,
    this.companyId,
    this.customerId,
    this.customerName = '',
    this.customerContact = '',
    this.deviceModel = '',
    this.brand = '',
    this.deviceType = 'Phone',
    this.serialNumber = '',
    this.conditionNotes = '',
    this.intakeRaw = '',
    this.aiParsed = false,
    this.aiAssessment = '',
    this.aiEstimatedValue,
    this.aiEstimatedResale,
    this.offerPrice,
    this.isLostGoods = false,
    this.status = 'in_queue',
    this.resolution = '',
    this.resalePrice,
    List<String>? tags,
    this.notes = '',
    DateTime? createdDate,
  })  : tags = tags ?? [],
        createdDate = createdDate ?? DateTime.now();

  final String id;
  String? companyId;
  String? customerId;
  String customerName;
  String customerContact;
  String deviceModel;
  String brand;
  String deviceType;
  String serialNumber;
  String conditionNotes;
  String intakeRaw;
  bool aiParsed;
  String aiAssessment;
  num? aiEstimatedValue;
  num? aiEstimatedResale;
  num? offerPrice;
  bool isLostGoods;
  String status;
  String resolution;
  num? resalePrice;
  List<String> tags;
  String notes;
  DateTime createdDate;

  Map<String, dynamic> toJson() => {
        'id': id,
        'company_id': companyId,
        'customer_id': customerId,
        'customer_name': customerName,
        'customer_contact': customerContact,
        'device_model': deviceModel,
        'brand': brand,
        'device_type': deviceType,
        'serial_number': serialNumber,
        'condition_notes': conditionNotes,
        'intake_raw': intakeRaw,
        'ai_parsed': aiParsed,
        'ai_assessment': aiAssessment,
        'ai_estimated_value': aiEstimatedValue,
        'ai_estimated_resale': aiEstimatedResale,
        'offer_price': offerPrice,
        'is_lost_goods': isLostGoods,
        'status': status,
        'resolution': resolution,
        'resale_price': resalePrice,
        'tags': tags,
        'notes': notes,
        'created_date': createdDate.toIso8601String(),
      };

  factory CustomerPurchase.fromJson(Map<String, dynamic> j) => CustomerPurchase(
        id: j['id'] as String,
        companyId: j['company_id'] as String?,
        customerId: j['customer_id'] as String?,
        customerName: j['customer_name'] as String? ?? '',
        customerContact: j['customer_contact'] as String? ?? '',
        deviceModel: j['device_model'] as String? ?? '',
        brand: j['brand'] as String? ?? '',
        deviceType: j['device_type'] as String? ?? 'Phone',
        serialNumber: j['serial_number'] as String? ?? '',
        conditionNotes: j['condition_notes'] as String? ?? '',
        intakeRaw: j['intake_raw'] as String? ?? '',
        aiParsed: j['ai_parsed'] as bool? ?? false,
        aiAssessment: j['ai_assessment'] as String? ?? '',
        aiEstimatedValue: j['ai_estimated_value'] as num?,
        aiEstimatedResale: j['ai_estimated_resale'] as num?,
        offerPrice: j['offer_price'] as num?,
        isLostGoods: j['is_lost_goods'] as bool? ?? false,
        status: j['status'] as String? ?? 'in_queue',
        resolution: j['resolution'] as String? ?? '',
        resalePrice: j['resale_price'] as num?,
        tags: (j['tags'] as List?)?.cast<String>() ?? [],
        notes: j['notes'] as String? ?? '',
        createdDate: DateTime.tryParse(j['created_date'] as String? ?? '') ?? DateTime.now(),
      );
}

class Supplier {
  Supplier({
    required this.id,
    this.companyId,
    this.name = '',
    this.contactName = '',
    this.email = '',
    this.phone = '',
    this.address = '',
    this.website = '',
    this.notes = '',
    this.isActive = true,
    DateTime? createdDate,
  }) : createdDate = createdDate ?? DateTime.now();

  final String id;
  String? companyId;
  String name;
  String contactName;
  String email;
  String phone;
  String address;
  String website;
  String notes;
  bool isActive;
  DateTime createdDate;

  Map<String, dynamic> toJson() => {
        'id': id,
        'company_id': companyId,
        'name': name,
        'contact_name': contactName,
        'email': email,
        'phone': phone,
        'address': address,
        'website': website,
        'notes': notes,
        'is_active': isActive,
        'created_date': createdDate.toIso8601String(),
      };

  factory Supplier.fromJson(Map<String, dynamic> j) => Supplier(
        id: j['id'] as String,
        companyId: j['company_id'] as String?,
        name: j['name'] as String? ?? '',
        contactName: j['contact_name'] as String? ?? '',
        email: j['email'] as String? ?? '',
        phone: j['phone'] as String? ?? '',
        address: j['address'] as String? ?? '',
        website: j['website'] as String? ?? '',
        notes: j['notes'] as String? ?? '',
        isActive: j['is_active'] as bool? ?? true,
        createdDate: DateTime.tryParse(j['created_date'] as String? ?? '') ?? DateTime.now(),
      );
}

class Comment {
  Comment({
    required this.id,
    required this.jobId,
    this.body = '',
    this.authorId = '',
    this.authorName = '',
    List<String>? taggedUsers,
    List<String>? taggedInventory,
    DateTime? createdDate,
  })  : taggedUsers = taggedUsers ?? [],
        taggedInventory = taggedInventory ?? [],
        createdDate = createdDate ?? DateTime.now();

  final String id;
  String jobId;
  String body;
  String authorId;
  String authorName;
  List<String> taggedUsers;
  List<String> taggedInventory;
  DateTime createdDate;

  Map<String, dynamic> toJson() => {
        'id': id,
        'job_id': jobId,
        'body': body,
        'author_id': authorId,
        'author_name': authorName,
        'tagged_users': taggedUsers,
        'tagged_inventory': taggedInventory,
        'created_date': createdDate.toIso8601String(),
      };

  factory Comment.fromJson(Map<String, dynamic> j) => Comment(
        id: j['id'] as String,
        jobId: j['job_id'] as String,
        body: j['body'] as String? ?? '',
        authorId: j['author_id'] as String? ?? '',
        authorName: j['author_name'] as String? ?? '',
        taggedUsers: (j['tagged_users'] as List?)?.cast<String>() ?? [],
        taggedInventory: (j['tagged_inventory'] as List?)?.cast<String>() ?? [],
        createdDate: DateTime.tryParse(j['created_date'] as String? ?? '') ?? DateTime.now(),
      );
}

class ParsedIntake {
  ParsedIntake({
    this.customerName = '',
    this.deviceModel = '',
    this.brand = '',
    this.deviceType = 'Phone',
    this.serviceTitle = '',
    this.issueDescription = '',
    this.estimatedDurationMinutes = 60,
    List<String>? tags,
    this.suggestedPriceNote = '',
  }) : tags = tags ?? [];

  String customerName;
  String deviceModel;
  String brand;
  String deviceType;
  String serviceTitle;
  String issueDescription;
  int estimatedDurationMinutes;
  List<String> tags;
  String suggestedPriceNote;

  Map<String, dynamic> toJson() => {
        'customer_name': customerName,
        'device_model': deviceModel,
        'brand': brand,
        'device_type': deviceType,
        'service_title': serviceTitle,
        'issue_description': issueDescription,
        'estimated_duration_minutes': estimatedDurationMinutes,
        'tags': tags,
        'suggested_price_note': suggestedPriceNote,
      };

  factory ParsedIntake.fromJson(Map<String, dynamic> j) => ParsedIntake(
        customerName: j['customer_name'] as String? ?? '',
        deviceModel: j['device_model'] as String? ?? '',
        brand: j['brand'] as String? ?? '',
        deviceType: j['device_type'] as String? ?? 'Phone',
        serviceTitle: j['service_title'] as String? ?? '',
        issueDescription: j['issue_description'] as String? ?? '',
        estimatedDurationMinutes: (j['estimated_duration_minutes'] as num?)?.toInt() ?? 60,
        tags: (j['tags'] as List?)?.cast<String>() ?? [],
        suggestedPriceNote: j['suggested_price_note'] as String? ?? '',
      );
}
