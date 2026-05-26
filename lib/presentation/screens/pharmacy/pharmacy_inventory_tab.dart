import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_constants.dart';
import '../../../data/models/pharmacy_model.dart';
import '../../../data/models/medicine_model.dart';
import '../../providers/auth_provider.dart';
import 'bulk_import_screen.dart';
// lib/presentation/screens/pharmacy/pharmacy_inventory_tab.dart


class PharmacyInventoryTab extends StatefulWidget {
  final PharmacyModel pharmacy;
  const PharmacyInventoryTab({super.key, required this.pharmacy});

  @override
  State<PharmacyInventoryTab> createState() => _PharmacyInventoryTabState();
}

class _PharmacyInventoryTabState extends State<PharmacyInventoryTab> {
  String _searchQuery = '';
  String? _filterCategory;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(AppColors.bgLight),
      body: Column(
        children: [
          // Header bar
          Container(
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 16),
            color: Colors.white,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Inventory',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    color: Color(AppColors.textPrimary),
                  ),
                ),
                const Text(
                  'Manage your medicine stock',
                  style: TextStyle(
                    fontSize: 13,
                    color: Color(AppColors.textSecondary),
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    // Bulk Import button
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => BulkImportScreen(
                              pharmacy: widget.pharmacy,
                            ),
                          ),
                        ),
                        icon: const Icon(Icons.upload_file_rounded, size: 18),
                        label: const Text('Import CSV'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: const Color(AppColors.primaryBlue),
                          side: const BorderSide(color: Color(AppColors.primaryBlue)),
                          padding: const EdgeInsets.symmetric(vertical: 10),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    // Add single medicine button
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () => _showAddMedicineDialog(context),
                        icon: const Icon(Icons.add_rounded, size: 18),
                        label: const Text('Add Medicine'),
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 10),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Search & filter
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Expanded(
                  child: Container(
                    height: 44,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: const Color(0xFFDDE3ED)),
                    ),
                    child: TextField(
                      onChanged: (v) => setState(() => _searchQuery = v.toLowerCase()),
                      decoration: const InputDecoration(
                        hintText: 'Search medicines...',
                        prefixIcon: Icon(Icons.search_rounded, size: 20),
                        border: InputBorder.none,
                        enabledBorder: InputBorder.none,
                        focusedBorder: InputBorder.none,
                        contentPadding: EdgeInsets.symmetric(vertical: 10),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                DropdownButtonHideUnderline(
                  child: Container(
                    height: 44,
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: const Color(0xFFDDE3ED)),
                    ),
                    child: DropdownButton<String?>(
                      value: _filterCategory,
                      hint: const Text('All Categories',
                          style: TextStyle(fontSize: 13)),
                      onChanged: (v) => setState(() => _filterCategory = v),
                      items: [
                        const DropdownMenuItem<String?>(
                          value: null,
                          child: Text('All Categories',
                              style: TextStyle(fontSize: 13)),
                        ),
                        ...AppConstants.medicineCategories
                            .map((c) => DropdownMenuItem<String?>(
                                  value: c,
                                  child: Text(c,
                                      style: const TextStyle(fontSize: 13)),
                                )),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Medicine list
          Expanded(
            child: StreamBuilder<List<MedicineModel>>(
              stream: context
                  .read<MedicineProvider>()
                  .streamPharmacyMedicines(widget.pharmacy.id),
              builder: (context, snap) {
                if (snap.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                var medicines = snap.data ?? [];

                // Apply search filter
                if (_searchQuery.isNotEmpty) {
                  medicines = medicines
                      .where((m) =>
                          m.medicineName.toLowerCase().contains(_searchQuery) ||
                          m.genericName.toLowerCase().contains(_searchQuery))
                      .toList();
                }

                // Apply category filter
                if (_filterCategory != null) {
                  medicines = medicines
                      .where((m) => m.category == _filterCategory)
                      .toList();
                }

                if (medicines.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.inventory_2_outlined,
                            size: 56, color: Color(AppColors.textHint)),
                        const SizedBox(height: 16),
                        const Text(
                          'No medicines found',
                          style: TextStyle(
                              fontSize: 16, color: Color(AppColors.textSecondary)),
                        ),
                        const SizedBox(height: 16),
                        ElevatedButton.icon(
                          onPressed: () => _showAddMedicineDialog(context),
                          icon: const Icon(Icons.add_rounded),
                          label: const Text('Add First Medicine'),
                        ),
                      ],
                    ),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  itemCount: medicines.length,
                  itemBuilder: (ctx, i) =>
                      _MedicineInventoryRow(
                        medicine: medicines[i],
                        onEdit: () => _showEditMedicineDialog(context, medicines[i]),
                        onDelete: () => _confirmDelete(context, medicines[i]),
                        onUpdateStock: () =>
                            _showUpdateStockDialog(context, medicines[i]),
                      ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  // ─── Add Medicine Dialog ─────────────────────────────────────────────────

  void _showAddMedicineDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => _MedicineFormDialog(
        pharmacy: widget.pharmacy,
        onSave: (medicine) async {
          await context.read<MedicineProvider>().addMedicine(medicine);
          if (ctx.mounted) Navigator.pop(ctx);
          if (context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Medicine added successfully'),
                backgroundColor: Color(AppColors.success),
              ),
            );
          }
        },
      ),
    );
  }

  // ─── Edit Medicine Dialog ────────────────────────────────────────────────

  void _showEditMedicineDialog(BuildContext context, MedicineModel medicine) {
    showDialog(
      context: context,
      builder: (ctx) => _MedicineFormDialog(
        pharmacy: widget.pharmacy,
        medicine: medicine,
        onSave: (updated) async {
          await context.read<MedicineProvider>().updateMedicine(medicine.id, {
            'medicineName': updated.medicineName,
            'genericName': updated.genericName,
            'category': updated.category,
            'manufacturer': updated.manufacturer,
            'price': updated.price,
            'stock': updated.stock,
            'description': updated.description,
            'dosage': updated.dosage,
            'requiresPrescription': updated.requiresPrescription,
          });
          if (ctx.mounted) Navigator.pop(ctx);
          if (context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Medicine updated successfully')),
            );
          }
        },
      ),
    );
  }

  // ─── Update Stock Dialog ─────────────────────────────────────────────────

  void _showUpdateStockDialog(BuildContext context, MedicineModel medicine) {
    final ctrl = TextEditingController(text: medicine.stock.toString());
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Update Stock: ${medicine.medicineName}'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Current Stock: ${medicine.stock} units',
              style: const TextStyle(color: Color(AppColors.textSecondary)),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: ctrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'New Stock Amount',
                hintText: 'Enter quantity',
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              final newStock = int.tryParse(ctrl.text);
              if (newStock == null || newStock < 0) return;
              await context.read<MedicineProvider>().updateMedicine(medicine.id, {
                'stock': newStock,
              });
              if (ctx.mounted) Navigator.pop(ctx);
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Stock updated')),
                );
              }
            },
            child: const Text('Update'),
          ),
        ],
      ),
    );
  }

  // ─── Delete Confirm ──────────────────────────────────────────────────────

  void _confirmDelete(BuildContext context, MedicineModel medicine) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Medicine'),
        content: Text(
            'Are you sure you want to delete "${medicine.medicineName}"? This action cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              await context.read<MedicineProvider>().deleteMedicine(medicine.id);
              if (ctx.mounted) Navigator.pop(ctx);
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Medicine deleted'),
                    backgroundColor: Color(AppColors.error),
                  ),
                );
              }
            },
            style: ElevatedButton.styleFrom(
                backgroundColor: const Color(AppColors.error)),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }
}

