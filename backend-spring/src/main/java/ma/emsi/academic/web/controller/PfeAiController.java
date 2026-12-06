package ma.emsi.academic.web.controller;

import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.security.SecurityRequirement;
import io.swagger.v3.oas.annotations.tags.Tag;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import ma.emsi.academic.domain.enums.StatutPfe;
import ma.emsi.academic.dto.pfe.*;
import ma.emsi.academic.service.PfeService;
import ma.emsi.academic.service.ai.OpenRouterAiService;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.security.core.Authentication;
import org.springframework.security.core.GrantedAuthority;
import org.springframework.web.bind.annotation.*;

import java.util.List;
import java.util.Map;

@RestController
@RequestMapping("/api/v1/pfe")
@RequiredArgsConstructor
@SecurityRequirement(name = "bearerAuth")
@Tag(name = "Gestion PFE & Intelligence Artificielle OpenRouter",
     description = "Workflow complet PFE MySQL, Catalogue sujets, Matching IA 4 membres, Grille d'évaluation EMSI /20 & PV")
public class PfeAiController {

    private final OpenRouterAiService openRouterAiService;
    private final PfeService pfeService;

    private static final List<Map<String, String>> ENSEIGNANTS_FALLBACK = List.of(
        Map.of("id", "1", "nom", "Pr. Alami Karim", "grade", "Docteur", "specialite", "Cloud, Deep Learning & DevOps", "departement", "IIR", "statut", "VACATAIRE"),
        Map.of("id", "2", "nom", "Pr. Benassou Noussair", "grade", "Professeur Habilité (HDR)", "specialite", "Java, Spring Boot, Microservices", "departement", "IIR", "statut", "PERMANENT"),
        Map.of("id", "3", "nom", "Pr. Tazi Kenza", "grade", "Professeur Habilité (HDR)", "specialite", "Recherche Opérationnelle & ERP", "departement", "GI", "statut", "PERMANENT"),
        Map.of("id", "4", "nom", "Pr. Abod Brahim", "grade", "Professeur Habilité (HDR)", "specialite", "Architecture Réseaux & PFE", "departement", "IIR", "statut", "PERMANENT")
    );

    // ================= CONSULTATION & CRUD PROJETS PFE (PERSISTANTS) =================

    @GetMapping
    @Operation(summary = "Lister tous les projets PFE avec filtre optionnel par statut")
    public ResponseEntity<List<PfeProjectDto>> listerTousLesPfe(
            @RequestParam(required = false) StatutPfe statut) {
        return ResponseEntity.ok(pfeService.listProjets(statut));
    }

    @GetMapping("/me")
    @PreAuthorize("hasAnyRole('ETUDIANT','SUPER_ADMIN')")
    @Operation(summary = "Consulter le projet PFE actif (ou dernier rejeté) de l'étudiant connecté")
    public ResponseEntity<PfeProjectDto> getMonPfe(Authentication authentication) {
        String username = authentication != null ? authentication.getName() : "etudiant";
        PfeProjectDto dto = pfeService.getMonPfe(username);
        if (dto == null) {
            return ResponseEntity.noContent().build();
        }
        return ResponseEntity.ok(dto);
    }

    @PostMapping("/me")
    @PreAuthorize("hasAnyRole('ETUDIANT','SUPER_ADMIN')")
    @Operation(summary = "Soumettre un sujet de stage PFE (monôme ou binôme du même groupe)")
    public ResponseEntity<PfeProjectDto> soumettreSujetStage(
            Authentication authentication,
            @Valid @RequestBody SoumettreSujetStageRequest request) {
        String username = authentication != null ? authentication.getName() : "etudiant";
        return new ResponseEntity<>(pfeService.soumettreSujetStage(username, request), HttpStatus.CREATED);
    }

    // ================= CATALOGUE DES SUJETS PFE =================

