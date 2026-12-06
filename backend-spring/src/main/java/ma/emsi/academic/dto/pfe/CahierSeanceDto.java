package ma.emsi.academic.dto.pfe;

import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;
import ma.emsi.academic.domain.enums.FrequenceEncadrement;

import java.time.LocalDate;

@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class CahierSeanceDto {
    private Long id;
    private Long pfeProjetId;
    private String pfeTitre;
    private String etudiants;
    private Long encadrantId;
    private String encadrantNom;
    private LocalDate dateSeance;
    private String heureDebut;
    private Integer dureeMinutes;
    private FrequenceEncadrement frequence;
    private String modeSeance;
    private String travailRealise;
    private String remarquesEncadrant;
    private String prochainesEtapes;
    private Boolean etudiantPresent;
}
