package ma.emsi.academic.controller;

import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.security.SecurityRequirement;
import io.swagger.v3.oas.annotations.tags.Tag;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import ma.emsi.academic.dto.common.PageResponse;
import ma.emsi.academic.dto.etudiant.CreateEtudiantRequest;
import ma.emsi.academic.dto.etudiant.EtudiantDto;
import ma.emsi.academic.security.SecurityUtils;
import ma.emsi.academic.service.EtudiantService;
import org.springframework.data.domain.Pageable;
import org.springframework.data.domain.Sort;
import org.springframework.data.web.PageableDefault;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.security.access.AccessDeniedException;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.security.core.Authentication;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/api/v1/etudiants")
@RequiredArgsConstructor
@Tag(name = "Gestion des Étudiants", description = "CRUD complet des étudiants, affectation de groupe et statut d'assiduité")

@SecurityRequirement(name = "bearerAuth")
public class EtudiantController {

    private final EtudiantService etudiantService;

    @GetMapping("/me")
    @PreAuthorize("hasAnyRole('ETUDIANT','SUPER_ADMIN')")
    @Operation(summary = "Consulter le profil complet de l'étudiant connecté")
    public ResponseEntity<EtudiantDto> getMonProfil(Authentication authentication) {
        return ResponseEntity.ok(etudiantService.getMonProfil(SecurityUtils.requireUsername(authentication)));
    }

    @GetMapping("/me/emploi")
    @PreAuthorize("hasAnyRole('ETUDIANT','SUPER_ADMIN')")
    @Operation(summary = "Consulter l'emploi du temps officiel de l'étudiant connecté (séances de son groupe)")
    public ResponseEntity<java.util.List<ma.emsi.academic.dto.seance.SeanceDetailsDto>> getMonEmploiDuTemps(Authentication authentication) {
        return ResponseEntity.ok(etudiantService.getMonEmploiDuTemps(SecurityUtils.requireUsername(authentication)));
    }

    @GetMapping
    @PreAuthorize("hasAnyRole('SUPER_ADMIN','RESPONSABLE_SCOLARITE','RESPONSABLE_FILIERE','RESPONSABLE_PLANNING','RESPONSABLE_PFE','PROFESSEUR_PERMANENT','PROFESSEUR_VACATAIRE')")
    @Operation(summary = "Lister tous les étudiants avec pagination")
    public ResponseEntity<PageResponse<EtudiantDto>> getAllEtudiants(
            @PageableDefault(page = 0, size = 15, sort = "nom", direction = Sort.Direction.ASC) Pageable pageable) {
        return ResponseEntity.ok(etudiantService.getAllEtudiants(pageable));
    }

    @GetMapping("/groupe/{groupeId}")
    @PreAuthorize("hasAnyRole('SUPER_ADMIN','RESPONSABLE_SCOLARITE','RESPONSABLE_FILIERE','RESPONSABLE_PLANNING','RESPONSABLE_PFE','PROFESSEUR_PERMANENT','PROFESSEUR_VACATAIRE','ETUDIANT')")
    @Operation(summary = "Lister les étudiants d'un groupe spécifique")
    public ResponseEntity<PageResponse<EtudiantDto>> getEtudiantsByGroupe(
            @PathVariable Long groupeId,
            Authentication authentication,
            @PageableDefault(page = 0, size = 35, sort = "nom", direction = Sort.Direction.ASC) Pageable pageable) {
        boolean isStaff = SecurityUtils.hasAnyRole(
                authentication,
                "ROLE_SUPER_ADMIN", "ROLE_RESPONSABLE_SCOLARITE", "ROLE_RESPONSABLE_FILIERE",
                "ROLE_RESPONSABLE_PLANNING", "ROLE_RESPONSABLE_PFE",
                "ROLE_PROFESSEUR_PERMANENT", "ROLE_PROFESSEUR_VACATAIRE"
        );
        if (!isStaff) {
            EtudiantDto caller = etudiantService.getMonProfil(SecurityUtils.requireUsername(authentication));
            if (caller.getGroupeId() == null || !caller.getGroupeId().equals(groupeId)) {
                throw new AccessDeniedException("Accès refusé aux étudiants d'un autre groupe.");
            }
        }
        return ResponseEntity.ok(etudiantService.getEtudiantsByGroupe(groupeId, pageable));
    }

    @GetMapping("/{id}")
    @PreAuthorize("hasAnyRole('SUPER_ADMIN','RESPONSABLE_SCOLARITE','RESPONSABLE_FILIERE','RESPONSABLE_PLANNING','RESPONSABLE_PFE','PROFESSEUR_PERMANENT','PROFESSEUR_VACATAIRE')")
    @Operation(summary = "Consulter le profil et le dossier d'un étudiant")
    public ResponseEntity<EtudiantDto> getEtudiantById(@PathVariable Long id) {
        return ResponseEntity.ok(etudiantService.getEtudiantById(id));
    }

    @PostMapping
    @org.springframework.security.access.prepost.PreAuthorize("hasAnyRole('SUPER_ADMIN','RESPONSABLE_SCOLARITE','RESPONSABLE_FILIERE')")
    @Operation(summary = "Inscrire un nouvel étudiant dans un groupe")
    public ResponseEntity<EtudiantDto> createEtudiant(@Valid @RequestBody CreateEtudiantRequest request) {
        return new ResponseEntity<>(etudiantService.createEtudiant(request), HttpStatus.CREATED);
    }

    @PutMapping("/{id}")
    @org.springframework.security.access.prepost.PreAuthorize("hasAnyRole('SUPER_ADMIN','RESPONSABLE_SCOLARITE','RESPONSABLE_FILIERE')")
    @Operation(summary = "Mettre à jour les informations d'un étudiant")
    public ResponseEntity<EtudiantDto> updateEtudiant(@PathVariable Long id, @Valid @RequestBody CreateEtudiantRequest request) {
        return ResponseEntity.ok(etudiantService.updateEtudiant(id, request));
    }

    @DeleteMapping("/{id}")
    @org.springframework.security.access.prepost.PreAuthorize("hasAnyRole('SUPER_ADMIN','RESPONSABLE_SCOLARITE','RESPONSABLE_FILIERE')")
    @Operation(summary = "Supprimer le dossier d'un étudiant")
    public ResponseEntity<Void> deleteEtudiant(@PathVariable Long id) {
        etudiantService.deleteEtudiant(id);
        return ResponseEntity.noContent().build();
    }
}
