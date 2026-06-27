import 'package:isar/isar.dart';

part 'audit_log.g.dart';

@collection
class AuditLog {
  Id isarId = Isar.autoIncrement;

  final String action;
  final String why;
  final DateTime timestamp;
  final int amount;
  final String cashType;

  AuditLog({
    required this.action,
    required this.why,
    required this.timestamp,
    this.amount = 0,
    this.cashType = 'Non-Keuangan',
  });
}