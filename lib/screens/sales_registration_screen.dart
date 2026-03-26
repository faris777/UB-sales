import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import '../../models/outlet.dart';
import '../../models/daily_sale.dart';
import '../../services/auth_service.dart';
import '../../services/firestore_service.dart';
import '../../utils/incentive_calculator.dart';

class SalesRegistrationScreen extends StatefulWidget {
  const SalesRegistrationScreen({super.key});

  @override
  State<SalesRegistrationScreen> createState() =>
      _SalesRegistrationScreenState();
}

class _SalesRegistrationScreenState extends State<SalesRegistrationScreen> {
  final _formKey = GlobalKey<FormState>();
  final _firestoreService = FirestoreService();

  // Dropdowns state
  List<String> _areas = [];
  List<String> _distributors = [];
  List<Outlet> _outlets = [];

  String? _selectedArea;
  String? _selectedDistributor;
  Outlet? _selectedOutlet;

  // Form fields
  final _dropSizeCtrl = TextEditingController();
  String? _channelType;
  double _incentive = 0;

  // Location
  double? _latitude;
  double? _longitude;
  bool _gettingLocation = false;
  String _locationText = 'Location not set';

  bool _submitting = false;
  bool _loadingAreas = true;

  @override
  void initState() {
    super.initState();
    _loadAreas();
  }

  Future<void> _loadAreas() async {
    final areas = await _firestoreService.getAreas();
    if (mounted) setState(() { _areas = areas; _loadingAreas = false; });
  }

  Future<void> _onAreaChanged(String? area) async {
    setState(() {
      _selectedArea = area;
      _selectedDistributor = null;
      _selectedOutlet = null;
      _distributors = [];
      _outlets = [];
    });
    if (area == null) return;
    final distributors = await _firestoreService.getDistributorsByArea(area);
    if (mounted) setState(() => _distributors = distributors);
  }

  Future<void> _onDistributorChanged(String? distributor) async {
    setState(() {
      _selectedDistributor = distributor;
      _selectedOutlet = null;
      _outlets = [];
    });
    if (distributor == null || _selectedArea == null) return;
    final outlets = await _firestoreService.getOutletsByDistributor(
        _selectedArea!, distributor);
    if (mounted) setState(() => _outlets = outlets);
  }

  void _onChannelChanged(String? channel) {
    setState(() {
      _channelType = channel;
      _recalcIncentive();
    });
  }

  void _onDropSizeChanged(String value) {
    _recalcIncentive();
  }

  void _recalcIncentive() {
    final drop = int.tryParse(_dropSizeCtrl.text.trim()) ?? 0;
    if (_channelType != null) {
      setState(() => _incentive = calculateIncentive(_channelType!, drop));
    }
  }

  Future<void> _getLocation() async {
    setState(() => _gettingLocation = true);
    try {
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.deniedForever) {
        setState(() {
          _locationText = 'Location permission denied';
          _gettingLocation = false;
        });
        return;
      }
      final pos = await Geolocator.getCurrentPosition(
          desiredAccuracy: LocationAccuracy.high);
      setState(() {
        _latitude = pos.latitude;
        _longitude = pos.longitude;
        _locationText =
            'Lat: ${pos.latitude.toStringAsFixed(5)}, Lng: ${pos.longitude.toStringAsFixed(5)}';
        _gettingLocation = false;
      });
    } catch (e) {
      setState(() {
        _locationText = 'Failed to get location';
        _gettingLocation = false;
      });
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedOutlet == null) {
      _showSnack('Please select an outlet', isError: true);
      return;
    }
    if (_latitude == null) {
      _showSnack('Please capture your location first', isError: true);
      return;
    }

    setState(() => _submitting = true);

    final salesman = AuthService.currentSalesman!;
    final sale = DailySale(
      salesmanUserId: salesman.userId,
      salesmanName: salesman.name,
      area: _selectedArea!,
      distributor: _selectedDistributor!,
      outletNameEn: _selectedOutlet!.outletNameEn,
      outletNameAm: _selectedOutlet!.outletNameAm,
      ownerName: _selectedOutlet!.ownerName,
      ownerNumber: _selectedOutlet!.ownerNumber,
      latitude: _latitude!,
      longitude: _longitude!,
      dropSize: int.parse(_dropSizeCtrl.text.trim()),
      channelType: _channelType!,
      incentive: _incentive,
      registeredAt: DateTime.now(),
    );

