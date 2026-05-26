import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:excel/excel.dart' hide Border, BorderStyle, BorderStyleType;
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import '../../../core/constants/app_constants.dart';
import '../../../data/models/pharmacy_model.dart';
// lib/presentation/screens/pharmacy/bulk_import_screen.dart


/// One parsed row — holds raw values + any validation error.
class _ImportRow {
  final int rowNumber;
  final String medicineName;
  final String genericName;
  final String category;
  final double price;
  final int stock;
  final String dosage;
  final String manufacturer;
  final bool requiresPrescription;
  final String? error; // null = valid

  const _ImportRow({
    required this.rowNumber,
    required this.medicineName,
    required this.genericName,
    required this.category,
    required this.price,
    required this.stock,
    required this.dosage,
    required this.manufacturer,
    required this.requiresPrescription,
    this.error,
  });

  bool get isValid => error == null;
}

// ─────────────────────────────────────────────────────────────────────────────

class BulkImportScreen extends StatefulWidget {
  final PharmacyModel pharmacy;
  const BulkImportScreen({super.key, required this.pharmacy});

  @override
  State<BulkImportScreen> createState() => _BulkImportScreenState();
}

class _BulkImportScreenState extends State<BulkImportScreen> {
  List<_ImportRow> _rows = [];
  String? _fileName;
  bool _isParsing = false;
  bool _isImporting = false;
  int _importedCount = 0;
  int _importProgress = 0;

  // ── Column header aliases accepted from user files ────────────────────────
  static const _nameKeys   = ['medicine_name', 'medicinename', 'name', 'medicine'];
  static const _genKeys    = ['generic_name', 'genericname', 'generic'];
  static const _catKeys    = ['category', 'cat'];
  static const _priceKeys  = ['price', 'cost', 'rate'];
  static const _stockKeys  = ['stock', 'quantity', 'qty'];
  static const _dosageKeys = ['dosage', 'dose', 'form'];
  static const _mfrKeys    = ['manufacturer', 'mfr', 'brand', 'company'];
  static const _rxKeys     = ['requires_prescription', 'prescription', 'rx', 'prescription_required'];

  String _findHeader(Map<String, dynamic> row, List<String> keys) {
    for (final k in keys) {
      if (row.containsKey(k)) return k;
    }
    return '';
  }

  // ── File Picker ───────────────────────────────────────────────────────────

