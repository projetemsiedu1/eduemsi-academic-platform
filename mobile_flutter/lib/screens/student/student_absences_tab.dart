import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import 'package:provider/provider.dart';
import '../../core/constants.dart';
import '../../models/seance_model.dart';
import '../../models/student_profile_model.dart';
import '../../providers/student_provider.dart';
import '../../widgets/mobile_components.dart';

class StudentAbsencesTab extends StatelessWidget {
  const StudentAbsencesTab({super.key});

  String _formatHours(double value) {
    return value == value.roundToDouble() ? '${value.toInt()}h' : '${value.toStringAsFixed(1)}h';
  }

  void _openJustifierSheet(BuildContext context, StudentProvider student, AbsenceItemModel item) {
    final controller = TextEditingController(text: item.motifJustification ?? '');
    bool submitting = false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (sheetCtx) => StatefulBuilder(
        builder: (ctx, setModalState) => Padding(
          padding: EdgeInsets.fromLTRB(20, 20, 20, MediaQuery.of(ctx).viewInsets.bottom + 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Justifier l\'absence · ${item.moduleNom}',
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppConstants.slateDark),
              ),
              const SizedBox(height: 4),
              Text(
                'Séance du ${item.dateSeance} (${_formatHours(item.heuresAbsence)}) · Soumission transmise à la Scolarité pour validation.',
                style: const TextStyle(fontSize: 12, color: AppConstants.slateMuted),
              ),
              const SizedBox(height: 14),
              TextField(
                controller: controller,
                maxLines: 3,
                decoration: InputDecoration(
                  labelText: 'Motif / Référence de certificat médical',
                  hintText: 'Ex: Certificat médical déposé au service scolarité (Réf. #...)',
                  filled: true,
                  fillColor: AppConstants.slateLight,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
              const SizedBox(height: 14),
              ElevatedButton.icon(
                icon: submitting
                    ? const SizedBox(
                        height: 16,
                        width: 16,
                        child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                      )
                    : const Icon(Icons.send_rounded, size: 18),
                label: Text(submitting ? 'Envoi en cours...' : 'Envoyer à la Scolarité'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppConstants.primaryGreen,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                onPressed: submitting
                    ? null
                    : () async {
                        final motif = controller.text.trim();
                        if (motif.isEmpty) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Veuillez renseigner un motif.')),
                          );
                          return;
                        }
                        setModalState(() => submitting = true);
                        try {
                          await student.soumettreJustification(item.id, motif);
                          if (ctx.mounted) Navigator.of(ctx).pop();
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Justificatif envoyé (en attente de validation par la Scolarité).'),
                                backgroundColor: AppConstants.primaryGreen,
                              ),
                            );
                          }
                        } catch (e) {
                          setModalState(() => submitting = false);
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(e.toString().replaceAll('Exception: ', '')),
                                backgroundColor: AppConstants.dangerRed,
                              ),
                            );
                          }
                        }
                      },
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final student = Provider.of<StudentProvider>(context);

    if (student.isLoading && student.absences.isEmpty && student.historiqueAbsences.isEmpty) {
      return const Center(child: CircularProgressIndicator(color: AppConstants.primaryGreen));
    }

    final bilan = student.absenceBilan;
    final totalHeuresManquees = bilan.cumulHeuresAbsence > 0
        ? bilan.cumulHeuresAbsence
        : student.absences.fold<double>(0.0, (sum, a) => sum + a.heuresAbsence);
    final radieCount = student.absences.where((a) => a.estEliminatoire).length;
    final isRadieGlobal = bilan.estRadieExamen || radieCount > 0;

    return RefreshIndicator(
      color: AppConstants.primaryGreen,
      onRefresh: student.loadData,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFFEFF6FF), Color(0xFFDBEAFE)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFF93C5FD)),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    height: 48,
                    width: 48,
                    child: Lottie.network(
                      'https://assets4.lottiefiles.com/packages/lf20_t24tpvcu.json',
                      errorBuilder: (_, __, ___) =>
                          const Icon(Icons.hourglass_top_rounded, color: AppConstants.infoBlue, size: 28),
                    ),
                  ),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Règle d\'Assiduité EMSI (Seuil 20%)',
                          style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: Color(0xFF1E3A8A)),
                        ),
                        SizedBox(height: 3),
                        Text(
                          'Tout étudiant dépassant 20% d\'absences non justifiées est radié de la session d\'examen jusqu\'à validation Scolarité.',
                          style: TextStyle(fontSize: 11, color: Color(0xFF1E40AF), height: 1.3),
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
                  child: _SummaryKpiCard(
                    label: 'Cumul non justifié',
                    value: '${_formatHours(totalHeuresManquees)} (${bilan.pourcentageAbsence.toStringAsFixed(1)}%)',
                    bgColor: Colors.white,
                    borderColor: AppConstants.borderGrey,
                    labelColor: AppConstants.slateMuted,
                    valueColor: AppConstants.slateDark,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _SummaryKpiCard(
                    label: 'Statut Examens',
                    value: isRadieGlobal ? 'Radié (>20%)' : 'Éligible',
                    bgColor: isRadieGlobal ? const Color(0xFFFEF2F2) : AppConstants.primarySoft,
                    borderColor: isRadieGlobal ? const Color(0xFFFECACA) : const Color(0xFFA7F3D0),
                    labelColor: isRadieGlobal ? const Color(0xFFB91C1C) : const Color(0xFF047857),
                    valueColor: isRadieGlobal ? AppConstants.dangerRed : AppConstants.primaryGreen,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            if (student.absences.isEmpty && student.historiqueAbsences.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 28),
                child: AcademicEmptyState(
                  icon: Icons.verified_user_outlined,
                  title: 'Assiduité exemplaire (0 absence)',
                  subtitle: 'Aucune absence enregistrée à votre dossier pour ce semestre.',
                ),
              )
            else ...[
              if (student.absences.isNotEmpty) ...[
                const Text(
                  'Synthèse par Module',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: AppConstants.slateDark),
                ),
                const SizedBox(height: 8),
                ...student.absences.map((abs) => _buildAbsenceCard(abs)),
              ],
              if (student.historiqueAbsences.isNotEmpty) ...[
                const SizedBox(height: 14),
                const Text(
                  'Historique des Séances & Justificatifs',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: AppConstants.slateDark),
                ),
                const SizedBox(height: 8),
                ...student.historiqueAbsences.map((item) => _buildHistoriqueCard(context, student, item)),
              ],
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildAbsenceCard(AbsenceModel abs) {
    final taux = abs.tauxAbsence;
    final isElim = abs.estEliminatoire;
    final isWarning = abs.estAvertissement;

    Color progressColor = AppConstants.primaryGreen;
    if (isWarning) progressColor = AppConstants.accentGold;
    if (isElim) progressColor = AppConstants.dangerRed;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isElim ? const Color(0xFFFECACA) : AppConstants.borderGrey,
          width: isElim ? 1.5 : 1,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        abs.moduleCode,
                        style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppConstants.slateMuted),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        abs.moduleNom,
                        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppConstants.slateDark),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: progressColor.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    '${taux.toStringAsFixed(1)}%',
                    style: TextStyle(color: progressColor, fontWeight: FontWeight.w800, fontSize: 13),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              '${_formatHours(abs.heuresAbsence)} manquées sur ${_formatHours(abs.totalHeuresModule)} (${abs.nombreAbsences} non justifiée(s))',
              style: const TextStyle(fontSize: 11, color: AppConstants.slateMuted),
            ),
            const SizedBox(height: 10),
            ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: LinearProgressIndicator(
                value: (taux / 100).clamp(0.0, 1.0),
                backgroundColor: const Color(0xFFF1F5F9),
                color: progressColor,
                minHeight: 8,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHistoriqueCard(BuildContext context, StudentProvider student, AbsenceItemModel item) {
    final badgeColor = item.isJustifiee
        ? AppConstants.primaryGreen
        : item.isEnAttente
            ? AppConstants.accentGold
            : AppConstants.dangerRed;
    final badgeLabel = item.isJustifiee
        ? 'Validée Scolarité'
        : item.isEnAttente
            ? 'En attente Scolarité'
            : 'Non justifiée';

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      elevation: 0,
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: AppConstants.borderGrey),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    item.moduleNom,
                    style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: AppConstants.slateDark),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: badgeColor.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Text(
                    badgeLabel,
                    style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: badgeColor),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              'Séance du ${item.dateSeance} · ${_formatHours(item.heuresAbsence)}',
              style: const TextStyle(fontSize: 11, color: AppConstants.slateMuted),
            ),
            if (item.motifJustification != null && item.motifJustification!.trim().isNotEmpty) ...[
              const SizedBox(height: 6),
              Text(
                'Motif transmis : ${item.motifJustification}',
                style: const TextStyle(fontSize: 11, fontStyle: FontStyle.italic, color: Color(0xFF475569)),
              ),
            ],
            if (!item.isJustifiee) ...[
              const SizedBox(height: 8),
              Align(
                alignment: Alignment.centerRight,
                child: OutlinedButton.icon(
                  onPressed: () => _openJustifierSheet(context, student, item),
                  icon: const Icon(Icons.upload_file_rounded, size: 15),
                  label: Text(
                    item.isEnAttente ? 'Modifier le justificatif' : 'Soumettre justificatif',
                    style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _SummaryKpiCard extends StatelessWidget {
  final String label;
  final String value;
  final Color bgColor;
  final Color borderColor;
  final Color labelColor;
  final Color valueColor;

  const _SummaryKpiCard({
    required this.label,
    required this.value,
    required this.bgColor,
    required this.borderColor,
    required this.labelColor,
    required this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: TextStyle(fontSize: 11, color: labelColor)),
          const SizedBox(height: 2),
          Text(
            value,
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: valueColor),
          ),
        ],
      ),
    );
  }
}