    try {
      await _firestoreService.registerSale(sale);
      if (!mounted) return;
      _showSnack('Sale registered successfully!');
      _resetForm();
    } catch (e) {
      _showSnack('Error: ${e.toString()}', isError: true);
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  void _resetForm() {
    _formKey.currentState?.reset();
    setState(() {
      _selectedArea = null;
      _selectedDistributor = null;
      _selectedOutlet = null;
      _distributors = [];
      _outlets = [];
      _channelType = null;
      _incentive = 0;
      _latitude = null;
      _longitude = null;
      _locationText = 'Location not set';
    });
    _dropSizeCtrl.clear();
  }

  void _showSnack(String msg, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(msg),
      backgroundColor: isError ? Colors.red.shade700 : Colors.green.shade700,
    ));
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _sectionHeader('Outlet Details', Icons.store_outlined),
            const SizedBox(height: 12),

            // ── Area Dropdown ──
            _buildDropdown<String>(
              label: 'Area',
              value: _selectedArea,
              items: _areas,
              itemLabel: (a) => a,
              onChanged: _onAreaChanged,
              loading: _loadingAreas,
              validator: (v) => v == null ? 'Select an area' : null,
            ),
            const SizedBox(height: 12),

            // ── Distributor Dropdown ──
            _buildDropdown<String>(
              label: 'Distributor',
              value: _selectedDistributor,
              items: _distributors,
              itemLabel: (d) => d,
              onChanged: _onDistributorChanged,
              enabled: _selectedArea != null,
              hint: _selectedArea == null ? 'Select area first' : 'Select Distributor',
              validator: (v) => v == null ? 'Select a distributor' : null,
            ),
            const SizedBox(height: 12),

            // ── Outlet Name Dropdown ──
          _buildDropdown<Outlet>(
              label: 'Outlet Name',
              value: _selectedOutlet,
              items: _outlets,
              itemLabel: (o) => o.outletNameEn,
              onChanged: (o) {                          // ✅ replace the old one-liner
                  setState(() {
                  _selectedOutlet = o;
                  _channelType = o?.channel;            // ✅ auto-set from outlet
                  _recalcIncentive();
    });
  },
  enabled: _selectedDistributor != null,
  hint: _selectedDistributor == null
      ? 'Select distributor first'
      : 'Select Outlet',
  validator: (v) => v == null ? 'Select an outlet' : null,
),


            // ── Outlet Info Card ──
            if (_selectedOutlet != null) ...[
              const SizedBox(height: 12),
              _outletInfoCard(_selectedOutlet!),
            ],

            const SizedBox(height: 20),
            _sectionHeader('Sale Details', Icons.receipt_long_outlined),
            const SizedBox(height: 12),

            // ── Drop Size ──
            TextFormField(
              controller: _dropSizeCtrl,
              keyboardType: TextInputType.number,
              onChanged: _onDropSizeChanged,
              decoration: InputDecoration(
                labelText: 'Drop Size (crates)',
                hintText: 'Enter number of crates',
                prefixIcon: const Icon(Icons.inventory_outlined),
                border:
                    OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                filled: true,
                fillColor: Colors.white,
              ),
              validator: (v) {
                if (v == null || v.isEmpty) return 'Enter drop size';
                final n = int.tryParse(v);
                if (n == null || n <= 0) return 'Must be a positive number';
                return null;
              },
            ),
            // const SizedBox(height: 12),

