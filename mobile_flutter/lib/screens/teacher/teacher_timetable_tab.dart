import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants.dart';
import '../../providers/teacher_provider.dart';
import '../../widgets/mobile_components.dart';

class TeacherTimetableTab extends StatefulWidget {
  const TeacherTimetableTab({super.key});

  @override
  State<TeacherTimetableTab> createState() => _TeacherTimetableTabState();
}

class _TeacherTimetableTabState extends State<TeacherTimetableTab> {
  late String _selectedJour;

  @override
  void initState() {
    super.initState();
    _selectedJour = AppConstants.todayDayName();
  }

  @override
  Widget build(BuildContext context) {
    final teacher = Provider.of<TeacherProvider>(context);
    final profile = teacher.profile;
    final seances = teacher.getSeancesByDay(_selectedJour);

    return Column(
      children: [
        if (profile != null)
          AcademicProfileBanner(
            title: profile.fullName,
            subtitle: '${profile.grade ?? 'Enseignant EMSI'}${profile.specialite != null ? ' · ${profile.specialite}' : ''}',
            badgeLabel: '${profile.heuresPlanifiees}h / ${profile.heuresContractuellesSemaine}h',
            chips: [
              BannerInfoChip(icon: Icons.badge_outlined, label: profile.typeContrat),
              BannerInfoChip(
                icon: Icons.calendar_today_rounded,
                label: '${teacher.seances.length} séance(s) / sem',
              ),
              if (teacher.supervisions.isNotEmpty)
                BannerInfoChip(
                  icon: Icons.shield_outlined,
                  label: '${teacher.supervisions.length} surveillance(s)',
                ),
            ],
          ),
        DaySelectorBar(
          selectedDay: _selectedJour,
          onSelected: (jour) => setState(() => _selectedJour = jour),
          countForDay: (jour) => teacher.getSeancesByDay(jour).length,
        ),
        Expanded(
          child: teacher.isLoading && teacher.seances.isEmpty
              ? const Center(child: CircularProgressIndicator(color: AppConstants.primaryGreen))
              : RefreshIndicator(
                  color: AppConstants.primaryGreen,
                  onRefresh: teacher.loadData,
                  child: seances.isEmpty
                      ? ListView(
                          physics: const AlwaysScrollableScrollPhysics(),
                          children: [
                            const SizedBox(height: 60),
                            AcademicEmptyState(
                              icon: Icons.event_busy_outlined,
                              title: 'Aucune séance le $_selectedJour',
                              subtitle: 'Tirez vers le bas pour actualiser votre emploi du temps.',
                            ),
                          ],
                        )
                      : ListView.builder(
                          physics: const AlwaysScrollableScrollPhysics(),
                          padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
                          itemCount: seances.length,
                          itemBuilder: (context, index) => SessionCard(
                            seance: seances[index],
                            showGroupInsteadOfTeacher: true,
                          ),
                        ),
                ),
        ),
      ],
    );
  }
}
