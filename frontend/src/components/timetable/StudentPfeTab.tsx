"use client";

import { useEffect, useState, type FormEvent } from "react";
import Link from "next/link";
import {
  Award,
  Briefcase,
  BookOpen,
  Calendar,
  MapPin,
  CheckCircle2,
  AlertTriangle,
  FileText,
  Sparkles,
  Users,
} from "lucide-react";
import { ApiClient, ApiError } from "@/lib/api-client";
import type { EtudiantProfil } from "@/types/student";
import type {
  CahierSeanceDto,
  PfeProjectDto,
  PhasePfe,
  SujetCatalogueDto,
} from "@/types/pfe";

interface CamaradeOption {
  id: number;
  nom: string;
  prenom: string;
  matricule: string;
}

interface TeacherOption {
  id: number;
  nom: string;
  prenom: string;
  specialite?: string;
}

const STEPS: { key: PhasePfe; label: string }[] = [
  { key: "AVANT_STAGE", label: "Avant Stage (Docs)" },
  { key: "DURANT_STAGE", label: "Durant Stage (Suivi)" },
  { key: "AVANT_SOUTENANCE", label: "Avant Soutenance" },
  { key: "SOUTENANCE", label: "Soutenance" },
  { key: "APRES_SOUTENANCE", label: "Fin Stage" },
];

function stepIndex(phase?: PhasePfe): number {
  const idx = STEPS.findIndex((s) => s.key === phase);
  return idx >= 0 ? idx : 0;
}