            // // ── Channel Type Dropdown ──
            // DropdownButtonFormField<String>(
            //   initialValue: _channelType,
            //   decoration: InputDecoration(
            //     labelText: 'Channel Type',
            //     prefixIcon: const Icon(Icons.category_outlined),
            //     border:
            //         OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
            //     filled: true,
            //     fillColor: Colors.white,
            //   ),
            //   items: const [
            //     DropdownMenuItem(value: 'Kebele', child: Text('Kebele')),
            //     DropdownMenuItem(value: 'Stockist', child: Text('Stockist')),
            //   ],
            //   onChanged: _onChannelChanged,
            //   validator: (v) => v == null ? 'Select channel type' : null,
            // ),
             Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
              decoration: BoxDecoration(
                color: _channelType != null
                    ? Colors.green.shade50
                    : Colors.grey.shade100,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: _channelType != null
                      ? Colors.green.shade300
                      : Colors.grey.shade300,
                ),
              ),
              child: Row(
                children: [
                  Icon(Icons.category_outlined,
                      color: _channelType != null
                          ? Colors.green.shade600
                          : Colors.grey,
                      size: 20),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Channel Type',
                            style: TextStyle(
                                fontSize: 11,
                                color: Colors.grey.shade600)),
                        const SizedBox(height: 2),
                        Text(
                          _channelType ?? 'Auto-filled when outlet selected',
                          style: TextStyle(
                            fontSize: 14,
                            color: _channelType != null
                                ? Colors.green.shade800
                                : Colors.grey.shade500,
                            fontWeight: _channelType != null
                                ? FontWeight.w600
                                : FontWeight.normal,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (_channelType != null)
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: Colors.green.shade100,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text('Auto',
                          style: TextStyle(
                              fontSize: 10,
                              color: Colors.green.shade700,
                              fontWeight: FontWeight.bold)),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 12),

            // ── Incentive (disabled) ──
            TextFormField(
              readOnly: true,
              enabled: false,
              controller:
                  TextEditingController(text: _incentive.toStringAsFixed(0)),
              decoration: InputDecoration(
                labelText: 'Incentive (auto-calculated)',
                prefixIcon: const Icon(Icons.star_outline),
                helperText: _channelType != null
                    ? incentiveDescription(_channelType!)
                    : 'Select channel type to see calculation',
                border:
                    OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                filled: true,
                fillColor: Colors.grey.shade100,
                suffixText: 'units',
              ),
            ),
            const SizedBox(height: 20),

            // ── Location Section ──
            _sectionHeader('Location', Icons.location_on_outlined),
            const SizedBox(height: 12),

            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white,
                border: Border.all(
                    color: _latitude != null
                        ? Colors.green.shade400
                        : Colors.grey.shade300),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                children: [
                  Icon(
                    _latitude != null
                        ? Icons.location_on
                        : Icons.location_off_outlined,
                    color: _latitude != null
                        ? Colors.green.shade600
                        : Colors.grey,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(_locationText,
                        style: TextStyle(
                            color: _latitude != null
                                ? Colors.green.shade800
                                : Colors.grey.shade600,
                            fontSize: 13)),
                  ),
                  ElevatedButton.icon(
                    onPressed: _gettingLocation ? null : _getLocation,
                    icon: _gettingLocation
                        ? const SizedBox(
                            width: 14,
                            height: 14,
                            child: CircularProgressIndicator(strokeWidth: 2))
                        : const Icon(Icons.my_location, size: 16),
                    label: Text(_gettingLocation ? 'Getting...' : 'Get Location'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue.shade700,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 8),
                      textStyle: const TextStyle(fontSize: 12),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8)),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 28),

            // ── Register Sale Button ──
            SizedBox(
              width: double.infinity,
              height: 54,
              child: ElevatedButton.icon(
                onPressed: _submitting ? null : _submit,
                icon: _submitting
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child:
                            CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                    : const Icon(Icons.check_circle_outline),
                label: Text(
                    _submitting ? 'Registering...' : 'Register Sale',
                    style: const TextStyle(
                        fontSize: 16, fontWeight: FontWeight.w600)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green.shade700,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _sectionHeader(String title, IconData icon) {
    return Row(
      children: [
        Icon(icon, color: Colors.blue.shade700, size: 20),
        const SizedBox(width: 8),
        Text(title,
            style: TextStyle(
                color: Colors.blue.shade700,
                fontWeight: FontWeight.bold,
                fontSize: 15)),
      ],
    );
  }

  Widget _buildDropdown<T>({
    required String label,
    required T? value,
    required List<T> items,
    required String Function(T) itemLabel,
    required ValueChanged<T?> onChanged,
    bool enabled = true,
    bool loading = false,
    String? hint,
    FormFieldValidator<T>? validator,
  }) {
    return DropdownButtonFormField<T>(
      initialValue: value,
      isExpanded: true,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: loading
            ? const Padding(
                padding: EdgeInsets.all(12),
                child: SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2)))
            : null,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
        filled: true,
        fillColor: enabled ? Colors.white : Colors.grey.shade100,
      ),
      hint: Text(hint ?? 'Select $label',
          style: const TextStyle(fontSize: 14)),
      items: items
          .map((item) => DropdownMenuItem<T>(
                value: item,
                child: Text(itemLabel(item),
                    overflow: TextOverflow.ellipsis),
              ))
          .toList(),
      onChanged: enabled ? onChanged : null,
      validator: validator,
    );
  }

  Widget _outletInfoCard(Outlet outlet) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.blue.shade50,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.blue.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Outlet Information',
              style: TextStyle(
                  color: Colors.blue.shade800,
                  fontWeight: FontWeight.bold,
                  fontSize: 13)),
          const SizedBox(height: 8),
          _infoRow(Icons.store, outlet.outletNameAm),
          _infoRow(Icons.location_city, outlet.landmark),
          _infoRow(Icons.person_outline, outlet.ownerName),
          _infoRow(Icons.phone_outlined, outlet.ownerNumber),
        ],
      ),
    );
  }

  Widget _infoRow(IconData icon, String text) {
    if (text.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        children: [
          Icon(icon, size: 14, color: Colors.blue.shade600),
          const SizedBox(width: 6),
          Expanded(
              child: Text(text,
                  style: const TextStyle(fontSize: 13),
                  overflow: TextOverflow.ellipsis)),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _dropSizeCtrl.dispose();
    super.dispose();
  }
}
