// lib/screens/admin_screen.dart
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:excel/excel.dart';
import '../../services/firestore_service.dart';
import '../../models/daily_sale.dart';

class AdminScreen extends StatefulWidget {
  const AdminScreen({super.key});

  @override
  State<AdminScreen> createState() => _AdminScreenState();
}

class _AdminScreenState extends State<AdminScreen> {
  final _firestoreService = FirestoreService();
  List<DailySale> _sales = [];
  bool _loading = true;
  bool _exporting = false;

  // Filters
  DateTimeRange? _dateRange;
  String? _filterArea;

  @override
  void initState() {
    super.initState();
    _loadSales();
  }

  Future<void> _loadSales() async {
    setState(() => _loading = true);
    final sales = await _firestoreService.getAllSales();
    if (mounted) setState(() { _sales = sales; _loading = false; });
  }

  List<DailySale> get _filteredSales {
    var list = _sales;
    if (_dateRange != null) {
      list = list.where((s) {
        return s.registeredAt.isAfter(
                _dateRange!.start.subtract(const Duration(seconds: 1))) &&
            s.registeredAt.isBefore(
                _dateRange!.end.add(const Duration(days: 1)));
      }).toList();
    }
    if (_filterArea != null && _filterArea!.isNotEmpty) {
      list = list.where((s) => s.area == _filterArea).toList();
    }
    return list;
  }

  List<String> get _allAreas {
    return _sales.map((s) => s.area).toSet().toList()..sort();
  }

  Future<void> _exportExcel() async {
    setState(() => _exporting = true);
    try {
      // Request permissions
      if (Platform.isAndroid) {
        final status = await Permission.storage.request();
        if (!status.isGranted) {
          _showSnack('Storage permission required', isError: true);
          setState(() => _exporting = false);
          return;
        }
      }

      final excel = Excel.createExcel();
      final sheet = excel['Sales Data'];
      excel.delete('Sheet1');

      // Header row
      final headers = [
        'Date',
        'Salesman Name',
        'User ID',
        'Area',
        'Distributor',
        'Outlet (English)',
        'Outlet (Amharic)',
        'Owner Name',
        'Owner Phone',
        'Drop Size',
        'Channel',
        'Incentive',
        'Latitude',
        'Longitude',
      ];

      for (int i = 0; i < headers.length; i++) {
        final cell = sheet.cell(
            CellIndex.indexByColumnRow(columnIndex: i, rowIndex: 0));
        cell.value = TextCellValue(headers[i]);
        cell.cellStyle = CellStyle(
          bold: true,
          backgroundColorHex: ExcelColor.fromHexString('#1565C0'),
          fontColorHex: ExcelColor.fromHexString('#FFFFFF'),
        );
      }

      // Data rows
      final data = _filteredSales;
      for (int rowIdx = 0; rowIdx < data.length; rowIdx++) {
        final s = data[rowIdx];
        final row = [
          DateFormat('yyyy-MM-dd HH:mm').format(s.registeredAt),
          s.salesmanName,
          s.salesmanUserId.toString(),
          s.area,
          s.distributor,
          s.outletNameEn,
          s.outletNameAm,
          s.ownerName,
          s.ownerNumber,
          s.dropSize.toString(),
          s.channelType,
          s.incentive.toStringAsFixed(0),
          s.latitude.toStringAsFixed(6),
          s.longitude.toStringAsFixed(6),
        ];
        for (int colIdx = 0; colIdx < row.length; colIdx++) {
          sheet
              .cell(CellIndex.indexByColumnRow(
                  columnIndex: colIdx, rowIndex: rowIdx + 1))
              .value = TextCellValue(row[colIdx]);
        }
      }

      // Save file
      final bytes = excel.encode()!;
      final dir = await getApplicationDocumentsDirectory();
      final fileName =
          'sales_${DateFormat('yyyyMMdd_HHmm').format(DateTime.now())}.xlsx';
      final file = File('${dir.path}/$fileName');
      await file.writeAsBytes(bytes);

      if (mounted) {
        _showSnack('Exported: $fileName');
        _showDownloadDialog(file.path);
      }
    } catch (e) {
      _showSnack('Export failed: $e', isError: true);
    } finally {
      if (mounted) setState(() => _exporting = false);
    }
  }

