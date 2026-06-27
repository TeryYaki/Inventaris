import 'package:flutter/material.dart';
import '../models/sparepart.dart';
import '../models/invoice.dart';
import '../config/global_state.dart';

class WarehouseScreen extends StatefulWidget {
  const WarehouseScreen({super.key});

  @override
  State<WarehouseScreen> createState() => _WarehouseScreenState();
}

class _WarehouseScreenState extends State<WarehouseScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  // ── Summary helpers ────────────────────────────────────────────
  int get _totalItems => globalInventory.length;
  int get _totalStock => globalInventory.fold(0, (s, p) => s + p.stock);
  int get _totalValue => globalInventory.fold(0, (s, p) => s + p.price * p.stock);
  int get _lowStockCount => globalInventory.where((p) => p.stock <= 5).length;

  List<InvoiceDraft> get _activeOrders =>
      globalInvoices.where((inv) => !inv.isPaid).toList();

  // ── Stok Masuk Dialog ─────────────────────────────────────────
  void _showStockInDialog() {
    if (globalInventory.isEmpty) return;
    Sparepart? selectedPart = globalInventory.first;
    final qtyCtrl = TextEditingController(text: '1');
    final noteCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (_) => StatefulBuilder(
        builder: (ctx, setDs) => Dialog(
          backgroundColor: const Color(0xff1e293b),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: const Color(0xff0d9488).withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(Icons.add_box_rounded, color: Color(0xff0d9488), size: 22),
                    ),
                    const SizedBox(width: 12),
                    const Text('Stok Masuk', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                  ],
                ),
                const SizedBox(height: 20),
                DropdownButtonFormField<Sparepart>(
                  initialValue: selectedPart,
                  dropdownColor: const Color(0xff1e293b),
                  style: const TextStyle(color: Colors.white),
                  decoration: _inputDeco('Pilih Sparepart'),
                  items: globalInventory.map((p) => DropdownMenuItem(
                    value: p,
                    child: Text('${p.name} (Stok: ${p.stock})',
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(color: Colors.white, fontSize: 13)),
                  )).toList(),
                  onChanged: (val) => setDs(() => selectedPart = val),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: qtyCtrl,
                  keyboardType: TextInputType.number,
                  style: const TextStyle(color: Colors.white),
                  decoration: _inputDeco('Jumlah Masuk'),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: noteCtrl,
                  style: const TextStyle(color: Colors.white),
                  decoration: _inputDeco('Keterangan (opsional)'),
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => Navigator.pop(ctx),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: const Color(0xff64748b),
                          side: const BorderSide(color: Color(0xff334155)),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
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
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        icon: const Icon(Icons.add, size: 16),
                        label: const Text('Simpan'),
                        onPressed: () {
                          if (selectedPart == null) return;
                          final qty = int.tryParse(qtyCtrl.text) ?? 0;
                          if (qty <= 0) return;
                          final note = noteCtrl.text.isEmpty ? 'Stok masuk dari gudang' : noteCtrl.text;
                          selectedPart!.stock += qty;
                          dbSaveSparepart(selectedPart!).then((_) {
                            addGlobalAuditLog(
                              action: 'Stok Masuk: ${selectedPart!.name} (+$qty unit)',
                              why: note,
                              amount: selectedPart!.price * qty,
                              cashType: 'Keluar',
                            ).then((_) { if (mounted) setState(() {}); });
                          });
                          Navigator.pop(ctx);
                        },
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

  // ── Stok Keluar Dialog ────────────────────────────────────────
  void _showStockOutDialog() {
    if (globalInventory.isEmpty) return;
    Sparepart? selectedPart = globalInventory.first;
    final qtyCtrl = TextEditingController(text: '1');
    final noteCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (_) => StatefulBuilder(
        builder: (ctx, setDs) => Dialog(
          backgroundColor: const Color(0xff1e293b),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.orangeAccent.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(Icons.remove_circle_outline, color: Colors.orangeAccent, size: 22),
                    ),
                    const SizedBox(width: 12),
                    const Text('Stok Keluar Manual', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                  ],
                ),
                const SizedBox(height: 20),
                DropdownButtonFormField<Sparepart>(
                  initialValue: selectedPart,
                  dropdownColor: const Color(0xff1e293b),
                  style: const TextStyle(color: Colors.white),
                  decoration: _inputDeco('Pilih Sparepart'),
                  items: globalInventory.map((p) => DropdownMenuItem(
                    value: p,
                    child: Text('${p.name} (Stok: ${p.stock})',
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(color: Colors.white, fontSize: 13)),
                  )).toList(),
                  onChanged: (val) => setDs(() => selectedPart = val),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: qtyCtrl,
                  keyboardType: TextInputType.number,
                  style: const TextStyle(color: Colors.white),
                  decoration: _inputDeco('Jumlah Keluar'),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: noteCtrl,
                  style: const TextStyle(color: Colors.white),
                  decoration: _inputDeco('Keterangan (wajib)'),
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => Navigator.pop(ctx),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: const Color(0xff64748b),
                          side: const BorderSide(color: Color(0xff334155)),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        child: const Text('Batal'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.orangeAccent,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        icon: const Icon(Icons.remove, size: 16),
                        label: const Text('Catat'),
                        onPressed: () {
                          if (selectedPart == null) return;
                          final qty = int.tryParse(qtyCtrl.text) ?? 0;
                          if (qty <= 0) return;
                          if (qty > selectedPart!.stock) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Jumlah melebihi stok!')),
                            );
                            return;
                          }
                          final note = noteCtrl.text.isEmpty ? 'Pengeluaran stok manual' : noteCtrl.text;
                          selectedPart!.stock -= qty;
                          dbSaveSparepart(selectedPart!).then((_) {
                            addGlobalAuditLog(
                              action: 'Stok Keluar Manual: ${selectedPart!.name} (-$qty unit)',
                              why: note,
                              amount: selectedPart!.price * qty,
                              cashType: 'Non-Keuangan',
                            ).then((_) { if (mounted) setState(() {}); });
                          });
                          Navigator.pop(ctx);
                        },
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

  InputDecoration _inputDeco(String label) => InputDecoration(
    labelText: label,
    labelStyle: const TextStyle(color: Color(0xff64748b)),
    filled: true,
    fillColor: const Color(0xff0f172a),
    border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: Color(0xff334155))),
    enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: Color(0xff334155))),
    focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: Color(0xff0d9488), width: 2)),
  );

  // ─── Build ─────────────────────────────────────────────────────
  @override
  Widget build(BuildContext context) {
    final filtered = globalInventory.where((p) {
      return p.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          p.id.toLowerCase().contains(_searchQuery.toLowerCase());
    }).toList();

    final lowStock = globalInventory.where((p) => p.stock <= 5).toList();
    final activeOrders = _activeOrders;

    return Column(
      children: [
        // ── HEADER DARK ─────────────────────────────────────────
        Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xff0f172a), Color(0xff1e293b)],
            ),
          ),
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Title + actions
              Row(
                children: [
                  const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Manajemen Gudang', style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
                      Text('Stok & Pesanan Kasir', style: TextStyle(color: Color(0xff64748b), fontSize: 12)),
                    ],
                  ),
                  const Spacer(),
                  _actionBtn(Icons.add_box_rounded, 'Stok Masuk', const Color(0xff0d9488), _showStockInDialog),
                  const SizedBox(width: 8),
                  _actionBtn(Icons.remove_circle_outline, 'Keluar', Colors.orangeAccent, _showStockOutDialog),
                ],
              ),
              const SizedBox(height: 16),

              // ── SUMMARY CARDS ──────────────────────────────────
              Row(
                children: [
                  _summaryCard('Total Item', '$_totalItems', Icons.category_rounded, const Color(0xff6366f1)),
                  const SizedBox(width: 8),
                  _summaryCard('Total Unit', '$_totalStock', Icons.inventory_2_rounded, const Color(0xff0d9488)),
                  const SizedBox(width: 8),
                  _summaryCard('Nilai Stok', _formatRp(_totalValue), Icons.monetization_on_rounded, const Color(0xfff59e0b)),
                  const SizedBox(width: 8),
                  _summaryCard('Menipis', '$_lowStockCount', Icons.warning_amber_rounded, Colors.redAccent, alert: _lowStockCount > 0),
                ],
              ),
              const SizedBox(height: 16),

              // ── TAB BAR ────────────────────────────────────────
              TabBar(
                controller: _tabController,
                labelColor: const Color(0xff0d9488),
                unselectedLabelColor: const Color(0xff64748b),
                indicatorColor: const Color(0xff0d9488),
                indicatorSize: TabBarIndicatorSize.label,
                tabs: [
                  const Tab(text: 'Semua Stok'),
                  Tab(
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text('Stok Menipis'),
                        if (_lowStockCount > 0) ...[
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                            decoration: BoxDecoration(color: Colors.redAccent, borderRadius: BorderRadius.circular(10)),
                            child: Text('$_lowStockCount', style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold)),
                          ),
                        ]
                      ],
                    ),
                  ),
                  Tab(
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text('Pesanan Kasir'),
                        if (activeOrders.isNotEmpty) ...[
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                            decoration: BoxDecoration(color: const Color(0xff0d9488), borderRadius: BorderRadius.circular(10)),
                            child: Text('${activeOrders.length}', style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold)),
                          ),
                        ]
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),

        // ── SEARCH (hanya untuk tab stok) ─────────────────────────
        AnimatedBuilder(
          animation: _tabController,
          builder: (_, child) => _tabController.index < 2
              ? Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                  child: TextField(
                    onChanged: (v) => setState(() => _searchQuery = v),
                    decoration: InputDecoration(
                      prefixIcon: const Icon(Icons.search, size: 20),
                      hintText: 'Cari nama atau ID sparepart...',
                      isDense: true,
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      contentPadding: const EdgeInsets.symmetric(vertical: 10),
                    ),
                  ),
                )
              : const SizedBox.shrink(),
        ),

        // ── TAB VIEWS ────────────────────────────────────────────
        Expanded(
          child: TabBarView(
            controller: _tabController,
            children: [
              _buildStockList(filtered),
              _buildStockList(lowStock),
              _buildOrdersView(activeOrders),
            ],
          ),
        ),
      ],
    );
  }

  // ── Pesanan Kasir View ─────────────────────────────────────────
  Widget _buildOrdersView(List<InvoiceDraft> orders) {
    if (orders.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: const Color(0xff1e293b),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.inbox_rounded, size: 48, color: Color(0xff334155)),
            ),
            const SizedBox(height: 16),
            const Text('Tidak ada pesanan aktif', style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xff334155), fontSize: 16)),
            const SizedBox(height: 4),
            const Text('Kasir belum membuka draf baru', style: TextStyle(color: Color(0xff64748b), fontSize: 12)),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: orders.length,
      itemBuilder: (_, i) {
        final inv = orders[i];
        final hasItems = inv.items.isNotEmpty;
        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xffe2e8f0)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.04),
                blurRadius: 8,
                offset: const Offset(0, 2),
              )
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header kartu
              Container(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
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
                          Text(inv.carModel, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15)),
                          const SizedBox(height: 2),
                          Text('${inv.customerName}  •  ${inv.mechanicName}', style: const TextStyle(color: Color(0xff94a3b8), fontSize: 12)),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        color: const Color(0xff0d9488).withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: const Color(0xff0d9488).withValues(alpha: 0.5)),
                      ),
                      child: Text(inv.id, style: const TextStyle(color: Color(0xff0d9488), fontSize: 11, fontWeight: FontWeight.bold)),
                    ),
                  ],
                ),
              ),

              // Body — daftar item yang dipesan
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.shopping_bag_outlined, size: 14, color: Color(0xff64748b)),
                        const SizedBox(width: 4),
                        Text(
                          hasItems ? 'Suku Cadang Dipesan (${inv.items.length} item)' : 'Belum ada suku cadang',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: hasItems ? const Color(0xff1e293b) : Colors.grey,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    if (!hasItems)
                      const Text('Kasir belum menambahkan item dari katalog.', style: TextStyle(color: Colors.grey, fontSize: 12, fontStyle: FontStyle.italic))
                    else
                      ...inv.items.map((item) {
                        final int price = item.price ?? 0;
                        final int qty = item.qty ?? 0;
                        return Padding(
                          padding: const EdgeInsets.symmetric(vertical: 4),
                          child: Row(
                            children: [
                              Container(
                                width: 6, height: 6,
                                decoration: const BoxDecoration(color: Color(0xff0d9488), shape: BoxShape.circle),
                              ),
                              const SizedBox(width: 10),
                              Expanded(child: Text(item.name ?? '', style: const TextStyle(fontSize: 13))),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                decoration: BoxDecoration(
                                  color: const Color(0xfff1f5f9),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Text('x$qty', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                              ),
                              const SizedBox(width: 8),
                              Text(_formatRp(price * qty), style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                            ],
                          ),
                        );
                      }),

                    if (inv.services.isNotEmpty) ...[
                      const SizedBox(height: 10),
                      const Divider(height: 1, color: Color(0xffe2e8f0)),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          const Icon(Icons.build_outlined, size: 14, color: Color(0xff64748b)),
                          const SizedBox(width: 4),
                          Text('Jasa Servis (${inv.services.length})', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xff1e293b))),
                        ],
                      ),
                      const SizedBox(height: 6),
                      ...inv.services.map((srv) => Padding(
                        padding: const EdgeInsets.symmetric(vertical: 2),
                        child: Row(
                          children: [
                            Container(width: 6, height: 6, decoration: BoxDecoration(color: Colors.orangeAccent.withValues(alpha: 0.8), shape: BoxShape.circle)),
                            const SizedBox(width: 10),
                            Expanded(child: Text(srv.name ?? '', style: const TextStyle(fontSize: 13))),
                            Text(_formatRp(srv.price ?? 0), style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500)),
                          ],
                        ),
                      )),
                    ],

                    // Footer total
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                      decoration: BoxDecoration(
                        color: const Color(0xfff0fdfa),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: const Color(0xff99f6e4)),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('Estimasi Total', style: TextStyle(fontSize: 12, color: Color(0xff065f46))),
                          Text(
                            _formatRp(inv.totalPrice),
                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Color(0xff0d9488)),
                          ),
                        ],
                      ),
                    ),

                    // Tanggal
                    const SizedBox(height: 8),
                    Text(
                      'Dibuka: ${_formatDate(inv.date)}',
                      style: const TextStyle(color: Color(0xff94a3b8), fontSize: 11),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildStockList(List<Sparepart> items) {
    if (items.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: const BoxDecoration(color: Color(0xfff1f5f9), shape: BoxShape.circle),
              child: const Icon(Icons.inventory_2_outlined, size: 40, color: Colors.grey),
            ),
            const SizedBox(height: 12),
            const Text('Tidak ada data', style: TextStyle(color: Colors.grey, fontWeight: FontWeight.bold)),
          ],
        ),
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      itemCount: items.length,
      itemBuilder: (_, i) {
        final p = items[i];
        final isLow = p.stock <= 5;
        return Container(
          margin: const EdgeInsets.only(bottom: 8),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: isLow ? Colors.red.shade200 : const Color(0xffe2e8f0)),
          ),
          child: ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
            leading: Container(
              width: 44, height: 44,
              decoration: BoxDecoration(
                color: isLow ? Colors.red.shade50 : const Color(0xfff0fdfa),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(Icons.inventory_rounded, color: isLow ? Colors.redAccent : const Color(0xff0d9488), size: 22),
            ),
            title: Text(p.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
            subtitle: Text('${p.category} • ${p.id}', style: const TextStyle(fontSize: 11, color: Colors.grey)),
            trailing: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: isLow ? Colors.red.shade100 : const Color(0xffd1fae5),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    '${p.stock} unit',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: isLow ? Colors.redAccent : const Color(0xff065f46)),
                  ),
                ),
                const SizedBox(height: 2),
                Text(_formatRp(p.price), style: const TextStyle(fontSize: 11, color: Colors.grey)),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _summaryCard(String title, String value, IconData icon, Color color, {bool alert = false}) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: alert ? color.withValues(alpha: 0.15) : Colors.white.withValues(alpha: 0.07),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: alert ? color.withValues(alpha: 0.4) : Colors.white.withValues(alpha: 0.1)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color, size: 18),
            const SizedBox(height: 6),
            Text(value, style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 13), overflow: TextOverflow.ellipsis),
            Text(title, style: const TextStyle(color: Color(0xff64748b), fontSize: 9)),
          ],
        ),
      ),
    );
  }

  Widget _actionBtn(IconData icon, String label, Color color, VoidCallback onTap) {
    return Material(
      color: color.withValues(alpha: 0.15),
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Row(
            children: [
              Icon(icon, color: color, size: 16),
              const SizedBox(width: 6),
              Text(label, style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 12)),
            ],
          ),
        ),
      ),
    );
  }

  String _formatRp(int value) {
    final s = value.toString();
    final buffer = StringBuffer();
    int count = 0;
    for (int i = s.length - 1; i >= 0; i--) {
      if (count > 0 && count % 3 == 0) buffer.write('.');
      buffer.write(s[i]);
      count++;
    }
    return 'Rp ${buffer.toString().split('').reversed.join()}';
  }

  String _formatDate(DateTime d) =>
      '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}  ${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';
}