// ─── Medicine Inventory Row ──────────────────────────────────────────────────

class _MedicineInventoryRow extends StatelessWidget {
  final MedicineModel medicine;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final VoidCallback onUpdateStock;

  const _MedicineInventoryRow({
    required this.medicine,
    required this.onEdit,
    required this.onDelete,
    required this.onUpdateStock,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFECEFF1)),
      ),
      child: Row(
        children: [
          // Icon
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: const Color(0xFFE3F2FD),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(
              Icons.medication_rounded,
              color: Color(AppColors.primaryBlue),
              size: 22,
            ),
          ),
          const SizedBox(width: 12),

          // Info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  medicine.medicineName,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Color(AppColors.textPrimary),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  medicine.category,
                  style: const TextStyle(
                    fontSize: 12,
                    color: Color(AppColors.textSecondary),
                  ),
                ),
              ],
            ),
          ),

          // Price
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                'Rs. ${medicine.price.toStringAsFixed(0)}',
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: Color(AppColors.primaryBlue),
                ),
              ),
              const SizedBox(height: 4),
              _buildStockChip(),
            ],
          ),
          const SizedBox(width: 4),

          // Actions menu
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert_rounded, size: 20),
            iconColor: const Color(AppColors.textHint),
            onSelected: (v) {
              if (v == 'stock') onUpdateStock();
              if (v == 'edit') onEdit();
              if (v == 'delete') onDelete();
            },
            itemBuilder: (_) => const [
              PopupMenuItem(
                value: 'stock',
                child: Row(
                  children: [
                    Icon(Icons.edit_note_rounded, size: 18, color: Color(AppColors.accent)),
                    SizedBox(width: 10),
                    Text('Update Stock'),
                  ],
                ),
              ),
              PopupMenuItem(
                value: 'edit',
                child: Row(
                  children: [
                    Icon(Icons.edit_rounded, size: 18, color: Color(AppColors.primaryBlue)),
                    SizedBox(width: 10),
                    Text('Edit Medicine'),
                  ],
                ),
              ),
              PopupMenuItem(
                value: 'delete',
                child: Row(
                  children: [
                    Icon(Icons.delete_outline_rounded, size: 18, color: Color(AppColors.error)),
                    SizedBox(width: 10),
                    Text('Delete', style: TextStyle(color: Color(AppColors.error))),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStockChip() {
    if (medicine.isOutOfStock) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
        decoration: BoxDecoration(
          color: const Color(0xFFFFEBEE),
          borderRadius: BorderRadius.circular(6),
        ),
        child: const Text('Out of Stock',
            style: TextStyle(
                fontSize: 11,
                color: Color(AppColors.error),
                fontWeight: FontWeight.w600)),
      );
    }
    if (medicine.isLowStock) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
        decoration: BoxDecoration(
          color: const Color(0xFFFFF8E1),
          borderRadius: BorderRadius.circular(6),
        ),
        child: Text('Low: ${medicine.stock}',
            style: const TextStyle(
                fontSize: 11,
                color: Color(0xFFF57F17),
                fontWeight: FontWeight.w600)),
      );
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: const Color(0xFFE8F5E9),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text('Stock: ${medicine.stock}',
          style: const TextStyle(
              fontSize: 11,
              color: Color(AppColors.success),
              fontWeight: FontWeight.w600)),
    );
  }
}

