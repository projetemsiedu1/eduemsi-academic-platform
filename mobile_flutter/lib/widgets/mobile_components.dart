import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import '../core/constants.dart';
import '../models/seance_model.dart';

class OfflineCacheBanner extends StatelessWidget {
  final VoidCallback onRetry;

  const OfflineCacheBanner({super.key, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFFFEF3C7),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFFCD34D)),
      ),
      child: Row(
        children: [
          const Icon(Icons.cloud_off_rounded, size: 18, color: Color(0xFFB45309)),
          const SizedBox(width: 8),
          const Expanded(
            child: Text(
              'Mode hors-ligne · Données synchronisées affichées depuis le cache local.',
              style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: Color(0xFF92400E)),
            ),
          ),
          TextButton(
            onPressed: onRetry,
            style: TextButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              minimumSize: Size.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            child: const Text('Réessayer', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }
}

class AcademicProfileBanner extends StatelessWidget {
  final String title;
  final String subtitle;
  final String badgeLabel;
  final Color badgeColor;
  final List<Widget> chips;

  const AcademicProfileBanner({
    super.key,
    required this.title,
    required this.subtitle,
    required this.badgeLabel,
    this.badgeColor = AppConstants.primaryGreen,
    this.chips = const [],
  });

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.96, end: 1.0),
      duration: const Duration(milliseconds: 280),
      curve: Curves.easeOutCubic,
      builder: (context, scale, child) => Transform.scale(scale: scale, child: child),
      child: Container(
        margin: const EdgeInsets.fromLTRB(16, 12, 16, 4),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [AppConstants.primaryDark, Color(0xFF065F46)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: AppConstants.primaryGreen.withValues(alpha: 0.18),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        subtitle,
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.white.withValues(alpha: 0.85),
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: badgeColor == AppConstants.dangerRed
                        ? AppConstants.dangerRed
                        : Colors.white.withValues(alpha: 0.18),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: Colors.white.withValues(alpha: 0.25)),
                  ),
                  child: Text(
                    badgeLabel,
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
            if (chips.isNotEmpty) ...[
              const SizedBox(height: 12),
              Wrap(spacing: 8, runSpacing: 6, children: chips),
            ],
          ],
        ),
      ),
    );
  }
}

class BannerInfoChip extends StatelessWidget {
  final IconData icon;
  final String label;

  const BannerInfoChip({super.key, required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: Colors.white),
          const SizedBox(width: 5),
          Text(
            label,
            style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: Colors.white),
          ),
        ],
      ),
    );
  }
}

class DaySelectorBar extends StatelessWidget {
  final String selectedDay;
  final ValueChanged<String> onSelected;
  final int Function(String day)? countForDay;

  const DaySelectorBar({
    super.key,
    required this.selectedDay,
    required this.onSelected,
    this.countForDay,
  });

  @override
  Widget build(BuildContext context) {
    final today = AppConstants.todayDayName();

    return SizedBox(
      height: 52,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        itemCount: AppConstants.joursSemaine.length,
        itemBuilder: (context, index) {
          final jour = AppConstants.joursSemaine[index];
          final isSelected = jour == selectedDay;
          final isToday = jour == today;
          final count = countForDay != null ? countForDay!(jour) : null;

          final labelText = count != null && count > 0
              ? '${jour.substring(0, 3)} ($count)'
              : jour.substring(0, 3);

          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: ChoiceChip(
              label: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    labelText,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                      color: isSelected ? Colors.white : AppConstants.slateDark,
                    ),
                  ),
                  if (isToday) ...[
                    const SizedBox(width: 4),
                    Container(
                      width: 6,
                      height: 6,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: isSelected ? Colors.white : AppConstants.primaryGreen,
                      ),
                    ),
                  ],
                ],
              ),
              selected: isSelected,
              showCheckmark: false,
              selectedColor: AppConstants.primaryGreen,
              backgroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
                side: BorderSide(
                  color: isSelected ? AppConstants.primaryGreen : AppConstants.borderGrey,
                ),
              ),
              onSelected: (selected) {
                if (selected) onSelected(jour);
              },
            ),
          );
        },
      ),
    );
  }
}

class SessionCard extends StatelessWidget {
  final SeanceModel seance;
  final bool showGroupInsteadOfTeacher;

  const SessionCard({
    super.key,
    required this.seance,
    this.showGroupInsteadOfTeacher = false,
  });

  @override
  Widget build(BuildContext context) {
    Color typeColor = AppConstants.primaryGreen;
    if (seance.typeSeance == 'TP') typeColor = AppConstants.infoBlue;
    if (seance.typeSeance == 'TD') typeColor = Colors.purple.shade700;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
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
                Row(
                  children: [
                    Icon(Icons.access_time_rounded, size: 15, color: typeColor),
                    const SizedBox(width: 6),
                    Text(
                      '${seance.heureDebut} - ${seance.heureFin}',
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: AppConstants.slateDark),
                    ),
                  ],
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                  decoration: BoxDecoration(
                    color: typeColor.withValues(alpha: 0.10),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    seance.typeSeance,
                    style: TextStyle(color: typeColor, fontWeight: FontWeight.bold, fontSize: 11),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              seance.moduleIntitule,
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: AppConstants.slateDark),
            ),
            if (seance.moduleCode.isNotEmpty) ...[
              const SizedBox(height: 2),
              Text(
                seance.moduleCode,
                style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: AppConstants.slateMuted),
              ),
            ],
            const SizedBox(height: 10),
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF1F5F9),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.meeting_room_outlined, size: 13, color: AppConstants.slateMuted),
                      const SizedBox(width: 4),
                      Text(
                        seance.salleCode.isEmpty ? 'Salle N/A' : seance.salleCode,
                        style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppConstants.slateDark),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Row(
                    children: [
                      Icon(
                        showGroupInsteadOfTeacher ? Icons.groups_outlined : Icons.person_outline,
                        size: 14,
                        color: AppConstants.slateMuted,
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          showGroupInsteadOfTeacher
                              ? (seance.groupeCode.isEmpty ? 'Groupe N/A' : seance.groupeCode)
                              : (seance.enseignantNom.isEmpty ? 'Enseignant' : seance.enseignantNom),
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 12, color: AppConstants.slateMuted, fontWeight: FontWeight.w500),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class AcademicEmptyState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final String? lottieUrl;
  final Widget? action;

  const AcademicEmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    this.lottieUrl,
    this.action,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (lottieUrl != null)
              SizedBox(
                height: 110,
                width: 110,
                child: Lottie.network(
                  lottieUrl!,
                  errorBuilder: (_, __, ___) => _FallbackIconBadge(icon: icon),
                ),
              )
            else
              _FallbackIconBadge(icon: icon),
            const SizedBox(height: 14),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppConstants.slateDark),
            ),
            const SizedBox(height: 6),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 13, color: AppConstants.slateMuted, height: 1.4),
            ),
            if (action != null) ...[
              const SizedBox(height: 16),
              action!,
            ],
          ],
        ),
      ),
    );
  }
}

class _FallbackIconBadge extends StatelessWidget {
  final IconData icon;
  const _FallbackIconBadge({required this.icon});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppConstants.primarySoft,
        shape: BoxShape.circle,
        border: Border.all(color: const Color(0xFFA7F3D0)),
      ),
      child: Icon(icon, size: 42, color: AppConstants.primaryGreen),
    );
  }
}