  Future<void> _pickFile() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['csv', 'xlsx', 'xls'],
      withData: true,
    );
    if (result == null || result.files.isEmpty) return;

    final file = result.files.first;
    setState(() {
      _isParsing = true;
      _fileName = file.name;
      _rows = [];
    });

    try {
      final ext = file.extension?.toLowerCase() ?? '';
      if (ext == 'csv') {
        await _parseCSV(file);
      } else {
        await _parseExcel(file);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to parse file: $e'),
            backgroundColor: const Color(AppColors.error),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isParsing = false);
    }
  }

  // ── CSV Parser (no external package — built-in) ───────────────────────────

  Future<void> _parseCSV(PlatformFile file) async {
    final bytes = file.bytes;
    if (bytes == null) return;

    final content = String.fromCharCodes(bytes);
    final rows = _splitCSV(content);

    if (rows.isEmpty) return;

    // First row = headers
    final headers = rows.first
        .map((h) => h.trim().toLowerCase().replaceAll(' ', '_'))
        .toList();

    final parsed = <_ImportRow>[];
    for (int i = 1; i < rows.length; i++) {
      final row = rows[i];
      if (row.every((c) => c.trim().isEmpty)) continue;

      final map = <String, dynamic>{};
      for (int j = 0; j < headers.length && j < row.length; j++) {
        map[headers[j]] = row[j];
      }
      parsed.add(_parseRow(map, i));
    }

    setState(() => _rows = parsed);
  }

  /// Splits a CSV string into a list of rows, each row being a list of fields.
  /// Handles quoted fields, escaped quotes (""), and both \r\n and \n endings.
  List<List<String>> _splitCSV(String content) {
    final rows = <List<String>>[];
    // Normalise line endings
    final lines = content.replaceAll('\r\n', '\n').replaceAll('\r', '\n').split('\n');

    for (final line in lines) {
      if (line.trim().isEmpty) continue;
      rows.add(_splitLine(line));
    }
    return rows;
  }

  List<String> _splitLine(String line) {
    final fields = <String>[];
    final buffer = StringBuffer();
    bool inQuotes = false;

    for (int i = 0; i < line.length; i++) {
      final ch = line[i];
      if (ch == '"') {
        // Escaped quote inside quoted field
        if (inQuotes && i + 1 < line.length && line[i + 1] == '"') {
          buffer.write('"');
          i++;
        } else {
          inQuotes = !inQuotes;
        }
      } else if (ch == ',' && !inQuotes) {
        fields.add(buffer.toString().trim());
        buffer.clear();
      } else {
        buffer.write(ch);
      }
    }
    fields.add(buffer.toString().trim());
    return fields;
  }

  // ── Excel Parser ──────────────────────────────────────────────────────────

  Future<void> _parseExcel(PlatformFile file) async {
    final bytes = file.bytes;
    if (bytes == null) return;

    final workbook = Excel.decodeBytes(bytes);
    final sheetName = workbook.tables.keys.first;
    final sheet = workbook.tables[sheetName];
    if (sheet == null || sheet.rows.isEmpty) return;

    // Helper: safely convert CellValue → plain String
    String cellStr(Data? cell) =>
        cell?.value?.toString().trim() ?? '';

    // First row = headers
    final headerRow = sheet.rows.first;
    final headers = headerRow
        .map((c) => cellStr(c).toLowerCase().replaceAll(' ', '_'))
        .toList();

    final parsed = <_ImportRow>[];
    for (int i = 1; i < sheet.rows.length; i++) {
      final row = sheet.rows[i];
      // Skip fully empty rows
      if (row.every((c) => cellStr(c).isEmpty)) continue;

      final map = <String, dynamic>{};
      for (int j = 0; j < headers.length && j < row.length; j++) {
        map[headers[j]] = cellStr(row[j]);
      }
      parsed.add(_parseRow(map, i));
    }

    setState(() => _rows = parsed);
  }

  // ── Row Validator ─────────────────────────────────────────────────────────

  String _cell(Map<String, dynamic> raw, List<String> keys) {
    final k = _findHeader(raw, keys);
    return k.isEmpty ? '' : raw[k]?.toString().trim() ?? '';
  }

  _ImportRow _parseRow(Map<String, dynamic> raw, int rowNum) {
    final name     = _cell(raw, _nameKeys);
    final generic  = _cell(raw, _genKeys);
    final cat      = _cell(raw, _catKeys);
    final priceStr = _cell(raw, _priceKeys);
    final stockStr = _cell(raw, _stockKeys);
    final dosage   = _cell(raw, _dosageKeys);
    final mfr      = _cell(raw, _mfrKeys);
    final rxStr    = _cell(raw, _rxKeys).toLowerCase();

    // ── Validate ──────────────────────────────────────────────────────────
    if (name.isEmpty) {
      return _ImportRow(
        rowNumber: rowNum, medicineName: name, genericName: generic,
        category: cat, price: 0, stock: 0, dosage: dosage,
        manufacturer: mfr, requiresPrescription: false,
        error: 'Medicine name is required',
      );
    }

    final price = double.tryParse(priceStr.replaceAll(',', ''));
    if (price == null || price < 0) {
      return _ImportRow(
        rowNumber: rowNum, medicineName: name, genericName: generic,
        category: cat, price: 0, stock: 0, dosage: dosage,
        manufacturer: mfr, requiresPrescription: false,
        error: 'Invalid price: "$priceStr"',
      );
    }

    final stock = int.tryParse(stockStr.replaceAll(',', '').split('.').first);
    if (stock == null || stock < 0) {
      return _ImportRow(
        rowNumber: rowNum, medicineName: name, genericName: generic,
        category: cat, price: price, stock: 0, dosage: dosage,
        manufacturer: mfr, requiresPrescription: false,
        error: 'Invalid stock: "$stockStr"',
      );
    }

    // Resolve category — fuzzy match to known list
    final resolvedCat = _resolveCategory(cat);

    final rx = rxStr == 'yes' || rxStr == 'true' || rxStr == '1';

    return _ImportRow(
      rowNumber: rowNum,
      medicineName: name,
      genericName: generic,
      category: resolvedCat,
      price: price,
      stock: stock,
      dosage: dosage,
      manufacturer: mfr,
      requiresPrescription: rx,
    );
  }

  String _resolveCategory(String raw) {
    if (raw.isEmpty) return AppConstants.medicineCategories.first;
    final lower = raw.toLowerCase();
    for (final c in AppConstants.medicineCategories) {
      if (c.toLowerCase() == lower || c.toLowerCase().contains(lower) || lower.contains(c.toLowerCase())) {
        return c;
      }
    }
    return AppConstants.medicineCategories.first; // default to first
  }

  // ── Firestore Batch Upload ────────────────────────────────────────────────

  Future<void> _importAll() async {
    final validRows = _rows.where((r) => r.isValid).toList();
    if (validRows.isEmpty) return;

    setState(() {
      _isImporting = true;
      _importedCount = 0;
      _importProgress = 0;
    });

    final db = FirebaseFirestore.instance;
    final pharmacy = widget.pharmacy;
    final now = DateTime.now();

    // Firestore batch limit = 500 writes; chunk if needed
    const chunkSize = 400;
    int uploaded = 0;

    for (int start = 0; start < validRows.length; start += chunkSize) {
      final chunk = validRows.skip(start).take(chunkSize).toList();
      final batch = db.batch();

      for (final row in chunk) {
        final ref = db.collection(AppConstants.colMedicines).doc();
        batch.set(ref, {
          'medicineName': row.medicineName,
          'medicineNameLower': row.medicineName.toLowerCase(),
          'genericName': row.genericName,
          'genericNameLower': row.genericName.toLowerCase(),
          'category': row.category,
          'manufacturer': row.manufacturer,
          'stock': row.stock,
          'price': row.price,
          'pharmacyId': pharmacy.id,
          'pharmacyName': pharmacy.name,
          'pharmacyLat': pharmacy.latitude,
          'pharmacyLng': pharmacy.longitude,
          'pharmacyAddress': pharmacy.address,
          'pharmacyPhone': pharmacy.phone,
          'imageUrl': null,
          'description': null,
          'dosage': row.dosage.isEmpty ? null : row.dosage,
          'requiresPrescription': row.requiresPrescription,
          'createdAt': Timestamp.fromDate(now),
          'updatedAt': Timestamp.fromDate(now),
          'isAvailable': row.stock > 0,
          'isLowStock': row.stock <= AppConstants.lowStockThreshold,
        });
      }

      await batch.commit();
      uploaded += chunk.length;

      if (mounted) {
        setState(() {
          _importedCount = uploaded;
          _importProgress = ((uploaded / validRows.length) * 100).round();
        });
      }
    }

    if (mounted) {
      setState(() => _isImporting = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('✅ $uploaded medicines imported successfully!'),
          backgroundColor: const Color(AppColors.success),
          duration: const Duration(seconds: 3),
        ),
      );
      Navigator.pop(context);
    }
  }

  // ── Build ─────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final validCount   = _rows.where((r) => r.isValid).length;
    final invalidCount = _rows.where((r) => !r.isValid).length;

    return Scaffold(
      backgroundColor: const Color(AppColors.bgLight),
      appBar: AppBar(
        title: const Text('Bulk Import Medicines'),
        actions: [
          if (_rows.isNotEmpty && validCount > 0 && !_isImporting)
            TextButton.icon(
              onPressed: _importAll,
              icon: const Icon(Icons.cloud_upload_rounded, color: Colors.white),
              label: Text(
                'Import $validCount',
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
              ),
            ),
        ],
      ),
      body: _isImporting ? _buildProgressView(validCount) : _buildContent(validCount, invalidCount),
    );
  }

  // ── Progress View ─────────────────────────────────────────────────────────

  Widget _buildProgressView(int total) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: const Color(AppColors.primaryBlue).withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.cloud_upload_rounded,
                size: 56,
                color: Color(AppColors.primaryBlue),
              ),
            ),
            const SizedBox(height: 28),
            Text(
              'Importing $_importedCount of $total medicines...',
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Color(AppColors.textPrimary),
              ),
            ),
            const SizedBox(height: 20),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: total > 0 ? _importedCount / total : 0,
                minHeight: 10,
                backgroundColor: const Color(0xFFE3F2FD),
                valueColor: const AlwaysStoppedAnimation<Color>(Color(AppColors.primaryBlue)),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              '$_importProgress%',
              style: const TextStyle(
                fontSize: 14,
                color: Color(AppColors.textSecondary),
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Main Content ──────────────────────────────────────────────────────────

  Widget _buildContent(int validCount, int invalidCount) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Template Info Card ─────────────────────────────────────────
          _TemplateCard(),
          const SizedBox(height: 20),

          // ── File Picker ────────────────────────────────────────────────
          _buildFilePicker(),
          const SizedBox(height: 20),

          // ── Parse Result ───────────────────────────────────────────────
          if (_isParsing)
            const Center(
              child: Padding(
                padding: EdgeInsets.all(32),
                child: Column(
                  children: [
                    CircularProgressIndicator(),
                    SizedBox(height: 16),
                    Text('Parsing file...'),
                  ],
                ),
              ),
            )
          else if (_rows.isNotEmpty) ...[
            _buildSummaryBar(validCount, invalidCount),
            const SizedBox(height: 16),
            _buildPreviewTable(),
            const SizedBox(height: 20),
            if (validCount > 0)
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton.icon(
                  onPressed: _importAll,
                  icon: const Icon(Icons.cloud_upload_rounded),
                  label: Text(
                    'Import $validCount Valid Medicine${validCount != 1 ? 's' : ''}',
                    style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(AppColors.success),
                  ),
                ),
              ),
          ],
        ],
      ),
    );
  }

  // ── File Picker Button ────────────────────────────────────────────────────

  Widget _buildFilePicker() {
    return GestureDetector(
      onTap: _pickFile,
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: _fileName != null
                ? const Color(AppColors.success)
                : const Color(AppColors.primaryBlue).withValues(alpha: 0.4),
            width: 2,
            style: BorderStyle.solid,
          ),
        ),
        child: Column(
          children: [
            Icon(
              _fileName != null
                  ? Icons.check_circle_rounded
                  : Icons.upload_file_rounded,
              size: 48,
              color: _fileName != null
                  ? const Color(AppColors.success)
                  : const Color(AppColors.primaryBlue),
            ),
            const SizedBox(height: 12),
            Text(
              _fileName ?? 'Tap to select CSV or Excel file',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: _fileName != null
                    ? const Color(AppColors.textPrimary)
                    : const Color(AppColors.primaryBlue),
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 6),
            Text(
              _fileName != null
                  ? 'Tap to pick a different file'
                  : 'Supported: .csv, .xlsx, .xls',
              style: const TextStyle(
                fontSize: 12,
                color: Color(AppColors.textSecondary),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Summary Bar ───────────────────────────────────────────────────────────

  Widget _buildSummaryBar(int valid, int invalid) {
    return Row(
      children: [
        Expanded(
          child: _summaryChip(
            Icons.check_circle_rounded,
            '$valid Valid',
            const Color(AppColors.success),
            const Color(0xFFE8F5E9),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _summaryChip(
            Icons.error_outline_rounded,
            '$invalid Error${invalid != 1 ? 's' : ''}',
            const Color(AppColors.error),
            const Color(0xFFFFEBEE),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _summaryChip(
            Icons.list_alt_rounded,
            '${_rows.length} Total',
            const Color(AppColors.primaryBlue),
            const Color(0xFFE3F2FD),
          ),
        ),
      ],
    );
  }

  Widget _summaryChip(IconData icon, String label, Color color, Color bg) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(12)),
      child: Column(
        children: [
          Icon(icon, color: color, size: 22),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  // ── Preview Table ─────────────────────────────────────────────────────────

  Widget _buildPreviewTable() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFECEFF1)),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Table header
          Container(
            color: const Color(AppColors.primaryBlue),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            child: const Row(
              children: [
                SizedBox(width: 28, child: Text('#', style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w700))),
                Expanded(flex: 3, child: Text('Medicine Name', style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w700))),
                Expanded(flex: 2, child: Text('Category', style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w700))),
                SizedBox(width: 52, child: Text('Price', style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w700))),
                SizedBox(width: 44, child: Text('Stock', style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w700))),
                SizedBox(width: 28),
              ],
            ),
          ),
          // Table rows
          ...List.generate(_rows.length, (i) => _buildTableRow(_rows[i], i)),
        ],
      ),
    );
  }

  Widget _buildTableRow(_ImportRow row, int index) {
    final isEven = index % 2 == 0;
    final hasError = !row.isValid;

    return Container(
      color: hasError
          ? const Color(0xFFFFEBEE)
          : isEven
              ? Colors.white
              : const Color(0xFFFAFAFA),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              SizedBox(
                width: 28,
                child: Text(
                  '${row.rowNumber}',
                  style: TextStyle(
                    fontSize: 11,
                    color: hasError
                        ? const Color(AppColors.error)
                        : const Color(AppColors.textHint),
                  ),
                ),
              ),
              Expanded(
                flex: 3,
                child: Text(
                  row.medicineName.isEmpty ? '—' : row.medicineName,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: hasError
                        ? const Color(AppColors.error)
                        : const Color(AppColors.textPrimary),
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Expanded(
                flex: 2,
                child: Text(
                  row.category,
                  style: const TextStyle(
                    fontSize: 12,
                    color: Color(AppColors.textSecondary),
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              SizedBox(
                width: 52,
                child: Text(
                  row.isValid ? 'Rs.${row.price.toStringAsFixed(0)}' : '—',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: Color(AppColors.primaryBlue),
                  ),
                ),
              ),
              SizedBox(
                width: 44,
                child: Text(
                  row.isValid ? '${row.stock}' : '—',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: row.isValid && row.stock > 0
                        ? const Color(AppColors.success)
                        : const Color(AppColors.error),
                  ),
                ),
              ),
              SizedBox(
                width: 28,
                child: Icon(
                  row.isValid
                      ? Icons.check_circle_rounded
                      : Icons.cancel_rounded,
                  size: 18,
                  color: row.isValid
                      ? const Color(AppColors.success)
                      : const Color(AppColors.error),
                ),
              ),
            ],
          ),
          if (hasError) ...[
            const SizedBox(height: 4),
            Row(
              children: [
                const SizedBox(width: 28),
                Expanded(
                  child: Text(
                    '⚠ ${row.error}',
                    style: const TextStyle(
                      fontSize: 11,
                      color: Color(AppColors.error),
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// Template Info Card
// ─────────────────────────────────────────────────────────────────────────────

class _TemplateCard extends StatefulWidget {
  @override
  State<_TemplateCard> createState() => _TemplateCardState();
}

class _TemplateCardState extends State<_TemplateCard> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFE8F4FD),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFBBDEFB)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header row
          InkWell(
            onTap: () => setState(() => _expanded = !_expanded),
            borderRadius: BorderRadius.circular(14),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  const Icon(Icons.info_outline_rounded,
                      color: Color(AppColors.primaryBlue), size: 22),
                  const SizedBox(width: 10),
                  const Expanded(
                    child: Text(
                      'How to prepare your file',
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 14,
                        color: Color(AppColors.primaryBlue),
                      ),
                    ),
                  ),
                  Icon(
                    _expanded
                        ? Icons.keyboard_arrow_up_rounded
                        : Icons.keyboard_arrow_down_rounded,
                    color: const Color(AppColors.primaryBlue),
                  ),
                ],
              ),
            ),
          ),

          if (_expanded) ...[
            const Divider(height: 1, color: Color(0xFFBBDEFB)),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Create a CSV or Excel file with these column headers in the first row:',
                    style: TextStyle(fontSize: 13, color: Color(AppColors.textPrimary)),
                  ),
                  const SizedBox(height: 12),
                  _colRow('medicine_name', 'Required', true),
                  _colRow('category', 'Required — e.g. Antibiotics, Painkillers', true),
                  _colRow('price', 'Required — numbers only, e.g. 150', true),
                  _colRow('stock', 'Required — whole number, e.g. 50', true),
                  _colRow('generic_name', 'Optional', false),
                  _colRow('dosage', 'Optional — e.g. 500mg Tablet', false),
                  _colRow('manufacturer', 'Optional — company name', false),
                  _colRow('requires_prescription', 'Optional — yes / no', false),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: const Color(0xFFBBDEFB)),
                    ),
                    child: const Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Example row:',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: Color(AppColors.textSecondary),
                          ),
                        ),
                        SizedBox(height: 4),
                        Text(
                          'Amoxicillin, Antibiotics, 150, 100, Amoxil, 500mg Capsule, GSK, no',
                          style: TextStyle(
                            fontSize: 11,
                            fontFamily: 'monospace',
                            color: Color(AppColors.textPrimary),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _colRow(String col, String desc, bool required) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(
              color: required
                  ? const Color(AppColors.primaryBlue)
                  : const Color(0xFF78909C),
              borderRadius: BorderRadius.circular(4),
            ),
            child: Text(
              col,
              style: const TextStyle(
                fontSize: 10,
                color: Colors.white,
                fontWeight: FontWeight.w600,
                fontFamily: 'monospace',
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              desc,
              style: const TextStyle(
                fontSize: 12,
                color: Color(AppColors.textSecondary),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