    @GetMapping("/sujets")
    @Operation(summary = "Lister les sujets PFE du catalogue (filtrés par filière et disponibilité pour les étudiants)")
    public ResponseEntity<List<SujetCatalogueDto>> getSujetsCatalogue(Authentication authentication) {
        String username = authentication != null ? authentication.getName() : "";
        String role = extractRole(authentication);
        return ResponseEntity.ok(pfeService.getSujetsCatalogue(username, role));
    }

    @GetMapping("/sujets/mes-sujets")
    @PreAuthorize("hasAnyRole('PROFESSEUR_PERMANENT','PROFESSEUR_VACATAIRE','SUPER_ADMIN','RESPONSABLE_PFE')")
    @Operation(summary = "Lister les sujets PFE proposés par l'enseignant connecté")
    public ResponseEntity<List<SujetCatalogueDto>> getMesSujets(Authentication authentication) {
        String username = authentication != null ? authentication.getName() : "prof_permanent";
        return ResponseEntity.ok(pfeService.getMesSujets(username));
    }

    @PostMapping("/sujets")
    @PreAuthorize("hasAnyRole('PROFESSEUR_PERMANENT','PROFESSEUR_VACATAIRE','SUPER_ADMIN','RESPONSABLE_PFE')")
    @Operation(summary = "Proposer un nouveau sujet PFE dans le catalogue")
    public ResponseEntity<SujetCatalogueDto> createSujet(
            Authentication authentication,
            @Valid @RequestBody CreateSujetCatalogueRequest request) {
        String username = authentication != null ? authentication.getName() : "prof_permanent";
        return new ResponseEntity<>(pfeService.createSujetCatalogue(username, request), HttpStatus.CREATED);
    }

    @PutMapping("/sujets/{id}")
    @PreAuthorize("hasAnyRole('PROFESSEUR_PERMANENT','PROFESSEUR_VACATAIRE','SUPER_ADMIN','RESPONSABLE_PFE')")
    @Operation(summary = "Modifier un sujet du catalogue")
    public ResponseEntity<SujetCatalogueDto> updateSujet(
            Authentication authentication,
            @PathVariable Long id,
            @Valid @RequestBody CreateSujetCatalogueRequest request) {
        String username = authentication != null ? authentication.getName() : "prof_permanent";
        boolean isPrivileged = hasRole(authentication, "ROLE_SUPER_ADMIN", "ROLE_RESPONSABLE_PFE");
        return ResponseEntity.ok(pfeService.updateSujetCatalogue(username, isPrivileged, id, request));
    }

    @DeleteMapping("/sujets/{id}")
    @PreAuthorize("hasAnyRole('PROFESSEUR_PERMANENT','PROFESSEUR_VACATAIRE','SUPER_ADMIN','RESPONSABLE_PFE')")
    @Operation(summary = "Supprimer un sujet du catalogue")
    public ResponseEntity<Void> deleteSujet(Authentication authentication, @PathVariable Long id) {
        String username = authentication != null ? authentication.getName() : "prof_permanent";
        boolean isPrivileged = hasRole(authentication, "ROLE_SUPER_ADMIN", "ROLE_RESPONSABLE_PFE");
        pfeService.deleteSujetCatalogue(username, isPrivileged, id);
        return ResponseEntity.noContent().build();
    }

    @PostMapping("/sujets/{id}/choisir")
    @PreAuthorize("hasAnyRole('ETUDIANT','SUPER_ADMIN')")
    @Operation(summary = "Choisir un sujet du catalogue (avec binôme optionnel du même groupe)")
    public ResponseEntity<PfeProjectDto> choisirSujet(
            Authentication authentication,
            @PathVariable Long id,
            @RequestBody(required = false) ChoisirSujetRequest request) {
        String username = authentication != null ? authentication.getName() : "etudiant";
        return new ResponseEntity<>(pfeService.choisirSujetCatalogue(username, id, request), HttpStatus.CREATED);
    }

    // ================= JURYS ENSEIGNANT CONNECTÉ =================

