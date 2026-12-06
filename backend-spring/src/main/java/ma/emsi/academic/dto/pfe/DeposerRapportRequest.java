package ma.emsi.academic.dto.pfe;

import jakarta.validation.constraints.NotBlank;
import lombok.Data;

@Data
public class DeposerRapportRequest {
    /**
     * "V1" (première version à corriger) ou "V2" (version finale)
     */
    @NotBlank(message = "La version du rapport (V1 ou V2) est requise")
    private String version;
    @NotBlank(message = "Le titre du rapport est requis")
    private String titre;
    @NotBlank(message = "Le lien ou fichier du rapport est requis")
    private String url;
    @NotBlank(message = "Le contenu ou résumé détaillé du rapport est requis pour l'analyse")
    private String contenu;
}
