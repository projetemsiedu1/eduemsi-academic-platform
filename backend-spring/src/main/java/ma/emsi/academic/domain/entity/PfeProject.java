package ma.emsi.academic.domain.entity;

import jakarta.persistence.*;
import lombok.*;
import ma.emsi.academic.domain.common.BaseEntity;
import ma.emsi.academic.domain.enums.FrequenceEncadrement;
import ma.emsi.academic.domain.enums.OriginePfe;
import ma.emsi.academic.domain.enums.PhasePfe;
import ma.emsi.academic.domain.enums.StatutPfe;
import ma.emsi.academic.domain.enums.StatutVerificationStage;

import java.math.BigDecimal;
import java.time.LocalDate;
import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.List;

@Entity
@Table(name = "pfe_projets")
@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
@Builder
@ToString(exclude = {"filiere", "jury", "sujetCatalogue", "etudiant1", "etudiant2", "encadrantSouhaite", "encadrantAcademique", "evaluations", "cahierSeances"})
@EqualsAndHashCode(callSuper = false, exclude = {"filiere", "jury", "sujetCatalogue", "etudiant1", "etudiant2", "encadrantSouhaite", "encadrantAcademique", "evaluations", "cahierSeances"})
public class PfeProject extends BaseEntity {

    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(name = "filiere_id", nullable = false)
    private Filiere filiere;

    @Column(name = "titre", nullable = false, length = 255)
    private String titre;

    @Column(name = "resume", nullable = false, columnDefinition = "TEXT")
    private String resume;

    @Column(name = "technologies_cles", length = 255)
    private String technologiesCles;

    @Column(name = "binome_etudiants", nullable = false, length = 255)
    private String binomeEtudiants;

    @Enumerated(EnumType.STRING)
    @Column(name = "statut", nullable = false, length = 50)
    @Builder.Default
    private StatutPfe statut = StatutPfe.EN_ATTENTE_JURY;

    @Enumerated(EnumType.STRING)
    @Column(name = "phase_courante", nullable = false, length = 40)
    @Builder.Default
    private PhasePfe phaseCourante = PhasePfe.AVANT_STAGE;

