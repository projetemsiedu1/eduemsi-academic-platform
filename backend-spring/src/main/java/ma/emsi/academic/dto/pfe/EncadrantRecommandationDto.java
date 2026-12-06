package ma.emsi.academic.dto.pfe;

import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class EncadrantRecommandationDto {
    private Long enseignantId;
    private String nomComplet;
    private String email;
    private String telephone;
    private String specialite;
    private String grade;
    private Integer ancienneteAnnees;
    private String typeContrat;
    private Long encadrementsActifs;
    private Double scoreAffinite;
    private String justification;
    private Boolean recommande;
}
