import 'package:flutter/material.dart';
import '../../models/purchase_request_model.dart';
import '../../services/purchase_request_service.dart';

class PurchaseRequestsScreen extends StatefulWidget {
  const PurchaseRequestsScreen({super.key});

  @override
  State<PurchaseRequestsScreen> createState() => _PurchaseRequestsScreenState();
}

class _PurchaseRequestsScreenState extends State<PurchaseRequestsScreen>
    with SingleTickerProviderStateMixin {
  final _service = PurchaseRequestService();
  late TabController _tabCtrl;
  List<PurchaseRequestModel> _mine = [];
  List<PurchaseRequestModel> _received = [];
  bool _loading = true;
  final Set<String> _markingAsSold = {};

  @override
  void initState() {
    super.initState();
    _tabCtrl = TabController(length: 2, vsync: this);
    _load();
  }

  @override
  void dispose() {
    _tabCtrl.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final m = await _service.getMyRequests();
      final r = await _service.getReceivedRequests();
      if (mounted) setState(() { _mine = m; _received = r; });
    } catch (_) {}
    if (mounted) setState(() => _loading = false);
  }

  Future<void> _update(String id, String status) async {
    try {
      await _service.updateRequestStatus(id, status: status);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text('Request $status'),
          backgroundColor: status == 'ACCEPTED' ? Colors.green : Colors.orange,
        ));
        _load();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red));
      }
    }
  }

  Future<void> _cancel(String id) async {
    try {
      await _service.cancelRequest(id);
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('Request cancelled')));
        _load();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red));
      }
    }
  }

  Future<void> _markAsSold(PurchaseRequestModel req) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Mark as Sold', style: TextStyle(fontWeight: FontWeight.w700)),
        content: Text(
          'Mark "${req.propertyName ?? 'this property'}" as sold? '
          'This will finalize the sale and close all other pending requests.',
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancel', style: TextStyle(color: Colors.grey))),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF0F3460),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Mark as Sold'),
          ),
        ],
      ),
    );

    if (confirm != true || !mounted) return;

    setState(() => _markingAsSold.add(req.requestId));
    try {
      await _service.markPropertyAsSold(req.propertyId);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Property marked as sold 🎉'),
          backgroundColor: Colors.green,
        ));
        _load();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red));
      }
    } finally {
      if (mounted) setState(() => _markingAsSold.remove(req.requestId));
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: const Color(0xFFF8F9FA),
        appBar: AppBar(
          title: const Text('Purchase Requests'),
          centerTitle: false,
          bottom: TabBar(
            controller: _tabCtrl,
            labelColor: const Color(0xFFDCA73E),
            unselectedLabelColor: Colors.grey,
            indicatorColor: const Color(0xFFDCA73E),
            tabs: [
              Tab(text: 'My Requests (${_mine.length})'),
              Tab(text: 'Received (${_received.length})'),
            ],
          ),
        ),
        body: _loading
            ? const Center(child: CircularProgressIndicator(color: Color(0xFFDCA73E)))
            : TabBarView(
                controller: _tabCtrl,
                children: [
                  _buildList(_mine, isMine: true),
                  _buildList(_received, isMine: false),
                ],
              ),
      );

  Widget _buildList(List<PurchaseRequestModel> items, {required bool isMine}) {
    if (items.isEmpty) {
      return Center(
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          Icon(Icons.shopping_bag_outlined, size: 60, color: Colors.grey.shade300),
          const SizedBox(height: 12),
          Text(
            isMine ? 'No purchase requests sent' : 'No purchase requests received',
            style: const TextStyle(color: Colors.grey, fontSize: 16),
          ),
        ]),
      );
    }
    return RefreshIndicator(
      onRefresh: _load,
      color: const Color(0xFFDCA73E),
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: items.length,
        itemBuilder: (_, i) => _buildCard(items[i], isMine: isMine),
      ),
    );
  }

  Widget _buildCard(PurchaseRequestModel req, {required bool isMine}) {
    final statusColor = {
      'PENDING': Colors.orange,
      'ACCEPTED': Colors.green,
      'REJECTED': Colors.red,
      'CANCELLED': Colors.grey,
    }[req.status] ?? Colors.grey;

    final isMarkingSold = _markingAsSold.contains(req.requestId);

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.06), blurRadius: 10)],
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        // Property name + status badge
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
            child: Text(req.status,
                style: TextStyle(color: statusColor, fontWeight: FontWeight.w600, fontSize: 12)),
          ),
        ]),

        const SizedBox(height: 10),

        // Buyer/Seller info
        if (!isMine && req.buyerName != null)
          _infoRow(Icons.person_outline_rounded, 'Buyer: ${req.buyerName}'),

        if (isMine && req.ownerName != null)
          _infoRow(Icons.person_outline_rounded, 'Owner: ${req.ownerName}'),

        // Message
        if (req.message != null && req.message!.isNotEmpty) ...[
          const SizedBox(height: 6),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: const Color(0xFFF8F9FA),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: Colors.grey.shade200),
            ),
            child: Text(
              '"${req.message}"',
              style: TextStyle(
                  color: Colors.grey.shade700,
                  fontSize: 13,
                  fontStyle: FontStyle.italic),
            ),
          ),
        ],

        // Unlocked contact info
        if (req.contactUnlocked && req.buyerEmail != null) ...[
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.green.withOpacity(0.05),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: Colors.green.withOpacity(0.2)),
            ),
            child: Row(children: [
              const Icon(Icons.lock_open_rounded, size: 14, color: Colors.green),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  'Contact unlocked: ${req.buyerEmail}',
                  style: const TextStyle(color: Colors.green, fontSize: 13, fontWeight: FontWeight.w600),
                ),
              ),
            ]),
          ),
        ],

        // ─── Action buttons ───

        // Seller: accept/reject pending
        if (!isMine && req.isPending) ...[
          const SizedBox(height: 14),
          Row(children: [
            Expanded(
              child: OutlinedButton(
                onPressed: () => _update(req.requestId, 'REJECTED'),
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
                onPressed: () => _update(req.requestId, 'ACCEPTED'),
                style: ElevatedButton.styleFrom(
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
                child: const Text('Accept'),
              ),
            ),
          ]),
        ],

        // Seller: mark as sold for accepted requests
        if (!isMine && req.isAccepted) ...[
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: isMarkingSold ? null : () => _markAsSold(req),
              style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF0F3460),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
              icon: isMarkingSold
                  ? const SizedBox(
                      width: 18, height: 18,
                      child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                  : const Icon(Icons.sell_rounded, size: 18),
              label: Text(isMarkingSold ? 'Processing...' : 'Mark as Sold'),
            ),
          ),
        ],

        // Buyer: cancel pending
        if (isMine && req.isPending) ...[
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton(
              onPressed: () => _cancel(req.requestId),
              style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.red,
                  side: const BorderSide(color: Colors.red),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
              child: const Text('Cancel Request'),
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