    @GetMapping("/jurys/me")
    @PreAuthorize("hasAnyRole('PROFESSEUR_PERMANENT','PROFESSEUR_VACATAIRE','SUPER_ADMIN','RESPONSABLE_PFE')")
    @Operation(summary = "Lister les soutenances où l'enseignant connecté est membre du jury")
    public ResponseEntity<List<PfeProjectDto>> getMesJurys(Authentication authentication) {
        String username = authentication != null ? authentication.getName() : "prof_permanent";
        return ResponseEntity.ok(pfeService.getMesJurys(username));
    }

    // ================= GESTION PROJET BY ID & WORKFLOW =================

    @GetMapping("/{id}")
    @Operation(summary = "Consulter le détail complet d'un projet PFE")
    public ResponseEntity<PfeProjectDto> getPfeById(@PathVariable Long id) {
        return ResponseEntity.ok(pfeService.getProjet(id));
    }

    @PutMapping("/{id}")
    @PreAuthorize("hasAnyRole('SUPER_ADMIN','RESPONSABLE_PFE','RESPONSABLE_FILIERE')")
    @Operation(summary = "Mettre à jour un projet PFE")
    public ResponseEntity<PfeProjectDto> modifierPfe(
            @PathVariable Long id,
            @Valid @RequestBody CreatePfeProjectRequest request) {
        return ResponseEntity.ok(pfeService.updateProjet(id, request));
    }

    @DeleteMapping("/{id}")
    @PreAuthorize("hasAnyRole('SUPER_ADMIN','RESPONSABLE_PFE','RESPONSABLE_FILIERE')")
    @Operation(summary = "Supprimer un projet PFE")
    public ResponseEntity<Void> supprimerPfe(@PathVariable Long id) {
        pfeService.deleteProjet(id);
        return ResponseEntity.noContent().build();
    }

    @PatchMapping("/{id}/valider-sujet")
    @PreAuthorize("hasAnyRole('SUPER_ADMIN','RESPONSABLE_PFE','RESPONSABLE_FILIERE')")
    @Operation(summary = "Valider ou rejeter un sujet PFE soumis (SOUMIS -> EN_ATTENTE_JURY | REJETE)")
    public ResponseEntity<PfeProjectDto> validerSujet(
            @PathVariable Long id,
            @Valid @RequestBody ValiderSujetRequest request) {
        return ResponseEntity.ok(pfeService.validerSujet(id, request));
    }

    @PostMapping("/{id}/proposer-jury")
    @PreAuthorize("hasAnyRole('SUPER_ADMIN','RESPONSABLE_PFE','RESPONSABLE_FILIERE')")
    @Operation(summary = "Proposer une composition de jury à 4 membres via l'IA OpenRouter (sans persister)")
    public ResponseEntity<MatchJuryResponse> proposerJury(@PathVariable Long id) {
        return ResponseEntity.ok(pfeService.proposerJury(id));
    }

    @PostMapping("/{id}/jury")
    @PreAuthorize("hasAnyRole('SUPER_ADMIN','RESPONSABLE_PFE','RESPONSABLE_FILIERE')")
    @Operation(summary = "Affecter officiellement le jury, la salle et la date de soutenance avec notifications")
    public ResponseEntity<PfeProjectDto> planifierJury(
            @PathVariable Long id,
            @Valid @RequestBody PlanifierSoutenanceRequest request) {
        return ResponseEntity.ok(pfeService.planifierJury(id, request));
    }

    // ================= GRILLE D'ÉVALUATION /20 & PV DE SOUTENANCE =================

    @GetMapping("/{id}/evaluations")
    @Operation(summary = "Consulter les évaluations saisies par les membres du jury")
    public ResponseEntity<List<EvaluationPfeDto>> getEvaluations(@PathVariable Long id) {
        return ResponseEntity.ok(pfeService.getEvaluations(id));
    }

