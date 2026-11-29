package ma.emsi.academic.controller;

import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.security.SecurityRequirement;
import io.swagger.v3.oas.annotations.tags.Tag;
import lombok.RequiredArgsConstructor;
import ma.emsi.academic.dto.absence.AbsenceDto;
import ma.emsi.academic.dto.absence.EtudiantAlerteAbsenceDto;
import ma.emsi.academic.dto.common.PageResponse;
import ma.emsi.academic.security.SecurityUtils;
import ma.emsi.academic.service.AbsenceService;
import org.springframework.data.domain.Pageable;
import org.springframework.data.domain.Sort;
import org.springframework.data.web.PageableDefault;
import org.springframework.http.ResponseEntity;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.security.core.Authentication;
import org.springframework.web.bind.annotation.*;

import java.util.List;
import java.util.Map;

@RestController
@RequestMapping("/api/v1/absences")
@RequiredArgsConstructor
@Tag(name = "Scolarité & Assiduité", description = "Feuille d'émargement, suivi des absences et seuil critique d'élimination de 20% (18h max)")

@SecurityRequirement(name = "bearerAuth")
public class AbsenceController {

    private final AbsenceService absenceService;

    @GetMapping
    @PreAuthorize("hasAnyRole('SUPER_ADMIN','RESPONSABLE_SCOLARITE','RESPONSABLE_FILIERE','RESPONSABLE_PLANNING','PROFESSEUR_PERMANENT','PROFESSEUR_VACATAIRE')")
    @Operation(summary = "Lister toutes les absences enregistrées avec pagination")
    public ResponseEntity<PageResponse<AbsenceDto>> getAllAbsences(
            @PageableDefault(page = 0, size = 15, sort = "dateSeance", direction = Sort.Direction.DESC) Pageable pageable) {
        return ResponseEntity.ok(absenceService.getAllAbsences(pageable));
    }

    @GetMapping("/me")
    @PreAuthorize("hasAnyRole('ETUDIANT','SUPER_ADMIN')")
    @Operation(summary = "Consulter le bilan complet de ses absences et l'état de la règle des 20% (Étudiant connecté)")
    public ResponseEntity<ma.emsi.academic.dto.absence.BilanAbsenceEtudiantDto> getMesAbsences(Authentication authentication) {
        return ResponseEntity.ok(absenceService.getBilanAbsencesEtudiant(SecurityUtils.requireUsername(authentication)));
    }

    @GetMapping("/etudiant/{etudiantId}")
    @PreAuthorize("hasAnyRole('SUPER_ADMIN','RESPONSABLE_SCOLARITE','RESPONSABLE_FILIERE','RESPONSABLE_PLANNING','PROFESSEUR_PERMANENT','PROFESSEUR_VACATAIRE')")
    @Operation(summary = "Lister les absences d'un étudiant spécifique")
    public ResponseEntity<List<AbsenceDto>> getAbsencesByEtudiant(@PathVariable Long etudiantId) {
        return ResponseEntity.ok(absenceService.getAbsencesByEtudiant(etudiantId));
    }

    @GetMapping("/seuil-elimination")
    @PreAuthorize("hasAnyRole('SUPER_ADMIN','RESPONSABLE_SCOLARITE','RESPONSABLE_FILIERE','RESPONSABLE_PLANNING','PROFESSEUR_PERMANENT','PROFESSEUR_VACATAIRE')")
    @Operation(summary = "Liste des étudiants en alerte ou ayant franchi le seuil d'élimination (20% ou 18h)")
    public ResponseEntity<List<EtudiantAlerteAbsenceDto>> getEtudiantsSeuilCritique() {
        return ResponseEntity.ok(absenceService.getEtudiantsSeuilCritique());
    }

    @PostMapping("/enregistrer")
    @PreAuthorize("hasAnyRole('SUPER_ADMIN','RESPONSABLE_SCOLARITE','RESPONSABLE_FILIERE')")
    @Operation(summary = "Enregistrer une absence pour une séance")
    public ResponseEntity<AbsenceDto> enregistrerAbsence(@RequestBody Map<String, Object> body) {
        Long etudiantId = Long.valueOf(body.get("etudiantId").toString());
        Long seanceId = Long.valueOf(body.get("seanceId").toString());
        String motif = body.getOrDefault("motif", "").toString();
        return ResponseEntity.ok(absenceService.enregistrerAbsence(etudiantId, seanceId, motif));
    }

    @PostMapping("/{id}/justifier-etudiant")
    @PreAuthorize("hasAnyRole('ETUDIANT','SUPER_ADMIN')")
    @Operation(summary = "Soumettre un motif ou certificat pour justifier une absence (en attente de validation scolarité)")
    public ResponseEntity<AbsenceDto> deposerJustificationEtudiant(
            @PathVariable Long id,
            Authentication authentication,
            @RequestBody Map<String, Object> body) {
        String username = SecurityUtils.requireUsername(authentication);
        boolean isSuperAdmin = SecurityUtils.hasAnyRole(authentication, "ROLE_SUPER_ADMIN");
        Object rawMotif = body != null ? body.get("motif") : null;
        String motif = rawMotif != null ? rawMotif.toString() : "";
        return ResponseEntity.ok(absenceService.soumettreJustificationEtudiant(id, username, isSuperAdmin, motif));
    }

    @PatchMapping("/{id}/justifier")
    @PreAuthorize("hasAnyRole('SUPER_ADMIN','RESPONSABLE_SCOLARITE','RESPONSABLE_FILIERE')")
    @Operation(summary = "Justifier ou requalifier une absence d'étudiant avec motif")
    public ResponseEntity<AbsenceDto> justifierAbsence(
            @PathVariable Long id,
            @RequestBody Map<String, Object> body) {
        String motif = body.getOrDefault("motif", "Justificatif médical validé").toString();
        boolean justifiee = body.containsKey("justifiee") ? Boolean.parseBoolean(body.get("justifiee").toString()) : true;
        return ResponseEntity.ok(absenceService.justifierAbsence(id, motif, justifiee));
    }

    @DeleteMapping("/{id}")
    @PreAuthorize("hasAnyRole('SUPER_ADMIN','RESPONSABLE_SCOLARITE','RESPONSABLE_FILIERE')")
    @Operation(summary = "Supprimer un enregistrement d'absence erroné")
    public ResponseEntity<Void> deleteAbsence(@PathVariable Long id) {
        absenceService.deleteAbsence(id);
        return ResponseEntity.noContent().build();
    }
}
