import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants.dart';
import '../../providers/auth_provider.dart';
import '../../providers/teacher_provider.dart';
import '../../widgets/mobile_components.dart';
import '../auth/login_screen.dart';
import 'teacher_jurys_tab.dart';
import 'teacher_supervisions_tab.dart';
import 'teacher_timetable_tab.dart';

class TeacherMainScreen extends StatefulWidget {
  const TeacherMainScreen({super.key});

  @override
  State<TeacherMainScreen> createState() => _TeacherMainScreenState();
}

class _TeacherMainScreenState extends State<TeacherMainScreen> {
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<TeacherProvider>(context, listen: false).loadData();
    });
  }

  static const List<String> _titles = [
    'Planning d\'Enseignement',
    'Surveillances & Contrôle',
    'Jurys & Soutenances PFE',
  ];

  static const List<Widget> _tabs = [
    TeacherTimetableTab(),
    TeacherSupervisionsTab(),
    TeacherJurysTab(),
  ];

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context);
    final teacher = Provider.of<TeacherProvider>(context);
    final user = auth.currentUser;
    final profile = teacher.profile;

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
              profile != null
                  ? '${profile.fullName} · ${profile.typeContrat}'
                  : (user?.fullName ?? 'Espace Enseignant'),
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
            icon: const Icon(Icons.refresh_rounded, color: AppConstants.slateDark),
            tooltip: 'Actualiser',
            onPressed: () => teacher.loadData(),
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
          if (teacher.isOffline) OfflineCacheBanner(onRetry: teacher.loadData),
          if (teacher.errorMessage != null)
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
                      teacher.errorMessage!,
                      style: const TextStyle(fontSize: 12, color: AppConstants.dangerRed),
                    ),
                  ),
                  TextButton(onPressed: teacher.loadData, child: const Text('Réessayer')),
                ],
              ),
            ),
          Expanded(
            child: IndexedStack(
              index: _currentIndex,
              children: _tabs,
            ),
          ),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (index) => setState(() => _currentIndex = index),
        destinations: [
          const NavigationDestination(
            icon: Icon(Icons.calendar_month_outlined),
            selectedIcon: Icon(Icons.calendar_month_rounded),
            label: 'Mes Cours',
          ),
          NavigationDestination(
            icon: Badge.count(
              count: teacher.supervisions.length,
              isLabelVisible: teacher.supervisions.isNotEmpty,
              backgroundColor: AppConstants.infoBlue,
              child: const Icon(Icons.shield_outlined),
            ),
            selectedIcon: Badge.count(
              count: teacher.supervisions.length,
              isLabelVisible: teacher.supervisions.isNotEmpty,
              backgroundColor: AppConstants.infoBlue,
              child: const Icon(Icons.shield_rounded),
            ),
            label: 'Surveillances',
          ),
          NavigationDestination(
            icon: Badge.count(
              count: teacher.mesJurys.length,
              isLabelVisible: teacher.mesJurys.isNotEmpty,
              backgroundColor: Colors.deepPurple,
              child: const Icon(Icons.workspace_premium_outlined),
            ),
            selectedIcon: Badge.count(
              count: teacher.mesJurys.length,
              isLabelVisible: teacher.mesJurys.isNotEmpty,
              backgroundColor: Colors.deepPurple,
              child: const Icon(Icons.workspace_premium_rounded),
            ),
            label: 'Jurys PFE',
          ),
        ],
      ),
    );
  }
}
