export type StatutPfe =
  | "SOUMIS"
  | "EN_ATTENTE_JURY"
  | "JURY_AFFECTE"
  | "SOUTENU"
  | "AJOURNE"
  | "REJETE";

export type PhasePfe =
  | "AVANT_STAGE"
  | "DURANT_STAGE"
  | "AVANT_SOUTENANCE"
  | "SOUTENANCE"
  | "APRES_SOUTENANCE";

export type StatutVerificationStage =
  | "NON_SOUMIS"
  | "EN_ATTENTE"
  | "VALIDE"
  | "A_CORRIGER";

export type FrequenceEncadrement = "HEBDO_30MIN" | "QUINZAINE_1H";

export type OriginePfe = "STAGE_ENTREPRISE" | "CATALOGUE";

export interface PfeProjectDto {
  id: number;
  filiereId: number | null;
  filiereCode: string | null;
  filiereLibelle: string | null;
  titre: string;
  resume: string;
  technologiesCles: string | null;
  binomeEtudiants: string;
  statut: StatutPfe;
  phaseCourante: PhasePfe;
  origine: OriginePfe;
  entrepriseAccueil: string | null;
  sujetCatalogueId: number | null;

  etudiant1Id: number | null;
  etudiant1Nom: string | null;
  etudiant1Email: string | null;
  etudiant1Telephone: string | null;
  etudiant1Matricule: string | null;
  etudiant2Id: number | null;
  etudiant2Nom: string | null;
  etudiant2Email: string | null;
  etudiant2Telephone: string | null;
  etudiant2Matricule: string | null;

  encadrantSouhaiteId: number | null;
  encadrantSouhaiteNom: string | null;
  encadrantAcademiqueId: number | null;
  encadrantAcademiqueNom: string | null;
  encadrantAcademiqueEmail: string | null;
  encadrantAcademiqueTelephone: string | null;
  frequenceEncadrement: FrequenceEncadrement;
  commentaireValidation: string | null;

  // Avant stage
  docConventionUrl: string | null;
  docAssuranceUrl: string | null;
  docFicheDescriptiveUrl: string | null;
  encadrantEntrepriseNom: string | null;
  encadrantEntrepriseEmail: string | null;
  encadrantEntrepriseTel: string | null;
  statutVerifStage: StatutVerificationStage;
  commentaireVerifStage: string | null;
  dateVerifStage: string | null;
  verifiePar: string | null;

  // Durant stage : deadlines, rapport V1/V2 & cahier
  deadlineRapportV1: string | null;
  deadlineRapportV2: string | null;
  rapportV1Titre: string | null;
  rapportV1Url: string | null;
  rapportV1Contenu: string | null;
  rapportV1DeposeLe: string | null;
  rapportV1Remarques: string | null;
  rapportV2Titre: string | null;
  rapportV2Url: string | null;
  rapportV2Contenu: string | null;
  rapportV2DeposeLe: string | null;
  rapportV2EnvoyeGmail: boolean;
  rapportV2EnvoyeGmailLe: string | null;
  rapportV2DestinataireGmail: string | null;
  nbSeancesCahier: number;

  // Avant soutenance : remarques du rapporteur
  remarquesRapporteur: string | null;
  remarquesRapporteurEnvoyeesLe: string | null;
  remarquesRapporteurEnvoyeesA: string | null;

  // Soutenance & fin de stage
  noteFinale: number | null;
  mention: string | null;
  pvVerrouille: boolean;
  dateVerrouillage: string | null;
  finStageValidee: boolean;
  commentaireFinStage: string | null;
  dateClotureStage: string | null;
  nbEvaluations: number;
  monRoleJury: string | null;
  maNoteSaisie: number | null;

  juryId: number | null;
  encadrantId: number | null;
  encadrantNom: string | null;
  rapporteurId: number | null;
  rapporteurNom: string | null;
  presidentHdrId: number | null;
  presidentHdrNom: string | null;
  examinateurIaId: number | null;
  examinateurIaNom: string | null;
  salleSoutenanceId: number | null;
  salleSoutenanceCode: string | null;
  dateSoutenance: string | null;
  scoreAffiniteIa: number | null;
  justificationIa: string | null;
}

export interface EncadrantRecommandationDto {
  enseignantId: number;
  nomComplet: string;
  email: string;
  telephone: string | null;
  specialite: string | null;
  grade: string | null;
  ancienneteAnnees: number;
  typeContrat: string;
  encadrementsActifs: number;
  scoreAffinite: number;
  justification: string;
  recommande: boolean;
}

