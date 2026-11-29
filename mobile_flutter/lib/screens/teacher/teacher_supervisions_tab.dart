import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants.dart';
import '../../models/examen_model.dart';
import '../../providers/teacher_provider.dart';
import '../../widgets/mobile_components.dart';
import 'teacher_room_control_screen.dart';

class TeacherSupervisionsTab extends StatelessWidget {
  const TeacherSupervisionsTab({super.key});

  @override
  Widget build(BuildContext context) {
    final teacher = Provider.of<TeacherProvider>(context);

    if (teacher.isLoading && teacher.supervisions.isEmpty) {
      return const Center(child: CircularProgressIndicator(color: AppConstants.primaryGreen));
    }

    return RefreshIndicator(
      color: AppConstants.primaryGreen,
      onRefresh: teacher.loadData,
      child: teacher.supervisions.isEmpty
          ? ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              children: const [
                SizedBox(height: 70),
                AcademicEmptyState(
                  icon: Icons.shield_outlined,
                  title: 'Aucune surveillance assignée',
                  subtitle: 'Les épreuves sous votre responsabilité apparaîtront ici avec la feuille de contrôle anti-triche.',
                ),
              ],
            )
          : ListView.builder(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(16),
              itemCount: teacher.supervisions.length,
              itemBuilder: (context, index) => _buildSupervisionCard(context, teacher.supervisions[index]),
            ),
    );
  }

  Widget _buildSupervisionCard(BuildContext context, ExamenModel ex) {
    return Card(
      margin: const EdgeInsets.only(bottom: 14),
      elevation: 0,
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: const BorderSide(color: AppConstants.borderGrey),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    const Icon(Icons.calendar_today_rounded, size: 14, color: AppConstants.primaryGreen),
                    const SizedBox(width: 6),
                    Text(ex.dateExamen, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                      decoration: BoxDecoration(color: AppConstants.primarySoft, borderRadius: BorderRadius.circular(12)),
                      child: Text(ex.session, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: AppConstants.primaryGreen)),
                    ),
                  ],
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(color: Colors.blue.shade50, borderRadius: BorderRadius.circular(6)),
                  child: Text('Salle ${ex.salleCode}', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.blue.shade800)),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              ex.moduleIntitule,
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: AppConstants.slateDark),
            ),
            const SizedBox(height: 4),
            Text(
              'Groupe : ${ex.groupeCode} · Horaire : ${ex.heureDebut} - ${ex.heureFin}',
              style: const TextStyle(fontSize: 12, color: AppConstants.slateMuted),
            ),
            const SizedBox(height: 14),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                icon: const Icon(Icons.fact_check_outlined, size: 18),
                label: const Text('Contrôler la salle & émarger', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppConstants.primaryGreen,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  elevation: 0,
                ),
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => TeacherRoomControlScreen(examen: ex)),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
