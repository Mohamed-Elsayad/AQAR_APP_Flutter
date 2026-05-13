import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/property_provider.dart';
import '../../models/property_model.dart';
import '../../services/property_service.dart';
import '../../config/app_config.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'add_property_screen.dart';
import 'property_detail_screen.dart';

class MyPropertiesScreen extends StatefulWidget {
  const MyPropertiesScreen({super.key});

  @override
  State<MyPropertiesScreen> createState() => _MyPropertiesScreenState();
}

class _MyPropertiesScreenState extends State<MyPropertiesScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<PropertyProvider>().fetchMyProperties();
    });
  }

  // Capture provider before async gap to satisfy analyzer
  Future<void> _navigateToAdd() async {
    final provider = context.read<PropertyProvider>();
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const AddPropertyScreen()),
    );
    if (mounted) provider.fetchMyProperties();
  }

  Future<void> _delete(PropertyModel p) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Delete Property', style: TextStyle(fontWeight: FontWeight.w700)),
        content: Text('Are you sure you want to delete "${p.propertyName}"? This cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel', style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirm == true && mounted) {
      // Capture before potential async gap
      final provider = context.read<PropertyProvider>();
      final messenger = ScaffoldMessenger.of(context);
      final ok = await provider.deleteProperty(p.propertyId);
      messenger.showSnackBar(SnackBar(
        content: Text(ok ? 'Property deleted ✅' : 'Failed to delete'),
        backgroundColor: ok ? Colors.green : Colors.red,
      ));
    }
  }

  void _showEditSheet(PropertyModel p) {
    final nameCtrl = TextEditingController(text: p.propertyName);
    final descCtrl = TextEditingController(text: p.propertyDesc);
    final locationCtrl = TextEditingController(text: p.location);
    final priceCtrl = TextEditingController(text: p.priceValue.toStringAsFixed(0));
    final sizeCtrl = TextEditingController(text: p.size);
    final service = PropertyService();
    bool saving = false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setS) => Padding(
          padding: EdgeInsets.fromLTRB(24, 24, 24, MediaQuery.of(ctx).viewInsets.bottom + 24),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(children: [
                  const Text('Edit Property', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
                  const Spacer(),
                  IconButton(onPressed: () => Navigator.pop(ctx), icon: const Icon(Icons.close_rounded)),
                ]),
                const SizedBox(height: 16),
                TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'Property Name', prefixIcon: Icon(Icons.home_outlined))),
                const SizedBox(height: 14),
                TextField(controller: descCtrl, maxLines: 3, decoration: const InputDecoration(labelText: 'Description')),
                const SizedBox(height: 14),
                TextField(controller: locationCtrl, decoration: const InputDecoration(labelText: 'Location', prefixIcon: Icon(Icons.location_on_outlined))),
                const SizedBox(height: 14),
                Row(children: [
                  Expanded(child: TextField(controller: priceCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Price', prefixIcon: Icon(Icons.attach_money_rounded)))),
                  const SizedBox(width: 12),
                  Expanded(child: TextField(controller: sizeCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Size (m²)', prefixIcon: Icon(Icons.straighten_rounded)))),
                ]),
                const SizedBox(height: 24),
                ElevatedButton(
                  onPressed: saving ? null : () async {
                    setS(() => saving = true);
                    // Capture messenger & provider before await
                    final messenger = ScaffoldMessenger.of(context);
                    final provider = context.read<PropertyProvider>();
                    final nav = Navigator.of(ctx);
                    try {
                      await service.editPropertyInfo(
                        p.propertyId,
                        propertyName: nameCtrl.text.trim(),
                        propertyDesc: descCtrl.text.trim(),
                        location: locationCtrl.text.trim(),
                        pricePerDay: double.tryParse(priceCtrl.text),
                        size: sizeCtrl.text.trim(),
                      );
                      if (ctx.mounted) {
                        nav.pop();
                        provider.fetchMyProperties();
                        messenger.showSnackBar(const SnackBar(content: Text('Property updated ✅'), backgroundColor: Colors.green));
                      }
                    } catch (e) {
                      setS(() => saving = false);
                      if (ctx.mounted) {
                        messenger.showSnackBar(SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red));
                      }
                    }
                  },
                  child: saving
                      ? const SizedBox(height: 22, width: 22, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5))
                      : const Text('Save Changes'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<PropertyProvider>();

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        title: const Text('My Properties'),
        centerTitle: false,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: TextButton.icon(
              onPressed: _navigateToAdd,
              icon: const Icon(Icons.add_rounded, color: Color(0xFFDCA73E)),
              label: const Text('Add', style: TextStyle(color: Color(0xFFDCA73E), fontWeight: FontWeight.w700)),
            ),
          ),
        ],
      ),
      body: provider.myPropsLoading
          ? const Center(child: CircularProgressIndicator(color: Color(0xFFDCA73E)))
          : provider.myProperties.isEmpty
              ? _buildEmpty()
              : RefreshIndicator(
                  onRefresh: () => context.read<PropertyProvider>().fetchMyProperties(),
                  color: const Color(0xFFDCA73E),
                  child: ListView.builder(
                    padding: const EdgeInsets.all(20),
                    itemCount: provider.myProperties.length,
                    itemBuilder: (_, i) => _buildPropertyCard(provider.myProperties[i]),
                  ),
                ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _navigateToAdd,
        backgroundColor: const Color(0xFFDCA73E),
        icon: const Icon(Icons.add_home_rounded, color: Colors.white),
        label: const Text('List Property', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
      ),
    );
  }

  Widget _buildEmpty() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 100, height: 100,
              decoration: BoxDecoration(
                color: const Color(0xFFDCA73E).withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.home_work_outlined, size: 50, color: Color(0xFFDCA73E)),
            ),
            const SizedBox(height: 20),
            const Text('No properties yet', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: Color(0xFF1A1A2E))),
            const SizedBox(height: 8),
            Text('List your first property and start earning', textAlign: TextAlign.center, style: TextStyle(color: Colors.grey.shade500, fontSize: 14)),
            const SizedBox(height: 28),
            ElevatedButton.icon(
              onPressed: _navigateToAdd,
              icon: const Icon(Icons.add_rounded),
              label: const Text('List a Property'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPropertyCard(PropertyModel p) {
    final listingStatusColor = {
      'active': Colors.green,
      'under_negotiation': Colors.orange,
      'sold': Colors.grey,
      'inactive': Colors.red,
    }[p.listingStatus ?? 'active'] ?? Colors.green;

    final listingStatusLabel = {
      'active': 'Active',
      'under_negotiation': 'Under Negotiation',
      'sold': 'Sold',
      'inactive': 'Inactive',
    }[p.listingStatus ?? 'active'] ?? 'Active';

    return GestureDetector(
      onTap: () => Navigator.push(context,
          MaterialPageRoute(builder: (_) => PropertyDetailScreen(propertyId: p.propertyId, property: p))),
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.06), blurRadius: 16, offset: const Offset(0, 4))],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
              child: Stack(
                children: [
                  SizedBox(
                    height: 160, width: double.infinity,
                    child: p.firstImage != null
                        ? CachedNetworkImage(imageUrl: AppConfig.imageUrl(p.firstImage!), fit: BoxFit.cover,
                            errorWidget: (_, __, ___) => _placeholder())
                        : _placeholder(),
                  ),
                  Positioned(
                    top: 10, left: 10,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                          color: p.isForSale ? const Color(0xFF0F3460) : const Color(0xFFDCA73E),
                          borderRadius: BorderRadius.circular(8)),
                      child: Text(p.isForSale ? 'For Sale' : 'For Rent',
                          style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w600)),
                    ),
                  ),
                  Positioned(
                    top: 10, right: 10,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
                      decoration: BoxDecoration(
                          color: p.isVerified ? Colors.green.shade600 : Colors.orange,
                          borderRadius: BorderRadius.circular(8)),
                      child: Row(mainAxisSize: MainAxisSize.min, children: [
                        Icon(p.isVerified ? Icons.verified_rounded : Icons.pending_rounded, color: Colors.white, size: 12),
                        const SizedBox(width: 4),
                        Text(p.isVerified ? 'Verified' : 'Pending',
                            style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w600)),
                      ]),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(14),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(p.propertyName,
                          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: Color(0xFF1A1A2E)),
                          maxLines: 1, overflow: TextOverflow.ellipsis),
                      const SizedBox(height: 4),
                      Row(children: [
                        const Icon(Icons.location_on_outlined, size: 13, color: Color(0xFFDCA73E)),
                        const SizedBox(width: 3),
                        Expanded(child: Text(p.location,
                            style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
                            maxLines: 1, overflow: TextOverflow.ellipsis)),
                      ]),
                    ]),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: listingStatusColor.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: listingStatusColor.withValues(alpha: 0.3)),
                    ),
                    child: Text(listingStatusLabel,
                        style: TextStyle(color: listingStatusColor, fontWeight: FontWeight.w600, fontSize: 11)),
                  ),
                ]),
                const SizedBox(height: 12),
                Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                  Text(p.displayPrice,
                      style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: Color(0xFFDCA73E))),
                  Row(children: [
                    _actionButton(icon: Icons.edit_outlined, color: const Color(0xFF0F3460), onTap: () => _showEditSheet(p)),
                    const SizedBox(width: 8),
                    _actionButton(icon: Icons.delete_outline_rounded, color: Colors.red, onTap: () => _delete(p)),
                  ]),
                ]),
              ]),
            ),
          ],
        ),
      ),
    );
  }

  Widget _actionButton({required IconData icon, required Color color, required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 36, height: 36,
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: color.withValues(alpha: 0.2)),
        ),
        child: Icon(icon, color: color, size: 18),
      ),
    );
  }

  Widget _placeholder() {
    return Container(color: const Color(0xFFF0F2F5),
        child: const Center(child: Icon(Icons.home_work_outlined, size: 50, color: Color(0xFFDCA73E))));
  }
}
