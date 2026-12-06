package ma.emsi.academic.dto.pfe;

import jakarta.validation.constraints.NotBlank;
import lombok.Data;

@Data
public class RemarquesRapportRequest {
    @NotBlank(message = "Le contenu des remarques est obligatoire")
    private String remarques;
}