  void _showDownloadDialog(String path) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Export Successful'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Icon(Icons.check_circle, color: Colors.green, size: 40),
            const SizedBox(height: 12),
            const Text('File saved to:'),
            const SizedBox(height: 6),
            Text(path,
                style: const TextStyle(fontSize: 12, color: Colors.grey)),
          ],
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('OK'))
        ],
      ),
    );
  }

  void _showSnack(String msg, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(msg),
      backgroundColor: isError ? Colors.red.shade700 : Colors.green.shade700,
    ));
  }

  Future<void> _pickDateRange() async {
    final range = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2024),
      lastDate: DateTime.now().add(const Duration(days: 1)),
    );
    if (range != null) setState(() => _dateRange = range);
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _filteredSales;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Admin — Sales Data'),
        backgroundColor: Colors.blue.shade900,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadSales,
          ),
          IconButton(
            icon: _exporting
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                        color: Colors.white, strokeWidth: 2))
                : const Icon(Icons.download_outlined),
            tooltip: 'Export to Excel',
            onPressed: _exporting ? null : _exportExcel,
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                // ── Filter Bar ──
                Container(
                  color: Colors.grey.shade100,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  child: Row(
                    children: [
                      // Date filter
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: _pickDateRange,
                          icon: const Icon(Icons.date_range, size: 16),
                          label: Text(
                            _dateRange == null
                                ? 'All Dates'
                                : '${DateFormat('MMM dd').format(_dateRange!.start)} - ${DateFormat('MMM dd').format(_dateRange!.end)}',
                            style: const TextStyle(fontSize: 12),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      // Area filter
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          initialValue: _filterArea,
                          isDense: true,
                          decoration: InputDecoration(
                            contentPadding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 8),
                            border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8)),
                          ),
                          hint: const Text('All Areas',
                              style: TextStyle(fontSize: 12)),
                          items: [
                            const DropdownMenuItem(
                                value: null, child: Text('All Areas')),
                            ..._allAreas.map((a) => DropdownMenuItem(
                                value: a,
                                child: Text(a,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(fontSize: 12))))
                          ],
                          onChanged: (v) => setState(() => _filterArea = v),
                        ),
                      ),
                      if (_dateRange != null || _filterArea != null)
                        IconButton(
                          icon: const Icon(Icons.clear, size: 18),
                          onPressed: () => setState(() {
                            _dateRange = null;
                            _filterArea = null;
                          }),
                        ),
                    ],
                  ),
                ),

                // ── Stats Row ──
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  color: Colors.blue.shade50,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _statChip('Records', filtered.length.toString(),
                          Colors.blue),
                      _statChip(
                          'Total Crates',
                          filtered
                              .fold(0, (sum, s) => sum + s.dropSize)
                              .toString(),
                          Colors.teal),
                      _statChip(
                          'Total Incentive',
                          filtered
                              .fold(0.0, (sum, s) => sum + s.incentive)
                              .toStringAsFixed(0),
                          Colors.orange),
                    ],
                  ),
                ),

                // ── Table ──
                Expanded(
                  child: filtered.isEmpty
                      ? const Center(child: Text('No sales found'))
                      : ListView.builder(
                          itemCount: filtered.length,
                          itemBuilder: (ctx, i) {
                            final s = filtered[i];
                            return Card(
                              margin: const EdgeInsets.symmetric(
                                  horizontal: 12, vertical: 4),
                              child: ExpansionTile(
                                leading: CircleAvatar(
                                  backgroundColor:
                                      s.channelType == 'Kebele'
                                          ? Colors.green.shade100
                                          : Colors.purple.shade100,
                                  child: Text(
                                    s.channelType[0],
                                    style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        color: s.channelType == 'Kebele'
                                            ? Colors.green.shade700
                                            : Colors.purple.shade700),
                                  ),
                                ),
                                title: Text(s.outletNameEn,
                                    style: const TextStyle(
                                        fontWeight: FontWeight.w600,
                                        fontSize: 14)),
                                subtitle: Text(
                                    '${s.salesmanName} • ${DateFormat('MMM dd HH:mm').format(s.registeredAt)}',
                                    style: const TextStyle(fontSize: 12)),
                                trailing: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text('${s.dropSize} crates',
                                        style: const TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 13)),
                                    Text('★ ${s.incentive.toStringAsFixed(0)}',
                                        style: TextStyle(
                                            color: Colors.amber.shade700,
                                            fontSize: 11)),
                                  ],
                                ),
                                children: [
                                  Padding(
                                    padding: const EdgeInsets.all(16),
                                    child: Table(
                                      columnWidths: const {
                                        0: FlexColumnWidth(1.2),
                                        1: FlexColumnWidth(2),
                                      },
                                      children: [
                                        _tableRow('Area', s.area),
                                        _tableRow('Distributor', s.distributor),
                                        _tableRow('Outlet (Am)', s.outletNameAm),
                                        _tableRow('Owner', s.ownerName),
                                        _tableRow('Phone', s.ownerNumber),
                                        _tableRow('Channel', s.channelType),
                                        _tableRow('Location',
                                            '${s.latitude.toStringAsFixed(5)}, ${s.longitude.toStringAsFixed(5)}'),
                                        _tableRow('Registered',
                                            DateFormat('yyyy-MM-dd HH:mm').format(s.registeredAt)),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                ),
              ],
            ),
    );
  }

  Widget _statChip(String label, String value, MaterialColor color) {
    return Column(
      children: [
        Text(value,
            style: TextStyle(
                color: color.shade700,
                fontWeight: FontWeight.bold,
                fontSize: 18)),
        Text(label,
            style: TextStyle(color: color.shade400, fontSize: 11)),
      ],
    );
  }

  TableRow _tableRow(String key, String value) {
    return TableRow(children: [
      Padding(
        padding: const EdgeInsets.symmetric(vertical: 3),
        child: Text(key,
            style: TextStyle(
                color: Colors.grey.shade600,
                fontSize: 12,
                fontWeight: FontWeight.w500)),
      ),
      Padding(
        padding: const EdgeInsets.symmetric(vertical: 3),
        child: Text(value, style: const TextStyle(fontSize: 12)),
      ),
    ]);
  }
}