    @Enumerated(EnumType.STRING)
    @Column(name = "origine", nullable = false, length = 30)
    @Builder.Default
    private OriginePfe origine = OriginePfe.STAGE_ENTREPRISE;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "sujet_catalogue_id")
    private PfeSujetCatalogue sujetCatalogue;

    @Column(name = "entreprise_accueil", length = 150)
    private String entrepriseAccueil;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "etudiant1_id")
    private Etudiant etudiant1;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "etudiant2_id")
    private Etudiant etudiant2;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "encadrant_souhaite_id")
    private Enseignant encadrantSouhaite;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "encadrant_academique_id")
    private Enseignant encadrantAcademique;

    @Enumerated(EnumType.STRING)
    @Column(name = "frequence_encadrement", length = 30)
    @Builder.Default
    private FrequenceEncadrement frequenceEncadrement = FrequenceEncadrement.HEBDO_30MIN;

    @Column(name = "commentaire_validation", columnDefinition = "TEXT")
    private String commentaireValidation;

    // --- AVANT STAGE : DOCUMENTS & VERIFICATION COMITE / RESPO PFE ---
    @Column(name = "doc_convention_url", length = 500)
    private String docConventionUrl;

    @Column(name = "doc_assurance_url", length = 500)
    private String docAssuranceUrl;

    @Column(name = "doc_fiche_descriptive_url", length = 500)
    private String docFicheDescriptiveUrl;

    @Column(name = "encadrant_entreprise_nom", length = 150)
    private String encadrantEntrepriseNom;

    @Column(name = "encadrant_entreprise_email", length = 150)
    private String encadrantEntrepriseEmail;

    @Column(name = "encadrant_entreprise_tel", length = 50)
    private String encadrantEntrepriseTel;

    @Enumerated(EnumType.STRING)
    @Column(name = "statut_verif_stage", nullable = false, length = 30)
    @Builder.Default
    private StatutVerificationStage statutVerifStage = StatutVerificationStage.NON_SOUMIS;

    @Column(name = "commentaire_verif_stage", columnDefinition = "TEXT")
    private String commentaireVerifStage;

    @Column(name = "date_verif_stage")
    private LocalDateTime dateVerifStage;

    @Column(name = "verifie_par", length = 120)
    private String verifiePar;

    // --- DURANT STAGE : DEADLINES & DEPOT RAPPORT V1 (A CORRIGER) / V2 (FINALE + GMAIL) ---
    @Column(name = "deadline_rapport_v1")
    private LocalDate deadlineRapportV1;

    @Column(name = "deadline_rapport_v2")
    private LocalDate deadlineRapportV2;

    @Column(name = "rapport_v1_titre", length = 255)
    private String rapportV1Titre;

    @Column(name = "rapport_v1_url", length = 500)
    private String rapportV1Url;

    @Column(name = "rapport_v1_contenu", columnDefinition = "TEXT")
    private String rapportV1Contenu;

    @Column(name = "rapport_v1_depose_le")
    private LocalDateTime rapportV1DeposeLe;

    @Column(name = "rapport_v1_remarques", columnDefinition = "TEXT")
    private String rapportV1Remarques;

    @Column(name = "rapport_v2_titre", length = 255)
    private String rapportV2Titre;

    @Column(name = "rapport_v2_url", length = 500)
    private String rapportV2Url;

    @Column(name = "rapport_v2_contenu", columnDefinition = "TEXT")
    private String rapportV2Contenu;

    @Column(name = "rapport_v2_depose_le")
    private LocalDateTime rapportV2DeposeLe;

    @Column(name = "rapport_v2_envoye_gmail", nullable = false)
    @Builder.Default
    private Boolean rapportV2EnvoyeGmail = false;

    @Column(name = "rapport_v2_envoye_gmail_le")
    private LocalDateTime rapportV2EnvoyeGmailLe;

    @Column(name = "rapport_v2_destinataire_gmail", length = 255)
    private String rapportV2DestinataireGmail;

    // --- AVANT SOUTENANCE : REMARQUES DU RAPPORTEUR ---
    @Column(name = "remarques_rapporteur", columnDefinition = "TEXT")
    private String remarquesRapporteur;

    @Column(name = "remarques_rapporteur_envoyees_le")
    private LocalDateTime remarquesRapporteurEnvoyeesLe;

    @Column(name = "remarques_rapporteur_envoyees_a", length = 255)
    private String remarquesRapporteurEnvoyeesA;

    // --- SOUTENANCE & APRES SOUTENANCE (FIN STAGE) ---
    @Column(name = "note_finale", precision = 4, scale = 2)
    private BigDecimal noteFinale;

    @Column(name = "mention", length = 60)
    private String mention;

    @Column(name = "pv_verrouille", nullable = false)
    @Builder.Default
    private Boolean pvVerrouille = false;

    @Column(name = "date_verrouillage")
    private LocalDateTime dateVerrouillage;

    @Column(name = "fin_stage_validee", nullable = false)
    @Builder.Default
    private Boolean finStageValidee = false;

    @Column(name = "commentaire_fin_stage", columnDefinition = "TEXT")
    private String commentaireFinStage;

    @Column(name = "date_cloture_stage")
    private LocalDateTime dateClotureStage;

    @OneToOne(mappedBy = "pfeProjet", cascade = CascadeType.ALL, orphanRemoval = true)
    private PfeJury jury;

    @OneToMany(mappedBy = "pfeProjet", cascade = CascadeType.ALL, orphanRemoval = true)
    @Builder.Default
    private List<PfeEvaluation> evaluations = new ArrayList<>();

    @OneToMany(mappedBy = "pfeProjet", cascade = CascadeType.ALL, orphanRemoval = true)
    @Builder.Default
    private List<PfeCahierSeance> cahierSeances = new ArrayList<>();
}
