import 'package:flutter/material.dart';
import '../../models/notification_model.dart';
import '../../services/notification_service.dart';
import '../../utils/date_helpers.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  final _service = NotificationService();
  List<NotificationModel> _notifications = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final data = await _service.getNotifications();
      setState(() => _notifications = data);
    } catch (_) {}
    setState(() => _loading = false);
  }

  Future<void> _markViewed(NotificationModel n) async {
    if (n.viewed) return;
    await _service.markAsViewed(n.notificationId);
    _load();
  }

  IconData _iconForType(String type) {
    switch (type) {
      case 'RENT_REQUEST': return Icons.home_outlined;
      case 'RENT_REQUEST_ACCEPTED': return Icons.check_circle_outline;
      case 'RENT_REQUEST_REJECTED': return Icons.cancel_outlined;
      case 'RENT_REQUEST_CANCELLED': return Icons.remove_circle_outline;
      case 'PAYMENT_SUCCESS': return Icons.payment_outlined;
      default: return Icons.notifications_outlined;
    }
  }

  Color _colorForType(String type) {
    switch (type) {
      case 'RENT_REQUEST': return const Color(0xFFDCA73E);
      case 'RENT_REQUEST_ACCEPTED': return Colors.green;
      case 'RENT_REQUEST_REJECTED': return Colors.red;
      case 'PAYMENT_SUCCESS': return Colors.blue;
      default: return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    final unread = _notifications.where((n) => !n.viewed).length;

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        title: const Text('Notifications'),
        centerTitle: false,
        actions: [
          if (unread > 0)
            Padding(
              padding: const EdgeInsets.only(right: 16),
              child: Center(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: const Color(0xFFDCA73E).withOpacity(0.15),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text('$unread unread',
                      style: const TextStyle(color: Color(0xFFDCA73E), fontWeight: FontWeight.w600, fontSize: 13)),
                ),
              ),
            ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator(color: Color(0xFFDCA73E)))
          : _notifications.isEmpty
              ? Center(
                  child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                    Icon(Icons.notifications_off_outlined, size: 70, color: Colors.grey.shade300),
                    const SizedBox(height: 16),
                    const Text('No notifications yet', style: TextStyle(color: Colors.grey, fontSize: 16)),
                  ]),
                )
              : RefreshIndicator(
                  onRefresh: _load,
                  color: const Color(0xFFDCA73E),
                  child: ListView.separated(
                    itemCount: _notifications.length,
                    separatorBuilder: (_, __) => const Divider(height: 1, indent: 72),
                    itemBuilder: (_, i) => _buildTile(_notifications[i]),
                  ),
                ),
    );
  }

  Widget _buildTile(NotificationModel n) {
    final color = _colorForType(n.eventType);
    return InkWell(
      onTap: () => _markViewed(n),
      child: Container(
        color: n.viewed ? Colors.transparent : const Color(0xFFDCA73E).withOpacity(0.04),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Container(
            width: 44, height: 44,
            decoration: BoxDecoration(color: color.withOpacity(0.1), shape: BoxShape.circle),
            child: Icon(_iconForType(n.eventType), color: color, size: 22),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                Expanded(
                  child: Text(n.title,
                      style: TextStyle(fontWeight: n.viewed ? FontWeight.w500 : FontWeight.w700, fontSize: 14),
                      maxLines: 1, overflow: TextOverflow.ellipsis),
                ),
                if (!n.viewed)
                  Container(width: 8, height: 8, decoration: const BoxDecoration(color: Color(0xFFDCA73E), shape: BoxShape.circle)),
              ]),
              if (n.body != null && n.body!.isNotEmpty) ...[
                const SizedBox(height: 4),
                Text(n.body!, style: TextStyle(color: Colors.grey.shade600, fontSize: 13, height: 1.4), maxLines: 2, overflow: TextOverflow.ellipsis),
              ],
              if (n.createdAt != null) ...[
                const SizedBox(height: 6),
                Text(DateHelpers.timeAgo(n.createdAt!), style: TextStyle(color: Colors.grey.shade400, fontSize: 12)),
              ],
            ]),
          ),
        ]),
      ),
    );
  }
}