// ─── Medicine Form Dialog ────────────────────────────────────────────────────

class _MedicineFormDialog extends StatefulWidget {
  final PharmacyModel pharmacy;
  final MedicineModel? medicine;
  final Future<void> Function(MedicineModel) onSave;

  const _MedicineFormDialog({
    required this.pharmacy,
    this.medicine,
    required this.onSave,
  });

  @override
  State<_MedicineFormDialog> createState() => _MedicineFormDialogState();
}

class _MedicineFormDialogState extends State<_MedicineFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameCtrl;
  late final TextEditingController _genericCtrl;
  late final TextEditingController _manufacturerCtrl;
  late final TextEditingController _priceCtrl;
  late final TextEditingController _stockCtrl;
  late final TextEditingController _descCtrl;
  late final TextEditingController _dosageCtrl;
  String _selectedCategory = AppConstants.medicineCategories.first;
  bool _requiresPrescription = false;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    final m = widget.medicine;
    _nameCtrl = TextEditingController(text: m?.medicineName ?? '');
    _genericCtrl = TextEditingController(text: m?.genericName ?? '');
    _manufacturerCtrl = TextEditingController(text: m?.manufacturer ?? '');
    _priceCtrl = TextEditingController(text: m?.price.toStringAsFixed(0) ?? '');
    _stockCtrl = TextEditingController(text: m?.stock.toString() ?? '');
    _descCtrl = TextEditingController(text: m?.description ?? '');
    _dosageCtrl = TextEditingController(text: m?.dosage ?? '');
    _selectedCategory = m?.category ?? AppConstants.medicineCategories.first;
    _requiresPrescription = m?.requiresPrescription ?? false;
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _genericCtrl.dispose();
    _manufacturerCtrl.dispose();
    _priceCtrl.dispose();
    _stockCtrl.dispose();
    _descCtrl.dispose();
    _dosageCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.medicine != null;
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        width: 560,
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      isEdit ? 'Edit Medicine' : 'Add New Medicine',
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: Color(AppColors.textPrimary),
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.close_rounded),
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                // Row 1: Name & Generic
                Row(
                  children: [
                    Expanded(
                      child: _formField('Medicine Name *', _nameCtrl,
                          validator: (v) => v!.isEmpty ? 'Required' : null),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: _formField('Generic Name', _genericCtrl),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Row 2: Category & Manufacturer
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Category *',
                              style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w500,
                                  color: Color(AppColors.textSecondary))),
                          const SizedBox(height: 6),
                          DropdownButtonFormField<String>(
                            initialValue: _selectedCategory,
                            decoration: const InputDecoration(
                              contentPadding: EdgeInsets.symmetric(
                                  horizontal: 12, vertical: 12),
                            ),
                            items: AppConstants.medicineCategories
                                .map((c) => DropdownMenuItem(
                                    value: c, child: Text(c, style: const TextStyle(fontSize: 13))))
                                .toList(),
                            onChanged: (v) =>
                                setState(() => _selectedCategory = v!),
                            validator: (v) => v == null ? 'Required' : null,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: _formField('Manufacturer', _manufacturerCtrl),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Row 3: Price & Stock
                Row(
                  children: [
                    Expanded(
                      child: _formField(
                        'Price (Rs.) *',
                        _priceCtrl,
                        keyboardType: TextInputType.number,
                        validator: (v) {
                          if (v == null || v.isEmpty) return 'Required';
                          if (double.tryParse(v) == null) return 'Invalid price';
                          return null;
                        },
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: _formField(
                        'Stock (Units) *',
                        _stockCtrl,
                        keyboardType: TextInputType.number,
                        validator: (v) {
                          if (v == null || v.isEmpty) return 'Required';
                          if (int.tryParse(v) == null) return 'Invalid number';
                          return null;
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Dosage
                _formField('Dosage / Form', _dosageCtrl,
                    hint: 'e.g. 500mg Tablet, 10ml Syrup'),
                const SizedBox(height: 16),

                // Description
                _formField('Description', _descCtrl, maxLines: 3),
                const SizedBox(height: 16),

                // Prescription toggle
                Row(
                  children: [
                    Switch(
                      value: _requiresPrescription,
                      onChanged: (v) =>
                          setState(() => _requiresPrescription = v),
                      activeThumbColor: const Color(AppColors.primaryBlue),
                    ),
                    const SizedBox(width: 8),
                    const Text('Requires Prescription'),
                  ],
                ),
                const SizedBox(height: 24),

                // Actions
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Cancel'),
                    ),
                    const SizedBox(width: 12),
                    ElevatedButton(
                      onPressed: _isSaving ? null : _save,
                      child: _isSaving
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                  strokeWidth: 2, color: Colors.white))
                          : Text(isEdit ? 'Save Changes' : 'Add Medicine'),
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

  Widget _formField(
    String label,
    TextEditingController ctrl, {
    String? hint,
    TextInputType keyboardType = TextInputType.text,
    String? Function(String?)? validator,
    int maxLines = 1,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w500,
            color: Color(AppColors.textSecondary),
          ),
        ),
        const SizedBox(height: 6),
        TextFormField(
          controller: ctrl,
          keyboardType: keyboardType,
          maxLines: maxLines,
          validator: validator,
          decoration: InputDecoration(
            hintText: hint,
            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          ),
        ),
      ],
    );
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSaving = true);

    final medicine = MedicineModel(
      id: widget.medicine?.id ?? '',
      medicineName: _nameCtrl.text.trim(),
      genericName: _genericCtrl.text.trim(),
      category: _selectedCategory,
      manufacturer: _manufacturerCtrl.text.trim(),
      price: double.parse(_priceCtrl.text),
      stock: int.parse(_stockCtrl.text),
      pharmacyId: widget.pharmacy.id,
      pharmacyName: widget.pharmacy.name,
      pharmacyLat: widget.pharmacy.latitude,
      pharmacyLng: widget.pharmacy.longitude,
      pharmacyAddress: widget.pharmacy.address,
      pharmacyPhone: widget.pharmacy.phone,
      description: _descCtrl.text.isEmpty ? null : _descCtrl.text.trim(),
      dosage: _dosageCtrl.text.isEmpty ? null : _dosageCtrl.text.trim(),
      requiresPrescription: _requiresPrescription,
      createdAt: widget.medicine?.createdAt ?? DateTime.now(),
      updatedAt: DateTime.now(),
    );

    await widget.onSave(medicine);
    if (mounted) setState(() => _isSaving = false);
  }
}
