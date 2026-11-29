package ma.emsi.academic.service.impl;

import lombok.RequiredArgsConstructor;
import ma.emsi.academic.domain.entity.Enseignant;
import ma.emsi.academic.domain.enums.TypeContrat;
import ma.emsi.academic.dto.common.PageResponse;
import ma.emsi.academic.dto.enseignant.CreateEnseignantRequest;
import ma.emsi.academic.dto.enseignant.EnseignantDto;
import ma.emsi.academic.exception.BadRequestException;
import ma.emsi.academic.exception.ResourceNotFoundException;
import ma.emsi.academic.repository.EnseignantRepository;
import ma.emsi.academic.service.EnseignantService;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;

@Service
@RequiredArgsConstructor
public class EnseignantServiceImpl implements EnseignantService {

    private final EnseignantRepository enseignantRepository;
    private final ma.emsi.academic.repository.TeachingRequirementRepository requirements;
    private final ma.emsi.academic.repository.TeacherQualificationRepository qualifications;
    private final ma.emsi.academic.service.PlanningAvailability availabilityParser;
    private final ma.emsi.academic.repository.SeanceRepository seanceRepository;
    private final ma.emsi.academic.repository.UtilisateurRepository utilisateurRepository;

    @Override
    @Transactional(readOnly = true)
    public EnseignantDto getMonProfil(String emailOuUsername) {
        String targetEmail = emailOuUsername;
        String userNom = null;
        if (emailOuUsername != null && !emailOuUsername.contains("@")) {
            java.util.Optional<ma.emsi.academic.domain.entity.Utilisateur> userOpt = utilisateurRepository.findByUsername(emailOuUsername);
            if (userOpt.isPresent()) {
                targetEmail = userOpt.get().getEmail();
                userNom = userOpt.get().getNom();
            }
        }

        final String expectedNom = userNom;
        Enseignant enseignant = enseignantRepository.findByEmail(targetEmail)
                .or(() -> {
                    if (expectedNom == null || expectedNom.isBlank()) {
                        return java.util.Optional.empty();
                    }
                    return enseignantRepository.findAll().stream()
                            .filter(e -> e.getNom() != null && e.getNom().equalsIgnoreCase(expectedNom))
                            .findFirst();
                })
                .orElseThrow(() -> new ResourceNotFoundException("Profil enseignant introuvable pour : " + emailOuUsername));

        return mapToDto(enseignant);
    }

    @Override
    @Transactional(readOnly = true)
    public List<ma.emsi.academic.dto.seance.SeanceDetailsDto> getMonEmploiDuTemps(String emailOuUsername) {
        EnseignantDto profil = getMonProfil(emailOuUsername);
        List<ma.emsi.academic.domain.entity.Seance> seances = seanceRepository
                .findByEnseignantIdOrderByJourSemaineAscNumeroCreneauAsc(profil.getId());

        return seances.stream().map(s -> ma.emsi.academic.dto.seance.SeanceDetailsDto.builder()
                .id(s.getId())
                .groupeId(s.getGroupe() != null ? s.getGroupe().getId() : null)
                .groupeNom(s.getGroupe() != null ? s.getGroupe().getCodeGroupe() : "")
                .salleId(s.getSalle() != null ? s.getSalle().getId() : null)
                .salleCode(s.getSalle() != null ? s.getSalle().getCodeSalle() : "")
                .campusNom(s.getSalle() != null && s.getSalle().getCampus() != null ? s.getSalle().getCampus().getNom() : "EMSI")
                .enseignantId(profil.getId())
                .enseignantNom(profil.getNom() + " " + profil.getPrenom())
                .elementModuleId(s.getElementModule() != null ? s.getElementModule().getId() : null)
                .elementModuleCode(s.getElementModule() != null ? s.getElementModule().getCodeElement() : "")
                .elementModuleIntitule(s.getElementModule() != null ? s.getElementModule().getIntitule() : "")
                .moduleNom(s.getElementModule() != null && s.getElementModule().getModule() != null ? s.getElementModule().getModule().getIntitule() : "")
                .jourSemaine(s.getJourSemaine() != null ? s.getJourSemaine().name() : "")
                .numeroCreneau(s.getNumeroCreneau() != null ? s.getNumeroCreneau().name() : "")
                .horaireDebut(s.getNumeroCreneau() != null ? s.getNumeroCreneau().getHeureDebut() : "08:30")
                .horaireFin(s.getNumeroCreneau() != null ? s.getNumeroCreneau().getHeureFin() : "10:00")
                .dureeMinutes(90)
                .typeSalle(s.getSalle() != null && s.getSalle().getTypeSalle() != null ? s.getSalle().getTypeSalle().name() : "STANDARD")
                .build()
        ).toList();
    }

    @Override
    @Transactional(readOnly = true)
    public PageResponse<EnseignantDto> getAllEnseignants(TypeContrat typeContrat, Pageable pageable) {
        Page<Enseignant> page = (typeContrat != null)
                ? enseignantRepository.findByTypeContrat(typeContrat, pageable)
                : enseignantRepository.findAll(pageable);

        List<EnseignantDto> dtos = page.getContent().stream()
                .map(this::mapToDto)
                .toList();

        return PageResponse.<EnseignantDto>builder()
                .content(dtos)
                .pageNumber(page.getNumber())
                .pageSize(page.getSize())
                .totalElements(page.getTotalElements())
                .totalPages(page.getTotalPages())
                .isFirst(page.isFirst())
                .isLast(page.isLast())
                .build();
    }

    @Override
    @Transactional(readOnly = true)
    public List<EnseignantDto> getEnseignantsByContrat(TypeContrat typeContrat) {
        return enseignantRepository.findByTypeContrat(typeContrat).stream()
                .map(this::mapToDto)
                .toList();
    }

