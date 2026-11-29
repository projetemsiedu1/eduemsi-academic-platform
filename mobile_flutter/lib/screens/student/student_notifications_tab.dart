import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants.dart';
import '../../models/student_profile_model.dart';
import '../../providers/student_provider.dart';
import '../../widgets/mobile_components.dart';

class StudentNotificationsTab extends StatefulWidget {
  final ValueChanged<int>? onNavigateToTab;

  const StudentNotificationsTab({super.key, this.onNavigateToTab});

  @override
  State<StudentNotificationsTab> createState() => _StudentNotificationsTabState();
}

class _StudentNotificationsTabState extends State<StudentNotificationsTab> {
  bool _onlyUnread = false;

  IconData _iconForType(String type) {
    switch (type) {
      case 'ALERTE_ASSIDUITE':
        return Icons.warning_amber_rounded;
      case 'CONVOCATION':
      case 'EXAMEN':
        return Icons.event_seat_rounded;
      case 'PFE_RESULTAT':
      case 'PFE':
        return Icons.workspace_premium_rounded;
      default:
        return Icons.notifications_active_outlined;
    }
  }

  Color _colorForType(String type) {
    switch (type) {
      case 'ALERTE_ASSIDUITE':
        return AppConstants.dangerRed;
      case 'CONVOCATION':
      case 'EXAMEN':
        return AppConstants.infoBlue;
      case 'PFE_RESULTAT':
      case 'PFE':
        return Colors.deepPurple;
      default:
        return AppConstants.primaryGreen;
    }
  }

  String _formatDate(String? raw) {
    if (raw == null || raw.trim().isEmpty) return 'Récent';
    final cleaned = raw.replaceAll('T', ' ');
    return cleaned.length >= 16 ? cleaned.substring(0, 16) : cleaned;
  }

  void _handleNotificationTap(StudentProvider student, NotificationModel notif) {
    if (!notif.lu) {
      student.markNotificationAsRead(notif.id);
    }
    if (widget.onNavigateToTab == null) return;
    if (notif.typeNotification.contains('ASSIDUITE')) {
      widget.onNavigateToTab!(2);
    } else if (notif.typeNotification.contains('CONVOCATION') || notif.typeNotification.contains('EXAMEN')) {
      widget.onNavigateToTab!(1);
    } else if (notif.typeNotification.contains('PFE')) {
      widget.onNavigateToTab!(3);
    }
  }

  @override
  Widget build(BuildContext context) {
    final student = Provider.of<StudentProvider>(context);
    final items = _onlyUnread
        ? student.notifications.where((n) => !n.lu).toList()
        : student.notifications;

    if (student.isLoading && student.notifications.isEmpty) {
      return const Center(child: CircularProgressIndicator(color: AppConstants.primaryGreen));
    }

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
          child: Row(
            children: [
              FilterChip(
                label: Text('Toutes (${student.notifications.length})'),
                selected: !_onlyUnread,
                showCheckmark: false,
                selectedColor: AppConstants.primarySoft,
                onSelected: (_) => setState(() => _onlyUnread = false),
              ),
              const SizedBox(width: 8),
              FilterChip(
                label: Text('Non lues (${student.unreadNotificationsCount})'),
                selected: _onlyUnread,
                showCheckmark: false,
                selectedColor: AppConstants.primarySoft,
                onSelected: (_) => setState(() => _onlyUnread = true),
              ),
              const Spacer(),
              if (student.unreadNotificationsCount > 0)
                TextButton.icon(
                  onPressed: () async {
                    final count = await student.markAllNotificationsAsRead();
                    if (context.mounted && count > 0) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('$count notification(s) marquée(s) comme lue(s).')),
                      );
                    }
                  },
                  icon: const Icon(Icons.done_all_rounded, size: 16),
                  label: const Text('Tout lire', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                ),
            ],
          ),
        ),
        Expanded(
          child: RefreshIndicator(
            color: AppConstants.primaryGreen,
            onRefresh: student.loadData,
            child: items.isEmpty
                ? ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    children: [
                      const SizedBox(height: 80),
                      AcademicEmptyState(
                        icon: Icons.notifications_none_rounded,
                        title: _onlyUnread ? 'Aucune notification non lue' : 'Aucune notification de scolarité',
                        subtitle: 'Les alertes d\'assiduité, convocations et décisions PFE apparaîtront ici.',
                      ),
                    ],
                  )
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
                    itemCount: items.length,
                    itemBuilder: (context, index) => _buildNotificationCard(student, items[index]),
                  ),
          ),
        ),
      ],
    );
  }

  Widget _buildNotificationCard(StudentProvider student, NotificationModel notif) {
    final color = _colorForType(notif.typeNotification);
    final isUnread = !notif.lu;

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      elevation: 0,
      color: isUnread ? Colors.white : const Color(0xFFF8FAFC),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(
          color: isUnread ? color.withValues(alpha: 0.45) : AppConstants.borderGrey,
          width: isUnread ? 1.4 : 1,
        ),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: () => _handleNotificationTap(student, notif),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(_iconForType(notif.typeNotification), color: color, size: 22),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            notif.titre,
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: isUnread ? FontWeight.w800 : FontWeight.w600,
                              color: AppConstants.slateDark,
                            ),
                          ),
                        ),
                        if (isUnread)
                          Container(
                            width: 9,
                            height: 9,
                            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
                          ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      notif.message,
                      style: const TextStyle(fontSize: 12, color: Color(0xFF475569), height: 1.4),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          _formatDate(notif.dateEnvoi),
                          style: const TextStyle(fontSize: 11, color: AppConstants.slateMuted),
                        ),
                        if (isUnread)
                          Text(
                            'Toucher pour marquer lu',
                            style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: color),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
