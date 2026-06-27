import 'package:flutter/material.dart';
import '../models/invoice.dart';
import '../config/global_state.dart';
import '../utils/receipt_printer.dart';

class CashierDashboardScreen extends StatefulWidget {
  const CashierDashboardScreen({super.key});

  @override
  State<CashierDashboardScreen> createState() => _CashierDashboardScreenState();
}

class _CashierDashboardScreenState extends State<CashierDashboardScreen> {
  final TextEditingController _carController = TextEditingController();
  final TextEditingController _customerController = TextEditingController();
  bool _showHistory = false;

  int _calculateTotal(InvoiceDraft inv) => inv.totalPrice;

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

  // ── Receipt Dialog ─────────────────────────────────────────────
  void _showReceiptDialog(InvoiceDraft invoice) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        final grandTotal = invoice.totalPrice;
        return Dialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          backgroundColor: Colors.grey.shade50,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 400),
            child: SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Header nota
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: const Color(0xff0f172a),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Column(
                        children: [
                          Text('BENGKEL ASIA MOTOR', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15, letterSpacing: 1.5, color: Colors.white)),
                          SizedBox(height: 4),
                          Text('Jl. Raya Otomotif No. 123', style: TextStyle(fontSize: 11, color: Color(0xff94a3b8))),
                          Text('Telp: 0812-3456-7890', style: TextStyle(fontSize: 11, color: Color(0xff94a3b8))),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Info transaksi
                    _receiptRow('No. Nota', invoice.id),
                    _receiptRow('Tanggal', '${invoice.date.day}/${invoice.date.month}/${invoice.date.year}  ${invoice.date.hour}:${invoice.date.minute.toString().padLeft(2, '0')}'),
                    _receiptRow('Pelanggan', invoice.customerName),
                    _receiptRow('Kendaraan', invoice.carModel),
                    _receiptRow('Mekanik', invoice.mechanicName),
                    const Divider(height: 24, color: Color(0xffe2e8f0)),

                    // Suku cadang
                    if (invoice.items.isNotEmpty) ...[
                      _sectionLabel('SUKU CADANG'),
                      ...invoice.items.map((item) {
                        final p = item.price ?? 0;
                        final q = item.qty ?? 0;
                        return _lineItem('${item.name} (x$q)', _formatRp(p * q));
                      }),
                      const SizedBox(height: 8),
                    ],

                    // Jasa servis
                    if (invoice.services.isNotEmpty) ...[
                      _sectionLabel('JASA SERVIS'),
                      ...invoice.services.map((srv) => _lineItem(srv.name ?? '', _formatRp(srv.price ?? 0))),
                      const SizedBox(height: 8),
                    ],

                    const Divider(color: Color(0xffe2e8f0)),

                    // Grand total
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                      decoration: BoxDecoration(
                        color: const Color(0xfff0fdfa),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: const Color(0xff99f6e4)),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('GRAND TOTAL', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                          Text(_formatRp(grandTotal), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Color(0xff0d9488))),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    const Text('✦  TERIMA KASIH  ✦', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, letterSpacing: 1.5)),
                    const SizedBox(height: 2),
                    const Text('Suku cadang asli, servis bergaransi.', style: TextStyle(fontSize: 10, fontStyle: FontStyle.italic, color: Colors.grey)),
                    const SizedBox(height: 16),

                    // Actions
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () => Navigator.pop(context),
                            style: OutlinedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                            ),
                            child: const Text('Tutup'),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xff0d9488),
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                            ),
                            onPressed: () {
                              Navigator.pop(context);
                              generateAndPrintReceipt(invoice);
                            },
                            icon: const Icon(Icons.print_rounded, size: 16),
                            label: const Text('Cetak Nota'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _receiptRow(String label, String value) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 2),
    child: Row(
      children: [
        SizedBox(width: 80, child: Text(label, style: const TextStyle(color: Colors.grey, fontSize: 12))),
        const Text(' : ', style: TextStyle(color: Colors.grey, fontSize: 12)),
        Expanded(child: Text(value, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500))),
      ],
    ),
  );

  Widget _sectionLabel(String text) => Padding(
    padding: const EdgeInsets.only(bottom: 6),
    child: Row(
      children: [
        Container(width: 3, height: 14, decoration: BoxDecoration(color: const Color(0xff0d9488), borderRadius: BorderRadius.circular(2))),
        const SizedBox(width: 8),
        Text(text, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xff0d9488), letterSpacing: 0.5)),
      ],
    ),
  );

  Widget _lineItem(String label, String value) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 2),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(child: Text(label, style: const TextStyle(fontSize: 12))),
        Text(value, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500)),
      ],
    ),
  );

  // ── Mechanic Dialog ────────────────────────────────────────────
  void _showAddMechanicGlobalDialog() {
    final ctrl = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDs) => Dialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    Icon(Icons.engineering_rounded, color: Color(0xff0d9488)),
                    SizedBox(width: 10),
                    Text('Kelola Mekanik', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: ctrl,
                        decoration: InputDecoration(
                          hintText: 'Nama mekanik baru...',
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                          isDense: true,
                          contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xff0d9488),
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                      onPressed: () {
                        if (ctrl.text.isEmpty) return;
                        dbAddMechanic(ctrl.text).then((_) {
                          addGlobalAuditLog(action: 'Menambahkan Mekanik: ${ctrl.text}', why: 'Registrasi staf').then((_) {
                            if (mounted) setState(() {});
                          });
                        });
                        setDs(() => ctrl.clear());
                      },
                      child: const Text('Tambah'),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                const Text('Mekanik Aktif:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Colors.grey)),
                const SizedBox(height: 8),
                Container(
                  constraints: const BoxConstraints(maxHeight: 200),
                  decoration: BoxDecoration(border: Border.all(color: const Color(0xffe2e8f0)), borderRadius: BorderRadius.circular(10)),
                  child: ListView.builder(
                    shrinkWrap: true,
                    itemCount: globalMechanics.length,
                    itemBuilder: (_, idx) {
                      final name = globalMechanics[idx];
                      return ListTile(
                        dense: true,
                        title: Text(name, style: const TextStyle(fontSize: 13)),
                        leading: const Icon(Icons.person, size: 18, color: Color(0xff0d9488)),
                        trailing: IconButton(
                          icon: const Icon(Icons.delete_outline, color: Colors.redAccent, size: 18),
                          onPressed: () {
                            if (globalMechanics.length <= 1) return;
                            dbDeleteMechanic(name).then((_) {
                              addGlobalAuditLog(action: 'Menghapus Mekanik: $name', why: 'Pembaruan staf').then((_) {
                                if (mounted) setState(() {});
                              });
                            });
                            setDs(() {});
                          },
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 14),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () => Navigator.pop(context),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xff1e293b),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                    child: const Text('Selesai'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ── Create Invoice ─────────────────────────────────────────────
  void _createNewInvoice() {
    if (globalMechanics.isEmpty) return;
    String selectedMechanic = globalMechanics.first;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDs) {
          bool hasHistory = _carController.text.length > 3 &&
              globalInvoices.any((inv) => inv.isPaid && inv.carModel.toLowerCase().contains(_carController.text.toLowerCase()));
          return Dialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Buat Order Servis Baru', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 4),
                  const Text('Isi data pelanggan & kendaraan', style: TextStyle(color: Colors.grey, fontSize: 12)),
                  const SizedBox(height: 20),
                  TextField(
                    controller: _customerController,
                    decoration: InputDecoration(
                      labelText: 'Nama Pelanggan',
                      prefixIcon: const Icon(Icons.person_outline, size: 20),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _carController,
                    onChanged: (_) => setDs(() {}),
                    decoration: InputDecoration(
                      labelText: 'Unit & No. Polisi Kendaraan',
                      hintText: 'Contoh: Avanza B 1234 ABC',
                      prefixIcon: const Icon(Icons.directions_car_outlined, size: 20),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                  ),
                  if (hasHistory) ...[
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(color: Colors.green.shade50, borderRadius: BorderRadius.circular(8)),
                      child: const Row(
                        children: [
                          Icon(Icons.history_rounded, color: Colors.green, size: 16),
                          SizedBox(width: 8),
                          Text('Pelanggan lama ditemukan!', style: TextStyle(color: Colors.green, fontSize: 12, fontWeight: FontWeight.bold)),
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    decoration: InputDecoration(
                      labelText: 'Mekanik Penanggung Jawab',
                      prefixIcon: const Icon(Icons.engineering_rounded, size: 20),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                    initialValue: globalMechanics.contains(selectedMechanic) ? selectedMechanic : globalMechanics.first,
                    items: globalMechanics.map((m) => DropdownMenuItem(value: m, child: Text(m))).toList(),
                    onChanged: (val) => setDs(() => selectedMechanic = val!),
                  ),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => Navigator.pop(context),
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                          ),
                          child: const Text('Batal'),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xff0d9488),
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                          ),
                          icon: const Icon(Icons.add_rounded, size: 18),
                          label: const Text('Buka Order'),
                          onPressed: () {
                            if (_carController.text.isEmpty || _customerController.text.isEmpty) return;
                            final id = 'INV-${DateTime.now().millisecondsSinceEpoch.toString().substring(8)}';
                            final customer = _customerController.text;
                            final vehicle = _carController.text;
                            final newInv = InvoiceDraft(
                              id: id, carModel: vehicle, customerName: customer,
                              mechanicName: selectedMechanic, items: [], services: [], date: DateTime.now(),
                            );
                            dbSaveInvoice(newInv).then((_) {
                              addGlobalAuditLog(
                                action: 'Membuka Order Baru ($id)',
                                why: 'Registrasi: $customer ($vehicle) — $selectedMechanic',
                              ).then((_) {
                                _carController.clear();
                                _customerController.clear();
                                if (mounted) setState(() {});
                              });
                            });
                            Navigator.pop(context);
                          },
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  // ── Change Mechanic Dialog ─────────────────────────────────────
  void _changeOrderMechanicDialog(InvoiceDraft invoice) {
    String current = invoice.mechanicName;
    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDs) => Dialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('Ganti Mekanik', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  initialValue: globalMechanics.contains(current) ? current : globalMechanics.first,
                  decoration: InputDecoration(border: OutlineInputBorder(borderRadius: BorderRadius.circular(10))),
                  items: globalMechanics.map((m) => DropdownMenuItem(value: m, child: Text(m))).toList(),
                  onChanged: (val) => setDs(() => current = val!),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(child: OutlinedButton(onPressed: () => Navigator.pop(context), child: const Text('Batal'))),
                    const SizedBox(width: 10),
                    Expanded(
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(backgroundColor: const Color(0xff1e293b), foregroundColor: Colors.white),
                        onPressed: () {
                          final old = invoice.mechanicName;
                          invoice.mechanicName = current;
                          dbSaveInvoice(invoice).then((_) {
                            addGlobalAuditLog(action: 'Ganti Mekanik ${invoice.id}', why: '$old → $current').then((_) {
                              if (mounted) setState(() {});
                            });
                          });
                          Navigator.pop(context);
                        },
                        child: const Text('Simpan'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ── Add Service Dialog ─────────────────────────────────────────
  void _addServiceFee(InvoiceDraft invoice) {
    final nameCtrl = TextEditingController();
    final priceCtrl = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Tambah Jasa Servis', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              const SizedBox(height: 16),
              TextField(controller: nameCtrl, decoration: InputDecoration(labelText: 'Nama Jasa', border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)))),
              const SizedBox(height: 10),
              TextField(controller: priceCtrl, keyboardType: TextInputType.number, decoration: InputDecoration(labelText: 'Biaya (Rp)', border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)))),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(child: OutlinedButton(onPressed: () => Navigator.pop(context), child: const Text('Batal'))),
                  const SizedBox(width: 10),
                  Expanded(
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(backgroundColor: const Color(0xff0d9488), foregroundColor: Colors.white),
                      onPressed: () {
                        if (nameCtrl.text.isEmpty || priceCtrl.text.isEmpty) return;
                        final price = int.tryParse(priceCtrl.text) ?? 0;
                        invoice.services = List.from(invoice.services)..add(InvoiceService(name: nameCtrl.text, price: price));
                        dbSaveInvoice(invoice).then((_) {
                          addGlobalAuditLog(action: 'Tambah Jasa ke ${invoice.id}', why: '${nameCtrl.text} - Rp $price').then((_) {
                            if (mounted) setState(() {});
                          });
                        });
                        Navigator.pop(context);
                      },
                      child: const Text('Simpan'),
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

  void _confirmPayment(InvoiceDraft inv) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Konfirmasi Pembayaran'),
        content: Text('Selesaikan pembayaran sejumlah ${_formatRp(_calculateTotal(inv))}?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Batal')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xff0d9488), foregroundColor: Colors.white),
            onPressed: () {
              Navigator.pop(context);
              _finalizePayment(inv);
            },
            child: const Text('Bayar'),
          ),
        ],
      ),
    );
  }

  // ── Finalize Payment ───────────────────────────────────────────
  void _finalizePayment(InvoiceDraft invoice) async {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: const Padding(
          padding: EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircularProgressIndicator(color: Color(0xff0d9488)),
              SizedBox(height: 16),
              Text('Memproses Transaksi...', style: TextStyle(fontWeight: FontWeight.bold)),
            ],
          ),
        ),
      ),
    );
    await Future.delayed(const Duration(seconds: 1));
    if (!mounted) return;
    Navigator.pop(context);
    invoice.isPaid = true;
    dbSaveInvoice(invoice).then((_) {
      addGlobalAuditLog(
        action: 'Transaksi LUNAS (${invoice.id})',
        why: '${invoice.customerName} (${invoice.carModel}) — ${_formatRp(invoice.totalPrice)}',
        amount: invoice.totalPrice,
        cashType: 'Masuk',
      ).then((_) {
        if (mounted) setState(() {});
        _showReceiptDialog(invoice);
      });
    });
  }

  Widget _tabButton(String title, bool active, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: active ? const Color(0xff0d9488) : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(title, style: TextStyle(color: active ? Colors.white : const Color(0xff94a3b8), fontSize: 12, fontWeight: FontWeight.bold)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    bool isWide = MediaQuery.of(context).size.width > 900;
    final activeInvoices = globalInvoices.where((inv) => !inv.isPaid).toList();
    final paidInvoices = globalInvoices.where((inv) => inv.isPaid).toList();
    final displayInvoices = _showHistory ? paidInvoices : activeInvoices;

    return Column(
      children: [
        // ── DARK HEADER ──────────────────────────────────────────
        Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xff0f172a), Color(0xff1e293b)],
            ),
          ),
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 20),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Kasir POS', style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
                    Text(
                      '${activeInvoices.length} order aktif  •  ${paidInvoices.length} riwayat',
                      style: const TextStyle(color: Color(0xff64748b), fontSize: 12),
                    ),
                  ],
                ),
              ),
              if (!isWide) // Spacing for mobile
                const SizedBox(width: 10),
              Container(
                margin: const EdgeInsets.only(right: 16),
                decoration: BoxDecoration(color: const Color(0xff1e293b), borderRadius: BorderRadius.circular(8)),
                child: Row(
                  children: [
                    _tabButton('Aktif', !_showHistory, () => setState(() => _showHistory = false)),
                    _tabButton('Riwayat', _showHistory, () => setState(() => _showHistory = true)),
                  ],
                ),
              ),
              ElevatedButton.icon(
                onPressed: _createNewInvoice,
                icon: const Icon(Icons.add_rounded, size: 18),
                label: const Text('Order Baru'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xff0d9488),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
              ),
              const SizedBox(width: 8),
              OutlinedButton.icon(
                onPressed: _showAddMechanicGlobalDialog,
                icon: const Icon(Icons.engineering_rounded, size: 16),
                label: const Text('Mekanik'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: const Color(0xff94a3b8),
                  side: const BorderSide(color: Color(0xff334155)),
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
              ),
            ],
          ),
        ),

        // ── BODY ─────────────────────────────────────────────────
        Expanded(
          child: displayInvoices.isEmpty
              ? Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(28),
                        decoration: const BoxDecoration(color: Color(0xfff8fafc), shape: BoxShape.circle),
                        child: const Icon(Icons.assignment_outlined, size: 52, color: Color(0xffcbd5e1)),
                      ),
                      const SizedBox(height: 16),
                      Text(_showHistory ? 'Belum ada riwayat' : 'Semua bersih!', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Color(0xff334155))),
                      const SizedBox(height: 4),
                      Text(_showHistory ? 'Belum ada order yang diselesaikan.' : 'Belum ada order aktif. Klik "Order Baru" untuk memulai.', style: const TextStyle(color: Color(0xff94a3b8), fontSize: 13)),
                    ],
                  ),
                )
              : Padding(
                  padding: const EdgeInsets.all(16),
                  child: isWide
                      ? GridView.builder(
                          gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                            maxCrossAxisExtent: 460, mainAxisSpacing: 12, crossAxisSpacing: 12, childAspectRatio: 0.78,
                          ),
                          itemCount: displayInvoices.length,
                          itemBuilder: (_, idx) => _buildInvoiceCard(displayInvoices[idx], isHistory: _showHistory),
                        )
                      : ListView.builder(
                          itemCount: displayInvoices.length,
                          itemBuilder: (_, idx) => _buildInvoiceCard(displayInvoices[idx], isHistory: _showHistory),
                        ),
                ),
        ),
      ],
    );
  }

  Widget _buildInvoiceCard(InvoiceDraft inv, {bool isHistory = false}) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xffe2e8f0)),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 8, offset: const Offset(0, 2))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Card header
          Container(
            padding: const EdgeInsets.fromLTRB(16, 14, 12, 14),
            decoration: const BoxDecoration(
              color: Color(0xff0f172a),
              borderRadius: BorderRadius.only(topLeft: Radius.circular(16), topRight: Radius.circular(16)),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(inv.carModel, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: Colors.white)),
                      const SizedBox(height: 2),
                      Text('${inv.customerName}  •  ${inv.mechanicName}', style: const TextStyle(fontSize: 12, color: Color(0xff94a3b8))),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: const Color(0xff0d9488).withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(inv.id, style: const TextStyle(color: Color(0xff0d9488), fontSize: 10, fontWeight: FontWeight.bold)),
                    ),
                    const SizedBox(height: 8),
                    if (!isHistory) Row(
                      children: [
                        GestureDetector(
                          onTap: () => _changeOrderMechanicDialog(inv),
                          child: const Row(
                            children: [
                              Icon(Icons.sync_alt, size: 12, color: Color(0xff64748b)),
                              SizedBox(width: 2),
                              Text('Ganti', style: TextStyle(fontSize: 10, color: Color(0xff64748b))),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        GestureDetector(
                          onTap: () {
                            showDialog(
                              context: context,
                              builder: (_) => AlertDialog(
                                title: const Text('Batalkan Pesanan?'),
                                content: const Text('Pesanan ini akan dihapus dan suku cadang (jika ada) akan hangus jika tidak dikembalikan ke gudang secara manual.'),
                                actions: [
                                  TextButton(onPressed: () => Navigator.pop(context), child: const Text('Tutup')),
                                  ElevatedButton(
                                    style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent, foregroundColor: Colors.white),
                                    onPressed: () {
                                      dbDeleteInvoice(inv.isarId).then((_) {
                                        addGlobalAuditLog(action: 'Membatalkan Order', why: '${inv.id} dibatalkan').then((_) {
                                          if (mounted) setState(() {});
                                        });
                                      });
                                      Navigator.pop(context);
                                    },
                                    child: const Text('Batalkan'),
                                  ),
                                ],
                              ),
                            );
                          },
                          child: const Row(
                            children: [
                              Icon(Icons.cancel_outlined, size: 12, color: Colors.redAccent),
                              SizedBox(width: 2),
                              Text('Batal', style: TextStyle(fontSize: 10, color: Colors.redAccent)),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),

          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Suku cadang
                _cardSectionLabel('Suku Cadang', Icons.inventory_2_outlined),
                const SizedBox(height: 6),
                if (inv.items.isEmpty)
                  _emptyHint('Belum ada item. Tambah dari tab Katalog.')
                else
                  ...inv.items.map((item) {
                    final price = item.price ?? 0;
                    final qty = item.qty ?? 0;
                    return _itemRow('${item.name} x$qty', _formatRp(price * qty), onDelete: isHistory ? null : () {
                      final newItems = List<InvoiceItem>.from(inv.items)..remove(item);
                      inv.items = newItems;
                      // Kembalikan stok
                      final pIndex = globalInventory.indexWhere((p) => p.id == item.id);
                      if (pIndex != -1) {
                        final p = globalInventory[pIndex];
                        p.stock += qty;
                        dbSaveSparepart(p);
                      }
                      dbSaveInvoice(inv).then((_) {
                        addGlobalAuditLog(action: 'Hapus Item Order ${inv.id}', why: 'Mengembalikan ${item.name} x$qty ke stok').then((_) {
                          if (mounted) setState(() {});
                        });
                      });
                    });
                  }),

                const SizedBox(height: 10),
                // Jasa servis
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _cardSectionLabel('Jasa Servis', Icons.build_outlined),
                    if (!isHistory) GestureDetector(
                      onTap: () => _addServiceFee(inv),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: const Color(0xfff0fdfa),
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(color: const Color(0xff99f6e4)),
                        ),
                        child: const Text('+ Tambah Jasa', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xff0d9488))),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                if (inv.services.isEmpty)
                  _emptyHint('Belum ada jasa servis.')
                else
                  ...inv.services.map((srv) => _itemRow(srv.name ?? '', _formatRp(srv.price ?? 0), onDelete: isHistory ? null : () {
                    final newServices = List<InvoiceService>.from(inv.services)..remove(srv);
                    inv.services = newServices;
                    dbSaveInvoice(inv).then((_) {
                      if (mounted) setState(() {});
                    });
                  })),

                const SizedBox(height: 12),
                const Divider(height: 1, color: Color(0xffe2e8f0)),
                const SizedBox(height: 12),

                // Total
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Total Tagihan', style: TextStyle(color: Color(0xff64748b), fontSize: 13)),
                    Text(_formatRp(_calculateTotal(inv)), style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xff0d9488))),
                  ],
                ),
                const SizedBox(height: 12),

                // Pay button
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: isHistory ? () => _showReceiptDialog(inv) : ((inv.items.isEmpty && inv.services.isEmpty) ? null : () => _confirmPayment(inv)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: isHistory ? const Color(0xff475569) : const Color(0xff0d9488),
                      foregroundColor: Colors.white,
                      disabledBackgroundColor: const Color(0xffe2e8f0),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(isHistory ? Icons.receipt_long_rounded : Icons.payments_rounded, size: 18),
                        const SizedBox(width: 8),
                        Text(isHistory ? 'CETAK ULANG NOTA' : 'BAYAR & SELESAI', style: const TextStyle(fontWeight: FontWeight.bold, letterSpacing: 0.5)),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _cardSectionLabel(String text, IconData icon) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Icon(icon, size: 13, color: const Color(0xff64748b)),
      const SizedBox(width: 5),
      Text(text, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xff475569))),
    ],
  );

  Widget _emptyHint(String text) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 4),
    child: Text(text, style: const TextStyle(fontSize: 12, color: Color(0xffcbd5e1), fontStyle: FontStyle.italic)),
  );

  Widget _itemRow(String label, String value, {VoidCallback? onDelete}) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 3),
    child: Row(
      children: [
        Container(width: 5, height: 5, decoration: const BoxDecoration(color: Color(0xff0d9488), shape: BoxShape.circle)),
        const SizedBox(width: 8),
        Expanded(child: Text(label, style: const TextStyle(fontSize: 13))),
        Text(value, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
        if (onDelete != null) ...[
          const SizedBox(width: 8),
          GestureDetector(
            onTap: onDelete,
            child: const Icon(Icons.close_rounded, size: 16, color: Colors.redAccent),
          ),
        ],
      ],
    ),
  );
}