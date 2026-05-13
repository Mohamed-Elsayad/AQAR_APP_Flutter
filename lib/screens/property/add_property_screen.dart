import 'package:flutter/material.dart';
import '../../services/property_service.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter/foundation.dart';
import 'dart:io' show File;

class AddPropertyScreen extends StatefulWidget {
  const AddPropertyScreen({super.key});

  @override
  State<AddPropertyScreen> createState() => _AddPropertyScreenState();
}

class _AddPropertyScreenState extends State<AddPropertyScreen> {
  final _formKey = GlobalKey<FormState>();
  final _service = PropertyService();
  bool _loading = false;
  int _step = 0;

  // Step 1
  final _nameCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  final _locationCtrl = TextEditingController();
  String _propertyType = 'for_rent';
  bool _isFurnished = false;

  // Step 2
  final _sizeCtrl = TextEditingController();
  final _bedroomsCtrl = TextEditingController();
  final _bedsCtrl = TextEditingController();
  final _bathroomsCtrl = TextEditingController();

  // Step 3
  String _pricingUnit = 'DAY';
  final _priceCtrl = TextEditingController();

  // Step 4
  List<XFile> _images = [];
  List<XFile> _proofImages = [];
  final _picker = ImagePicker();

  @override
  void dispose() {
    _nameCtrl.dispose(); _descCtrl.dispose(); _locationCtrl.dispose();
    _sizeCtrl.dispose(); _bedroomsCtrl.dispose(); _bedsCtrl.dispose(); _bathroomsCtrl.dispose();
    _priceCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickImages(bool isProof) async {
    final files = await _picker.pickMultiImage(imageQuality: 75);
    if (files.isNotEmpty) {
      setState(() {
        if (isProof) _proofImages = files;
        else _images = files;
      });
    }
  }

  Future<void> _submit() async {
    if (_images.isEmpty || _proofImages.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please select property images and ownership proof')));
      return;
    }
    setState(() => _loading = true);
    try {
      await _service.addProperty(
        propertyName: _nameCtrl.text.trim(),
        propertyDesc: _descCtrl.text.trim(),
        location: _locationCtrl.text.trim(),
        pricingUnit: _pricingUnit,
        priceValue: double.tryParse(_priceCtrl.text) ?? 0,
        size: _sizeCtrl.text.trim(),
        bedroomsNumber: int.tryParse(_bedroomsCtrl.text) ?? 0,
        bedsNumber: int.tryParse(_bedsCtrl.text) ?? 0,
        bathroomsNumber: int.tryParse(_bathroomsCtrl.text) ?? 0,
        isFurnished: _isFurnished,
        propertyType: _propertyType,
        imageFiles: _images,
        proofFiles: _proofImages,
      );
      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Property listed! Awaiting verification ✅'), backgroundColor: Colors.green),
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() => _loading = false);
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        title: const Text('List a Property'),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(6),
          child: LinearProgressIndicator(
            value: (_step + 1) / 4,
            backgroundColor: Colors.grey.shade200,
            color: const Color(0xFFDCA73E),
          ),
        ),
      ),
      body: Form(
        key: _formKey,
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 300),
          child: _buildStep(),
        ),
      ),
      bottomNavigationBar: _buildNavBar(),
    );
  }

  Widget _buildStep() {
    switch (_step) {
      case 0: return _step1();
      case 1: return _step2();
      case 2: return _step3();
      case 3: return _step4();
      default: return _step1();
    }
  }

  Widget _stepWrapper(String title, String subtitle, Widget child) {
    return SingleChildScrollView(
      key: ValueKey(_step),
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Step ${_step + 1} of 4', style: const TextStyle(color: Color(0xFFDCA73E), fontWeight: FontWeight.w600)),
          const SizedBox(height: 4),
          Text(title, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: Color(0xFF1A1A2E))),
          Text(subtitle, style: TextStyle(color: Colors.grey.shade600)),
          const SizedBox(height: 28),
          child,
        ],
      ),
    );
  }

  Widget _step1() => _stepWrapper('Basic Info', 'Tell us about your property', Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      TextFormField(controller: _nameCtrl, decoration: const InputDecoration(labelText: 'Property Name'), validator: (v) => v!.isEmpty ? 'Required' : null),
      const SizedBox(height: 16),
      TextFormField(controller: _descCtrl, maxLines: 4, decoration: const InputDecoration(labelText: 'Description'), validator: (v) => v!.isEmpty ? 'Required' : null),
      const SizedBox(height: 16),
      TextFormField(controller: _locationCtrl, decoration: const InputDecoration(labelText: 'Location', prefixIcon: Icon(Icons.location_on_outlined)), validator: (v) => v!.isEmpty ? 'Required' : null),
      const SizedBox(height: 20),
      const Text('Listing Type', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 15)),
      const SizedBox(height: 10),
      Row(children: [
        _selectionChip('For Rent', _propertyType == 'for_rent', () => setState(() => _propertyType = 'for_rent')),
        const SizedBox(width: 12),
        _selectionChip('For Sale', _propertyType == 'for_sale', () => setState(() => _propertyType = 'for_sale')),
      ]),
      const SizedBox(height: 16),
      SwitchListTile(
        value: _isFurnished,
        onChanged: (v) => setState(() => _isFurnished = v),
        title: const Text('Furnished', style: TextStyle(fontWeight: FontWeight.w600)),
        activeColor: const Color(0xFFDCA73E),
        contentPadding: EdgeInsets.zero,
      ),
    ],
  ));

  Widget _step2() => _stepWrapper('Property Details', 'Specify size and rooms', Column(children: [
    TextFormField(controller: _sizeCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Size (m²)'), validator: (v) => v!.isEmpty ? 'Required' : null),
    const SizedBox(height: 16),
    Row(children: [
      Expanded(child: TextFormField(controller: _bedroomsCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Bedrooms'), validator: (v) => v!.isEmpty ? 'Required' : null)),
      const SizedBox(width: 12),
      Expanded(child: TextFormField(controller: _bedsCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Beds'))),
    ]),
    const SizedBox(height: 16),
    TextFormField(controller: _bathroomsCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Bathrooms'), validator: (v) => v!.isEmpty ? 'Required' : null),
  ]));

  Widget _step3() => _stepWrapper('Pricing', 'Set your price', Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const Text('Pricing Unit', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 15)),
      const SizedBox(height: 10),
      Row(children: [
        _selectionChip('Per Day', _pricingUnit == 'DAY', () => setState(() => _pricingUnit = 'DAY')),
        const SizedBox(width: 8),
        _selectionChip('Per Month', _pricingUnit == 'MONTH', () => setState(() => _pricingUnit = 'MONTH')),
        const SizedBox(width: 8),
        _selectionChip('Per Year', _pricingUnit == 'YEAR', () => setState(() => _pricingUnit = 'YEAR')),
      ]),
      const SizedBox(height: 20),
      TextFormField(
        controller: _priceCtrl,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        decoration: InputDecoration(labelText: 'Price (\$)', prefixIcon: const Icon(Icons.attach_money_rounded),
          suffix: Text('/${_pricingUnit.toLowerCase()}', style: const TextStyle(color: Color(0xFFDCA73E), fontWeight: FontWeight.w600)),
        ),
        validator: (v) => v!.isEmpty ? 'Required' : null,
      ),
    ],
  ));

  Widget _step4() => _stepWrapper('Photos', 'Upload photos', Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      _imagePickerSection('Property Images', _images, false),
      const SizedBox(height: 24),
      _imagePickerSection('Ownership Proof', _proofImages, true),
    ],
  ));

  Widget _imagePickerSection(String title, List<XFile> files, bool isProof) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(title, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
      const SizedBox(height: 8),
      GestureDetector(
        onTap: () => _pickImages(isProof),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 20),
          decoration: BoxDecoration(
            color: const Color(0xFFF0F2F5),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFFDCA73E).withOpacity(0.4), style: BorderStyle.solid),
          ),
          child: Column(children: [
            const Icon(Icons.add_photo_alternate_outlined, size: 40, color: Color(0xFFDCA73E)),
            const SizedBox(height: 8),
            Text('Tap to select ${files.length > 0 ? '(${files.length} selected)' : 'images'}',
                style: const TextStyle(color: Color(0xFFDCA73E), fontWeight: FontWeight.w600)),
          ]),
        ),
      ),
      if (files.isNotEmpty) ...[
        const SizedBox(height: 12),
        SizedBox(
          height: 80,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: files.length,
            itemBuilder: (_, i) => Container(
              margin: const EdgeInsets.only(right: 8),
              width: 80, height: 80,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10),
                image: DecorationImage(
                  image: kIsWeb
                      ? NetworkImage(files[i].path)
                      : FileImage(File(files[i].path)) as ImageProvider,
                  fit: BoxFit.cover,
                ),
              ),
            ),
          ),
        ),
      ],
    ]);
  }

  Widget _selectionChip(String label, bool selected, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
        decoration: BoxDecoration(
          color: selected ? const Color(0xFFDCA73E) : const Color(0xFFF0F2F5),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Text(label, style: TextStyle(color: selected ? Colors.white : Colors.black87, fontWeight: FontWeight.w600)),
      ),
    );
  }

  Widget _buildNavBar() {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
      decoration: const BoxDecoration(color: Colors.white),
      child: Row(children: [
        if (_step > 0)
          Expanded(
            child: OutlinedButton(
              onPressed: () => setState(() => _step--),
              style: OutlinedButton.styleFrom(
                minimumSize: const Size(0, 54),
                side: const BorderSide(color: Color(0xFFDCA73E)),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              ),
              child: const Text('Back', style: TextStyle(color: Color(0xFFDCA73E), fontWeight: FontWeight.w600)),
            ),
          ),
        if (_step > 0) const SizedBox(width: 12),
        Expanded(
          flex: 2,
          child: ElevatedButton(
            onPressed: _loading ? null : () {
              if (_step < 3) {
                if (_formKey.currentState!.validate()) setState(() => _step++);
              } else {
                _submit();
              }
            },
            child: _loading
                ? const SizedBox(height: 22, width: 22, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5))
                : Text(_step == 3 ? 'Submit Listing' : 'Next'),
          ),
        ),
      ]),
    );
  }
}