    @PutMapping("/{id}/evaluations/me")
    @PreAuthorize("hasAnyRole('PROFESSEUR_PERMANENT','PROFESSEUR_VACATAIRE','SUPER_ADMIN','RESPONSABLE_PFE')")
    @Operation(summary = "Saisir ou modifier sa grille d'évaluation EMSI (/20) en tant que membre du jury")
    public ResponseEntity<EvaluationPfeDto> evaluerMoi(
            Authentication authentication,
            @PathVariable Long id,
            @Valid @RequestBody EvaluationPfeRequest request) {
        String username = authentication != null ? authentication.getName() : "prof_permanent";
        return ResponseEntity.ok(pfeService.enregistrerEvaluationMoi(id, username, request));
    }

    @PutMapping("/{id}/evaluations/{enseignantId}")
    @PreAuthorize("hasAnyRole('SUPER_ADMIN','RESPONSABLE_PFE')")
    @Operation(summary = "Saisir ou mettre à jour la grille d'évaluation pour un membre désigné du jury")
    public ResponseEntity<EvaluationPfeDto> evaluerParMembre(
            @PathVariable Long id,
            @PathVariable Long enseignantId,
            @Valid @RequestBody EvaluationPfeRequest request) {
        return ResponseEntity.ok(pfeService.enregistrerEvaluationPourEnseignant(id, enseignantId, request));
    }

    @PostMapping("/{id}/pv/verrouiller")
    @PreAuthorize("hasAnyRole('PROFESSEUR_PERMANENT','PROFESSEUR_VACATAIRE','SUPER_ADMIN','RESPONSABLE_PFE')")
    @Operation(summary = "Calculer la note finale, attribuer la mention marocaine et verrouiller le PV (Président HDR)")
    public ResponseEntity<PvSoutenanceDto> verrouillerPv(
            Authentication authentication,
            @PathVariable Long id) {
        String username = authentication != null ? authentication.getName() : "prof_permanent";
        boolean isSuperAdmin = hasRole(authentication, "ROLE_SUPER_ADMIN");
        return ResponseEntity.ok(pfeService.verrouillerPv(id, username, isSuperAdmin));
    }

    @GetMapping("/{id}/pv")
    @Operation(summary = "Consulter le Procès-Verbal de soutenance PFE")
    public ResponseEntity<PvSoutenanceDto> getPv(@PathVariable Long id) {
        return ResponseEntity.ok(pfeService.getPv(id));
    }

    // ================= CYCLE DE VIE STAGE, ENCADREMENTS, CAHIER & RAPPORTS =================

    @PutMapping("/me/documents-stage")
    @PreAuthorize("hasAnyRole('ETUDIANT','SUPER_ADMIN')")
    @Operation(summary = "Déposer les documents de stage (Avant Stage) pour vérification par le comité/respo PFE")
    public ResponseEntity<PfeProjectDto> soumettreDocumentsStage(
            Authentication authentication,
            @Valid @RequestBody DocumentsStageRequest request) {
        String username = authentication != null ? authentication.getName() : "etudiant";
        return ResponseEntity.ok(pfeService.soumettreDocumentsStage(username, request));
    }

    @PatchMapping("/{id}/verifier-stage")
    @PreAuthorize("hasAnyRole('SUPER_ADMIN','RESPONSABLE_PFE','RESPONSABLE_FILIERE')")
    @Operation(summary = "Valider ou demander correction des documents de stage (Comité / Respo PFE)")
    public ResponseEntity<PfeProjectDto> verifierDocumentsStage(
            Authentication authentication,
            @PathVariable Long id,
            @Valid @RequestBody VerifierStageRequest request) {
        String username = authentication != null ? authentication.getName() : "resp_pfe";
        return ResponseEntity.ok(pfeService.verifierDocumentsStage(id, username, request));
    }

    @GetMapping("/{id}/recommander-encadrants")
    @PreAuthorize("hasAnyRole('SUPER_ADMIN','RESPONSABLE_PFE','RESPONSABLE_FILIERE','RESPONSABLE_PLANNING')")
    @Operation(summary = "Recommander des encadrants académiques selon le sujet et technologies du PFE")
    public ResponseEntity<List<EncadrantRecommandationDto>> recommanderEncadrants(@PathVariable Long id) {
        return ResponseEntity.ok(pfeService.recommanderEncadrants(id));
    }

