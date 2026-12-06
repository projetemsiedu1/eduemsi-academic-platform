package ma.emsi.academic.dto.pfe;

import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.util.List;

@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class RapportAnalysisJuryDto {
    private Long pfeProjetId;
    private String sourceAnalysee;
    private List<String> motsClesDetectes;
    private String resumeAnalyse;
    private EncadrantRecommandationDto encadrantActuel;
    private EncadrantRecommandationDto rapporteurRecommande;
    private EncadrantRecommandationDto examinateurRecommande;
    private EncadrantRecommandationDto presidentRecommande;
    private List<EncadrantRecommandationDto> candidatsRapporteurs;
    private List<EncadrantRecommandationDto> candidatsExaminateurs;
    private List<EncadrantRecommandationDto> candidatsPresidentsAnciens;
}
