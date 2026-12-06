package ma.emsi.academic.domain.entity;

import jakarta.persistence.*;
import lombok.*;
import ma.emsi.academic.domain.common.BaseEntity;
import ma.emsi.academic.domain.enums.FrequenceEncadrement;

import java.time.LocalDate;

@Entity
@Table(name = "pfe_cahier_seances")
@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
@Builder
@ToString(exclude = {"pfeProjet", "encadrant"})
@EqualsAndHashCode(callSuper = false, exclude = {"pfeProjet", "encadrant"})
public class PfeCahierSeance extends BaseEntity {

    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(name = "pfe_projet_id", nullable = false)
    private PfeProject pfeProjet;

    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(name = "encadrant_id", nullable = false)
    private Enseignant encadrant;

    @Column(name = "date_seance", nullable = false)
    private LocalDate dateSeance;

    @Column(name = "heure_debut", length = 10)
    @Builder.Default
    private String heureDebut = "10:00";

    @Column(name = "duree_minutes", nullable = false)
    @Builder.Default
    private Integer dureeMinutes = 30;

    @Enumerated(EnumType.STRING)
    @Column(name = "frequence", nullable = false, length = 30)
    @Builder.Default
    private FrequenceEncadrement frequence = FrequenceEncadrement.HEBDO_30MIN;

    /**
     * SUIVI_PROJET (avant mois 9) ou VERIFICATION_RAPPORT (mois >= 9). Le mois 8 (août) est exclu.
     */
    @Column(name = "mode_seance", nullable = false, length = 40)
    @Builder.Default
    private String modeSeance = "SUIVI_PROJET";

    @Column(name = "travail_realise", nullable = false, columnDefinition = "TEXT")
    private String travailRealise;

    @Column(name = "remarques_encadrant", columnDefinition = "TEXT")
    private String remarquesEncadrant;

    @Column(name = "prochaines_etapes", columnDefinition = "TEXT")
    private String prochainesEtapes;

    @Column(name = "etudiant_present", nullable = false)
    @Builder.Default
    private Boolean etudiantPresent = true;
}
