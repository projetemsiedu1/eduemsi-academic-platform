package ma.emsi.academic.dto.pfe;

import jakarta.validation.constraints.NotNull;
import lombok.Data;
import ma.emsi.academic.domain.enums.PhasePfe;

@Data
public class PhasePfeRequest {
    @NotNull(message = "La phase cible est requise")
    private PhasePfe phase;
}