    @PostMapping("/{id}/affecter-encadrant")
    @PreAuthorize("hasAnyRole('SUPER_ADMIN','RESPONSABLE_PFE','RESPONSABLE_FILIERE')")
    @Operation(summary = "Affecter l'encadrant académique et la fréquence des séances (30min/sem ou 1h/15j)")
    public ResponseEntity<PfeProjectDto> affecterEncadrant(
            @PathVariable Long id,
            @Valid @RequestBody AffecterEncadrantRequest request) {
        return ResponseEntity.ok(pfeService.affecterEncadrant(id, request));
    }

    @GetMapping("/encadrements/me")
    @PreAuthorize("hasAnyRole('PROFESSEUR_PERMANENT','PROFESSEUR_VACATAIRE','SUPER_ADMIN','RESPONSABLE_PFE')")
    @Operation(summary = "Lister tous les étudiants et PFE affectés en encadrement au professeur connecté (avec contacts)")
    public ResponseEntity<List<PfeProjectDto>> getMesEncadrements(Authentication authentication) {
        String username = authentication != null ? authentication.getName() : "prof_permanent";
        return ResponseEntity.ok(pfeService.getMesEncadrements(username));
    }

    @GetMapping("/cahier/me")
    @PreAuthorize("hasAnyRole('PROFESSEUR_PERMANENT','PROFESSEUR_VACATAIRE','SUPER_ADMIN','RESPONSABLE_PFE')")
    @Operation(summary = "Consulter le cahier d'encadrement global du professeur connecté")
    public ResponseEntity<List<CahierSeanceDto>> getMonCahier(Authentication authentication) {
        String username = authentication != null ? authentication.getName() : "prof_permanent";
        return ResponseEntity.ok(pfeService.getMonCahierEncadrement(username));
    }

    @GetMapping("/{id}/cahier")
    @Operation(summary = "Consulter le cahier d'encadrement d'un projet PFE")
    public ResponseEntity<List<CahierSeanceDto>> getCahierProjet(@PathVariable Long id) {
        return ResponseEntity.ok(pfeService.getCahierProjet(id));
    }

    @PostMapping("/{id}/cahier")
    @PreAuthorize("hasAnyRole('PROFESSEUR_PERMANENT','PROFESSEUR_VACATAIRE','SUPER_ADMIN','RESPONSABLE_PFE')")
    @Operation(summary = "Ajouter une séance au cahier d'encadrement (mois 8 exclu, mois 9+ vérification rapport)")
    public ResponseEntity<CahierSeanceDto> ajouterSeanceCahier(
            Authentication authentication,
            @PathVariable Long id,
            @Valid @RequestBody CreateCahierSeanceRequest request) {
        String username = authentication != null ? authentication.getName() : "prof_permanent";
        boolean isPrivileged = hasRole(authentication, "ROLE_SUPER_ADMIN", "ROLE_RESPONSABLE_PFE");
        return new ResponseEntity<>(pfeService.ajouterSeanceCahier(id, username, isPrivileged, request), HttpStatus.CREATED);
    }

    @PatchMapping("/{id}/deadlines")
    @PreAuthorize("hasAnyRole('SUPER_ADMIN','RESPONSABLE_PFE','PROFESSEUR_PERMANENT','PROFESSEUR_VACATAIRE')")
    @Operation(summary = "Définir les deadlines de dépôt des rapports V1 (à corriger) et V2 (finale)")
    public ResponseEntity<PfeProjectDto> definirDeadlines(
            @PathVariable Long id,
            @RequestBody DeadlinesRapportRequest request) {
        return ResponseEntity.ok(pfeService.definirDeadlinesRapport(id, request));
    }

    @PostMapping("/me/rapport")
    @PreAuthorize("hasAnyRole('ETUDIANT','SUPER_ADMIN')")
    @Operation(summary = "Déposer la version V1 (à corriger) ou V2 (finale) du rapport PFE")
    public ResponseEntity<PfeProjectDto> deposerRapportEtudiant(
            Authentication authentication,
            @Valid @RequestBody DeposerRapportRequest request) {
        String username = authentication != null ? authentication.getName() : "etudiant";
        return ResponseEntity.ok(pfeService.deposerRapportEtudiant(username, request));
    }

