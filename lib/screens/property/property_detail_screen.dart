import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:provider/provider.dart';
import '../../models/property_model.dart';
import '../../config/app_config.dart';
import '../../providers/auth_provider.dart';
import '../../providers/property_provider.dart';
import '../../services/rent_request_service.dart';
import '../../services/purchase_request_service.dart';
import '../../utils/date_helpers.dart';
import '../auth/login_screen.dart';

class PropertyDetailScreen extends StatefulWidget {
  final int propertyId;
  final PropertyModel? property;

  const PropertyDetailScreen({super.key, required this.propertyId, this.property});

  @override
  State<PropertyDetailScreen> createState() => _PropertyDetailScreenState();
}

class _PropertyDetailScreenState extends State<PropertyDetailScreen> {
  int _currentImageIndex = 0;
  final PageController _pageCtrl = PageController();
  final _rentService = RentRequestService();
  final _purchaseService = PurchaseRequestService();

  @override
  void dispose() {
    _pageCtrl.dispose();
    super.dispose();
  }

  void _showRentBottomSheet() {
    DateTime? checkIn;
    DateTime? checkOut;
    String rentType = 'DAY';
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setS) => Padding(
          padding: EdgeInsets.fromLTRB(24, 24, 24, MediaQuery.of(ctx).viewInsets.bottom + 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Book Property', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
              const SizedBox(height: 20),
              // Rent type
              Row(children: [
                _typeChip('DAY', rentType, (v) => setS(() => rentType = v)),
                const SizedBox(width: 12),
                _typeChip('MONTH', rentType, (v) => setS(() => rentType = v)),
              ]),
              const SizedBox(height: 20),
              _datePicker('Check In', checkIn, (d) => setS(() => checkIn = d)),
              const SizedBox(height: 12),
              _datePicker('Check Out', checkOut, (d) => setS(() => checkOut = d)),
              const SizedBox(height: 24),
              if (checkIn != null && checkOut != null)
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(color: const Color(0xFFDCA73E).withOpacity(0.1), borderRadius: BorderRadius.circular(12)),
                  child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                    const Text('Estimated Total:', style: TextStyle(fontWeight: FontWeight.w600)),
                    Text(
                      '\$${_calcPrice(widget.property!, checkIn!, checkOut!, rentType).toStringAsFixed(0)}',
                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: Color(0xFFDCA73E)),
                    ),
                  ]),
                ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: () async {
                  if (checkIn == null || checkOut == null) {
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Select check-in and check-out dates')));
                    return;
                  }
                  try {
                    await _rentService.createRentRequest(
                      propertyId: widget.propertyId,
                      checkInDate: DateHelpers.formatDate(checkIn!),
                      checkOutDate: DateHelpers.formatDate(checkOut!),
                      rentingType: rentType,
                    );
                    if (ctx.mounted) {
                      Navigator.pop(ctx);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Rent request sent! ✅'), backgroundColor: Colors.green),
                      );
                    }
                  } catch (e) {
                    if (ctx.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red));
                    }
                  }
                },
                child: const Text('Send Rent Request'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showBuyBottomSheet() {
    final msgCtrl = TextEditingController();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) => Padding(
        padding: EdgeInsets.fromLTRB(24, 24, 24, MediaQuery.of(ctx).viewInsets.bottom + 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Send Purchase Request', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
            const SizedBox(height: 8),
            Text('Your contact info will be shared with the seller upon acceptance.', style: TextStyle(color: Colors.grey.shade600, fontSize: 13)),
            const SizedBox(height: 20),
            TextField(
              controller: msgCtrl,
              maxLines: 3,
              decoration: const InputDecoration(labelText: 'Message (optional)', hintText: 'e.g. I\'m interested in this property...'),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF0F3460)),
              onPressed: () async {
                try {
                  await _purchaseService.sendPurchaseRequest(
                    propertyId: widget.propertyId,
                    message: msgCtrl.text.isNotEmpty ? msgCtrl.text : null,
                  );
                  if (ctx.mounted) {
                    Navigator.pop(ctx);
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Purchase request sent! ✅'), backgroundColor: Colors.green));
                  }
                } catch (e) {
                  if (ctx.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red));
                }
              },
              child: const Text('Send Request'),
            ),
          ],
        ),
      ),
    );
  }

  double _calcPrice(PropertyModel p, DateTime checkIn, DateTime checkOut, String type) {
    final days = checkOut.difference(checkIn).inDays;
    if (type == 'MONTH') return p.priceValue;
    return p.pricePerDay * days;
  }

  Widget _typeChip(String value, String selected, Function(String) onTap) {
    final isSelected = value == selected;
    return GestureDetector(
      onTap: () => onTap(value),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFFDCA73E) : const Color(0xFFF0F2F5),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Text(value, style: TextStyle(color: isSelected ? Colors.white : Colors.black, fontWeight: FontWeight.w600)),
      ),
    );
  }

  Widget _datePicker(String label, DateTime? value, Function(DateTime) onPicked) {
    return GestureDetector(
      onTap: () async {
        final picked = await showDatePicker(
          context: context,
          initialDate: DateTime.now().add(const Duration(days: 1)),
          firstDate: DateTime.now(),
          lastDate: DateTime.now().add(const Duration(days: 365)),
        );
        if (picked != null) onPicked(picked);
      },
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(color: const Color(0xFFF0F2F5), borderRadius: BorderRadius.circular(12)),
        child: Row(children: [
          const Icon(Icons.calendar_today_outlined, size: 18, color: Color(0xFFDCA73E)),
          const SizedBox(width: 10),
          Text(value != null ? '$label: ${DateHelpers.formatDisplay(value)}' : 'Select $label',
              style: TextStyle(color: value != null ? const Color(0xFF1A1A2E) : Colors.grey, fontWeight: FontWeight.w500)),
        ]),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final property = widget.property;
    final auth = context.watch<AuthProvider>();
    final propProvider = context.watch<PropertyProvider>();
    final isFav = propProvider.isFavorite(widget.propertyId);

    if (property == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      body: CustomScrollView(
        slivers: [
          // Image carousel app bar
          SliverAppBar(
            expandedHeight: 300,
            pinned: true,
            backgroundColor: Colors.white,
            leading: Container(
              margin: const EdgeInsets.all(8),
              decoration: BoxDecoration(color: Colors.white.withOpacity(0.9), shape: BoxShape.circle),
              child: const BackButton(color: Color(0xFF1A1A2E)),
            ),
            actions: [
              Container(
                margin: const EdgeInsets.all(8),
                decoration: BoxDecoration(color: Colors.white.withOpacity(0.9), shape: BoxShape.circle),
                child: IconButton(
                  icon: Icon(isFav ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                      color: isFav ? Colors.red : const Color(0xFF1A1A2E)),
                  onPressed: () {
                    if (!auth.isLoggedIn) {
                      Navigator.push(context, MaterialPageRoute(builder: (_) => const LoginScreen()));
                      return;
                    }
                    propProvider.toggleFavorite(property.propertyId);
                  },
                ),
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: Stack(
                children: [
                  property.images.isNotEmpty
                      ? PageView.builder(
                          controller: _pageCtrl,
                          itemCount: property.images.length,
                          onPageChanged: (i) => setState(() => _currentImageIndex = i),
                          itemBuilder: (_, i) => CachedNetworkImage(
                            imageUrl: AppConfig.imageUrl(property.images[i]),
                            fit: BoxFit.cover,
                            errorWidget: (_, __, ___) => Container(color: const Color(0xFFF0F2F5), child: const Icon(Icons.home_work_outlined, size: 60, color: Color(0xFFDCA73E))),
                          ),
                        )
                      : Container(color: const Color(0xFFF0F2F5), child: const Icon(Icons.home_work_outlined, size: 80, color: Color(0xFFDCA73E))),
                  if (property.images.length > 1)
                    Positioned(
                      bottom: 12,
                      left: 0, right: 0,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: List.generate(property.images.length, (i) => AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          margin: const EdgeInsets.symmetric(horizontal: 3),
                          width: _currentImageIndex == i ? 20 : 6,
                          height: 6,
                          decoration: BoxDecoration(
                            color: _currentImageIndex == i ? const Color(0xFFDCA73E) : Colors.white.withOpacity(0.6),
                            borderRadius: BorderRadius.circular(3),
                          ),
                        )),
                      ),
                    ),
                ],
              ),
            ),
          ),

          SliverToBoxAdapter(
            child: Container(
              decoration: const BoxDecoration(color: Colors.white, borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                        decoration: BoxDecoration(
                          color: property.isForSale ? const Color(0xFF0F3460) : const Color(0xFFDCA73E),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(property.isForSale ? 'For Sale' : 'For Rent',
                            style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600)),
                      ),
                      if (property.isVerified) ...[
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                          decoration: BoxDecoration(color: Colors.green.shade600, borderRadius: BorderRadius.circular(8)),
                          child: const Row(
                            children: [
                              Icon(Icons.verified_rounded, color: Colors.white, size: 12),
                              SizedBox(width: 4),
                              Text('Verified', style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600)),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(property.propertyName,
                      style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: Color(0xFF1A1A2E))),
                  const SizedBox(height: 8),
                  Row(children: [
                    const Icon(Icons.location_on_outlined, size: 16, color: Color(0xFFDCA73E)),
                    const SizedBox(width: 4),
                    Expanded(child: Text(property.location, style: TextStyle(color: Colors.grey.shade600, fontSize: 14))),
                  ]),
                  const SizedBox(height: 16),
                  Text(property.displayPrice,
                      style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w900, color: Color(0xFFDCA73E))),
                  const SizedBox(height: 20),

                  // Amenities row
                  Row(children: [
                    _amenityBox(Icons.bed_outlined, '${property.bedroomsNo}', 'Bedrooms'),
                    _amenityBox(Icons.bathtub_outlined, '${property.bathroomsNo}', 'Bathrooms'),
                    _amenityBox(Icons.straighten_rounded, property.size, 'Size m²'),
                    _amenityBox(Icons.chair_outlined, property.isFurnished ? 'Yes' : 'No', 'Furnished'),
                  ]),
                  const SizedBox(height: 24),

                  // Description
                  const Text('Description', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: Color(0xFF1A1A2E))),
                  const SizedBox(height: 8),
                  Text(property.propertyDesc, style: TextStyle(color: Colors.grey.shade700, fontSize: 14, height: 1.6)),
                  const SizedBox(height: 24),

                  // Owner info
                  if (property.ownerFirstName != null) ...[
                    const Text('Owner', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: Color(0xFF1A1A2E))),
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF8F9FA),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: Colors.grey.shade200),
                      ),
                      child: Row(children: [
                        CircleAvatar(
                          radius: 24,
                          backgroundColor: const Color(0xFFDCA73E),
                          child: Text(
                            (property.ownerFirstName ?? 'U')[0].toUpperCase(),
                            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 18),
                          ),
                        ),
                        const SizedBox(width: 14),
                        Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text(property.ownerName, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15)),
                          if (property.ownerEmail != null)
                            Text(property.ownerEmail!, style: TextStyle(color: Colors.grey.shade600, fontSize: 13)),
                        ]),
                      ]),
                    ),
                    const SizedBox(height: 100),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: auth.isLoggedIn
          ? Container(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.08), blurRadius: 20, offset: const Offset(0, -4))],
              ),
              child: Row(children: [
                if (property.isForRent)
                  Expanded(
                    child: ElevatedButton(
                      onPressed: _showRentBottomSheet,
                      child: const Text('Book Now'),
                    ),
                  ),
                if (property.isForRent && property.isForSale) const SizedBox(width: 12),
                if (property.isForSale)
                  Expanded(
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF0F3460)),
                      onPressed: _showBuyBottomSheet,
                      child: const Text('Buy Now'),
                    ),
                  ),
              ]),
            )
          : null,
    );
  }

  Widget _amenityBox(IconData icon, String value, String label) {
    return Expanded(
      child: Container(
        margin: const EdgeInsets.only(right: 8),
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: const Color(0xFFF8F9FA),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: Colors.grey.shade200),
        ),
        child: Column(children: [
          Icon(icon, color: const Color(0xFFDCA73E), size: 22),
          const SizedBox(height: 6),
          Text(value, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
          Text(label, style: TextStyle(color: Colors.grey.shade600, fontSize: 11)),
        ]),
      ),
    );
  }
}
