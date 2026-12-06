package ma.emsi.academic.dto.pfe;

import lombok.Data;

import java.time.LocalDate;

@Data
public class DeadlinesRapportRequest {
    private LocalDate deadlineRapportV1;
    private LocalDate deadlineRapportV2;
}
