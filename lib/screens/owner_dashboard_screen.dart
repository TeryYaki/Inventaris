import 'package:flutter/material.dart';
import '../config/global_state.dart';
import '../models/audit_log.dart';

class OwnerDashboardScreen extends StatefulWidget {
  const OwnerDashboardScreen({super.key});

  @override
  State<OwnerDashboardScreen> createState() => _OwnerDashboardScreenState();
}

class _OwnerDashboardScreenState extends State<OwnerDashboardScreen> {
  String _formatRp(int value) {
    final s = value.toString();
    final buf = StringBuffer();
    int count = 0;
    for (int i = s.length - 1; i >= 0; i--) {
      if (count > 0 && count % 3 == 0) buf.write('.');
      buf.write(s[i]);
      count++;
    }
    return 'Rp ${buf.toString().split('').reversed.join()}';
  }

  void _triggerManualAuditDialog() {
    final actionCtrl = TextEditingController();
    final reasonCtrl = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Row(
                children: [
                  Icon(Icons.security_rounded, color: Color(0xff6366f1)),
                  SizedBox(width: 10),
                  Text('Buat Log Audit Manual', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                ],
              ),
              const SizedBox(height: 16),
              TextField(
                controller: actionCtrl,
                decoration: InputDecoration(labelText: 'Tindakan / Aktivitas', border: OutlineInputBorder(borderRadius: BorderRadius.circular(10))),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: reasonCtrl,
                decoration: InputDecoration(labelText: 'Alasan / Keterangan', border: OutlineInputBorder(borderRadius: BorderRadius.circular(10))),
                maxLines: 2,
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(child: OutlinedButton(onPressed: () => Navigator.pop(context), child: const Text('Batal'))),
                  const SizedBox(width: 10),
                  Expanded(
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(backgroundColor: const Color(0xff6366f1), foregroundColor: Colors.white),
                      onPressed: () {
                        if (actionCtrl.text.isEmpty) return;
                        addGlobalAuditLog(action: actionCtrl.text, why: reasonCtrl.text).then((_) {
                          if (mounted) setState(() {});
                        });
                        Navigator.pop(context);
                      },
                      child: const Text('Simpan Log'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Color _auditColor(AuditLog log) {
    if (log.cashType == 'Masuk') return Colors.green;
    if (log.cashType == 'Keluar') return Colors.orange;
    return const Color(0xff6366f1);
  }

  IconData _auditIcon(AuditLog log) {
    if (log.cashType == 'Masuk') return Icons.arrow_downward_rounded;
    if (log.cashType == 'Keluar') return Icons.arrow_upward_rounded;
    return Icons.notes_rounded;
  }

  @override
  Widget build(BuildContext context) {
    final paidInvoices = globalInvoices.where((inv) => inv.isPaid).toList();
    final totalSCRev = paidInvoices.fold<int>(0, (sum, inv) =>
        sum + inv.items.fold<int>(0, (s, i) => s + (i.price ?? 0) * (i.qty ?? 0)));
    final totalJasaRev = paidInvoices.fold<int>(0, (sum, inv) =>
        sum + inv.services.fold<int>(0, (s, srv) => s + (srv.price ?? 0)));
    final totalRevenue = totalSCRev + totalJasaRev;
    final lowStockItems = globalInventory.where((p) => p.stock <= 5).toList();
    final activeOrders = globalInvoices.where((inv) => !inv.isPaid).length;

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── DARK GRADIENT HEADER ─────────────────────────────
          Container(
            width: double.infinity,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xff0f172a), Color(0xff1e293b)],
              ),
            ),
            padding: const EdgeInsets.fromLTRB(24, 24, 24, 28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    Icon(Icons.analytics_rounded, color: Color(0xff0d9488), size: 20),
                    SizedBox(width: 8),
                    Text('Dashboard Owner', style: TextStyle(color: Color(0xff94a3b8), fontSize: 13, fontWeight: FontWeight.w500)),
                  ],
                ),
                const SizedBox(height: 12),
                const Text('Total Revenue', style: TextStyle(color: Color(0xff64748b), fontSize: 12, letterSpacing: 0.5)),
                const SizedBox(height: 4),
                Text(
                  _formatRp(totalRevenue),
                  style: const TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 20),
                // KPI row
                Row(
                  children: [
                    _kpiChip('Suku Cadang', _formatRp(totalSCRev), const Color(0xff0d9488)),
                    const SizedBox(width: 10),
                    _kpiChip('Jasa Servis', _formatRp(totalJasaRev), const Color(0xff6366f1)),
                    const SizedBox(width: 10),
                    _kpiChip('Transaksi Lunas', '${paidInvoices.length}x', const Color(0xfff59e0b)),
                    const SizedBox(width: 10),
                    _kpiChip('Order Aktif', '$activeOrders', Colors.tealAccent),
                  ],
                ),
              ],
            ),
          ),

          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ── STOK MENIPIS ─────────────────────────────────
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(color: Colors.red.shade50, borderRadius: BorderRadius.circular(8)),
                      child: const Icon(Icons.warning_amber_rounded, color: Colors.redAccent, size: 18),
                    ),
                    const SizedBox(width: 10),
                    const Text('Peringatan Stok Menipis', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: lowStockItems.isEmpty ? Colors.green.shade50 : Colors.red.shade50,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        lowStockItems.isEmpty ? 'Aman' : '${lowStockItems.length} item',
                        style: TextStyle(
                          color: lowStockItems.isEmpty ? Colors.green : Colors.redAccent,
                          fontSize: 12, fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                if (lowStockItems.isEmpty)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.green.shade50,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.green.shade100),
                    ),
                    child: const Row(
                      children: [
                        Icon(Icons.check_circle_outline, color: Colors.green, size: 18),
                        SizedBox(width: 10),
                        Text('Semua stok aman dan tercukupi.', style: TextStyle(color: Colors.green, fontSize: 13, fontWeight: FontWeight.w500)),
                      ],
                    ),
                  )
                else
                  SizedBox(
                    height: 90,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: lowStockItems.length,
                      itemBuilder: (_, i) {
                        final p = lowStockItems[i];
                        return Container(
                          width: 160,
                          margin: const EdgeInsets.only(right: 10),
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: Colors.red.shade200, width: 1.5),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(p.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12), maxLines: 1, overflow: TextOverflow.ellipsis),
                              const SizedBox(height: 4),
                              Row(
                                children: [
                                  const Icon(Icons.inventory_2_outlined, size: 12, color: Colors.redAccent),
                                  const SizedBox(width: 4),
                                  Text('Sisa ${p.stock} unit', style: const TextStyle(color: Colors.redAccent, fontSize: 12, fontWeight: FontWeight.bold)),
                                ],
                              ),
                              Text(p.id, style: const TextStyle(color: Colors.grey, fontSize: 10)),
                            ],
                          ),
                        );
                      },
                    ),
                  ),

                const SizedBox(height: 24),

                // ── AUDIT TRAIL ───────────────────────────────────
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(color: const Color(0xffede9fe), borderRadius: BorderRadius.circular(8)),
                      child: const Icon(Icons.receipt_long_rounded, color: Color(0xff6366f1), size: 18),
                    ),
                    const SizedBox(width: 10),
                    const Text('Audit Trail', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                    const Spacer(),
                    TextButton.icon(
                      onPressed: _triggerManualAuditDialog,
                      icon: const Icon(Icons.add_rounded, size: 16),
                      label: const Text('Log Manual', style: TextStyle(fontSize: 12)),
                      style: TextButton.styleFrom(foregroundColor: const Color(0xff6366f1)),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                if (globalAuditLogs.isEmpty)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(color: const Color(0xfff8fafc), borderRadius: BorderRadius.circular(12), border: Border.all(color: const Color(0xffe2e8f0))),
                    child: const Center(child: Text('Belum ada aktivitas tercatat.', style: TextStyle(color: Colors.grey, fontStyle: FontStyle.italic))),
                  )
                else
                  ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: globalAuditLogs.length,
                    itemBuilder: (_, i) {
                      final log = globalAuditLogs[i];
                      final color = _auditColor(log);
                      final icon = _auditIcon(log);
                      final ts = log.timestamp;
                      return Container(
                        margin: const EdgeInsets.only(bottom: 8),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: const Color(0xffe2e8f0)),
                        ),
                        child: ListTile(
                          contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                          leading: Container(
                            width: 36, height: 36,
                            decoration: BoxDecoration(color: color.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(10)),
                            child: Icon(icon, color: color, size: 18),
                          ),
                          title: Text(log.action, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13), maxLines: 1, overflow: TextOverflow.ellipsis),
                          subtitle: Text(log.why, style: const TextStyle(fontSize: 11, color: Colors.grey), maxLines: 1, overflow: TextOverflow.ellipsis),
                          trailing: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                '${ts.day.toString().padLeft(2, '0')}/${ts.month.toString().padLeft(2, '0')}',
                                style: const TextStyle(color: Colors.grey, fontSize: 10),
                              ),
                              Text(
                                '${ts.hour.toString().padLeft(2, '0')}:${ts.minute.toString().padLeft(2, '0')}',
                                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
                              ),
                              if (log.amount > 0)
                                Text(
                                  _formatRp(log.amount),
                                  style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.bold),
                                ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _kpiChip(String label, String value, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: color.withValues(alpha: 0.3)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(value, style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 13), overflow: TextOverflow.ellipsis),
            Text(label, style: const TextStyle(color: Color(0xff94a3b8), fontSize: 9)),
          ],
        ),
      ),
    );
  }
}