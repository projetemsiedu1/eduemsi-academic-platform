import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants.dart';
import '../../providers/auth_provider.dart';
import '../../providers/student_provider.dart';
import '../../widgets/mobile_components.dart';
import '../auth/login_screen.dart';
import 'student_absences_tab.dart';
import 'student_convocations_tab.dart';
import 'student_notifications_tab.dart';
import 'student_pfe_tab.dart';
import 'student_timetable_tab.dart';

class StudentMainScreen extends StatefulWidget {
  const StudentMainScreen({super.key});

  @override
  State<StudentMainScreen> createState() => _StudentMainScreenState();
}

class _StudentMainScreenState extends State<StudentMainScreen> {
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<StudentProvider>(context, listen: false).loadData();
    });
  }

  static const List<String> _titles = [
    'Emploi du Temps',
    'Convocations & Tables',
    'Suivi des Absences (20%)',
    'Mon PFE & Soutenance',
    'Notifications Scolarité',
  ];

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context);
    final student = Provider.of<StudentProvider>(context);
    final user = auth.currentUser;
    final unread = student.unreadNotificationsCount;

    final tabs = [
      const StudentTimetableTab(),
      const StudentConvocationsTab(),
      const StudentAbsencesTab(),
      const StudentPfeTab(),
      StudentNotificationsTab(
        onNavigateToTab: (idx) => setState(() => _currentIndex = idx),
      ),
    ];

    return Scaffold(
      backgroundColor: AppConstants.slateLight,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              _titles[_currentIndex],
              style: const TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.bold,
                color: AppConstants.slateDark,
              ),
            ),
            Text(
              student.profile?.fullName.isNotEmpty == true
                  ? '${student.profile!.fullName}${student.profile!.codeGroupe != null ? ' · ${student.profile!.codeGroupe}' : ''}'
                  : (user?.fullName ?? 'Espace Étudiant'),
              style: const TextStyle(
                fontSize: 12,
                color: AppConstants.slateMuted,
                fontWeight: FontWeight.normal,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Notifications Scolarité',
            onPressed: () => setState(() => _currentIndex = 4),
            icon: Badge.count(
              count: unread,
              isLabelVisible: unread > 0,
              backgroundColor: AppConstants.dangerRed,
              child: Icon(
                _currentIndex == 4 ? Icons.notifications_rounded : Icons.notifications_outlined,
                color: _currentIndex == 4 ? AppConstants.primaryGreen : AppConstants.slateDark,
              ),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.refresh_rounded, color: AppConstants.slateDark),
            tooltip: 'Actualiser les données',
            onPressed: () => student.loadData(),
          ),
          IconButton(
            icon: const Icon(Icons.logout_rounded, color: AppConstants.dangerRed),
            tooltip: 'Se déconnecter',
            onPressed: () async {
              await auth.logout();
              if (!context.mounted) return;
              Navigator.of(context).pushReplacement(
                MaterialPageRoute(builder: (_) => const LoginScreen()),
              );
            },
          ),
        ],
      ),
      body: Column(
        children: [
          if (student.isOffline) OfflineCacheBanner(onRetry: student.loadData),
          if (student.errorMessage != null)
            Container(
              margin: const EdgeInsets.fromLTRB(16, 8, 16, 0),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: const Color(0xFFFEF2F2),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: const Color(0xFFFECACA)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.error_outline_rounded, size: 18, color: AppConstants.dangerRed),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      student.errorMessage!,
                      style: const TextStyle(fontSize: 12, color: AppConstants.dangerRed),
                    ),
                  ),
                  TextButton(onPressed: student.loadData, child: const Text('Réessayer')),
                ],
              ),
            ),
          Expanded(
            child: IndexedStack(
              index: _currentIndex,
              children: tabs,
            ),
          ),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (index) => setState(() => _currentIndex = index),
        destinations: [
          const NavigationDestination(
            icon: Icon(Icons.calendar_today_outlined),
            selectedIcon: Icon(Icons.calendar_today_rounded),
            label: 'Planning',
          ),
          const NavigationDestination(
            icon: Icon(Icons.event_seat_outlined),
            selectedIcon: Icon(Icons.event_seat_rounded),
            label: 'Examens',
          ),
          const NavigationDestination(
            icon: Icon(Icons.hourglass_bottom_outlined),
            selectedIcon: Icon(Icons.hourglass_bottom_rounded),
            label: 'Absences',
          ),
          const NavigationDestination(
            icon: Icon(Icons.workspace_premium_outlined),
            selectedIcon: Icon(Icons.workspace_premium_rounded),
            label: 'PFE',
          ),
          NavigationDestination(
            icon: Badge.count(
              count: unread,
              isLabelVisible: unread > 0,
              backgroundColor: AppConstants.dangerRed,
              child: const Icon(Icons.notifications_outlined),
            ),
            selectedIcon: Badge.count(
              count: unread,
              isLabelVisible: unread > 0,
              backgroundColor: AppConstants.dangerRed,
              child: const Icon(Icons.notifications_rounded),
            ),
            label: 'Alertes',
          ),
        ],
      ),
    );
  }
}