export interface CahierSeanceDto {
  id: number;
  pfeProjetId: number;
  pfeTitre: string;
  etudiants: string;
  encadrantId: number;
  encadrantNom: string;
  dateSeance: string;
  heureDebut: string;
  dureeMinutes: number;
  frequence: FrequenceEncadrement;
  modeSeance: string;
  travailRealise: string;
  remarquesEncadrant: string | null;
  prochainesEtapes: string | null;
  etudiantPresent: boolean;
}

export interface RapportAnalysisJuryDto {
  pfeProjetId: number;
  sourceAnalysee: string;
  motsClesDetectes: string[];
  resumeAnalyse: string;
  encadrantActuel: EncadrantRecommandationDto;
  rapporteurRecommande: EncadrantRecommandationDto;
  examinateurRecommande: EncadrantRecommandationDto;
  presidentRecommande: EncadrantRecommandationDto;
  candidatsRapporteurs: EncadrantRecommandationDto[];
  candidatsExaminateurs: EncadrantRecommandationDto[];
  candidatsPresidentsAnciens: EncadrantRecommandationDto[];
}

export interface EnvoyerGmailResponse {
  envoye: boolean;
  destinataires: string;
  sujetEmail: string;
  gmailComposeUrl: string;
  horodatage: string;
  message: string;
}

export interface SujetCatalogueDto {
  id: number;
  enseignantId: number;
  enseignantNomComplet: string;
  enseignantGrade: string | null;
  filiereId: number;
  filiereCode: string;
  filiereLibelle: string;
  titre: string;
  description: string;
  technologies: string | null;
  placesMax: number;
  placesOccupees: number;
  estDisponible: boolean;
}

export interface CreateSujetCatalogueRequest {
  filiereId: number;
  titre: string;
  description: string;
  technologies?: string;
  placesMax?: number;
  estDisponible?: boolean;
}

export interface SoumettreSujetStageRequest {
  titre: string;
  resume: string;
  technologiesCles?: string;
  entrepriseAccueil: string;
  binomeEtudiantId?: number | null;
  encadrantSouhaiteId?: number | null;
}

export interface ChoisirSujetRequest {
  binomeEtudiantId?: number | null;
}

export interface ValiderSujetRequest {
  accepte: boolean;
  commentaire?: string;
}

export interface MembreJuryDto {
  id: string;
  nom: string;
  prenom?: string;
  role: string;
  grade?: string;
  specialite?: string;
  departement?: string;
  statut?: string;
  scoreAffinite?: number;
}

export interface JuryMembresDto {
  encadrant: MembreJuryDto;
  rapporteur: MembreJuryDto;
  examinateurIa: MembreJuryDto;
  presidentHdr: MembreJuryDto;
}

export interface MatchJuryResponse {
  sujet: string;
  resume: string;
  technologies: string;
  jury: JuryMembresDto;
  scoreMatching: number;
  justification: string;
  modeleUtilise: string;
  statut: string;
}

export interface PlanifierSoutenanceRequest {
  pfeProjetId?: number;
  encadrantId: number;
  rapporteurId: number;
  examinateurIaId: number;
  presidentHdrId: number;
  salleSoutenanceId?: number | null;
  dateSoutenance: string;
  scoreAffiniteIa?: number;
  justificationIa?: string;
}

export interface EvaluationPfeRequest {
  noteTechnique: number;
  noteRapport: number;
  noteDemo: number;
  noteReponses: number;
  commentaire?: string;
}

export interface EvaluationPfeDto {
  id: number;
  pfeProjetId: number;
  evaluateurId: number;
  evaluateurNomComplet: string;
  evaluateurGrade: string | null;
  roleJury: string;
  noteTechnique: number;
  noteRapport: number;
  noteDemo: number;
  noteReponses: number;
  total: number;
  commentaire: string | null;
}

export interface PvSoutenanceDto {
  projet: PfeProjectDto;
  etudiants: string[];
  jury: MembreJuryDto[];
  evaluations: EvaluationPfeDto[];
  noteFinale: number | null;
  mention: string | null;
  dateSoutenance: string | null;
  salle: string | null;
  campus: string | null;
  pvVerrouille: boolean;
  dateVerrouillage: string | null;
}
