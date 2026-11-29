import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants.dart';
import '../../models/pfe_model.dart';
import '../../models/student_profile_model.dart';
import '../../providers/student_provider.dart';

class StudentPfeTab extends StatefulWidget {
  const StudentPfeTab({super.key});

  @override
  State<StudentPfeTab> createState() => _StudentPfeTabState();
}

class _StudentPfeTabState extends State<StudentPfeTab> {
  String _search = '';

  String _statutLabel(String statut) {
    switch (statut) {
      case 'SOUMIS':
        return 'Soumis (En attente validation)';
      case 'EN_ATTENTE_JURY':
        return 'Validé · Attente du jury IA';
      case 'JURY_AFFECTE':
        return 'Jury affecté · Convocation prête';
      case 'SOUTENU':
        return 'Soutenu (Admis)';
      case 'AJOURNE':
        return 'Ajourné';
      case 'REJETE':
        return 'Refusé / À corriger';
      default:
        return statut;
    }
  }

  Color _statutColor(String statut) {
    switch (statut) {
      case 'SOUTENU':
        return AppConstants.primaryGreen;
      case 'JURY_AFFECTE':
        return Colors.deepPurple;
      case 'EN_ATTENTE_JURY':
        return AppConstants.infoBlue;
      case 'REJETE':
      case 'AJOURNE':
        return AppConstants.dangerRed;
      default:
        return AppConstants.accentGold;
    }
  }

  int _stepIndex(String statut) {
    if (statut == 'EN_ATTENTE_JURY') return 1;
    if (statut == 'JURY_AFFECTE') return 2;
    if (statut == 'SOUTENU' || statut == 'AJOURNE') return 3;
    return 0;
  }

