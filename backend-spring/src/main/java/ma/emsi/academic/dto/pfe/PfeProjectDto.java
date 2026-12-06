package ma.emsi.academic.dto.pfe;

import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;
import ma.emsi.academic.domain.enums.FrequenceEncadrement;
import ma.emsi.academic.domain.enums.OriginePfe;
import ma.emsi.academic.domain.enums.PhasePfe;
import ma.emsi.academic.domain.enums.StatutPfe;
import ma.emsi.academic.domain.enums.StatutVerificationStage;

import java.math.BigDecimal;
import java.time.LocalDate;
import java.time.LocalDateTime;

@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class PfeProjectDto {
    private Long id;
    private Long filiereId;
    private String filiereCode;
    private String filiereLibelle;
    private String titre;
    private String resume;
    private String technologiesCles;
    private String binomeEtudiants;
    private StatutPfe statut;
    private PhasePfe phaseCourante;
    private OriginePfe origine;
    private String entrepriseAccueil;
    private Long sujetCatalogueId;

    // Étudiant 1 & 2 avec contacts complets (pour espace encadrements professeur)
    private Long etudiant1Id;
    private String etudiant1Nom;
    private String etudiant1Email;
    private String etudiant1Telephone;
    private String etudiant1Matricule;
    private Long etudiant2Id;
    private String etudiant2Nom;
    private String etudiant2Email;
    private String etudiant2Telephone;
    private String etudiant2Matricule;

    private Long encadrantSouhaiteId;
    private String encadrantSouhaiteNom;
    private Long encadrantAcademiqueId;
    private String encadrantAcademiqueNom;
    private String encadrantAcademiqueEmail;
    private String encadrantAcademiqueTelephone;
    private FrequenceEncadrement frequenceEncadrement;
    private String commentaireValidation;

    // Avant Stage : documents & vérification comité / respo PFE
    private String docConventionUrl;
    private String docAssuranceUrl;
    private String docFicheDescriptiveUrl;
    private String encadrantEntrepriseNom;
    private String encadrantEntrepriseEmail;
    private String encadrantEntrepriseTel;
    private StatutVerificationStage statutVerifStage;
    private String commentaireVerifStage;
    private LocalDateTime dateVerifStage;
    private String verifiePar;

    // Durant Stage : deadlines, rapport V1 / V2, Gmail & cahier d'encadrement
    private LocalDate deadlineRapportV1;
    private LocalDate deadlineRapportV2;
    private String rapportV1Titre;
    private String rapportV1Url;
    private String rapportV1Contenu;
    private LocalDateTime rapportV1DeposeLe;
    private String rapportV1Remarques;
    private String rapportV2Titre;
    private String rapportV2Url;
    private String rapportV2Contenu;
    private LocalDateTime rapportV2DeposeLe;
    private Boolean rapportV2EnvoyeGmail;
    private LocalDateTime rapportV2EnvoyeGmailLe;
    private String rapportV2DestinataireGmail;
    private Integer nbSeancesCahier;

    // Avant Soutenance : remarques du rapporteur envoyées à l'étudiant + encadrant
    private String remarquesRapporteur;
    private LocalDateTime remarquesRapporteurEnvoyeesLe;
    private String remarquesRapporteurEnvoyeesA;

    // Soutenance & Après Soutenance (Fin Stage)
    private BigDecimal noteFinale;
    private String mention;
    private Boolean pvVerrouille;
    private LocalDateTime dateVerrouillage;
    private Boolean finStageValidee;
    private String commentaireFinStage;
    private LocalDateTime dateClotureStage;
    private Integer nbEvaluations;
    private String monRoleJury;
    private BigDecimal maNoteSaisie;

    // Soutenance & Jury associés (si planifiés)
    private Long juryId;
    private Long encadrantId;
    private String encadrantNom;
    private Long rapporteurId;
    private String rapporteurNom;
    private Long presidentHdrId;
    private String presidentHdrNom;
    private Long examinateurIaId;
    private String examinateurIaNom;
    private Long salleSoutenanceId;
    private String salleSoutenanceCode;
    private LocalDateTime dateSoutenance;
    private BigDecimal scoreAffiniteIa;
    private String justificationIa;
}