    @Override
    @Transactional(readOnly = true)
    public EnseignantDto getEnseignantById(Long id) {
        Enseignant enseignant = enseignantRepository.findById(id)
                .orElseThrow(() -> new ResourceNotFoundException("Enseignant introuvable avec l'identifiant : " + id));
        return mapToDto(enseignant);
    }

    @Override
    @Transactional
    public EnseignantDto createEnseignant(CreateEnseignantRequest request) {
        availabilityParser.read(request.getDisponibilitesFixesJson());
        request.setMatricule(request.getMatricule().trim().toUpperCase(java.util.Locale.ROOT));
        request.setEmail(request.getEmail().trim().toLowerCase(java.util.Locale.ROOT));
        if (enseignantRepository.existsByMatricule(request.getMatricule())) {
            throw new BadRequestException("Un enseignant avec le matricule '" + request.getMatricule() + "' existe déjà.");
        }
        if (enseignantRepository.existsByEmail(request.getEmail())) {
            throw new BadRequestException("Un enseignant avec l'email '" + request.getEmail() + "' existe déjà.");
        }

        int heures = request.getHeuresContractuellesSemaine() != null ? request.getHeuresContractuellesSemaine() :
                (request.getTypeContrat() == TypeContrat.VACATAIRE ? 12 : 18);

        Enseignant enseignant = Enseignant.builder()
                .matricule(request.getMatricule().trim().toUpperCase())
                .nom(request.getNom().trim())
                .prenom(request.getPrenom().trim())
                .email(request.getEmail().trim().toLowerCase())
                .telephone(request.getTelephone())
                .specialite(request.getSpecialite())
                .typeContrat(request.getTypeContrat())
                .heuresContractuellesSemaine(heures)
                .disponibilitesFixesJson(request.getDisponibilitesFixesJson())
                .estActif(!Boolean.FALSE.equals(request.getEstActif()))
                .build();

        Enseignant saved = enseignantRepository.save(enseignant);
        return mapToDto(saved);
    }

    @Override
    @Transactional
    public EnseignantDto updateEnseignant(Long id, CreateEnseignantRequest request) {
        availabilityParser.read(request.getDisponibilitesFixesJson());
        request.setMatricule(request.getMatricule().trim().toUpperCase(java.util.Locale.ROOT));
        request.setEmail(request.getEmail().trim().toLowerCase(java.util.Locale.ROOT));
        Enseignant enseignant = enseignantRepository.findById(id)
                .orElseThrow(() -> new ResourceNotFoundException("Enseignant introuvable avec l'identifiant : " + id));

        enseignantRepository.findByMatricule(request.getMatricule()).ifPresent(e -> {
            if (!e.getId().equals(id)) {
                throw new BadRequestException("Le matricule '" + request.getMatricule() + "' est déjà attribué.");
            }
        });

        enseignantRepository.findByEmail(request.getEmail()).ifPresent(e -> {
            if (!e.getId().equals(id)) {
                throw new BadRequestException("L'adresse email '" + request.getEmail() + "' est déjà utilisée.");
            }
        });

        enseignant.setMatricule(request.getMatricule().trim().toUpperCase());
        enseignant.setNom(request.getNom().trim());
        enseignant.setPrenom(request.getPrenom().trim());
        enseignant.setEmail(request.getEmail().trim().toLowerCase());
        enseignant.setTelephone(request.getTelephone());
        enseignant.setSpecialite(request.getSpecialite());
        enseignant.setTypeContrat(request.getTypeContrat());
        if (request.getEstActif() != null) enseignant.setEstActif(request.getEstActif());
        if (request.getHeuresContractuellesSemaine() != null) {
            enseignant.setHeuresContractuellesSemaine(request.getHeuresContractuellesSemaine());
        }
        if (request.getDisponibilitesFixesJson() != null) {
            enseignant.setDisponibilitesFixesJson(request.getDisponibilitesFixesJson());
        }

        Enseignant updated = enseignantRepository.save(enseignant);
        return mapToDto(updated);
    }

    @Override
    @Transactional
    public void deleteEnseignant(Long id) {
        Enseignant enseignant = enseignantRepository.findById(id)
                .orElseThrow(() -> new ResourceNotFoundException("Enseignant introuvable avec l'identifiant : " + id));
        if (enseignant.getSeances() != null && !enseignant.getSeances().isEmpty()) {
            throw new BadRequestException("Impossible de supprimer cet enseignant car il a des séances de cours planifiées.");
        }
        if (requirements.existsByEnseignantId(id) || qualifications.existsByEnseignantId(id)) {
            throw new BadRequestException("Cet enseignant est utilisé par des besoins ou qualifications. Réaffectez-les dans la planification avant de supprimer son profil.");
        }
        enseignantRepository.delete(enseignant);
    }

    private EnseignantDto mapToDto(Enseignant enseignant) {
        int heuresPlanifiees = (enseignant.getSeances() != null)
                ? (int) Math.round(enseignant.getSeances().size() * 1.5)
                : 0;

        return EnseignantDto.builder()
                .id(enseignant.getId())
                .matricule(enseignant.getMatricule())
                .nom(enseignant.getNom())
                .prenom(enseignant.getPrenom())
                .email(enseignant.getEmail())
                .telephone(enseignant.getTelephone())
                .specialite(enseignant.getSpecialite())
                .grade(enseignant.getGrade())
                .typeContrat(enseignant.getTypeContrat())
                .heuresContractuellesSemaine(enseignant.getHeuresContractuellesSemaine())
                .heuresPlanifiees(heuresPlanifiees)
                .estActif(enseignant.getEstActif())
                .build();
    }
}
