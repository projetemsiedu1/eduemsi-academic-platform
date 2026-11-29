import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants.dart';
import '../../models/convocation_model.dart';
import '../../providers/student_provider.dart';
import '../../widgets/mobile_components.dart';

class StudentConvocationsTab extends StatefulWidget {
  const StudentConvocationsTab({super.key});

  @override
  State<StudentConvocationsTab> createState() => _StudentConvocationsTabState();
}

class _StudentConvocationsTabState extends State<StudentConvocationsTab> {
  String _filter = 'TOUS'; // TOUS, CONVOQUE, RADIE

  @override
  Widget build(BuildContext context) {
    final student = Provider.of<StudentProvider>(context);

    if (student.isLoading && student.convocations.isEmpty) {
      return const Center(child: CircularProgressIndicator(color: AppConstants.primaryGreen));
    }

    final filtered = student.convocations.where((c) {
      if (_filter == 'CONVOQUE') return !c.estRadie;
      if (_filter == 'RADIE') return c.estRadie;
      return true;
    }).toList();

    return Column(
      children: [
        if (student.convocations.isNotEmpty)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 4),
            child: Row(
              children: [
                FilterChip(
                  label: Text('Toutes (${student.convocations.length})'),
                  selected: _filter == 'TOUS',
                  showCheckmark: false,
                  selectedColor: AppConstants.primarySoft,
                  onSelected: (_) => setState(() => _filter = 'TOUS'),
                ),
                const SizedBox(width: 8),
                FilterChip(
                  label: Text('Convoqué (${student.convocations.where((c) => !c.estRadie).length})'),
                  selected: _filter == 'CONVOQUE',
                  showCheckmark: false,
                  selectedColor: AppConstants.primarySoft,
                  onSelected: (_) => setState(() => _filter = 'CONVOQUE'),
                ),
                const SizedBox(width: 8),
                if (student.convocations.any((c) => c.estRadie))
                  FilterChip(
                    label: Text('Radié (${student.convocations.where((c) => c.estRadie).length})'),
                    selected: _filter == 'RADIE',
                    showCheckmark: false,
                    selectedColor: const Color(0xFFFEF2F2),
                    onSelected: (_) => setState(() => _filter = 'RADIE'),
                  ),
              ],
            ),
          ),
        Expanded(
          child: RefreshIndicator(
            color: AppConstants.primaryGreen,
            onRefresh: student.loadData,
            child: filtered.isEmpty
                ? ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    children: const [
                      SizedBox(height: 70),
                      AcademicEmptyState(
                        icon: Icons.assignment_turned_in_outlined,
                        lottieUrl: 'https://assets2.lottiefiles.com/packages/lf20_ndj9wbwq.json',
                        title: 'Aucune convocation d\'examen',
                        subtitle: 'Vos épreuves, salles et numéros de table apparaîtront dès publication du planning.',
                      ),
                    ],
                  )
                : ListView.builder(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.all(16),
                    itemCount: filtered.length,
                    itemBuilder: (context, index) => _buildConvocationCard(filtered[index]),
                  ),
          ),
        ),
      ],
    );
  }

  Widget _buildConvocationCard(ConvocationModel conv) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: conv.estRadie ? const Color(0xFFFECACA) : AppConstants.borderGrey,
          width: conv.estRadie ? 1.5 : 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: conv.estRadie ? const Color(0xFFFFF1F2) : AppConstants.slateLight,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
              border: Border(
                bottom: BorderSide(
                  color: conv.estRadie ? const Color(0xFFFECACA) : AppConstants.borderGrey,
                ),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.event_available_rounded,
                      size: 18,
                      color: conv.estRadie ? AppConstants.dangerRed : AppConstants.primaryGreen,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      conv.dateExamen,
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: AppConstants.slateDark),
                    ),
                  ],
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: conv.session == 'NORMALE' ? AppConstants.primarySoft : const Color(0xFFFEF3C7),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: conv.session == 'NORMALE' ? const Color(0xFFA7F3D0) : const Color(0xFFFDE68A),
                    ),
                  ),
                  child: Text(
                    'Session ${conv.session}',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: conv.session == 'NORMALE' ? const Color(0xFF047857) : const Color(0xFFB45309),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  conv.moduleNom,
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppConstants.slateDark),
                ),
                const SizedBox(height: 4),
                Text(
                  'Code module : ${conv.moduleCode}',
                  style: const TextStyle(fontSize: 12, color: AppConstants.slateMuted),
                ),
                const SizedBox(height: 14),
                if (conv.estRadie)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFEF2F2),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: const Color(0xFFFCA5A5)),
                    ),
                    child: const Row(
                      children: [
                        Icon(Icons.warning_amber_rounded, color: AppConstants.dangerRed, size: 22),
                        SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'NON CONVOQUÉ(E) — Radié(e) pour dépassement du seuil de 20% d\'absences.',
                            style: TextStyle(color: Color(0xFF991B1B), fontSize: 12, fontWeight: FontWeight.bold),
                          ),
                        ),
                      ],
                    ),
                  )
                else
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [AppConstants.primarySoft, Color(0xFFF0FDF4)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: const Color(0xFF6EE7B7)),
                    ),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: AppConstants.primaryGreen,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Icon(Icons.event_seat_rounded, color: Colors.white, size: 20),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Row(
                                children: [
                                  Text(
                                    'NUMÉRO DE TABLE (ANTI-TRICHE)',
                                    style: TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.w800,
                                      color: Color(0xFF065F46),
                                      letterSpacing: 0.5,
                                    ),
                                  ),
                                  SizedBox(width: 6),
                                  Icon(Icons.verified_rounded, size: 14, color: AppConstants.primaryGreen),
                                ],
                              ),
                              const SizedBox(height: 2),
                              Text(
                                conv.codePlace,
                                style: const TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w800,
                                  color: AppConstants.slateDark,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: _buildDetailItem(
                        icon: Icons.access_time_rounded,
                        label: 'Horaire',
                        value: '${conv.heureDebut} - ${conv.heureFin} (${conv.dureeMinutes} min)',
                      ),
                    ),
                    Expanded(
                      child: _buildDetailItem(
                        icon: Icons.meeting_room_outlined,
                        label: 'Salle d\'examen',
                        value: '${conv.salleCode} (${conv.campusNom})',
                      ),
                    ),
                  ],
                ),
                if (conv.surveillantPrincipalNom != null) ...[
                  const SizedBox(height: 10),
                  _buildDetailItem(
                    icon: Icons.person_pin_circle_outlined,
                    label: 'Surveillant responsable',
                    value: conv.surveillantPrincipalNom!,
                  ),
                ],
                if (conv.consignes != null && conv.consignes!.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                    decoration: BoxDecoration(
                      color: AppConstants.slateLight,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: AppConstants.borderGrey),
                    ),
                    child: Text(
                      'Consignes : ${conv.consignes}',
                      style: const TextStyle(fontSize: 11, fontStyle: FontStyle.italic, color: Color(0xFF475569)),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailItem({required IconData icon, required String label, required String value}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 14, color: AppConstants.slateMuted),
            const SizedBox(width: 4),
            Text(label, style: const TextStyle(fontSize: 11, color: AppConstants.slateMuted)),
          ],
        ),
        const SizedBox(height: 3),
        Text(
          value,
          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppConstants.slateDark),
        ),
      ],
    );
  }
}
