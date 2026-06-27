import 'package:flutter/material.dart';
import '../models/sparepart.dart';
import '../models/invoice.dart';
import '../config/global_state.dart';

class CatalogScreen extends StatefulWidget {
  const CatalogScreen({super.key});

  @override
  State<CatalogScreen> createState() => _CatalogScreenState();
}

class _CatalogScreenState extends State<CatalogScreen> {
  String _searchQuery = '';
  String _selectedCategory = 'Semua Kategori';
  InvoiceDraft? _selectedInvoiceTarget;
  
  final List<String> _categories = [
    'Semua Kategori', 'Oli', 'Pengereman', 'Mesin', 'Filter', 'Kelistrikan', 'Ban', 'Transmisi'
  ];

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

  InputDecoration _inputDeco(String label) => InputDecoration(
    labelText: label,
    labelStyle: const TextStyle(color: Color(0xff64748b)),
    filled: true,
    fillColor: const Color(0xfff8fafc),
    border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: Color(0xffe2e8f0))),
    enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: Color(0xffe2e8f0))),
    focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: const BorderSide(color: Color(0xff0d9488), width: 2)),
    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
  );

  void _showAddSparepartDialog() {
    final nameCtrl = TextEditingController();
    final priceCtrl = TextEditingController();
    final stockCtrl = TextEditingController();
    final reasonCtrl = TextEditingController();
    
    List<String> selectableCategories = _categories.where((c) => c != 'Semua Kategori').toList();
    String newCategory = selectableCategories.first;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDs) => Dialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 400),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Icon(Icons.add_box_rounded, color: Color(0xff0d9488)),
                      SizedBox(width: 10),
                      Text('Tambah Master Suku Cadang', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                    ],
                  ),
                  const SizedBox(height: 20),
                  TextField(controller: nameCtrl, decoration: _inputDeco('Nama Suku Cadang')),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    decoration: _inputDeco('Kategori').copyWith(contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12)),
                    initialValue: newCategory,
                    items: selectableCategories.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
                    onChanged: (val) => setDs(() => newCategory = val!),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(child: TextField(controller: priceCtrl, keyboardType: TextInputType.number, decoration: _inputDeco('Harga Jual (Rp)'))),
                      const SizedBox(width: 12),
                      Expanded(child: TextField(controller: stockCtrl, keyboardType: TextInputType.number, decoration: _inputDeco('Stok Awal'))),
                    ],
                  ),
                  const SizedBox(height: 12),
                  TextField(controller: reasonCtrl, decoration: _inputDeco('Alasan (Audit)')),
                  const SizedBox(height: 24),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => Navigator.pop(context),
                          style: OutlinedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 14), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
                          child: const Text('Batal'),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(backgroundColor: const Color(0xff0d9488), foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(vertical: 14), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
                          onPressed: () {
                            if (nameCtrl.text.isEmpty || priceCtrl.text.isEmpty || stockCtrl.text.isEmpty) return;
                            final generatedId = 'SP-${DateTime.now().millisecondsSinceEpoch.toString().substring(8)}';
                            final price = int.tryParse(priceCtrl.text) ?? 0;
                            final stock = int.tryParse(stockCtrl.text) ?? 0;
                            final auditReason = reasonCtrl.text.isEmpty ? 'Penambahan master data baru' : reasonCtrl.text;
                            final newPart = Sparepart(id: generatedId, name: nameCtrl.text, category: newCategory, price: price, stock: stock);
                            
                            dbSaveSparepart(newPart).then((_) {
                              addGlobalAuditLog(
                                action: "Menambah Suku Cadang: ${nameCtrl.text}",
                                why: "$auditReason (Stok awal: $stock unit)",
                                amount: price * stock,
                                cashType: 'Keluar',
                              ).then((_) { if (mounted) setState(() {}); });
                            });
                            Navigator.pop(context);
                          },
                          child: const Text('Simpan'),
                        ),
                      )
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _showEditSparepartDialog(Sparepart part) {
    final nameCtrl = TextEditingController(text: part.name);
    final priceCtrl = TextEditingController(text: part.price.toString());
    final stockCtrl = TextEditingController(text: part.stock.toString());
    final reasonCtrl = TextEditingController();
    String currentCategory = part.category;
    List<String> selectableCategories = _categories.where((c) => c != 'Semua Kategori').toList();

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDs) => Dialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 400),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.edit_rounded, color: Color(0xff6366f1)),
                      const SizedBox(width: 10),
                      Text('Edit ${part.id}', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                    ],
                  ),
                  const SizedBox(height: 20),
                  TextField(controller: nameCtrl, decoration: _inputDeco('Nama Suku Cadang')),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    decoration: _inputDeco('Kategori').copyWith(contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12)),
                    initialValue: selectableCategories.contains(currentCategory) ? currentCategory : selectableCategories.first,
                    items: selectableCategories.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
                    onChanged: (val) => setDs(() => currentCategory = val!),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(child: TextField(controller: priceCtrl, keyboardType: TextInputType.number, decoration: _inputDeco('Harga (Rp)'))),
                      const SizedBox(width: 12),
                      Expanded(child: TextField(controller: stockCtrl, keyboardType: TextInputType.number, decoration: _inputDeco('Stok'))),
                    ],
                  ),
                  const SizedBox(height: 12),
                  TextField(controller: reasonCtrl, decoration: _inputDeco('Alasan Perubahan (Audit)')),
                  const SizedBox(height: 24),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => Navigator.pop(context),
                          style: OutlinedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 14), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
                          child: const Text('Batal'),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(backgroundColor: const Color(0xff6366f1), foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(vertical: 14), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
                          onPressed: () {
                            if (nameCtrl.text.isEmpty || priceCtrl.text.isEmpty || stockCtrl.text.isEmpty) return;
                            final auditReason = reasonCtrl.text.isEmpty ? 'Pembaruan data suku cadang' : reasonCtrl.text;
                            final newPrice = int.tryParse(priceCtrl.text) ?? part.price;
                            final newStock = int.tryParse(stockCtrl.text) ?? part.stock;
                            
                            String oldData = "S: ${part.stock}, H: ${part.price}";
                            part.name = nameCtrl.text;
                            part.category = currentCategory;
                            part.price = newPrice;
                            part.stock = newStock;

                            dbSaveSparepart(part).then((_) {
                              addGlobalAuditLog(
                                action: "Edit Suku Cadang ${part.id}",
                                why: "$auditReason (Sblm: $oldData)",
                                amount: 0,
                                cashType: 'Non-Keuangan',
                              ).then((_) { if (mounted) setState(() {}); });
                            });
                            Navigator.pop(context);
                          },
                          child: const Text('Update'),
                        ),
                      )
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _addItemToInvoice(Sparepart part) {
    if (_selectedInvoiceTarget == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(backgroundColor: Colors.redAccent, content: Text('Pilih draf pesanan terlebih dahulu di header!')));
      return;
    }
    if (part.stock <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(backgroundColor: Colors.orangeAccent, content: Text('Stok suku cadang habis!')));
      return;
    }

    part.stock--; 
    final idx = _selectedInvoiceTarget!.items.indexWhere((element) => element.id == part.id);
    final newItems = List<InvoiceItem>.from(_selectedInvoiceTarget!.items);
    if (idx != -1) {
      final currentQty = newItems[idx].qty ?? 0;
      final oldItem = newItems[idx];
      newItems[idx] = InvoiceItem(id: oldItem.id, name: oldItem.name, price: oldItem.price, qty: currentQty + 1);
    } else {
      newItems.add(InvoiceItem(id: part.id, name: part.name, price: part.price, qty: 1));
    }
    _selectedInvoiceTarget!.items = newItems;

    Future.wait([
      dbSaveSparepart(part),
      dbSaveInvoice(_selectedInvoiceTarget!),
      addGlobalAuditLog(
        action: "Alokasi Item '${part.name}'",
        why: "Dialirkan ke ${_selectedInvoiceTarget!.carModel}",
        amount: part.price,
        cashType: 'Non-Keuangan',
      ),
    ]).then((_) {
      if (mounted) setState(() {});
    });

    ScaffoldMessenger.of(context).clearSnackBars(); 
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: const Color(0xff1e293b), 
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        duration: const Duration(seconds: 2),
        content: Row(
          children: [
            Container(padding: const EdgeInsets.all(6), decoration: const BoxDecoration(color: Color(0xff0d9488), shape: BoxShape.circle), child: const Icon(Icons.check, color: Colors.white, size: 14)),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Ditambahkan!', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Colors.white)),
                  Text('${part.name} → ${_selectedInvoiceTarget!.carModel}', style: TextStyle(fontSize: 11, color: Colors.grey.shade300), maxLines: 1, overflow: TextOverflow.ellipsis),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    bool isWideScreen = MediaQuery.of(context).size.width > 900;
    List<InvoiceDraft> activeInvoices = globalInvoices.where((inv) => !inv.isPaid).toList();

    if (_selectedInvoiceTarget != null) {
      final index = activeInvoices.indexWhere((inv) => inv.id == _selectedInvoiceTarget!.id);
      if (index != -1) {
        _selectedInvoiceTarget = activeInvoices[index];
      } else {
        _selectedInvoiceTarget = null;
      }
    }

    List<Sparepart> filtered = globalInventory.where((p) {
      final matchesSearch = p.name.toLowerCase().contains(_searchQuery.toLowerCase()) || p.id.toLowerCase().contains(_searchQuery.toLowerCase());
      final matchesCategory = _selectedCategory == 'Semua Kategori' || p.category == _selectedCategory;
      return matchesSearch && matchesCategory;
    }).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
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
          child: Column(
            children: [
              Row(
                children: [
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Katalog Suku Cadang', style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
                        Text('Cari, kelola, dan alokasikan stok ke pesanan', style: TextStyle(color: Color(0xff64748b), fontSize: 12)),
                      ],
                    ),
                  ),
                  ElevatedButton.icon(
                    onPressed: _showAddSparepartDialog,
                    icon: const Icon(Icons.add_rounded, size: 18),
                    label: const Text('Item Baru'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xff0d9488),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              
              // Target invoice selector
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                decoration: BoxDecoration(
                  color: const Color(0xff1e293b),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xff334155)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.shopping_cart_checkout_rounded, size: 18, color: Color(0xff0d9488)),
                    const SizedBox(width: 10),
                    const Text('Keranjang:', style: TextStyle(color: Color(0xff94a3b8), fontSize: 13)),
                    const SizedBox(width: 12),
                    Expanded(
                      child: activeInvoices.isEmpty
                          ? const Text('Belum ada pesanan aktif', style: TextStyle(color: Color(0xff64748b), fontSize: 13, fontStyle: FontStyle.italic))
                          : DropdownButtonHideUnderline(
                              child: DropdownButton<InvoiceDraft>(
                                dropdownColor: const Color(0xff1e293b),
                                style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold),
                                icon: const Icon(Icons.keyboard_arrow_down_rounded, color: Color(0xff64748b)),
                                value: _selectedInvoiceTarget != null && activeInvoices.contains(_selectedInvoiceTarget) ? _selectedInvoiceTarget : null,
                                isExpanded: true,
                                hint: const Text('Pilih Pesanan Kasir...', style: TextStyle(color: Color(0xff64748b), fontSize: 13)),
                                items: activeInvoices.map((inv) => DropdownMenuItem(
                                  value: inv,
                                  child: Text('${inv.carModel} (${inv.customerName})'),
                                )).toList(),
                                onChanged: (val) => setState(() => _selectedInvoiceTarget = val),
                              ),
                            ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),

        // ── SEARCH & FILTER BAR ──────────────────────────────────
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
          child: TextField(
            onChanged: (val) => setState(() => _searchQuery = val),
            decoration: InputDecoration(
              prefixIcon: const Icon(Icons.search, color: Color(0xff64748b)),
              hintText: 'Cari nama, SKU, atau ID barang...',
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
              contentPadding: const EdgeInsets.symmetric(vertical: 14),
            ),
          ),
        ),

        SizedBox(
          height: 48,
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            scrollDirection: Axis.horizontal,
            itemCount: _categories.length,
            itemBuilder: (_, idx) {
              final cat = _categories[idx];
              final isSelected = _selectedCategory == cat;
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ChoiceChip(
                  label: Text(cat, style: TextStyle(color: isSelected ? Colors.white : const Color(0xff475569), fontSize: 12, fontWeight: isSelected ? FontWeight.bold : FontWeight.normal)),
                  selected: isSelected,
                  selectedColor: const Color(0xff0d9488),
                  backgroundColor: Colors.white,
                  side: BorderSide(color: isSelected ? const Color(0xff0d9488) : const Color(0xffcbd5e1)),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                  showCheckmark: false,
                  onSelected: (val) { if (val) setState(() => _selectedCategory = cat); },
                ),
              );
            },
          ),
        ),

        // ── CATALOG GRID/LIST ────────────────────────────────────
        Expanded(
          child: filtered.isEmpty
              ? Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(padding: const EdgeInsets.all(24), decoration: const BoxDecoration(color: Color(0xfff1f5f9), shape: BoxShape.circle), child: const Icon(Icons.search_off_rounded, size: 48, color: Color(0xffcbd5e1))),
                      const SizedBox(height: 16),
                      const Text('Barang tidak ditemukan', style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xff475569), fontSize: 16)),
                    ],
                  ),
                )
              : Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: isWideScreen
                      ? GridView.builder(
                          padding: const EdgeInsets.only(bottom: 20, top: 4),
                          gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(maxCrossAxisExtent: 400, mainAxisSpacing: 10, crossAxisSpacing: 10, mainAxisExtent: 100),
                          itemCount: filtered.length,
                          itemBuilder: (_, idx) => _buildPartCard(filtered[idx]),
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.only(bottom: 20, top: 4),
                          itemCount: filtered.length,
                          itemBuilder: (_, idx) => Padding(
                            padding: const EdgeInsets.only(bottom: 10),
                            child: _buildPartCard(filtered[idx]),
                          ),
                        ),
                ),
        ),
      ],
    );
  }

  Widget _buildPartCard(Sparepart part) {
    final isLow = part.stock <= 5;
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: isLow ? Colors.red.shade200 : const Color(0xffe2e8f0)),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.02), blurRadius: 4, offset: const Offset(0, 2))],
      ),
      child: Row(
        children: [
          // Indicator / Icon
          Container(
            width: 80,
            decoration: BoxDecoration(
              color: isLow ? Colors.red.shade50 : const Color(0xfff0fdfa),
              borderRadius: const BorderRadius.only(topLeft: Radius.circular(16), bottomLeft: Radius.circular(16)),
            ),
            child: Center(
              child: Icon(Icons.inventory_2_rounded, size: 32, color: isLow ? Colors.redAccent : const Color(0xff0d9488)),
            ),
          ),
          
          Expanded(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(part.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14), maxLines: 1, overflow: TextOverflow.ellipsis),
                  const SizedBox(height: 2),
                  Text('${part.category} • ${part.id}', style: const TextStyle(fontSize: 11, color: Color(0xff94a3b8))),
                  const Spacer(),
                  Row(
                    children: [
                      Text(_formatRp(part.price), style: const TextStyle(fontWeight: FontWeight.w800, color: Color(0xff0d9488), fontSize: 14)),
                      const Spacer(),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: isLow ? Colors.red.shade100 : const Color(0xfff1f5f9),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          'Sisa ${part.stock}',
                          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 11, color: isLow ? Colors.red.shade700 : const Color(0xff64748b)),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          
          // Actions
          Container(
            width: 48,
            decoration: const BoxDecoration(
              border: Border(left: BorderSide(color: Color(0xfff1f5f9))),
            ),
            child: Column(
              children: [
                Expanded(
                  child: InkWell(
                    onTap: () => _addItemToInvoice(part),
                    borderRadius: const BorderRadius.only(topRight: Radius.circular(16)),
                    child: const Center(child: Icon(Icons.add_shopping_cart_rounded, color: Color(0xff0d9488), size: 20)),
                  ),
                ),
                const Divider(height: 1, color: Color(0xfff1f5f9)),
                Expanded(
                  child: InkWell(
                    onTap: () => _showEditSparepartDialog(part),
                    borderRadius: const BorderRadius.only(bottomRight: Radius.circular(16)),
                    child: const Center(child: Icon(Icons.edit_rounded, color: Color(0xff64748b), size: 18)),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}