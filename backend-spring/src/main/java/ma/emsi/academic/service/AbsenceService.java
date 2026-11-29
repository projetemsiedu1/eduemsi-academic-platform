package ma.emsi.academic.service;

import ma.emsi.academic.dto.absence.AbsenceDto;
import ma.emsi.academic.dto.absence.EtudiantAlerteAbsenceDto;
import ma.emsi.academic.dto.common.PageResponse;
import org.springframework.data.domain.Pageable;

import java.util.List;

public interface AbsenceService {
    PageResponse<AbsenceDto> getAllAbsences(Pageable pageable);
    List<AbsenceDto> getAbsencesByEtudiant(Long etudiantId);
    ma.emsi.academic.dto.absence.BilanAbsenceEtudiantDto getBilanAbsencesEtudiant(String emailOuUsername);
    List<EtudiantAlerteAbsenceDto> getEtudiantsSeuilCritique();
    AbsenceDto enregistrerAbsence(Long etudiantId, Long seanceId, String motif);
    AbsenceDto soumettreJustificationEtudiant(Long absenceId, String username, boolean isSuperAdmin, String motif);
    AbsenceDto justifierAbsence(Long absenceId, String motif, boolean justifiee);
    void deleteAbsence(Long absenceId);
}
