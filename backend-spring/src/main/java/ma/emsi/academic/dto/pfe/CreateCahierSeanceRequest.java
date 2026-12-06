package ma.emsi.academic.dto.pfe;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import lombok.Data;
import ma.emsi.academic.domain.enums.FrequenceEncadrement;

import java.time.LocalDate;

@Data
public class CreateCahierSeanceRequest {
    @NotNull(message = "La date de la séance est obligatoire")
    private LocalDate dateSeance;
    private String heureDebut = "10:00";
    private FrequenceEncadrement frequence;
    @NotBlank(message = "Le travail réalisé pendant la séance est obligatoire")
    private String travailRealise;
    private String remarquesEncadrant;
    private String prochainesEtapes;
    private Boolean etudiantPresent = true;
}
