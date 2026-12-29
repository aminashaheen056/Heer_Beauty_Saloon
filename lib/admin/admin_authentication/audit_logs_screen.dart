import 'package:flutter/material.dart';

import '../../models/gallery_offer_notification_models.dart';
import '../../services/audit_log_repository.dart';
import '../../utils/formatters.dart';
import '../admin_theme.dart';

/// Displays immutable Activity / Audit Logs from Firestore.
class AuditLogsScreen extends StatefulWidget {
  const AuditLogsScreen({super.key});

  @override
  State<AuditLogsScreen> createState() => _AuditLogsScreenState();
}

class _AuditLogsScreenState extends State<AuditLogsScreen> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AdminColors.cream,
      appBar: AdminUi.appBar('Activity / Audit Logs'),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: AdminUi.searchBar(
              'Search action, actor, or details',
              (v) => setState(() => _query = v.trim().toLowerCase()),
            ),
          ),
          Expanded(
            child: StreamBuilder<List<AuditLogModel>>(
              stream: AuditLogRepository.instance.streamLogs(),
              builder: (context, snap) {
                if (snap.connectionState == ConnectionState.waiting &&
                    !snap.hasData) {
                  return const Center(
                    child: CircularProgressIndicator(
                      color: AdminColors.blushPink,
                    ),
                  );
                }
                final all = snap.data ?? const [];
                final list = all.where((log) {
                  if (_query.isEmpty) return true;
                  return log.action.toLowerCase().contains(_query) ||
                      log.actorName.toLowerCase().contains(_query) ||
                      log.details.toLowerCase().contains(_query) ||
                      log.targetType.toLowerCase().contains(_query);
                }).toList();

                if (list.isEmpty) {
                  return AdminUi.emptyState(
                    'No activity logs recorded yet',
                    icon: Icons.history_edu_outlined,
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 6, 16, 24),
                  itemCount: list.length,
                  itemBuilder: (context, i) {
                    final log = list[i];
                    return AdminUi.card(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: AdminColors.softBeige,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: const Icon(
                              Icons.history,
                              color: AdminColors.mocha,
                              size: 20,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  log.action,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: AdminColors.mocha,
                                    fontSize: 13.5,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                if (log.details.isNotEmpty)
                                  Text(
                                    log.details,
                                    style: const TextStyle(
                                      fontSize: 13,
                                      color: AdminColors.mocha,
                                    ),
                                  ),
                                const SizedBox(height: 4),
                                Text(
                                  '${log.actorName} (${log.actorRole}) • ${HeerFormatters.timeAgo(log.createdAt)}',
                                  style: TextStyle(
                                    fontSize: 11.5,
                                    color: AdminColors.mocha
                                        .withValues(alpha: 0.65),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
