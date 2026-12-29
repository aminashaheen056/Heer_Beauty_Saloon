import 'package:flutter/material.dart';

import '../../models/gallery_offer_notification_models.dart';
import '../../services/notification_repository.dart';
import '../../utils/formatters.dart';
import '../admin_theme.dart';

class NotificationHistoryScreen extends StatefulWidget {
  const NotificationHistoryScreen({super.key});

  @override
  State<NotificationHistoryScreen> createState() =>
      _NotificationHistoryScreenState();
}

class _NotificationHistoryScreenState extends State<NotificationHistoryScreen> {
  static const audiences = ['All Customers', 'Package Holders', 'Staff'];

  String _filter = 'All';

  Future<void> _send() async {
    final formKey = GlobalKey<FormState>();
    final title = TextEditingController();
    final message = TextEditingController();
    String audience = audiences.first;
    String category = 'General';

    final ok = await AdminUi.formDialog(
      context,
      title: 'Send Notification',
      formKey: formKey,
      confirmText: 'Send',
      fields: (setState) => Column(
        children: [
          AdminUi.dropdown<String>(
            value: audience,
            items: audiences,
            label: 'Send to',
            icon: Icons.groups_outlined,
            onChanged: (v) => setState(() => audience = v ?? audience),
          ),
          AdminUi.dropdown<String>(
            value: category,
            items: const ['General', 'Offers', 'Appointment', 'Package', 'Payment'],
            label: 'Category',
            icon: Icons.label_outline,
            onChanged: (v) => setState(() => category = v ?? category),
          ),
          AdminUi.field(
            title,
            'Title',
            icon: Icons.title,
            validator: AdminUi.validateRequired,
          ),
          AdminUi.field(
            message,
            'Message',
            icon: Icons.message_outlined,
            maxLines: 4,
            validator: AdminUi.validateRequired,
          ),
        ],
      ),
    );

    if (!ok) return;
    final res = await NotificationRepository.instance.sendNotification(
      title: title.text.trim(),
      message: message.text.trim(),
      audience: audience,
      category: category,
    );
    if (!mounted) return;
    AdminUi.snack(
      context,
      res.success
          ? 'Notification sent to $audience'
          : (res.errorMessage ?? 'Could not send notification'),
      isError: !res.success,
    );
  }

  Future<void> _delete(AppNotificationModel n) async {
    final ok = await AdminUi.confirm(
      context,
      title: 'Delete notification?',
      message: 'Remove "${n.title}" from the history?',
      confirmText: 'Delete',
      danger: true,
    );
    if (!ok) return;
    await NotificationRepository.instance.deleteNotification(n.id);
  }

  IconData _iconFor(AppNotificationModel n) {
    final t = '${n.title} ${n.category}'.toLowerCase();
    if (t.contains('refund')) return Icons.assignment_return_outlined;
    if (t.contains('appointment')) return Icons.event_note;
    if (t.contains('offer')) return Icons.local_offer_outlined;
    if (t.contains('package')) return Icons.card_giftcard;
    return Icons.notifications_none;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AdminColors.cream,
      appBar: AdminUi.appBar('Notifications'),
      floatingActionButton:
          AdminUi.fab('Send New', Icons.send_outlined, _send),
      body: StreamBuilder<List<AppNotificationModel>>(
        stream: NotificationRepository.instance.streamAllNotifications(),
        builder: (context, snap) {
          final all = snap.data ?? const [];
          final list = all.where((n) {
            if (_filter == 'All') return true;
            if (_filter == 'Individual') return n.audience == 'Individual';
            return n.audience == _filter;
          }).toList();

          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                child: AdminUi.filterChips(
                  ['All', ...audiences, 'Individual'],
                  _filter,
                  (v) => setState(() => _filter = v),
                ),
              ),
              Expanded(
                child: (snap.connectionState == ConnectionState.waiting &&
                        !snap.hasData)
                    ? const Center(
                        child: CircularProgressIndicator(
                          color: AdminColors.blushPink,
                        ),
                      )
                    : list.isEmpty
                        ? AdminUi.emptyState(
                            'No notifications sent yet.',
                            icon: Icons.notifications_off_outlined,
                          )
                        : ListView.builder(
                            padding: const EdgeInsets.fromLTRB(16, 6, 16, 90),
                            itemCount: list.length,
                            itemBuilder: (context, i) {
                              final n = list[i];
                              final toLabel = n.targetUserName.isNotEmpty
                                  ? n.targetUserName
                                  : n.audience;
                              return AdminUi.card(
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Container(
                                      width: 42,
                                      height: 42,
                                      decoration: BoxDecoration(
                                        color: AdminColors.blushPink
                                            .withValues(alpha: 0.2),
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: Icon(
                                        _iconFor(n),
                                        color: AdminColors.blushPink,
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            n.title,
                                            style: const TextStyle(
                                              fontWeight: FontWeight.bold,
                                              color: AdminColors.mocha,
                                            ),
                                          ),
                                          const SizedBox(height: 2),
                                          Text(
                                            n.message,
                                            style: const TextStyle(
                                              fontSize: 13,
                                              height: 1.4,
                                              color: AdminColors.mocha,
                                            ),
                                          ),
                                          const SizedBox(height: 6),
                                          Text(
                                            'To: $toLabel  •  ${HeerFormatters.timeAgo(n.createdAt)}',
                                            style: TextStyle(
                                              fontSize: 11.5,
                                              color: AdminColors.mocha
                                                  .withValues(alpha: 0.6),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    IconButton(
                                      visualDensity: VisualDensity.compact,
                                      icon: const Icon(
                                        Icons.delete_outline,
                                        color: AdminColors.red,
                                        size: 20,
                                      ),
                                      onPressed: () => _delete(n),
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
              ),
            ],
          );
        },
      ),
    );
  }
}
