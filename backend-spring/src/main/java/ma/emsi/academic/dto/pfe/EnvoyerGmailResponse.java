package ma.emsi.academic.dto.pfe;

import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.time.LocalDateTime;

@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class EnvoyerGmailResponse {
    private Boolean envoye;
    private String destinataires;
    private String sujetEmail;
    private String gmailComposeUrl;
    private LocalDateTime horodatage;
    private String message;
}
