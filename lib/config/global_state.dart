import 'package:isar/isar.dart';
import '../models/sparepart.dart';
import '../models/invoice.dart';
import '../models/audit_log.dart';
import '../models/mechanic.dart';
import '../models/user_account.dart';

late Isar isar;

// ─── AUTH ────────────────────────────────────────────────
UserAccount? currentUser;

const List<UserAccount> appAccounts = [
  UserAccount(username: 'owner',  displayName: 'Budi Santoso',   pin: '1234', role: UserRole.owner),
  UserAccount(username: 'kasir',  displayName: 'Siti Rahayu',    pin: '1111', role: UserRole.kasir),
  UserAccount(username: 'gudang', displayName: 'Agus Wijaya',    pin: '2222', role: UserRole.gudang),
];

/// Mencari akun berdasarkan username + PIN. Return null jika tidak cocok.
UserAccount? login(String username, String pin) {
  try {
    return appAccounts.firstWhere(
      (a) => a.username.toLowerCase() == username.toLowerCase() && a.pin == pin,
    );
  } catch (_) {
    return null;
  }
}

// ─── INVENTORY CACHE ─────────────────────────────────────
List<Sparepart> globalInventory = [];
List<String> globalMechanics = [];
List<InvoiceDraft> globalInvoices = [];
List<AuditLog> globalAuditLogs = [];

// Data awal (Seed Data) jika database kosong
final List<Sparepart> seedInventory = [
  Sparepart(id: 'SP-001', name: 'Oli Mesin Yamalube 1L', category: 'Oli', price: 65000, stock: 20),
  Sparepart(id: 'SP-002', name: 'Oli Gardan Motul', category: 'Oli', price: 35000, stock: 15),
  Sparepart(id: 'SP-003', name: 'Kampas Rem Depan Vario', category: 'Pengereman', price: 45000, stock: 10),
  Sparepart(id: 'SP-004', name: 'Kampas Rem Belakang Supra', category: 'Pengereman', price: 35000, stock: 3), 
  Sparepart(id: 'SP-005', name: 'Busi NGK', category: 'Mesin', price: 15000, stock: 50),
  Sparepart(id: 'SP-006', name: 'Filter Udara Beat', category: 'Filter', price: 30000, stock: 8),
  Sparepart(id: 'SP-007', name: 'Aki GS Astra MTZ-5S', category: 'Kelistrikan', price: 210000, stock: 4), 
  Sparepart(id: 'SP-008', name: 'Lampu Depan LED', category: 'Kelistrikan', price: 45000, stock: 12),
  Sparepart(id: 'SP-009', name: 'Ban Luar IRC 80/90-14', category: 'Ban', price: 180000, stock: 6),
  Sparepart(id: 'SP-010', name: 'Vanbelt Mio', category: 'Transmisi', price: 95000, stock: 7),
]; 

final List<String> seedMechanics = [
  'Andi Pratama (Head Mechanic)', 
  'Budi (Mekanik Junior)', 
  'Citra (Kelistrikan)'
];

/// Menginisialisasi Isar dan memuat cache global
Future<void> initIsar(String? directory) async {
  isar = await Isar.open(
    [SparepartSchema, InvoiceDraftSchema, AuditLogSchema, MechanicSchema],
    directory: directory ?? '',
  );

  // Seed Data awal jika kosong
  final countParts = await isar.spareparts.count();
  if (countParts == 0) {
    await isar.writeTxn(() async {
      await isar.spareparts.putAll(seedInventory);
    });
  }

  final countMechs = await isar.mechanics.count();
  if (countMechs == 0) {
    await isar.writeTxn(() async {
      await isar.mechanics.putAll(seedMechanics.map((name) => Mechanic(name: name)).toList());
    });
  }

  // Muat data ke memori
  await refreshGlobalCache();
}

/// Memperbarui variabel cache global dari Isar
Future<void> refreshGlobalCache() async {
  globalInventory = await isar.spareparts.where().findAll();
  
  final mechs = await isar.mechanics.where().findAll();
  globalMechanics = mechs.map((m) => m.name).toList();
  
  globalInvoices = await isar.invoiceDrafts.where().findAll();
  
  // Ambil log audit diurutkan dari yang terbaru ke terlama
  globalAuditLogs = await isar.auditLogs.where().sortByTimestampDesc().findAll();
}

/// Helper untuk menambahkan catatan audit baru ke Isar & Cache
Future<void> addGlobalAuditLog({
  required String action, 
  required String why,
  int amount = 0,
  String cashType = 'Non-Keuangan',
}) async {
  final newLog = AuditLog(
    action: action,
    why: why,
    timestamp: DateTime.now(),
    amount: amount,
    cashType: cashType,
  );

  await isar.writeTxn(() async {
    await isar.auditLogs.put(newLog);
  });

  // Sinkronisasi cache agar UI segera ter-update
  await refreshGlobalCache();
}

/// Menyimpan/Memperbarui sparepart ke Isar
Future<void> dbSaveSparepart(Sparepart part) async {
  await isar.writeTxn(() async {
    await isar.spareparts.put(part);
  });
  await refreshGlobalCache();
}

/// Menyimpan/Memperbarui invoice ke Isar
Future<void> dbSaveInvoice(InvoiceDraft inv) async {
  await isar.writeTxn(() async {
    await isar.invoiceDrafts.put(inv);
  });
  await refreshGlobalCache();
}

/// Menghapus invoice dari Isar (misal dibatalkan)
Future<void> dbDeleteInvoice(int isarId) async {
  await isar.writeTxn(() async {
    await isar.invoiceDrafts.delete(isarId);
  });
  await refreshGlobalCache();
}

/// Menambahkan mekanik baru ke Isar
Future<void> dbAddMechanic(String name) async {
  final mech = Mechanic(name: name);
  await isar.writeTxn(() async {
    await isar.mechanics.put(mech);
  });
  await refreshGlobalCache();
}

/// Menghapus mekanik dari Isar
Future<void> dbDeleteMechanic(String name) async {
  await isar.writeTxn(() async {
    final mech = await isar.mechanics.filter().nameEqualTo(name).findFirst();
    if (mech != null) {
      await isar.mechanics.delete(mech.isarId);
    }
  });
  await refreshGlobalCache();
}