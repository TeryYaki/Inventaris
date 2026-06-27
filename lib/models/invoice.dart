import 'package:isar/isar.dart';

part 'invoice.g.dart';

@embedded
class InvoiceItem {
  String? id;
  String? name;
  int? price;
  int? qty;

  InvoiceItem({
    this.id,
    this.name,
    this.price,
    this.qty,
  });
}

@embedded
class InvoiceService {
  String? name;
  int? price;

  InvoiceService({
    this.name,
    this.price,
  });
}

@collection
class InvoiceDraft {
  Id isarId = Isar.autoIncrement;

  @Index(unique: true, replace: true)
  final String id;
  
  final String carModel;
  final String customerName;
  String mechanicName;
  
  List<InvoiceItem> items;
  List<InvoiceService> services;
  bool isPaid;
  final DateTime date;

  InvoiceDraft({
    required this.id,
    required this.carModel,
    required this.customerName,
    required this.mechanicName,
    required this.items,
    required this.services,
    this.isPaid = false,
    required this.date,
  });

  int get totalItemsPrice => items.fold<int>(0, (sum, item) => sum + ((item.price ?? 0) * (item.qty ?? 0)));
  int get totalServicesPrice => services.fold<int>(0, (sum, srv) => sum + (srv.price ?? 0));
  int get totalPrice => totalItemsPrice + totalServicesPrice;
}