  void _openStageProposalSheet(BuildContext context, StudentProvider student) {
    final titreCtrl = TextEditingController();
    final entrepriseCtrl = TextEditingController();
    final techCtrl = TextEditingController();
    final resumeCtrl = TextEditingController();
    bool busy = false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (sheetCtx) => StatefulBuilder(
        builder: (ctx, setModalState) => SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(20, 20, 20, MediaQuery.of(ctx).viewInsets.bottom + 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Proposer mon sujet de stage PFE',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppConstants.slateDark),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: titreCtrl,
                decoration: InputDecoration(
                  labelText: 'Titre du PFE *',
                  filled: true,
                  fillColor: AppConstants.slateLight,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: entrepriseCtrl,
                decoration: InputDecoration(
                  labelText: 'Entreprise d\'accueil *',
                  filled: true,
                  fillColor: AppConstants.slateLight,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: techCtrl,
                decoration: InputDecoration(
                  labelText: 'Technologies clés',
                  hintText: 'Ex: Spring Boot, Flutter, Docker...',
                  filled: true,
                  fillColor: AppConstants.slateLight,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: resumeCtrl,
                maxLines: 3,
                decoration: InputDecoration(
                  labelText: 'Résumé & problématique *',
                  filled: true,
                  fillColor: AppConstants.slateLight,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                icon: busy
                    ? const SizedBox(
                        height: 16,
                        width: 16,
                        child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                      )
                    : const Icon(Icons.check_circle_outline_rounded),
                label: Text(busy ? 'Soumission...' : 'Soumettre mon PFE'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppConstants.primaryGreen,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                onPressed: busy
                    ? null
                    : () async {
                        if (titreCtrl.text.trim().isEmpty ||
                            entrepriseCtrl.text.trim().isEmpty ||
                            resumeCtrl.text.trim().isEmpty) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Veuillez remplir tous les champs obligatoires (*).')),
                          );
                          return;
                        }
                        setModalState(() => busy = true);
                        try {
                          await student.soumettreSujetStage(
                            titre: titreCtrl.text,
                            entrepriseAccueil: entrepriseCtrl.text,
                            resume: resumeCtrl.text,
                            technologiesCles: techCtrl.text,
                          );
                          if (ctx.mounted) Navigator.of(ctx).pop();
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Sujet de stage PFE soumis pour validation.'),
                                backgroundColor: AppConstants.primaryGreen,
                              ),
                            );
                          }
                        } catch (e) {
                          setModalState(() => busy = false);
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

  Future<void> _confirmChoisirSujet(BuildContext context, StudentProvider student, SujetCatalogueModel sujet) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Réserver ce sujet PFE ?'),
        content: Text(
          'Vous allez choisir :\n« ${sujet.titre} »\nEncadré par ${sujet.enseignantNomComplet ?? 'Enseignant EMSI'}.',
        ),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: const Text('Annuler')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppConstants.primaryGreen, foregroundColor: Colors.white),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Confirmer'),
          ),
        ],
      ),
    );
    if (confirm != true || !context.mounted) return;
    try {
      await student.choisirSujetCatalogue(sujet.id);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Sujet réservé avec succès !'), backgroundColor: AppConstants.primaryGreen),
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
    final student = Provider.of<StudentProvider>(context);

    if (student.isLoading && student.monPfe == null && student.sujetsCatalogue.isEmpty) {
      return const Center(child: CircularProgressIndicator(color: AppConstants.primaryGreen));
    }

    final PfeModel? pfe = student.monPfe;
    final showCatalog = pfe == null || pfe.statut == 'REJETE';

    return RefreshIndicator(
      color: AppConstants.primaryGreen,
      onRefresh: student.loadData,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        children: [
          if (pfe != null) ...[
            _buildProjectDetails(pfe),
            if (showCatalog) const SizedBox(height: 16),
          ],
          if (showCatalog) _buildSelectionSection(context, student),
        ],
      ),
    );
  }

  Widget _buildProjectDetails(PfeModel pfe) {
    final statusColor = _statutColor(pfe.statut);
    final activeStep = _stepIndex(pfe.statut);
    const steps = ['Soumis', 'Validé', 'Jury', 'Soutenance'];

    return Column(
      children: [
        if (pfe.statut != 'REJETE')
          Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppConstants.borderGrey),
            ),
            child: Row(
              children: List.generate(steps.length, (i) {
                final done = i <= activeStep;
                return Expanded(
                  child: Column(
                    children: [
                      CircleAvatar(
                        radius: 13,
                        backgroundColor: done ? AppConstants.primaryGreen : const Color(0xFFE2E8F0),
                        child: Text(
                          '${i + 1}',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: done ? Colors.white : AppConstants.slateMuted,
                          ),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        steps[i],
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: done ? FontWeight.bold : FontWeight.normal,
                          color: done ? AppConstants.primaryGreen : AppConstants.slateMuted,
                        ),
                      ),
                    ],
                  ),
                );
              }),
            ),
          ),
        Card(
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
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: statusColor.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    _statutLabel(pfe.statut),
                    style: TextStyle(color: statusColor, fontSize: 12, fontWeight: FontWeight.bold),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  pfe.titre,
                  style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: AppConstants.slateDark),
                ),
                const SizedBox(height: 6),
                Text(
                  'Équipe : ${pfe.binomeEtudiants}',
                  style: TextStyle(fontSize: 13, color: Colors.grey.shade700, fontWeight: FontWeight.w500),
                ),
                if (pfe.entrepriseAccueil != null && pfe.entrepriseAccueil!.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    'Organisme : ${pfe.entrepriseAccueil}',
                    style: const TextStyle(fontSize: 13, color: AppConstants.primaryGreen, fontWeight: FontWeight.w600),
                  ),
                ],
                const SizedBox(height: 10),
                Text(
                  pfe.resume,
                  style: TextStyle(fontSize: 13, color: Colors.grey.shade800, height: 1.4),
                ),
                if (pfe.technologiesCles != null && pfe.technologiesCles!.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  Text('Technologies : ${pfe.technologiesCles}', style: TextStyle(fontSize: 12, color: Colors.grey.shade600)),
                ],
                if (pfe.statut == 'REJETE' && pfe.commentaireValidation != null) ...[
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFEF2F2),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: const Color(0xFFFECACA)),
                    ),
                    child: Text('Motif : ${pfe.commentaireValidation}', style: const TextStyle(color: AppConstants.dangerRed, fontSize: 12)),
                  ),
                ],
              ],
            ),
          ),
        ),
        if (pfe.pvVerrouille && pfe.noteFinale != null) ...[
          const SizedBox(height: 12),
          Card(
            elevation: 0,
            color: AppConstants.primarySoft,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
              side: const BorderSide(color: AppConstants.primaryGreen, width: 1.5),
            ),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('RÉSULTAT DE SOUTENANCE', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppConstants.primaryDark)),
                      const SizedBox(height: 4),
                      Text(pfe.mention ?? 'Validé', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppConstants.slateDark)),
                    ],
                  ),
                  Text('${pfe.noteFinale!.toStringAsFixed(2)} / 20', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: AppConstants.primaryGreen)),
                ],
              ),
            ),
          ),
        ],
        if (pfe.juryMembers.isNotEmpty) ...[
          const SizedBox(height: 12),
          Card(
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
                  const Text('Convocation & Jury Officiel', style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: AppConstants.slateDark)),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      const Icon(Icons.calendar_today_rounded, size: 15, color: AppConstants.primaryGreen),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          pfe.dateSoutenance != null
                              ? pfe.dateSoutenance!.replaceAll('T', ' à ').substring(0, pfe.dateSoutenance!.length >= 16 ? 16 : pfe.dateSoutenance!.length)
                              : 'Date à confirmer',
                          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      const Icon(Icons.location_on_outlined, size: 15, color: AppConstants.primaryGreen),
                      const SizedBox(width: 6),
                      Text('Salle : ${pfe.salleSoutenanceCode ?? 'À définir'}', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                    ],
                  ),
                  const Divider(height: 22),
                  ...pfe.juryMembers.map(
                    (m) => Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(m.role, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppConstants.primaryGreen)),
                          Text(m.nom, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500)),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildSelectionSection(BuildContext context, StudentProvider student) {
    final filtered = student.sujetsCatalogue.where((s) {
      if (_search.trim().isEmpty) return true;
      final q = _search.toLowerCase();
      return s.titre.toLowerCase().contains(q) ||
          (s.technologies ?? '').toLowerCase().contains(q) ||
          (s.enseignantNomComplet ?? '').toLowerCase().contains(q);
    }).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppConstants.primarySoft,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: const Color(0xFFA7F3D0)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Soumettre ou choisir votre sujet PFE',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: AppConstants.primaryDark),
              ),
              const SizedBox(height: 4),
              const Text(
                'Proposez votre propre stage en entreprise ou sélectionnez un sujet encadré depuis le catalogue.',
                style: TextStyle(fontSize: 12, color: Color(0xFF065F46)),
              ),
              const SizedBox(height: 12),
              ElevatedButton.icon(
                onPressed: () => _openStageProposalSheet(context, student),
                icon: const Icon(Icons.business_center_outlined, size: 18),
                label: const Text('Proposer mon sujet de stage'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppConstants.primaryGreen,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        TextField(
          onChanged: (v) => setState(() => _search = v),
          decoration: InputDecoration(
            hintText: 'Rechercher un sujet, techno ou encadrant...',
            prefixIcon: const Icon(Icons.search_rounded),
            filled: true,
            fillColor: Colors.white,
            contentPadding: const EdgeInsets.symmetric(vertical: 10),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: AppConstants.borderGrey)),
          ),
        ),
        const SizedBox(height: 12),
        if (filtered.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 20),
            child: Text('Aucun sujet disponible dans le catalogue pour ce critère.', textAlign: TextAlign.center, style: TextStyle(color: AppConstants.slateMuted)),
          )
        else
          ...filtered.map(
            (s) => Card(
              margin: const EdgeInsets.only(bottom: 10),
              elevation: 0,
              color: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
                side: const BorderSide(color: AppConstants.borderGrey),
              ),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        if (s.filiereCode != null)
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(color: const Color(0xFFEFF6FF), borderRadius: BorderRadius.circular(8)),
                            child: Text(s.filiereCode!, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: AppConstants.infoBlue)),
                          ),
                        Text(
                          '${s.placesOccupees}/${s.placesMax} place(s)',
                          style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: AppConstants.slateMuted),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(s.titre, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppConstants.slateDark)),
                    if (s.enseignantNomComplet != null) ...[
                      const SizedBox(height: 3),
                      Text('Encadrant : ${s.enseignantNomComplet}', style: const TextStyle(fontSize: 12, color: AppConstants.primaryGreen, fontWeight: FontWeight.w600)),
                    ],
                    const SizedBox(height: 6),
                    Text(s.description, maxLines: 3, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12, color: Color(0xFF475569))),
                    if (s.technologies != null && s.technologies!.isNotEmpty) ...[
                      const SizedBox(height: 6),
                      Text('Technos : ${s.technologies}', style: const TextStyle(fontSize: 11, color: AppConstants.slateMuted)),
                    ],
                    const SizedBox(height: 10),
                    Align(
                      alignment: Alignment.centerRight,
                      child: ElevatedButton(
                        onPressed: s.estDisponible ? () => _confirmChoisirSujet(context, student, s) : null,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppConstants.primaryGreen,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        ),
                        child: Text(s.estDisponible ? 'Choisir ce sujet' : 'Complet', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}
