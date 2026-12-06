package ma.emsi.academic.dto.pfe;

import jakarta.validation.constraints.NotNull;
import lombok.Data;
import ma.emsi.academic.domain.enums.StatutVerificationStage;

@Data
public class VerifierStageRequest {
    @NotNull(message = "Le statut de vérification est requis")
    private StatutVerificationStage statutVerifStage;
    private String commentaire;
}
