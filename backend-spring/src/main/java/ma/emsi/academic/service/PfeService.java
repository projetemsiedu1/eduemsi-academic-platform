package ma.emsi.academic.service;

import ma.emsi.academic.domain.enums.PhasePfe;
import ma.emsi.academic.domain.enums.StatutPfe;
import ma.emsi.academic.dto.pfe.*;

import java.util.List;

public interface PfeService {
    List<PfeProjectDto> listProjets(StatutPfe statut);
    PfeProjectDto getProjet(Long id);
    PfeProjectDto updateProjet(Long id, CreatePfeProjectRequest request);
    void deleteProjet(Long id);

    PfeProjectDto getMonPfe(String username);
    PfeProjectDto soumettreSujetStage(String username, SoumettreSujetStageRequest request);

    List<SujetCatalogueDto> getSujetsCatalogue(String username, String role);
    PfeProjectDto choisirSujetCatalogue(String username, Long sujetId, ChoisirSujetRequest request);

    List<SujetCatalogueDto> getMesSujets(String username);
    SujetCatalogueDto createSujetCatalogue(String username, CreateSujetCatalogueRequest request);
    SujetCatalogueDto updateSujetCatalogue(String username, boolean isPrivileged, Long id, CreateSujetCatalogueRequest request);
    void deleteSujetCatalogue(String username, boolean isPrivileged, Long id);

    PfeProjectDto validerSujet(Long id, ValiderSujetRequest request);
    MatchJuryResponse proposerJury(Long id);
    PfeProjectDto planifierJury(Long id, PlanifierSoutenanceRequest request);

    List<PfeProjectDto> getMesJurys(String username);
    EvaluationPfeDto enregistrerEvaluationMoi(Long pfeId, String username, EvaluationPfeRequest request);
    EvaluationPfeDto enregistrerEvaluationPourEnseignant(Long pfeId, Long enseignantId, EvaluationPfeRequest request);
    List<EvaluationPfeDto> getEvaluations(Long pfeId);
    PvSoutenanceDto verrouillerPv(Long pfeId, String username, boolean isSuperAdmin);
    PvSoutenanceDto getPv(Long pfeId);

    // --- Cycle de vie Soutenance & Stage ---
    PfeProjectDto soumettreDocumentsStage(String username, DocumentsStageRequest request);
    PfeProjectDto verifierDocumentsStage(Long pfeId, String verifierUsername, VerifierStageRequest request);
    List<EncadrantRecommandationDto> recommanderEncadrants(Long pfeId);
    PfeProjectDto affecterEncadrant(Long pfeId, AffecterEncadrantRequest request);

    List<PfeProjectDto> getMesEncadrements(String username);
    List<CahierSeanceDto> getMonCahierEncadrement(String username);
    List<CahierSeanceDto> getCahierProjet(Long pfeId);
    CahierSeanceDto ajouterSeanceCahier(Long pfeId, String username, boolean isPrivileged, CreateCahierSeanceRequest request);

    PfeProjectDto definirDeadlinesRapport(Long pfeId, DeadlinesRapportRequest request);
    PfeProjectDto deposerRapportEtudiant(String username, DeposerRapportRequest request);
    PfeProjectDto enregistrerRemarquesRapportV1(Long pfeId, String username, boolean isPrivileged, RemarquesRapportRequest request);
    EnvoyerGmailResponse envoyerRapportV2Gmail(Long pfeId, String username, boolean isPrivileged);

    RapportAnalysisJuryDto analyserRapportEtRecommanderJury(Long pfeId);
    PfeProjectDto envoyerRemarquesRapporteur(Long pfeId, String username, boolean isPrivileged, RemarquesRapportRequest request);
    PfeProjectDto changerPhasePfe(Long pfeId, PhasePfe phase);
    PfeProjectDto cloturerFinStage(Long pfeId, ClotureFinStageRequest request);
}
