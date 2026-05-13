import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../models/rent_request_model.dart';
import '../../services/rent_request_service.dart';
import '../../services/payment_service.dart';

class RentRequestsScreen extends StatefulWidget {
  const RentRequestsScreen({super.key});

  @override
  State<RentRequestsScreen> createState() => _RentRequestsScreenState();
}

class _RentRequestsScreenState extends State<RentRequestsScreen>
    with SingleTickerProviderStateMixin {
  final _service = RentRequestService();
  final _paymentService = PaymentService();
  late TabController _tabCtrl;
  List<RentRequestModel> _sent = [];
  List<RentRequestModel> _received = [];
  bool _loading = true;
  final Set<String> _payingIds = {};

  @override
  void initState() {
    super.initState();
    _tabCtrl = TabController(length: 2, vsync: this);
    _loadRequests();
  }

  @override
  void dispose() {
    _tabCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadRequests() async {
    setState(() => _loading = true);
    try {
      final data = await _service.getRentRequests();
      setState(() {
        _sent = data['sent']!;
        _received = data['received']!;
      });
    } catch (_) {}
    setState(() => _loading = false);
  }

  Future<void> _acceptRequest(String id) async {
    try {
      await _service.acceptRentRequest(id);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Request accepted ✅'), backgroundColor: Colors.green));
        _loadRequests();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red));
      }
    }
  }

  Future<void> _rejectRequest(String id) async {
    try {
      await _service.rejectRentRequest(id);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Request rejected'), backgroundColor: Colors.orange));
        _loadRequests();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red));
      }
    }
  }

  Future<void> _cancelRequest(String id) async {
    try {
      await _service.cancelRentRequest(id);
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('Request cancelled')));
        _loadRequests();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red));
      }
    }
  }

  Future<void> _payNow(RentRequestModel req) async {
    setState(() => _payingIds.add(req.requestId));
    try {
      final url = await _paymentService.getPaymentLink(requestId: req.requestId);
      final uri = Uri.parse(url);
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      } else {
        throw Exception('Could not open payment page');
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Payment error: $e'), backgroundColor: Colors.red));
      }
    } finally {
      if (mounted) setState(() => _payingIds.remove(req.requestId));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        title: const Text('Rent Requests'),
        centerTitle: false,
        bottom: TabBar(
          controller: _tabCtrl,
          labelColor: const Color(0xFFDCA73E),
          unselectedLabelColor: Colors.grey,
          indicatorColor: const Color(0xFFDCA73E),
          tabs: [
            Tab(text: 'Sent (${_sent.length})'),
            Tab(text: 'Received (${_received.length})'),
          ],
        ),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator(color: Color(0xFFDCA73E)))
          : TabBarView(
              controller: _tabCtrl,
              children: [
                _buildList(_sent, isSent: true),
                _buildList(_received, isSent: false),
              ],
            ),
    );
  }

  Widget _buildList(List<RentRequestModel> items, {required bool isSent}) {
    if (items.isEmpty) {
      return Center(
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          Icon(Icons.assignment_outlined, size: 60, color: Colors.grey.shade300),
          const SizedBox(height: 12),
          Text('No ${isSent ? 'sent' : 'received'} requests',
              style: const TextStyle(color: Colors.grey, fontSize: 16)),
        ]),
      );
    }
    return RefreshIndicator(
      onRefresh: _loadRequests,
      color: const Color(0xFFDCA73E),
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: items.length,
        itemBuilder: (_, i) => _buildCard(items[i], isSent: isSent),
      ),
    );
  }

  Widget _buildCard(RentRequestModel req, {required bool isSent}) {
    final statusColor = {
      'PENDING': Colors.orange,
      'ACCEPTED': Colors.green,
      'REJECTED': Colors.red,
      'CANCELLED': Colors.grey,
      'PAID': Colors.blue,
    }[req.requestState] ?? Colors.grey;

    final isPaying = _payingIds.contains(req.requestId);

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.06), blurRadius: 10)],
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        // Property name + status
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Expanded(
            child: Text(
              req.propertyName ?? 'Property #${req.propertyId}',
              style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
                color: statusColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8)),
            child: Text(req.requestState,
                style: TextStyle(color: statusColor, fontWeight: FontWeight.w600, fontSize: 12)),
          ),
        ]),
        const SizedBox(height: 10),
        // Renter/owner info row
        if (!isSent && req.renterName != null)
          _infoRow(Icons.person_outline_rounded, 'Renter: ${req.renterName}'),
        // Date range
        _infoRow(Icons.calendar_today_outlined,
            '${req.checkInDate} → ${req.checkOutDate}'),
        const SizedBox(height: 4),
        // Price + type
        _infoRow(Icons.attach_money_rounded,
            '\$${req.totalPrice.toStringAsFixed(0)} • ${req.rentingType}'),

        // Action buttons
        if (!isSent && req.isPending) ...[ // Owner: accept/reject
          const SizedBox(height: 14),
          Row(children: [
            Expanded(
              child: OutlinedButton(
                onPressed: () => _rejectRequest(req.requestId),
                style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.red,
                    side: const BorderSide(color: Colors.red),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
                child: const Text('Reject'),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: ElevatedButton(
                onPressed: () => _acceptRequest(req.requestId),
                style: ElevatedButton.styleFrom(
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
                child: const Text('Accept'),
              ),
            ),
          ]),
        ],

        if (isSent && req.isPending) ...[ // Buyer: cancel while pending
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton(
              onPressed: () => _cancelRequest(req.requestId),
              style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.red,
                  side: const BorderSide(color: Colors.red),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
              child: const Text('Cancel Request'),
            ),
          ),
        ],

        if (isSent && req.isAccepted) ...[ // Buyer: pay now for accepted requests
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: isPaying ? null : () => _payNow(req),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
              icon: isPaying
                  ? const SizedBox(width: 18, height: 18,
                      child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                  : const Icon(Icons.payment_rounded, size: 18),
              label: Text(isPaying ? 'Opening payment...' : 'Pay Now • \$${req.totalPrice.toStringAsFixed(0)}'),
            ),
          ),
        ],
      ]),
    );
  }

  Widget _infoRow(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(children: [
        Icon(icon, size: 14, color: const Color(0xFFDCA73E)),
        const SizedBox(width: 6),
        Expanded(
          child: Text(text,
              style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
              maxLines: 1,
              overflow: TextOverflow.ellipsis),
        ),
      ]),
    );
  }
}