export function StudentPfeTab({ profil }: { profil: EtudiantProfil | null }) {
  const [pfe, setPfe] = useState<PfeProjectDto | null>(null);
  const [cahier, setCahier] = useState<CahierSeanceDto[]>([]);
  const [sujets, setSujets] = useState<SujetCatalogueDto[]>([]);
  const [camarades, setCamarades] = useState<CamaradeOption[]>([]);
  const [teachers, setTeachers] = useState<TeacherOption[]>([]);
  const [loading, setLoading] = useState(true);
  const [busy, setBusy] = useState(false);
  const [error, setError] = useState("");
  const [notice, setNotice] = useState("");

  // Form stage
  const [titre, setTitre] = useState("");
  const [entreprise, setEntreprise] = useState("");
  const [technologies, setTechnologies] = useState("");
  const [resume, setResume] = useState("");
  const [binomeStageId, setBinomeStageId] = useState("");
  const [encadrantId, setEncadrantId] = useState("");

  // Catalogue binôme
  const [binomeCatalogueId, setBinomeCatalogueId] = useState("");

  // Avant Stage : Documents à vérifier par le comité / respo PFE
  const [docConvention, setDocConvention] = useState("");
  const [docAssurance, setDocAssurance] = useState("");
  const [docFiche, setDocFiche] = useState("");
  const [encEntNom, setEncEntNom] = useState("");
  const [encEntEmail, setEncEntEmail] = useState("");
  const [encEntTel, setEncEntTel] = useState("");

  // Durant Stage : Dépôt Rapport V1 / V2
  const [rapportVersion, setRapportVersion] = useState<"V1" | "V2">("V1");
  const [rapportTitre, setRapportTitre] = useState("");
  const [rapportUrl, setRapportUrl] = useState("");
  const [rapportContenu, setRapportContenu] = useState("");

  async function loadPfeData() {
    setLoading(true);
    setError("");
    try {
      const [meRes, sujetsRes, ensRes] = await Promise.allSettled([
        ApiClient.get<PfeProjectDto>("/pfe/me"),
        ApiClient.get<SujetCatalogueDto[]>("/pfe/sujets"),
        ApiClient.get<{ content?: TeacherOption[] } | TeacherOption[]>("/enseignants?size=100"),
      ]);

      if (meRes.status === "fulfilled") {
        const val = meRes.value;
        const proj = val && typeof val === "object" && "id" in val && val.id ? val : null;
        setPfe(proj);
        if (proj) {
          setDocConvention(proj.docConventionUrl || "");
          setDocAssurance(proj.docAssuranceUrl || "");
          setDocFiche(proj.docFicheDescriptiveUrl || "");
          setEncEntNom(proj.encadrantEntrepriseNom || "");
          setEncEntEmail(proj.encadrantEntrepriseEmail || "");
          setEncEntTel(proj.encadrantEntrepriseTel || "");
          if (proj.rapportV1Titre && !proj.rapportV2Titre) {
            setRapportVersion("V2");
          }
          try {
            const cah = await ApiClient.get<CahierSeanceDto[]>(`/pfe/${proj.id}/cahier`);
            setCahier(Array.isArray(cah) ? cah : []);
          } catch {
            setCahier([]);
          }
        }
      }
      if (sujetsRes.status === "fulfilled" && Array.isArray(sujetsRes.value)) {
        setSujets(sujetsRes.value);
      }
      if (ensRes.status === "fulfilled" && ensRes.value) {
        const list = Array.isArray(ensRes.value) ? ensRes.value : ensRes.value.content ?? [];
        setTeachers(list);
      }

      if (profil?.groupeId) {
        try {
          const grpRes = await ApiClient.get<{ content?: CamaradeOption[] } | CamaradeOption[]>(
            `/etudiants/groupe/${profil.groupeId}?size=50`
          );
          const list = Array.isArray(grpRes) ? grpRes : grpRes.content ?? [];
          setCamarades(list.filter((c) => c.id !== profil.id));
        } catch {
          setCamarades([]);
        }
      }
    } finally {
      setLoading(false);
    }
  }

  useEffect(() => {
    void loadPfeData();
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [profil?.id, profil?.groupeId]);

  async function handleSoumettreStage(e: FormEvent) {
    e.preventDefault();
    if (busy) return;
    setBusy(true);
    setError("");
    setNotice("");
    try {
      const created = await ApiClient.post<PfeProjectDto>("/pfe/me", {
        titre,
        entrepriseAccueil: entreprise,
        technologiesCles: technologies,
        resume,
        binomeEtudiantId: binomeStageId ? Number(binomeStageId) : null,
        encadrantSouhaiteId: encadrantId ? Number(encadrantId) : null,
      });
      setPfe(created);
      setNotice("Votre sujet de stage PFE a été soumis pour validation !");
    } catch (err) {
      setError(err instanceof ApiError ? err.message : "Erreur lors de la soumission du sujet.");
    } finally {
      setBusy(false);
    }
  }

  async function handleSoumettreDocumentsStage(e: FormEvent) {
    e.preventDefault();
    if (busy) return;
    setBusy(true);
    setError("");
    setNotice("");
    try {
      const updated = await ApiClient.put<PfeProjectDto>("/pfe/me/documents-stage", {
        docConventionUrl: docConvention,
        docAssuranceUrl: docAssurance,
        docFicheDescriptiveUrl: docFiche,
        encadrantEntrepriseNom: encEntNom,
        encadrantEntrepriseEmail: encEntEmail,
        encadrantEntrepriseTel: encEntTel,
      });
      setPfe(updated);
      setNotice("Documents de stage envoyés pour vérification par le Responsable / Comité PFE !");
    } catch (err) {
      setError(err instanceof ApiError ? err.message : "Erreur lors de l'envoi des documents.");
    } finally {
      setBusy(false);
    }
  }

  async function handleDeposerRapport(e: FormEvent) {
    e.preventDefault();
    if (busy) return;
    setBusy(true);
    setError("");
    setNotice("");
    try {
      const updated = await ApiClient.post<PfeProjectDto>("/pfe/me/rapport", {
        version: rapportVersion,
        titre: rapportTitre,
        url: rapportUrl,
        contenu: rapportContenu,
      });
      setPfe(updated);
      setRapportTitre("");
      setRapportUrl("");
      setRapportContenu("");
      setNotice(`Rapport ${rapportVersion} déposé avec succès !`);
    } catch (err) {
      setError(err instanceof ApiError ? err.message : "Erreur lors du dépôt du rapport.");
    } finally {
      setBusy(false);
    }
  }

  async function handleChoisirCatalogue(sujetId: number) {
    if (busy) return;
    setBusy(true);
    setError("");
    setNotice("");
    try {
      const created = await ApiClient.post<PfeProjectDto>(`/pfe/sujets/${sujetId}/choisir`, {
        binomeEtudiantId: binomeCatalogueId ? Number(binomeCatalogueId) : null,
      });
      setPfe(created);
      setNotice("Sujet du catalogue sélectionné avec succès !");
    } catch (err) {
      setError(err instanceof ApiError ? err.message : "Impossible de sélectionner ce sujet.");
    } finally {
      setBusy(false);
    }
  }

  if (loading) {
    return (
      <div style={{ padding: "2.5rem", textAlign: "center", color: "var(--muted)" }}>
        Chargement de votre espace PFE...
      </div>
    );
  }

  const showSelectionMode = !pfe || pfe.statut === "REJETE";

  return (
    <div style={{ display: "grid", gap: "1.5rem" }}>
      {notice && (
        <div className="planning-feedback" style={{ margin: 0 }}>
          <span>{notice}</span>
        </div>
      )}
      {error && (
        <div className="planning-feedback error" style={{ margin: 0 }}>
          <span>{error}</span>
        </div>
      )}

      {pfe?.statut === "REJETE" && (
        <div
          style={{
            padding: "1rem 1.25rem",
            borderRadius: "0.75rem",
            backgroundColor: "#fef2f2",
            border: "1px solid #fecaca",
            color: "#991b1b",
            display: "flex",
            gap: "0.75rem",
            alignItems: "flex-start",
          }}
        >
          <AlertTriangle size={20} style={{ flexShrink: 0, marginTop: "2px" }} />
          <div>
            <strong>Votre proposition précédente (« {pfe.titre} ») a été refusée :</strong>
            <p style={{ margin: "0.25rem 0 0", fontSize: "0.875rem" }}>
              {pfe.commentaireValidation || "Merci de soumettre un nouveau sujet ou de choisir un sujet dans le catalogue."}
            </p>
          </div>
        </div>
      )}

      {showSelectionMode ? (
        <div style={{ display: "grid", gridTemplateColumns: "repeat(auto-fit, minmax(min(100%, 380px), 1fr))", gap: "1.5rem" }}>
          {/* PANEL 1 : PROPOSER SUJET DE STAGE */}
          <div style={{ backgroundColor: "var(--surface)", border: "1px solid var(--border)", borderRadius: "0.75rem", padding: "1.5rem" }}>
            <div style={{ display: "flex", alignItems: "center", gap: "0.6rem", marginBottom: "1rem" }}>
              <Briefcase size={20} style={{ color: "#059669" }} />
              <h3 style={{ margin: 0, fontSize: "1.05rem", fontWeight: 700 }}>Proposer mon sujet de stage</h3>
            </div>
            <form onSubmit={handleSoumettreStage} style={{ display: "flex", flexDirection: "column", gap: "0.9rem" }}>
              <div className="planning-field">
                <label htmlFor="pfe-titre">Titre du PFE *</label>
                <input
                  id="pfe-titre"
                  required
                  value={titre}
                  onChange={(e) => setTitre(e.target.value)}
                  placeholder="Ex: Plateforme Cloud Kubernetes & Microservices"
                />
              </div>

              <div className="planning-field">
                <label htmlFor="pfe-ent">Entreprise d&apos;accueil *</label>
                <input
                  id="pfe-ent"
                  required
                  value={entreprise}
                  onChange={(e) => setEntreprise(e.target.value)}
                  placeholder="Ex: Capgemini, CGI, OCP Solutions..."
                />
              </div>

              <div className="planning-field">
                <label htmlFor="pfe-tech">Technologies clés</label>
                <input
                  id="pfe-tech"
                  value={technologies}
                  onChange={(e) => setTechnologies(e.target.value)}
                  placeholder="Ex: Java, Spring Boot, Next.js, Docker..."
                />
              </div>

              <div style={{ display: "grid", gridTemplateColumns: "1fr 1fr", gap: "0.75rem" }}>
                <div className="planning-field">
                  <label htmlFor="pfe-binome">Binôme (même groupe)</label>
                  <select id="pfe-binome" value={binomeStageId} onChange={(e) => setBinomeStageId(e.target.value)}>
                    <option value="">Monôme (individuel)</option>
                    {camarades.map((c) => (
                      <option key={c.id} value={c.id}>
                        {c.prenom} {c.nom} ({c.matricule})
                      </option>
                    ))}
                  </select>
                </div>

                <div className="planning-field">
                  <label htmlFor="pfe-enc">Encadrant souhaité</label>
                  <select id="pfe-enc" value={encadrantId} onChange={(e) => setEncadrantId(e.target.value)}>
                    <option value="">À désigner</option>
                    {teachers.map((t) => (
                      <option key={t.id} value={t.id}>
                        Pr. {t.nom} {t.prenom}
                      </option>
                    ))}
                  </select>
                </div>
              </div>

              <div className="planning-field">
                <label htmlFor="pfe-resume">Résumé & Problématique *</label>
                <textarea
                  id="pfe-resume"
                  required
                  rows={3}
                  value={resume}
                  onChange={(e) => setResume(e.target.value)}
                  placeholder="Décrivez les objectifs fonctionnels et techniques du stage..."
                />
              </div>

              <button type="submit" className="planning-primary" disabled={busy}>
                {busy ? "Soumission..." : "Soumettre mon sujet de stage"}
              </button>
            </form>
          </div>

          {/* PANEL 2 : CATALOGUE DES SUJETS ENSEIGNANTS */}
          <div style={{ backgroundColor: "var(--surface)", border: "1px solid var(--border)", borderRadius: "0.75rem", padding: "1.5rem" }}>
            <div style={{ display: "flex", alignItems: "center", justifyContent: "space-between", gap: "0.6rem", marginBottom: "1rem", flexWrap: "wrap" }}>
              <div style={{ display: "flex", alignItems: "center", gap: "0.6rem" }}>
                <BookOpen size={20} style={{ color: "#2563eb" }} />
                <h3 style={{ margin: 0, fontSize: "1.05rem", fontWeight: 700 }}>Catalogue des sujets EMSI ({sujets.length})</h3>
              </div>
            </div>

            <div className="planning-field" style={{ marginBottom: "1rem" }}>
              <label htmlFor="cat-binome">Choisir avec un binôme (optionnel)</label>
              <select id="cat-binome" value={binomeCatalogueId} onChange={(e) => setBinomeCatalogueId(e.target.value)}>
                <option value="">Travail en monôme</option>
                {camarades.map((c) => (
                  <option key={c.id} value={c.id}>
                    {c.prenom} {c.nom} ({c.matricule})
                  </option>
                ))}
              </select>
            </div>

            {sujets.length === 0 ? (
              <p style={{ color: "var(--muted)", fontSize: "0.9rem" }}>
                Aucun sujet disponible actuellement dans votre filière.
              </p>
            ) : (
              <div style={{ display: "grid", gap: "0.85rem", maxHeight: "480px", overflowY: "auto" }}>
                {sujets.map((s) => (
                  <div
                    key={s.id}
                    style={{
                      border: "1px solid var(--border)",
                      borderRadius: "0.6rem",
                      padding: "1rem",
                      backgroundColor: "var(--background)",
                    }}
                  >
                    <div style={{ display: "flex", justifyContent: "space-between", alignItems: "flex-start", gap: "0.5rem" }}>
                      <strong style={{ fontSize: "0.95rem" }}>{s.titre}</strong>
                      <span style={{ fontSize: "0.72rem", fontWeight: 700, padding: "0.15rem 0.45rem", borderRadius: "9999px", backgroundColor: "#dbeafe", color: "#1e40af" }}>
                        {s.filiereCode}
                      </span>
                    </div>
                    <p style={{ margin: "0.35rem 0", fontSize: "0.82rem", color: "var(--muted)" }}>{s.description}</p>
                    <div style={{ fontSize: "0.78rem", color: "#059669", fontWeight: 600 }}>
                      Proposé par : {s.enseignantNomComplet}
                    </div>
                    {s.technologies && (
                      <div style={{ fontSize: "0.75rem", color: "var(--muted)", marginTop: "0.2rem" }}>
                        Stack : {s.technologies}
                      </div>
                    )}
                    <div style={{ marginTop: "0.75rem", display: "flex", justifyContent: "space-between", alignItems: "center" }}>
                      <span style={{ fontSize: "0.75rem", color: "var(--muted)" }}>
                        Places : {s.placesOccupees ?? 0} / {s.placesMax}
                      </span>
                      <button
                        type="button"
                        disabled={busy || !s.estDisponible}
                        onClick={() => void handleChoisirCatalogue(s.id)}
                        style={{
                          padding: "0.4rem 0.85rem",
                          borderRadius: "0.4rem",
                          border: "none",
                          backgroundColor: "#059669",
                          color: "white",
                          fontSize: "0.8rem",
                          fontWeight: 600,
                          cursor: "pointer",
                        }}
                      >
                        Choisir ce sujet
                      </button>
                    </div>
                  </div>
                ))}
              </div>
            )}
          </div>
        </div>
      ) : (
        /* SUIVI DU PROJET PFE ACTIF */
        <div style={{ display: "grid", gap: "1.25rem" }}>
          {/* STEPPER D'AVANCEMENT 5 PHASES */}
          <div style={{ backgroundColor: "var(--surface)", border: "1px solid var(--border)", borderRadius: "0.75rem", padding: "1.25rem" }}>
            <div style={{ display: "grid", gridTemplateColumns: "repeat(auto-fit, minmax(140px, 1fr))", gap: "0.6rem" }}>
              {STEPS.map((st, idx) => {
                const cur = stepIndex(pfe.phaseCourante);
                const done = idx <= cur;
                return (
                  <div
                    key={st.key}
                    style={{
                      padding: "0.65rem 0.75rem",
                      borderRadius: "0.5rem",
                      border: `1px solid ${done ? "#10b981" : "var(--border)"}`,
                      backgroundColor: done ? "#ecfdf5" : "var(--background)",
                      color: done ? "#065f46" : "var(--muted)",
                      display: "flex",
                      alignItems: "center",
                      gap: "0.45rem",
                      fontSize: "0.8rem",
                      fontWeight: done ? 700 : 500,
                    }}
                  >
                    <CheckCircle2 size={15} />
                    <span>{idx + 1}. {st.label}</span>
                  </div>
                );
              })}
            </div>
          </div>

          {/* CARTE DÉTAILS DU PROJET */}
          <div style={{ backgroundColor: "var(--surface)", border: "1px solid var(--border)", borderRadius: "0.75rem", padding: "1.5rem" }}>
            <div style={{ display: "flex", justifyContent: "space-between", alignItems: "flex-start", flexWrap: "wrap", gap: "1rem" }}>
              <div>
                <span style={{ fontSize: "0.75rem", fontWeight: 700, padding: "0.2rem 0.55rem", borderRadius: "9999px", backgroundColor: "#ecfdf5", color: "#065f46" }}>
                  {pfe.origine === "CATALOGUE" ? "Sujet Catalogue EMSI" : `Stage · ${pfe.entrepriseAccueil || "Entreprise"}`}
                </span>
                <h3 style={{ margin: "0.5rem 0 0.25rem", fontSize: "1.2rem", fontWeight: 700 }}>{pfe.titre}</h3>
                <p style={{ margin: 0, fontSize: "0.85rem", color: "var(--muted)" }}>
                  <Users size={14} style={{ display: "inline", marginRight: "0.3rem" }} />
                  Équipe : <strong style={{ color: "var(--foreground)" }}>{pfe.binomeEtudiants}</strong> · Filière : {pfe.filiereCode}
                </p>
              </div>
              {pfe.pvVerrouille && pfe.noteFinale !== null && (
                <div style={{ padding: "0.75rem 1.25rem", borderRadius: "0.6rem", backgroundColor: "#ecfdf5", border: "2px solid #059669", textAlign: "center" }}>
                  <div style={{ fontSize: "0.72rem", fontWeight: 700, textTransform: "uppercase", color: "#065f46" }}>Résultat Final</div>
                  <div style={{ fontSize: "1.4rem", fontWeight: 800, color: "#047857" }}>{pfe.noteFinale.toFixed(2)} / 20</div>
                  <div style={{ fontSize: "0.8rem", fontWeight: 700, color: "#065f46" }}>{pfe.mention}</div>
                </div>
              )}
            </div>

            <p style={{ marginTop: "1rem", fontSize: "0.9rem", color: "var(--foreground)", lineHeight: 1.6 }}>{pfe.resume}</p>
            {pfe.technologiesCles && (
              <div style={{ fontSize: "0.82rem", color: "var(--muted)" }}>
                <strong>Technologies :</strong> {pfe.technologiesCles}
              </div>
            )}

            {pfe.pvVerrouille && (
              <div style={{ marginTop: "1rem" }}>
                <Link
                  href={`/timetable/pfe/pv/${pfe.id}`}
                  style={{
                    display: "inline-flex",
                    alignItems: "center",
                    gap: "0.45rem",
                    padding: "0.55rem 1rem",
                    borderRadius: "0.5rem",
                    backgroundColor: "#0f172a",
                    color: "white",
                    fontSize: "0.85rem",
                    fontWeight: 600,
                    textDecoration: "none",
                  }}
                >
                  <FileText size={16} />
                  Consulter & Imprimer le PV Officiel (PDF)
                </Link>
              </div>
            )}
          </div>

          {/* AVANT STAGE : DOCUMENTS A VERIFIER PAR LE COMITE / RESPO PFE */}
          <div style={{ backgroundColor: "var(--surface)", border: "1px solid var(--border)", borderRadius: "0.75rem", padding: "1.5rem" }}>
            <div style={{ display: "flex", justifyContent: "space-between", alignItems: "center", flexWrap: "wrap", gap: "0.5rem", marginBottom: "1rem" }}>
              <h4 style={{ margin: 0, fontSize: "1.05rem", fontWeight: 700 }}>
                1. Avant Stage · Documents & Vérification Comité / Respo PFE
              </h4>
              <span
                style={{
                  fontSize: "0.75rem",
                  fontWeight: 700,
                  padding: "0.2rem 0.6rem",
                  borderRadius: "9999px",
                  backgroundColor:
                    pfe.statutVerifStage === "VALIDE"
                      ? "#d1fae5"
                      : pfe.statutVerifStage === "EN_ATTENTE"
                        ? "#fef3c7"
                        : pfe.statutVerifStage === "A_CORRIGER"
                          ? "#fee2e2"
                          : "#f1f5f9",
                  color:
                    pfe.statutVerifStage === "VALIDE"
                      ? "#065f46"
                      : pfe.statutVerifStage === "EN_ATTENTE"
                        ? "#92400e"
                        : pfe.statutVerifStage === "A_CORRIGER"
                          ? "#991b1b"
                          : "#475569",
                }}
              >
                Statut : {pfe.statutVerifStage || "NON_SOUMIS"}
              </span>
            </div>

            {pfe.commentaireVerifStage && (
              <div style={{ padding: "0.65rem 0.85rem", borderRadius: "0.5rem", backgroundColor: "#f8fafc", border: "1px solid var(--border)", fontSize: "0.84rem", marginBottom: "1rem" }}>
                <strong>Avis du comité ({pfe.verifiePar || "Respo PFE"}) :</strong> {pfe.commentaireVerifStage}
              </div>
            )}

            <form onSubmit={handleSoumettreDocumentsStage} style={{ display: "grid", gap: "0.85rem" }}>
              <div style={{ display: "grid", gridTemplateColumns: "repeat(auto-fit, minmax(220px, 1fr))", gap: "0.75rem" }}>
                <div className="planning-field">
                  <label htmlFor="doc-conv">Convention de stage (fichier/lien) *</label>
                  <input id="doc-conv" required value={docConvention} onChange={(e) => setDocConvention(e.target.value)} placeholder="convention_stage_2026.pdf" />
                </div>
                <div className="planning-field">
                  <label htmlFor="doc-assur">Attestation d&apos;assurance *</label>
                  <input id="doc-assur" required value={docAssurance} onChange={(e) => setDocAssurance(e.target.value)} placeholder="assurance_2026.pdf" />
                </div>
                <div className="planning-field">
                  <label htmlFor="doc-fiche">Fiche descriptive / Lettre *</label>
                  <input id="doc-fiche" required value={docFiche} onChange={(e) => setDocFiche(e.target.value)} placeholder="fiche_descriptive.pdf" />
                </div>
              </div>

              <div style={{ display: "grid", gridTemplateColumns: "repeat(auto-fit, minmax(200px, 1fr))", gap: "0.75rem" }}>
                <div className="planning-field">
                  <label htmlFor="enc-ent-nom">Encadrant entreprise (Nom)</label>
                  <input id="enc-ent-nom" value={encEntNom} onChange={(e) => setEncEntNom(e.target.value)} placeholder="Nom tuteur entreprise" />
                </div>
                <div className="planning-field">
                  <label htmlFor="enc-ent-mail">Email encadrant entreprise</label>
                  <input id="enc-ent-mail" type="email" value={encEntEmail} onChange={(e) => setEncEntEmail(e.target.value)} placeholder="tuteur@entreprise.com" />
                </div>
                <div className="planning-field">
                  <label htmlFor="enc-ent-tel">Tél. encadrant entreprise</label>
                  <input id="enc-ent-tel" value={encEntTel} onChange={(e) => setEncEntTel(e.target.value)} placeholder="06..." />
                </div>
              </div>

              <div>
                <button type="submit" className="planning-primary" disabled={busy}>
                  {busy ? "Envoi..." : "Soumettre / Mettre à jour les documents de stage"}
                </button>
              </div>
            </form>
          </div>

          {/* DURANT STAGE : ENCADRANT, CAHIER & DEPOT RAPPORT V1/V2 */}
          <div style={{ backgroundColor: "var(--surface)", border: "1px solid var(--border)", borderRadius: "0.75rem", padding: "1.5rem", display: "grid", gap: "1.1rem" }}>
            <h4 style={{ margin: 0, fontSize: "1.05rem", fontWeight: 700 }}>
              2. Durant Stage · Encadrement, Cahier & Dépôt des Rapports (V1 / V2)
            </h4>

            <div style={{ display: "grid", gridTemplateColumns: "repeat(auto-fit, minmax(240px, 1fr))", gap: "0.75rem" }}>
              <div style={{ padding: "0.85rem", borderRadius: "0.55rem", backgroundColor: "#ecfdf5", border: "1px solid #a7f3d0", fontSize: "0.84rem" }}>
                <div style={{ fontWeight: 700, color: "#065f46", marginBottom: "0.25rem" }}>Encadrant Académique Affecté</div>
                <div><strong>{pfe.encadrantAcademiqueNom || pfe.encadrantNom || "En attente d'affectation"}</strong></div>
                {pfe.encadrantAcademiqueEmail && <div>Email : {pfe.encadrantAcademiqueEmail}</div>}
                {pfe.encadrantAcademiqueTelephone && <div>Tél : {pfe.encadrantAcademiqueTelephone}</div>}
                <div style={{ marginTop: "0.25rem", color: "#047857", fontWeight: 600 }}>
                  Rythme : {pfe.frequenceEncadrement === "QUINZAINE_1H" ? "1h / 15 jours" : "30 min / semaine"} (Mois 8 exclu · Mois 9+ vérif. rapport)
                </div>
              </div>

              <div style={{ padding: "0.85rem", borderRadius: "0.55rem", backgroundColor: "#f8fafc", border: "1px solid var(--border)", fontSize: "0.84rem" }}>
                <div style={{ fontWeight: 700, marginBottom: "0.25rem" }}>Deadlines & État des Rapports</div>
                <div><strong>V1 (à corriger) :</strong> {pfe.rapportV1Titre ? `✓ ${pfe.rapportV1Titre}` : "Non déposée"} {pfe.deadlineRapportV1 ? `(DL : ${pfe.deadlineRapportV1})` : ""}</div>
                <div><strong>V2 (finale) :</strong> {pfe.rapportV2Titre ? `✓ ${pfe.rapportV2Titre}` : "Non déposée"} {pfe.deadlineRapportV2 ? `(DL : ${pfe.deadlineRapportV2})` : ""}</div>
                {pfe.rapportV2EnvoyeGmail && (
                  <div style={{ color: "#4338ca", fontWeight: 600, marginTop: "0.2rem" }}>
                    ✓ V2 envoyée par l&apos;encadrant via Gmail pour vérification
                  </div>
                )}
              </div>
            </div>

            {pfe.rapportV1Remarques && (
              <div style={{ padding: "0.8rem", borderRadius: "0.5rem", backgroundColor: "#fffbeb", border: "1px solid #fde68a", fontSize: "0.84rem", color: "#92400e" }}>
                <strong>Corrections demandées par l&apos;encadrant sur V1 :</strong> {pfe.rapportV1Remarques}
              </div>
            )}

            {pfe.remarquesRapporteur && (
              <div style={{ padding: "0.8rem", borderRadius: "0.5rem", backgroundColor: "#eef2ff", border: "1px solid #c7d2fe", fontSize: "0.84rem", color: "#312e81" }}>
                <strong>Remarques du Rapporteur (avant soutenance) :</strong> {pfe.remarquesRapporteur}
              </div>
            )}

            <form onSubmit={handleDeposerRapport} style={{ display: "grid", gap: "0.75rem", padding: "1rem", borderRadius: "0.6rem", backgroundColor: "var(--background)", border: "1px solid var(--border)" }}>
              <div style={{ fontWeight: 700, fontSize: "0.92rem" }}>Déposer une version du rapport</div>
              <div style={{ display: "grid", gridTemplateColumns: "180px 1fr 1fr", gap: "0.75rem" }}>
                <div className="planning-field">
                  <label htmlFor="rap-ver">Version</label>
                  <select id="rap-ver" value={rapportVersion} onChange={(e) => setRapportVersion(e.target.value as "V1" | "V2")}>
                    <option value="V1">V1 (À corriger)</option>
                    <option value="V2">V2 (Finale)</option>
                  </select>
                </div>
                <div className="planning-field">
                  <label htmlFor="rap-tit">Titre du document *</label>
                  <input id="rap-tit" required value={rapportTitre} onChange={(e) => setRapportTitre(e.target.value)} placeholder="Rapport PFE V1 / V2" />
                </div>
                <div className="planning-field">
                  <label htmlFor="rap-url">Lien / Fichier PDF *</label>
                  <input id="rap-url" required value={rapportUrl} onChange={(e) => setRapportUrl(e.target.value)} placeholder="rapport_pfe_v1.pdf" />
                </div>
              </div>
              <div className="planning-field">
                <label htmlFor="rap-cnt">Contenu / Résumé détaillé des chapitres (analysé pour recommander le rapporteur) *</label>
                <textarea id="rap-cnt" rows={3} required value={rapportContenu} onChange={(e) => setRapportContenu(e.target.value)} placeholder="Collez la table des matières, le résumé technique et les mots-clés du rapport..." />
              </div>
              <div>
                <button type="submit" className="planning-primary" disabled={busy}>
                  {busy ? "Dépôt..." : `Déposer le Rapport ${rapportVersion}`}
                </button>
              </div>
            </form>

            {cahier.length > 0 && (
              <div>
                <h5 style={{ margin: "0 0 0.5rem", fontSize: "0.92rem", fontWeight: 700 }}>
                  Mon Cahier d&apos;Encadrement ({cahier.length} séance{cahier.length > 1 ? "s" : ""})
                </h5>
                <div style={{ display: "grid", gap: "0.5rem" }}>
                  {cahier.map((s) => (
                    <div key={s.id} style={{ padding: "0.7rem", borderRadius: "0.5rem", border: "1px solid var(--border)", fontSize: "0.82rem" }}>
                      <div style={{ fontWeight: 700 }}>
                        {s.dateSeance} ({s.dureeMinutes} min) · {s.modeSeance === "VERIFICATION_RAPPORT" ? "Mois 9+ Vérification Rapport" : "Suivi Technique"}
                      </div>
                      <div>{s.travailRealise}</div>
                      {s.remarquesEncadrant && <div style={{ color: "var(--muted)" }}>Remarques : {s.remarquesEncadrant}</div>}
                    </div>
                  ))}
                </div>
              </div>
            )}
          </div>

          {/* CARTE CONVOCATION SOUTENANCE & JURY IA */}
          {pfe.juryId && (
            <div style={{ backgroundColor: "var(--surface)", border: "1px solid var(--border)", borderRadius: "0.75rem", padding: "1.5rem" }}>
              <div style={{ display: "flex", alignItems: "center", justifyContent: "space-between", flexWrap: "wrap", gap: "0.75rem", marginBottom: "1rem" }}>
                <h4 style={{ margin: 0, fontSize: "1.05rem", fontWeight: 700, display: "flex", alignItems: "center", gap: "0.5rem" }}>
                  <Award size={18} style={{ color: "#059669" }} />
                  Convocation de Soutenance & Jury Officiel (4 Membres)
                </h4>
                {pfe.scoreAffiniteIa && (
                  <span style={{ fontSize: "0.78rem", fontWeight: 700, color: "#059669", display: "flex", alignItems: "center", gap: "0.3rem" }}>
                    <Sparkles size={14} />
                    Affinité IA : {pfe.scoreAffiniteIa}%
                  </span>
                )}
              </div>

              <div style={{ display: "flex", gap: "1.5rem", flexWrap: "wrap", marginBottom: "1rem", fontSize: "0.9rem" }}>
                <div style={{ display: "flex", alignItems: "center", gap: "0.4rem" }}>
                  <Calendar size={16} style={{ color: "#059669" }} />
                  <strong>Date :</strong> {pfe.dateSoutenance ? pfe.dateSoutenance.replace("T", " à ").substring(0, 18) : "À confirmer"}
                </div>
                <div style={{ display: "flex", alignItems: "center", gap: "0.4rem" }}>
                  <MapPin size={16} style={{ color: "#059669" }} />
                  <strong>Salle :</strong> {pfe.salleSoutenanceCode || "À confirmer"}
                </div>
              </div>

              <div style={{ display: "grid", gridTemplateColumns: "repeat(auto-fit, minmax(180px, 1fr))", gap: "0.75rem" }}>
                {[
                  { role: "Président HDR", nom: pfe.presidentHdrNom },
                  { role: "Rapporteur", nom: pfe.rapporteurNom },
                  { role: "Examinateur IA", nom: pfe.examinateurIaNom },
                  { role: "Encadrant", nom: pfe.encadrantNom },
                ].map((m) => (
                  <div key={m.role} style={{ padding: "0.75rem", borderRadius: "0.5rem", border: "1px solid var(--border)", backgroundColor: "var(--background)" }}>
                    <div style={{ fontSize: "0.72rem", fontWeight: 700, color: "#059669", textTransform: "uppercase" }}>{m.role}</div>
                    <div style={{ fontWeight: 600, fontSize: "0.88rem", marginTop: "0.2rem" }}>{m.nom || "—"}</div>
                  </div>
                ))}
              </div>
            </div>
          )}
        </div>
      )}
    </div>
  );
}
