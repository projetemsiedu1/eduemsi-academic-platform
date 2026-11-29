import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants.dart';
import '../../models/pfe_model.dart';
import '../../providers/teacher_provider.dart';
import '../../widgets/mobile_components.dart';

class TeacherJurysTab extends StatelessWidget {
  const TeacherJurysTab({super.key});

  void _openEvaluationSheet(BuildContext context, TeacherProvider teacher, PfeModel p) {
    double tech = 4.5;
    double rapport = 4.0;
    double demo = 4.0;
    double reponses = 3.0;
    final commentCtrl = TextEditingController();
    bool saving = false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (sheetCtx) => StatefulBuilder(
        builder: (ctx, setModalState) {
          final total = tech + rapport + demo + reponses;
          return SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(20, 20, 20, MediaQuery.of(ctx).viewInsets.bottom + 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Grille d\'Évaluation PFE (/20)',
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppConstants.slateDark),
                ),
                const SizedBox(height: 4),
                Text(p.titre, style: const TextStyle(fontSize: 12, color: AppConstants.slateMuted)),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppConstants.primarySoft,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFFA7F3D0)),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Total calculé', style: TextStyle(fontWeight: FontWeight.bold, color: AppConstants.primaryDark)),
                      Text(
                        '${total.toStringAsFixed(2)} / 20',
                        style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: AppConstants.primaryGreen),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                _buildScoreSlider('Technique & Architecture (/6)', tech, 6.0, (v) => setModalState(() => tech = v)),
                _buildScoreSlider('Rapport & Rédaction (/5)', rapport, 5.0, (v) => setModalState(() => rapport = v)),
                _buildScoreSlider('Présentation Orale & Démo (/5)', demo, 5.0, (v) => setModalState(() => demo = v)),
                _buildScoreSlider('Réponses aux Questions (/4)', reponses, 4.0, (v) => setModalState(() => reponses = v)),
                const SizedBox(height: 8),
                TextField(
                  controller: commentCtrl,
                  maxLines: 2,
                  decoration: InputDecoration(
                    labelText: 'Appréciation du membre de jury',
                    filled: true,
                    fillColor: AppConstants.slateLight,
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),
                const SizedBox(height: 16),
                ElevatedButton.icon(
                  icon: saving
                      ? const SizedBox(
                          height: 16,
                          width: 16,
                          child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                        )
                      : const Icon(Icons.save_outlined),
                  label: Text(saving ? 'Enregistrement...' : 'Valider ma note (${total.toStringAsFixed(2)}/20)'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppConstants.primaryGreen,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  onPressed: saving
                      ? null
                      : () async {
                          setModalState(() => saving = true);
                          try {
                            await teacher.evaluerJuryPfe(
                              pfeId: p.id,
                              noteTechnique: double.parse(tech.toStringAsFixed(2)),
                              noteRapport: double.parse(rapport.toStringAsFixed(2)),
                              noteDemo: double.parse(demo.toStringAsFixed(2)),
                              noteReponses: double.parse(reponses.toStringAsFixed(2)),
                              commentaire: commentCtrl.text,
                            );
                            if (ctx.mounted) Navigator.of(ctx).pop();
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('Évaluation PFE enregistrée avec succès.'),
                                  backgroundColor: AppConstants.primaryGreen,
                                ),
                              );
                            }
                          } catch (e) {
                            setModalState(() => saving = false);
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
          );
        },
      ),
    );
  }

  Widget _buildScoreSlider(String label, double value, double max, ValueChanged<double> onChanged) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppConstants.slateDark)),
            Text('${value.toStringAsFixed(2)} / ${max.toInt()}', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppConstants.primaryGreen)),
          ],
        ),
        Slider(
          value: value,
          min: 0.0,
          max: max,
          divisions: (max * 4).round(),
          activeColor: AppConstants.primaryGreen,
          onChanged: onChanged,
        ),
      ],
    );
  }

  Future<void> _confirmVerrouillerPv(BuildContext context, TeacherProvider teacher, PfeModel p) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Verrouiller le PV de Soutenance ?'),
        content: Text(
          'La note finale sera calculée à partir des ${p.nbEvaluations}/4 évaluations et publiée définitivement pour « ${p.titre} ».',
        ),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: const Text('Annuler')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.deepPurple, foregroundColor: Colors.white),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Verrouiller le PV'),
          ),
        ],
      ),
    );
    if (confirm != true || !context.mounted) return;
    try {
      await teacher.verrouillerPv(p.id);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('PV verrouillé et publié.'), backgroundColor: AppConstants.primaryGreen),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString().replaceAll('Exception: ', '')), backgroundColor: AppConstants.dangerRed),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final teacher = Provider.of<TeacherProvider>(context);

    if (teacher.isLoading && teacher.mesJurys.isEmpty) {
      return const Center(child: CircularProgressIndicator(color: AppConstants.primaryGreen));
    }

    return RefreshIndicator(
      color: AppConstants.primaryGreen,
      onRefresh: teacher.loadData,
      child: teacher.mesJurys.isEmpty
          ? ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              children: const [
                SizedBox(height: 70),
                AcademicEmptyState(
                  icon: Icons.workspace_premium_outlined,
                  title: 'Aucun jury PFE assigné',
                  subtitle: 'Vos prochaines soutenances PFE (Président HDR, Rapporteur, Examinateur ou Encadrant) apparaîtront ici.',
                ),
              ],
            )
          : ListView.builder(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(16),
              itemCount: teacher.mesJurys.length,
              itemBuilder: (context, index) => _buildJuryCard(context, teacher, teacher.mesJurys[index]),
            ),
    );
  }

  Widget _buildJuryCard(BuildContext context, TeacherProvider teacher, PfeModel p) {
    final isPresident = (p.monRoleJury ?? '').toLowerCase().contains('président') ||
        (p.monRoleJury ?? '').toLowerCase().contains('president');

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
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(color: Colors.deepPurple.shade50, borderRadius: BorderRadius.circular(16)),
                  child: Text(
                    p.monRoleJury ?? 'Membre du Jury',
                    style: TextStyle(color: Colors.deepPurple.shade700, fontSize: 11, fontWeight: FontWeight.bold),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: p.pvVerrouille ? AppConstants.primarySoft : Colors.amber.shade50,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Text(
                    p.pvVerrouille
                        ? 'PV Verrouillé · ${p.noteFinale?.toStringAsFixed(2) ?? "-"}/20'
                        : 'Évals : ${p.nbEvaluations}/4',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: p.pvVerrouille ? AppConstants.primaryGreen : Colors.amber.shade900,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              p.titre,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppConstants.slateDark),
            ),
            const SizedBox(height: 4),
            Text(
              'Candidat(s) : ${p.binomeEtudiants} · ${p.filiereCode ?? ""}',
              style: TextStyle(fontSize: 13, color: Colors.grey.shade700),
            ),
            if (p.maNoteSaisie != null) ...[
              const SizedBox(height: 6),
              Text(
                'Ma note saisie : ${p.maNoteSaisie!.toStringAsFixed(2)} / 20',
                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppConstants.primaryGreen),
              ),
            ],
            const SizedBox(height: 10),
            Row(
              children: [
                const Icon(Icons.calendar_today_rounded, size: 14, color: AppConstants.primaryGreen),
                const SizedBox(width: 6),
                Text(
                  p.dateSoutenance != null
                      ? p.dateSoutenance!.replaceAll('T', ' ').substring(0, p.dateSoutenance!.length >= 16 ? 16 : p.dateSoutenance!.length)
                      : 'Date à confirmer',
                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                ),
                const SizedBox(width: 14),
                const Icon(Icons.location_on_outlined, size: 14, color: AppConstants.primaryGreen),
                const SizedBox(width: 4),
                Text(p.salleSoutenanceCode ?? 'Salle à définir', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
              ],
            ),
            if (!p.pvVerrouille) ...[
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => _openEvaluationSheet(context, teacher, p),
                      icon: const Icon(Icons.grading_rounded, size: 16),
                      label: Text(p.maNoteSaisie != null ? 'Modifier ma note' : 'Évaluer (/20)', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                    ),
                  ),
                  if (isPresident && p.nbEvaluations >= 4) ...[
                    const SizedBox(width: 10),
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () => _confirmVerrouillerPv(context, teacher, p),
                        icon: const Icon(Icons.lock_outline_rounded, size: 16),
                        label: const Text('Verrouiller PV', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.deepPurple,
                          foregroundColor: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