    @PatchMapping("/{id}/rapport-v1/remarques")
    @PreAuthorize("hasAnyRole('PROFESSEUR_PERMANENT','PROFESSEUR_VACATAIRE','SUPER_ADMIN','RESPONSABLE_PFE')")
    @Operation(summary = "Enregistrer les remarques de correction sur la V1 du rapport")
    public ResponseEntity<PfeProjectDto> enregistrerRemarquesV1(
            Authentication authentication,
            @PathVariable Long id,
            @Valid @RequestBody RemarquesRapportRequest request) {
        String username = authentication != null ? authentication.getName() : "prof_permanent";
        boolean isPrivileged = hasRole(authentication, "ROLE_SUPER_ADMIN", "ROLE_RESPONSABLE_PFE");
        return ResponseEntity.ok(pfeService.enregistrerRemarquesRapportV1(id, username, isPrivileged, request));
    }

    @PostMapping("/{id}/rapport-v2/envoyer-gmail")
    @PreAuthorize("hasAnyRole('PROFESSEUR_PERMANENT','PROFESSEUR_VACATAIRE','SUPER_ADMIN','RESPONSABLE_PFE')")
    @Operation(summary = "Envoyer la version finale V2 par Gmail pour vérification")
    public ResponseEntity<EnvoyerGmailResponse> envoyerRapportV2Gmail(
            Authentication authentication,
            @PathVariable Long id) {
        String username = authentication != null ? authentication.getName() : "prof_permanent";
        boolean isPrivileged = hasRole(authentication, "ROLE_SUPER_ADMIN", "ROLE_RESPONSABLE_PFE");
        return ResponseEntity.ok(pfeService.envoyerRapportV2Gmail(id, username, isPrivileged));
    }

    @PostMapping("/{id}/analyser-rapport-jury")
    @PreAuthorize("hasAnyRole('SUPER_ADMIN','RESPONSABLE_PFE','RESPONSABLE_FILIERE')")
    @Operation(summary = "Analyser le contenu du rapport et recommander Rapporteur, Examinateur et Président (anciens profs)")
    public ResponseEntity<RapportAnalysisJuryDto> analyserRapportEtRecommander(@PathVariable Long id) {
        return ResponseEntity.ok(pfeService.analyserRapportEtRecommanderJury(id));
    }

    @PostMapping("/{id}/rapporteur-remarques")
    @PreAuthorize("hasAnyRole('PROFESSEUR_PERMANENT','PROFESSEUR_VACATAIRE','SUPER_ADMIN','RESPONSABLE_PFE')")
    @Operation(summary = "Envoyer les remarques du rapporteur à l'étudiant et à son professeur encadrant")
    public ResponseEntity<PfeProjectDto> envoyerRemarquesRapporteur(
            Authentication authentication,
            @PathVariable Long id,
            @Valid @RequestBody RemarquesRapportRequest request) {
        String username = authentication != null ? authentication.getName() : "prof_permanent";
        boolean isPrivileged = hasRole(authentication, "ROLE_SUPER_ADMIN", "ROLE_RESPONSABLE_PFE");
        return ResponseEntity.ok(pfeService.envoyerRemarquesRapporteur(id, username, isPrivileged, request));
    }

    @PatchMapping("/{id}/phase")
    @PreAuthorize("hasAnyRole('SUPER_ADMIN','RESPONSABLE_PFE','RESPONSABLE_FILIERE')")
    @Operation(summary = "Basculer manuellement la phase du cycle de vie PFE")
    public ResponseEntity<PfeProjectDto> changerPhase(
            @PathVariable Long id,
            @Valid @RequestBody PhasePfeRequest request) {
        return ResponseEntity.ok(pfeService.changerPhasePfe(id, request.getPhase()));
    }

