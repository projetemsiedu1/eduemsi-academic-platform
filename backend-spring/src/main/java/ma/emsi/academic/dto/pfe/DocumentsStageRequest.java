package ma.emsi.academic.dto.pfe;

import jakarta.validation.constraints.NotBlank;
import lombok.Data;

@Data
public class DocumentsStageRequest {
    @NotBlank(message = "La référence ou URL de la convention de stage est obligatoire")
    private String docConventionUrl;
    @NotBlank(message = "La référence ou URL de l'attestation d'assurance est obligatoire")
    private String docAssuranceUrl;
    @NotBlank(message = "La fiche descriptive de stage est obligatoire")
    private String docFicheDescriptiveUrl;
    private String encadrantEntrepriseNom;
    private String encadrantEntrepriseEmail;
    private String encadrantEntrepriseTel;
}
