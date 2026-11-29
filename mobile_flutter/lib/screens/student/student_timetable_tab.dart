import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants.dart';
import '../../providers/student_provider.dart';
import '../../widgets/mobile_components.dart';

class StudentTimetableTab extends StatefulWidget {
  const StudentTimetableTab({super.key});

  @override
  State<StudentTimetableTab> createState() => _StudentTimetableTabState();
}

class _StudentTimetableTabState extends State<StudentTimetableTab> {
  late String _selectedJour;

  @override
  void initState() {
    super.initState();
    _selectedJour = AppConstants.todayDayName();
  }

  @override
  Widget build(BuildContext context) {
    final student = Provider.of<StudentProvider>(context);
    final seances = student.getSeancesByDay(_selectedJour);
    final profile = student.profile;
    final isRadie = student.absenceBilan.estRadieExamen || (profile?.estRadieExamen ?? false);

    return Column(
      children: [
        if (profile != null)
          AcademicProfileBanner(
            title: profile.fullName,
            subtitle: '${profile.matricule} · ${profile.nomFiliere ?? 'EMSI Ingénierie'}',
            badgeLabel: isRadie ? 'Radié (>20%)' : 'Éligible Examens',
            badgeColor: isRadie ? AppConstants.dangerRed : AppConstants.primaryGreen,
            chips: [
              if (profile.codeGroupe != null && profile.codeGroupe!.isNotEmpty)
                BannerInfoChip(icon: Icons.groups_rounded, label: profile.codeGroupe!),
              if (profile.nomCampus != null && profile.nomCampus!.isNotEmpty)
                BannerInfoChip(icon: Icons.location_city_rounded, label: profile.nomCampus!),
              BannerInfoChip(
                icon: Icons.event_note_rounded,
                label: '${student.seances.length} séance(s) / sem',
              ),
            ],
          ),
        DaySelectorBar(
          selectedDay: _selectedJour,
          onSelected: (jour) => setState(() => _selectedJour = jour),
          countForDay: (jour) => student.getSeancesByDay(jour).length,
        ),
        Expanded(
          child: student.isLoading && student.seances.isEmpty
              ? const Center(child: CircularProgressIndicator(color: AppConstants.primaryGreen))
              : RefreshIndicator(
                  color: AppConstants.primaryGreen,
                  onRefresh: student.loadData,
                  child: seances.isEmpty
                      ? ListView(
                          physics: const AlwaysScrollableScrollPhysics(),
                          children: [
                            const SizedBox(height: 60),
                            AcademicEmptyState(
                              icon: Icons.event_available_outlined,
                              title: 'Aucun cours le $_selectedJour',
                              subtitle: 'Tirez vers le bas pour actualiser votre emploi du temps officiel.',
                            ),
                          ],
                        )
                      : ListView.builder(
                          physics: const AlwaysScrollableScrollPhysics(),
                          padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
                          itemCount: seances.length,
                          itemBuilder: (context, index) => SessionCard(seance: seances[index]),
                        ),
                ),
        ),
      ],
    );
  }
}