    @PostMapping("/{id}/cloturer-fin-stage")
    @PreAuthorize("hasAnyRole('SUPER_ADMIN','RESPONSABLE_PFE','PROFESSEUR_PERMANENT')")
    @Operation(summary = "Clôturer officiellement la phase Après Soutenance / Fin de stage")
    public ResponseEntity<PfeProjectDto> cloturerFinStage(
            @PathVariable Long id,
            @RequestBody(required = false) ClotureFinStageRequest request) {
        return ResponseEntity.ok(pfeService.cloturerFinStage(id, request));
    }

    // ================= OUTILS IA STATELESS & RH (CONSERVÉS) =================

    @PostMapping("/match-jury")
    @Operation(summary = "Matching IA OpenRouter d'un Jury PFE à 4 membres (stateless)")
    public ResponseEntity<MatchJuryResponse> matchJuryQuatreMembres(@RequestBody MatchJuryRequest request) {
        return ResponseEntity.ok(openRouterAiService.matcherJuryPfe(request, ENSEIGNANTS_FALLBACK));
    }

    @PostMapping("/match-jury-direct")
    @Operation(summary = "Matching IA instantané direct à partir de texte libre")
    public ResponseEntity<MatchJuryResponse> matcherJuryDirect(@RequestBody MatchJuryRequest request) {
        return ResponseEntity.ok(openRouterAiService.matcherJuryPfe(request, ENSEIGNANTS_FALLBACK));
    }

    @GetMapping("/enseignants")
    @Operation(summary = "Lister un extrait d'enseignants de référence PFE")
    public ResponseEntity<List<Map<String, String>>> listerEnseignants() {
        return ResponseEntity.ok(ENSEIGNANTS_FALLBACK);
    }

    @GetMapping("/rh/deficits")
    @Operation(summary = "Lister les déficits d'enseignants détectés par filière")
    public ResponseEntity<List<Map<String, Object>>> listerDeficitsRh() {
        List<Map<String, Object>> deficits = List.of(
            Map.of("filiere", "5A-IIR (Informatique)", "matiere", "Architectures Cloud & Microservices", "heuresManquantes", 120, "urgence", "CRITIQUE", "campus", "Guéliz"),
            Map.of("filiere", "5A-IIR (IA & Big Data)", "matiere", "LLMOps & Vision Artificielle", "heuresManquantes", 90, "urgence", "MOYENNE", "campus", "Guéliz"),
            Map.of("filiere", "5A-GI (Génie Industriel)", "matiere", "Supervision SCADA & FAO Robotique", "heuresManquantes", 60, "urgence", "MODÉRÉE", "campus", "Targa"),
            Map.of("filiere", "4A-IFA (Automatisme)", "matiere", "Cybersécurité Industrielle IEC 62443", "heuresManquantes", 45, "urgence", "FAIBLE", "campus", "Centre")
        );
        return ResponseEntity.ok(deficits);
    }

    @PostMapping("/rh/analyse-cv")
    @Operation(summary = "Analyser un CV candidat et calculer l'adéquation IA avec les filières déficitaires")
    public ResponseEntity<Map<String, Object>> analyserCv(@RequestBody Map<String, String> payload) {
        String cvTexte = payload.getOrDefault("cvTexte", "");
        List<String> matieres = List.of("Java / Spring Cloud", "DevOps & Cloud", "Intelligence Artificielle / Data", "Génie Industriel & Robotique");
        return ResponseEntity.ok(openRouterAiService.analyserCvCandidat(cvTexte, matieres));
    }

    private String extractRole(Authentication authentication) {
        if (authentication == null || authentication.getAuthorities() == null) return null;
        return authentication.getAuthorities().stream()
                .map(GrantedAuthority::getAuthority)
                .findFirst()
                .orElse(null);
    }

    private boolean hasRole(Authentication authentication, String... roles) {
        if (authentication == null || authentication.getAuthorities() == null) return false;
        for (GrantedAuthority auth : authentication.getAuthorities()) {
            for (String r : roles) {
                if (r.equals(auth.getAuthority())) return true;
            }
        }
        return false;
    }
}
