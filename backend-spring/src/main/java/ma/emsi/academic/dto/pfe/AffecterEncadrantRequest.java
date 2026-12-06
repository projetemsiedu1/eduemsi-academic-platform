package ma.emsi.academic.dto.pfe;

import jakarta.validation.constraints.NotNull;
import lombok.Data;
import ma.emsi.academic.domain.enums.FrequenceEncadrement;

@Data
public class AffecterEncadrantRequest {
    @NotNull(message = "L'identifiant de l'encadrant académique est requis")
    private Long encadrantId;
    private FrequenceEncadrement frequenceEncadrement = FrequenceEncadrement.HEBDO_30MIN;
}
