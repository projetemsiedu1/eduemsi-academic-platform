import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import 'package:provider/provider.dart';
import '../../core/constants.dart';
import '../../models/examen_model.dart';
import '../../providers/teacher_provider.dart';

class TeacherRoomControlScreen extends StatefulWidget {
  final ExamenModel examen;

  const TeacherRoomControlScreen({super.key, required this.examen});

  @override
  State<TeacherRoomControlScreen> createState() => _TeacherRoomControlScreenState();
}

class _TeacherRoomControlScreenState extends State<TeacherRoomControlScreen> {
  String _search = '';
  String _statusFilter = 'TOUS'; // TOUS, PRESENT, ABSENT, RADIE

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<TeacherProvider>(context, listen: false).loadRoomPlaces(widget.examen.id);
    });
  }

  Future<void> _markPresence(TeacherProvider teacher, int affectationId, String statut) async {
    final ok = await teacher.updateStudentPresence(affectationId, statut);
    if (!mounted) return;
    if (!ok) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Impossible d\'enregistrer l\'émargement. Vérifiez la connexion serveur.'),
          backgroundColor: AppConstants.dangerRed,
        ),
      );
    }
  }

  void _showFraudeDialog(ExamenAffectationModel place) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Row(
          children: [
            Icon(Icons.warning_amber_rounded, color: AppConstants.dangerRed),
            SizedBox(width: 8),
            Text('Signalement de Fraude', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          ],
        ),
        content: Text(
          'Confirmez-vous le constat d\'une tentative de triche ou non-respect du plan de table pour l\'étudiant :\n\n'
          '${place.etudiantFullName} (${place.codePlace}) ?\n\n'
          'Cette action sera enregistrée officiellement dans le système académique EMSI.',
          style: const TextStyle(fontSize: 13, height: 1.4),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Annuler', style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppConstants.dangerRed,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
            onPressed: () async {
              Navigator.of(ctx).pop();
              final teacher = Provider.of<TeacherProvider>(context, listen: false);
              final ok = await teacher.updateStudentPresence(place.id, 'FRAUDE_SUSPECTEE');
              if (!mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    ok
                        ? 'Fraude signalée et transmise à l\'administration avec succès.'
                        : 'Erreur lors du signalement de fraude.',
                  ),
                  backgroundColor: ok ? AppConstants.dangerRed : AppConstants.slateDark,
                ),
              );
            },
            child: const Text('Confirmer Fraude', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final teacher = Provider.of<TeacherProvider>(context);
    final places = teacher.currentRoomPlaces;

    final presentsCount = places.where((p) => p.statutPresence == 'PRESENT').length;
    final absentsCount = places.where((p) => p.statutPresence == 'ABSENT').length;
    final fraudesCount = places.where((p) => p.statutPresence == 'FRAUDE_SUSPECTEE').length;

    final filtered = places.where((p) {
      if (_statusFilter == 'PRESENT' && p.statutPresence != 'PRESENT') return false;
      if (_statusFilter == 'ABSENT' && p.statutPresence != 'ABSENT') return false;
      if (_statusFilter == 'RADIE' && !p.estRadie) return false;
      if (_search.trim().isNotEmpty) {
        final q = _search.toLowerCase();
        return p.etudiantFullName.toLowerCase().contains(q) ||
            p.etudiantMatricule.toLowerCase().contains(q) ||
            p.codePlace.toLowerCase().contains(q);
      }
      return true;
    }).toList();

    return Scaffold(
      backgroundColor: AppConstants.slateLight,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Salle ${widget.examen.salleCode} · Émargement & Contrôle',
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppConstants.slateDark),
            ),
            Text(
              '${widget.examen.moduleCode} (${widget.examen.groupeCode})',
              style: const TextStyle(fontSize: 12, color: AppConstants.slateMuted, fontWeight: FontWeight.normal),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded, color: AppConstants.slateDark),
            tooltip: 'Actualiser la liste',
            onPressed: () => teacher.loadRoomPlaces(widget.examen.id),
          ),
        ],
      ),
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: const BoxDecoration(
              color: AppConstants.primarySoft,
              border: Border(bottom: BorderSide(color: Color(0xFFA7F3D0))),
            ),
            child: Row(
              children: [
                SizedBox(
                  height: 40,
                  width: 40,
                  child: Lottie.network(
                    'https://assets1.lottiefiles.com/packages/lf20_jbrwutsd.json',
                    errorBuilder: (_, __, ___) => Container(
                      padding: const EdgeInsets.all(8),
                      decoration: const BoxDecoration(color: AppConstants.primaryGreen, shape: BoxShape.circle),
                      child: const Icon(Icons.security_rounded, color: Colors.white, size: 18),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Protocole Anti-Fraude EMSI en Rigueur', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: Color(0xFF065F46))),
                      SizedBox(height: 2),
                      Text('Vérifiez la carte d\'étudiant et la table attribuée (1 siège d\'écart).', style: TextStyle(fontSize: 11, color: Color(0xFF047857))),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
            color: Colors.white,
            child: Column(
              children: [
                TextField(
                  onChanged: (v) => setState(() => _search = v),
                  decoration: InputDecoration(
                    hintText: 'Rechercher nom, matricule ou N° table...',
                    prefixIcon: const Icon(Icons.search_rounded, size: 20),
                    filled: true,
                    fillColor: AppConstants.slateLight,
                    contentPadding: const EdgeInsets.symmetric(vertical: 8),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none),
                  ),
                ),
                const SizedBox(height: 8),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      _buildFilterPill('TOUS', 'Total : ${places.length}', const Color(0xFFF1F5F9), const Color(0xFF334155)),
                      const SizedBox(width: 8),
                      _buildFilterPill('PRESENT', '$presentsCount Présents', AppConstants.primarySoft, const Color(0xFF047857)),
                      const SizedBox(width: 8),
                      _buildFilterPill('ABSENT', '$absentsCount Absents', const Color(0xFFFEF2F2), AppConstants.dangerRed),
                      const SizedBox(width: 8),
                      _buildFilterPill('RADIE', 'Radiés', const Color(0xFFFEF3C7), const Color(0xFFB45309)),
                      if (fraudesCount > 0) ...[
                        const SizedBox(width: 8),
                        _buildStatBadge('$fraudesCount Fraude(s)', const Color(0xFFFEF3C7), const Color(0xFFB45309)),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1, color: AppConstants.borderGrey),
          Expanded(
            child: teacher.isLoadingPlaces
                ? const Center(child: CircularProgressIndicator(color: AppConstants.primaryGreen))
                : RefreshIndicator(
                    color: AppConstants.primaryGreen,
                    onRefresh: () => teacher.loadRoomPlaces(widget.examen.id),
                    child: filtered.isEmpty
                        ? ListView(
                            physics: const AlwaysScrollableScrollPhysics(),
                            children: const [
                              SizedBox(height: 60),
                              Center(
                                child: Text('Aucun étudiant correspondant à ce filtre.', style: TextStyle(color: AppConstants.slateMuted)),
                              ),
                            ],
                          )
                        : ListView.builder(
                            physics: const AlwaysScrollableScrollPhysics(),
                            padding: const EdgeInsets.all(14),
                            itemCount: filtered.length,
                            itemBuilder: (context, index) => _buildStudentCard(teacher, filtered[index]),
                          ),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterPill(String code, String label, Color bg, Color text) {
    final selected = _statusFilter == code;
    return InkWell(
      onTap: () => setState(() => _statusFilter = code),
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: selected ? text : bg,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Text(
          label,
          style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: selected ? Colors.white : text),
        ),
      ),
    );
  }

  Widget _buildStatBadge(String label, Color bg, Color text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(16)),
      child: Text(label, style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: text)),
    );
  }

  Widget _buildStudentCard(TeacherProvider teacher, ExamenAffectationModel p) {
    Color statusColor = AppConstants.slateMuted;
    Color statusBg = const Color(0xFFF1F5F9);

    if (p.statutPresence == 'PRESENT') {
      statusColor = const Color(0xFF047857);
      statusBg = AppConstants.primarySoft;
    } else if (p.statutPresence == 'ABSENT') {
      statusColor = AppConstants.dangerRed;
      statusBg = const Color(0xFFFEF2F2);
    } else if (p.statutPresence == 'FRAUDE_SUSPECTEE') {
      statusColor = const Color(0xFFB45309);
      statusBg = const Color(0xFFFEF3C7);
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: p.statutPresence == 'FRAUDE_SUSPECTEE' ? const Color(0xFFFCA5A5) : AppConstants.borderGrey,
          width: p.statutPresence == 'FRAUDE_SUSPECTEE' ? 1.5 : 1,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: p.estRadie ? const Color(0xFFFEF2F2) : const Color(0xFFF0FDF4),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: p.estRadie ? const Color(0xFFFECACA) : const Color(0xFFA7F3D0)),
                  ),
                  child: Text(
                    p.estRadie ? 'RADIÉ (>20%)' : p.codePlace,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      color: p.estRadie ? AppConstants.dangerRed : const Color(0xFF065F46),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(p.etudiantFullName, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: AppConstants.slateDark)),
                      Text('Matricule : ${p.etudiantMatricule}', style: const TextStyle(fontSize: 11, color: AppConstants.slateMuted)),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(color: statusBg, borderRadius: BorderRadius.circular(20)),
                  child: Text(p.statutPresence, style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: statusColor)),
                ),
              ],
            ),
            const SizedBox(height: 10),
            const Divider(height: 1, color: Color(0xFFF1F5F9)),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                _buildActionButton(
                  label: 'Présent',
                  color: AppConstants.primaryGreen,
                  isSelected: p.statutPresence == 'PRESENT',
                  onTap: () => _markPresence(teacher, p.id, 'PRESENT'),
                ),
                const SizedBox(width: 8),
                _buildActionButton(
                  label: 'Absent',
                  color: AppConstants.dangerRed,
                  isSelected: p.statutPresence == 'ABSENT',
                  onTap: () => _markPresence(teacher, p.id, 'ABSENT'),
                ),
                const SizedBox(width: 8),
                _buildActionButton(
                  label: 'Fraude !',
                  color: AppConstants.accentGold,
                  isSelected: p.statutPresence == 'FRAUDE_SUSPECTEE',
                  onTap: () => _showFraudeDialog(p),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionButton({
    required String label,
    required Color color,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected ? color : color.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: color.withValues(alpha: isSelected ? 1.0 : 0.4)),
        ),
        child: Text(
          label,
          style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: isSelected ? Colors.white : color),
        ),
      ),
    );
  }
}
