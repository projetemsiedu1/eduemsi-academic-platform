"use client";

import { useEffect, useState } from "react";
import Link from "next/link";
import {
  Award,
  CheckCircle2,
  XCircle,
  Sparkles,
  FileText,
  Calendar,
  MapPin,
  Search,
  ClipboardCheck,
  UserPlus,
  BookOpen,
  Clock,
  Flag,
} from "lucide-react";
import { TimetableHeader } from "@/components/timetable/TimetableHeader";
import { ApiClient, ApiError } from "@/lib/api-client";
import { Modal } from "@/components/ui/modal";
import { JuryPfeModal } from "./JuryPfeModal";
import type {
  CahierSeanceDto,
  EncadrantRecommandationDto,
  FrequenceEncadrement,
  PfeProjectDto,
  PhasePfe,
  StatutPfe,
} from "@/types/pfe";

const STATUT_BADGES: Record<StatutPfe, { bg: string; fg: string; label: string }> = {
  SOUMIS: { bg: "#fef3c7", fg: "#92400e", label: "Soumis (Validation)" },
  EN_ATTENTE_JURY: { bg: "#dbeafe", fg: "#1e40af", label: "Validé · Attente Jury" },
  JURY_AFFECTE: { bg: "#ede9fe", fg: "#5b21b6", label: "Jury Affecté" },
  SOUTENU: { bg: "#d1fae5", fg: "#065f46", label: "Soutenu (Admis)" },
  AJOURNE: { bg: "#fee2e2", fg: "#991b1b", label: "Ajourné" },
  REJETE: { bg: "#f1f5f9", fg: "#475569", label: "Rejeté" },
};

const PHASE_META: { key: PhasePfe; label: string; color: string; bg: string }[] = [
  { key: "AVANT_STAGE", label: "Avant Stage", color: "#b45309", bg: "#fef3c7" },
  { key: "DURANT_STAGE", label: "Durant Stage", color: "#047857", bg: "#d1fae5" },
  { key: "AVANT_SOUTENANCE", label: "Avant Soutenance", color: "#4338ca", bg: "#e0e7ff" },
  { key: "SOUTENANCE", label: "Soutenance", color: "#6d28d9", bg: "#ede9fe" },
  { key: "APRES_SOUTENANCE", label: "Après Soutenance (Fin Stage)", color: "#0f172a", bg: "#e2e8f0" },
];

export function PlanningPfe() {
  const [projets, setProjets] = useState<PfeProjectDto[]>([]);
  const [loading, setLoading] = useState(true);
  const [filterPhase, setFilterPhase] = useState<string>("ALL");
  const [filterStatut, setFilterStatut] = useState<string>("ALL");
  const [search, setSearch] = useState("");
  const [notice, setNotice] = useState("");
  const [error, setError] = useState("");
  const [busyId, setBusyId] = useState<number | null>(null);

  const [juryModalProject, setJuryModalProject] = useState<PfeProjectDto | null>(null);
  const [rejectTarget, setRejectTarget] = useState<PfeProjectDto | null>(null);
  const [rejectComment, setRejectComment] = useState("");

  // Modal Vérification Documents Avant Stage
  const [verifTarget, setVerifTarget] = useState<PfeProjectDto | null>(null);
  const [verifComment, setVerifComment] = useState("");

  // Modal Recommandation & Affectation Encadrant Durant Stage
  const [encTarget, setEncTarget] = useState<PfeProjectDto | null>(null);
  const [encRecos, setEncRecos] = useState<EncadrantRecommandationDto[]>([]);
  const [loadingRecos, setLoadingRecos] = useState(false);
  const [selectedEncId, setSelectedEncId] = useState("");
  const [selectedFreq, setSelectedFreq] = useState<FrequenceEncadrement>("HEBDO_30MIN");

  // Modal Deadlines & Cahier d'encadrement
  const [cahierTarget, setCahierTarget] = useState<PfeProjectDto | null>(null);
  const [cahierSeances, setCahierSeances] = useState<CahierSeanceDto[]>([]);
  const [dlV1, setDlV1] = useState("");
  const [dlV2, setDlV2] = useState("");

  async function loadProjets() {
    setLoading(true);
    setError("");
    try {
      const data = await ApiClient.get<PfeProjectDto[]>("/pfe");
      setProjets(Array.isArray(data) ? data : []);
    } catch (err) {
      setError(err instanceof ApiError ? err.message : "Impossible de charger les projets PFE.");
    } finally {
      setLoading(false);
    }
  }

  useEffect(() => {
    void loadProjets();
  }, []);

  async function handleValider(p: PfeProjectDto, accepte: boolean, commentaire?: string) {
    setBusyId(p.id);
    setError("");
    try {
      const updated = await ApiClient.patch<PfeProjectDto>(`/pfe/${p.id}/valider-sujet`, {
        accepte,
        commentaire: commentaire || (accepte ? "Sujet conforme aux exigences de la filière." : "Sujet à retravailler."),
      });
      setProjets((prev) => prev.map((item) => (item.id === p.id ? updated : item)));
      setNotice(accepte ? `Sujet « ${p.titre} » validé avec succès.` : `Sujet « ${p.titre} » refusé.`);
      setTimeout(() => setNotice(""), 4500);
      setRejectTarget(null);
      setRejectComment("");
    } catch (err) {
      setError(err instanceof ApiError ? err.message : "Erreur lors de la validation.");
    } finally {
      setBusyId(null);
    }
  }

  async function handleVerifierStage(statutVerifStage: "VALIDE" | "A_CORRIGER") {
    if (!verifTarget) return;
    setBusyId(verifTarget.id);
    setError("");
    try {
      const updated = await ApiClient.patch<PfeProjectDto>(`/pfe/${verifTarget.id}/verifier-stage`, {
        statutVerifStage,
        commentaire: verifComment.trim() || (statutVerifStage === "VALIDE" ? "Documents vérifiés et conformes." : "Pièces à corriger."),
      });
      setProjets((prev) => prev.map((item) => (item.id === updated.id ? updated : item)));
      setVerifTarget(null);
      setVerifComment("");
      setNotice(
        statutVerifStage === "VALIDE"
          ? `Documents de stage validés pour « ${updated.titre} » (passage en Durant Stage).`
          : `Demande de correction envoyée à l'étudiant.`,
      );
      setTimeout(() => setNotice(""), 4500);
    } catch (err) {
      setError(err instanceof ApiError ? err.message : "Erreur lors de la vérification.");
    } finally {
      setBusyId(null);
    }
  }

  async function openEncadrantModal(p: PfeProjectDto) {
    setEncTarget(p);
    setSelectedEncId(p.encadrantAcademiqueId ? String(p.encadrantAcademiqueId) : "");
    setSelectedFreq(p.frequenceEncadrement || "HEBDO_30MIN");
    setLoadingRecos(true);
    setError("");
    try {
      const recos = await ApiClient.get<EncadrantRecommandationDto[]>(`/pfe/${p.id}/recommander-encadrants`);
      setEncRecos(Array.isArray(recos) ? recos : []);
      if (!p.encadrantAcademiqueId && Array.isArray(recos) && recos.length > 0) {
        setSelectedEncId(String(recos[0].enseignantId));
      }
    } catch (err) {
      setError(err instanceof ApiError ? err.message : "Impossible de calculer les recommandations d'encadrants.");
    } finally {
      setLoadingRecos(false);
    }
  }

  async function handleAffecterEncadrant() {
    if (!encTarget || !selectedEncId) return;
    setBusyId(encTarget.id);
    setError("");
    try {
      const updated = await ApiClient.post<PfeProjectDto>(`/pfe/${encTarget.id}/affecter-encadrant`, {
        encadrantId: Number(selectedEncId),
        frequenceEncadrement: selectedFreq,
      });
      setProjets((prev) => prev.map((item) => (item.id === updated.id ? updated : item)));
      setEncTarget(null);
      setNotice(`Encadrant ${updated.encadrantAcademiqueNom} affecté avec succès à « ${updated.titre} » !`);
      setTimeout(() => setNotice(""), 4500);
    } catch (err) {
      setError(err instanceof ApiError ? err.message : "Impossible d'affecter l'encadrant.");
    } finally {
      setBusyId(null);
    }
  }

  async function openCahierModal(p: PfeProjectDto) {
    setCahierTarget(p);
    setDlV1(p.deadlineRapportV1 || "");
    setDlV2(p.deadlineRapportV2 || "");
    try {
      const data = await ApiClient.get<CahierSeanceDto[]>(`/pfe/${p.id}/cahier`);
      setCahierSeances(Array.isArray(data) ? data : []);
    } catch {
      setCahierSeances([]);
    }
  }

  async function handleSaveDeadlines() {
    if (!cahierTarget) return;
    setBusyId(cahierTarget.id);
    try {
      const updated = await ApiClient.patch<PfeProjectDto>(`/pfe/${cahierTarget.id}/deadlines`, {
        deadlineRapportV1: dlV1 || null,
        deadlineRapportV2: dlV2 || null,
      });
      setProjets((prev) => prev.map((item) => (item.id === updated.id ? updated : item)));
      setCahierTarget(updated);
      setNotice("Deadlines de rapport V1/V2 mises à jour !");
      setTimeout(() => setNotice(""), 4000);
    } catch (err) {
      setError(err instanceof ApiError ? err.message : "Impossible d'enregistrer les deadlines.");
    } finally {
      setBusyId(null);
    }
  }

  async function handleCloturerStage(p: PfeProjectDto) {
    if (!window.confirm(`Clôturer officiellement la fin de stage pour « ${p.titre} » ?`)) return;
    setBusyId(p.id);
    try {
      const updated = await ApiClient.post<PfeProjectDto>(`/pfe/${p.id}/cloturer-fin-stage`, {
        commentaireFinStage: "Soutenance et stage validés par le Responsable PFE.",
      });
      setProjets((prev) => prev.map((item) => (item.id === updated.id ? updated : item)));
      setNotice(`Fin de stage clôturée pour « ${updated.titre} » !`);
      setTimeout(() => setNotice(""), 4500);
    } catch (err) {
      setError(err instanceof ApiError ? err.message : "Erreur lors de la clôture.");
    } finally {
      setBusyId(null);
    }
  }

  function handleJuryUpdated(updated: PfeProjectDto) {
    setProjets((prev) => prev.map((item) => (item.id === updated.id ? updated : item)));
    setNotice(`Jury affecté et convocations envoyées pour « ${updated.titre} ».`);
    setTimeout(() => setNotice(""), 5000);
  }

  const filtered = projets.filter((p) => {
    if (filterPhase !== "ALL" && (p.phaseCourante || "AVANT_STAGE") !== filterPhase) return false;
    if (filterStatut !== "ALL" && p.statut !== filterStatut) return false;
    if (search) {
      const q = search.toLowerCase();
      const matchTitre = p.titre?.toLowerCase().includes(q);
      const matchEtud = p.binomeEtudiants?.toLowerCase().includes(q);
      const matchFil = p.filiereCode?.toLowerCase().includes(q);
      if (!matchTitre && !matchEtud && !matchFil) return false;
    }
    return true;
  });

  const countByStatut = (st: StatutPfe) => projets.filter((p) => p.statut === st).length;
  const countByPhase = (ph: PhasePfe) => projets.filter((p) => (p.phaseCourante || "AVANT_STAGE") === ph).length;

  return (
    <>
      <TimetableHeader
        title="Responsable PFE · Planification par Phases & Soutenances"
        subtitle="Pilotez tout le cycle PFE : Avant Stage (vérif. documents), Durant Stage (recommandation encadrant, cahier & rapports V1/V2), Avant Soutenance (analyse rapport & jury), Soutenance et Fin de Stage."
      />

      <main className="planning-content">
        {notice && (
          <div className="planning-feedback" style={{ margin: "0 0 1.25rem" }}>
            <span>{notice}</span>
          </div>
        )}
        {error && (
          <div className="planning-feedback error" style={{ margin: "0 0 1.25rem" }}>
            <span>{error}</span>
          </div>
        )}

        {/* NAVIGATION PAR PHASES DU CYCLE PFE */}
        <div
          style={{
            display: "flex",
            gap: "0.5rem",
            flexWrap: "wrap",
            marginBottom: "1.25rem",
            padding: "0.75rem",
            borderRadius: "0.75rem",
            backgroundColor: "var(--surface)",
            border: "1px solid var(--border)",
          }}
        >
          <button
            type="button"
            onClick={() => setFilterPhase("ALL")}
            style={{
              padding: "0.5rem 0.9rem",
              borderRadius: "0.5rem",
              border: filterPhase === "ALL" ? "2px solid #0f172a" : "1px solid var(--border)",
              backgroundColor: filterPhase === "ALL" ? "#0f172a" : "var(--background)",
              color: filterPhase === "ALL" ? "white" : "var(--foreground)",
              fontSize: "0.82rem",
              fontWeight: 700,
              cursor: "pointer",
            }}
          >
            Toutes les phases ({projets.length})
          </button>
          {PHASE_META.map((ph) => {
            const active = filterPhase === ph.key;
            return (
              <button
                key={ph.key}
                type="button"
                onClick={() => setFilterPhase(ph.key)}
                style={{
                  padding: "0.5rem 0.9rem",
                  borderRadius: "0.5rem",
                  border: active ? `2px solid ${ph.color}` : "1px solid var(--border)",
                  backgroundColor: active ? ph.bg : "var(--background)",
                  color: active ? ph.color : "var(--foreground)",
                  fontSize: "0.82rem",
                  fontWeight: 700,
                  cursor: "pointer",
                }}
              >
                {ph.label} ({countByPhase(ph.key)})
              </button>
            );
          })}
        </div>

        {/* STATS */}
        <div className="planning-indicators" style={{ marginBottom: "1.5rem" }}>
          <div className="planning-stat-card">
            <div className="planning-stat-header"><span>Avant Stage · À vérifier</span><ClipboardCheck size={18} /></div>
            <p className="planning-stat-value" style={{ color: "#d97706" }}>{countByPhase("AVANT_STAGE")}</p>
            <span className="planning-stat-hint">Documents & sujets étudiants</span>
          </div>
          <div className="planning-stat-card">
            <div className="planning-stat-header"><span>Durant Stage · Suivi</span><BookOpen size={18} /></div>
            <p className="planning-stat-value" style={{ color: "#059669" }}>{countByPhase("DURANT_STAGE")}</p>
            <span className="planning-stat-hint">Encadrements, cahier & V1/V2</span>
          </div>
          <div className="planning-stat-card">
            <div className="planning-stat-header"><span>Avant Soutenance · Jury</span><Sparkles size={18} /></div>
            <p className="planning-stat-value" style={{ color: "#4338ca" }}>{countByPhase("AVANT_SOUTENANCE")}</p>
            <span className="planning-stat-hint">Analyse rapport & remarques</span>
          </div>
          <div className="planning-stat-card">
            <div className="planning-stat-header"><span>Soutenance & Fin Stage</span><Award size={18} /></div>
            <p className="planning-stat-value" style={{ color: "#7c3aed" }}>
              {countByPhase("SOUTENANCE") + countByPhase("APRES_SOUTENANCE")}
            </p>
            <span className="planning-stat-hint">PV & clôture stage</span>
          </div>
        </div>

        {/* BARRE DE FILTRE */}
        <div style={{ display: "flex", gap: "1rem", flexWrap: "wrap", alignItems: "center", marginBottom: "1.5rem" }}>
          <div style={{ position: "relative", flex: "1 1 260px", maxWidth: "400px" }}>
            <Search size={16} style={{ position: "absolute", left: "0.75rem", top: "50%", transform: "translateY(-50%)", color: "var(--muted)" }} />
            <input
              type="text"
              placeholder="Rechercher par titre, étudiant, filière..."
              value={search}
              onChange={(e) => setSearch(e.target.value)}
              style={{ width: "100%", paddingLeft: "2.25rem", paddingRight: "0.75rem", borderRadius: "0.5rem", border: "1px solid var(--border)", minHeight: "42px" }}
            />
          </div>

          <select
            value={filterStatut}
            onChange={(e) => setFilterStatut(e.target.value)}
            style={{ minHeight: "42px", padding: "0 0.75rem", borderRadius: "0.5rem", border: "1px solid var(--border)", backgroundColor: "var(--surface)" }}
          >
            <option value="ALL">Tous les statuts ({projets.length})</option>
            <option value="SOUMIS">Soumis ({countByStatut("SOUMIS")})</option>
            <option value="EN_ATTENTE_JURY">Validé · Attente Jury ({countByStatut("EN_ATTENTE_JURY")})</option>
            <option value="JURY_AFFECTE">Jury Affecté ({countByStatut("JURY_AFFECTE")})</option>
            <option value="SOUTENU">Soutenu ({countByStatut("SOUTENU")})</option>
            <option value="AJOURNE">Ajourné ({countByStatut("AJOURNE")})</option>
            <option value="REJETE">Rejeté ({countByStatut("REJETE")})</option>
          </select>
        </div>

        {/* TABLEAU PFE */}
        <section className="planning-panel">
          <h2 style={{ fontSize: "1.1rem", fontWeight: 700, marginBottom: "1rem" }}>
            Dossiers PFE & Planification Soutenances ({filtered.length})
          </h2>

          {loading ? (
            <p style={{ padding: "2rem", textAlign: "center", color: "var(--muted)" }}>Chargement des projets PFE...</p>
          ) : filtered.length === 0 ? (
            <p style={{ padding: "2rem", textAlign: "center", color: "var(--muted)" }}>Aucun projet PFE correspondant.</p>
          ) : (
            <div style={{ overflowX: "auto" }}>
              <table style={{ width: "100%", borderCollapse: "collapse", textAlign: "left", fontSize: "0.875rem" }}>
                <thead>
                  <tr style={{ borderBottom: "2px solid var(--border)", color: "var(--muted)" }}>
                    <th style={{ padding: "0.75rem 0.5rem" }}>Phase & Sujet PFE</th>
                    <th style={{ padding: "0.75rem 0.5rem" }}>Étudiant(s) & Docs Stage</th>
                    <th style={{ padding: "0.75rem 0.5rem" }}>Encadrant / Jury</th>
                    <th style={{ padding: "0.75rem 0.5rem" }}>Rapports & Soutenance</th>
                    <th style={{ padding: "0.75rem 0.5rem" }}>Statut / Note</th>
                    <th style={{ padding: "0.75rem 0.5rem", textAlign: "right" }}>Actions par Phase</th>
                  </tr>
                </thead>
                <tbody>
                  {filtered.map((p) => {
                    const st = STATUT_BADGES[p.statut] || STATUT_BADGES.SOUMIS;
                    const ph = PHASE_META.find((m) => m.key === (p.phaseCourante || "AVANT_STAGE")) || PHASE_META[0];
                    return (
                      <tr key={p.id} style={{ borderBottom: "1px solid var(--border)" }}>
                        <td style={{ padding: "0.85rem 0.5rem", maxWidth: "260px" }}>
                          <span
                            style={{
                              display: "inline-block",
                              padding: "0.15rem 0.5rem",
                              borderRadius: "9999px",
                              fontSize: "0.7rem",
                              fontWeight: 700,
                              backgroundColor: ph.bg,
                              color: ph.color,
                              marginBottom: "0.3rem",
                            }}
                          >
                            {ph.label}
                          </span>
                          <div style={{ fontWeight: 700, color: "var(--foreground)" }}>{p.titre}</div>
                          {p.entrepriseAccueil && (
                            <div style={{ fontSize: "0.75rem", color: "#059669", fontWeight: 600 }}>
                              {p.origine === "CATALOGUE" ? "Catalogue EMSI" : `Stage : ${p.entrepriseAccueil}`}
                            </div>
                          )}
                          {p.technologiesCles && (
                            <div style={{ fontSize: "0.74rem", color: "var(--muted)", marginTop: "0.15rem" }}>
                              {p.technologiesCles}
                            </div>
                          )}
                        </td>

                        <td style={{ padding: "0.85rem 0.5rem", fontSize: "0.8rem" }}>
                          <div style={{ fontWeight: 700 }}>{p.binomeEtudiants}</div>
                          <div style={{ fontSize: "0.75rem", color: "var(--muted)" }}>{p.filiereCode || "Ingénierie"}</div>
                          <div style={{ marginTop: "0.3rem" }}>
                            <span
                              style={{
                                fontSize: "0.72rem",
                                fontWeight: 700,
                                color:
                                  p.statutVerifStage === "VALIDE"
                                    ? "#059669"
                                    : p.statutVerifStage === "EN_ATTENTE"
                                      ? "#d97706"
                                      : p.statutVerifStage === "A_CORRIGER"
                                        ? "#dc2626"
                                        : "var(--muted)",
                              }}
                            >
                              Docs stage : {p.statutVerifStage || "NON_SOUMIS"}
                            </span>
                          </div>
                        </td>

                        <td style={{ padding: "0.85rem 0.5rem", fontSize: "0.8rem" }}>
                          {p.encadrantAcademiqueNom ? (
                            <div style={{ marginBottom: "0.25rem" }}>
                              <strong>Encadrant :</strong> {p.encadrantAcademiqueNom}
                              <div style={{ fontSize: "0.72rem", color: "#059669" }}>
                                {p.frequenceEncadrement === "QUINZAINE_1H" ? "1h / 15j" : "30min / sem"} · {p.nbSeancesCahier ?? 0} séance(s)
                              </div>
                            </div>
                          ) : (
                            <div style={{ color: "var(--muted)", marginBottom: "0.25rem" }}>
                              {p.encadrantSouhaiteNom ? `Souhaité : ${p.encadrantSouhaiteNom}` : "Encadrant non affecté"}
                            </div>
                          )}
                          {p.juryId && (
                            <div style={{ fontSize: "0.75rem", color: "var(--muted)" }}>
                              <div><strong>Prés. :</strong> {p.presidentHdrNom}</div>
                              <div><strong>Rapp. :</strong> {p.rapporteurNom}</div>
                              <div><strong>Exam. :</strong> {p.examinateurIaNom}</div>
                            </div>
                          )}
                        </td>

                        <td style={{ padding: "0.85rem 0.5rem", fontSize: "0.78rem" }}>
                          <div>
                            <strong>V1 :</strong> {p.rapportV1Titre ? "✓ Déposée" : "—"}
                            {" · "}
                            <strong>V2 :</strong> {p.rapportV2Titre ? (p.rapportV2EnvoyeGmail ? "✓ Gmail" : "✓ Déposée") : "—"}
                          </div>
                          {p.dateSoutenance ? (
                            <div style={{ marginTop: "0.25rem" }}>
                              <div style={{ fontWeight: 600, display: "flex", alignItems: "center", gap: "0.3rem" }}>
                                <Calendar size={12} />
                                {p.dateSoutenance.replace("T", " ").substring(0, 16)}
                              </div>
                              <div style={{ color: "var(--muted)", display: "flex", alignItems: "center", gap: "0.3rem" }}>
                                <MapPin size={12} />
                                {p.salleSoutenanceCode || "Salle à définir"} · Évals : {p.nbEvaluations ?? 0}/4
                              </div>
                            </div>
                          ) : (
                            <div style={{ color: "var(--muted)", marginTop: "0.2rem" }}>Soutenance non planifiée</div>
                          )}
                        </td>

                        <td style={{ padding: "0.85rem 0.5rem" }}>
                          <span
                            style={{
                              display: "inline-block",
                              padding: "0.25rem 0.6rem",
                              borderRadius: "9999px",
                              fontSize: "0.73rem",
                              fontWeight: 700,
                              backgroundColor: st.bg,
                              color: st.fg,
                            }}
                          >
                            {st.label}
                          </span>
                          {p.pvVerrouille && p.noteFinale !== null && (
                            <div style={{ marginTop: "0.35rem", fontSize: "0.78rem", fontWeight: 700, color: "#059669" }}>
                              {p.noteFinale.toFixed(2)}/20 · {p.mention}
                            </div>
                          )}
                          {p.finStageValidee && (
                            <div style={{ marginTop: "0.2rem", fontSize: "0.72rem", fontWeight: 700, color: "#0f172a" }}>
                              ✓ Fin stage clôturée
                            </div>
                          )}
                        </td>

                        <td style={{ padding: "0.85rem 0.5rem", textAlign: "right" }}>
                          <div style={{ display: "inline-flex", gap: "0.35rem", flexWrap: "wrap", justifyContent: "flex-end" }}>
                            {p.statut === "SOUMIS" && (
                              <>
                                <button
                                  type="button"
                                  disabled={busyId === p.id}
                                  onClick={() => void handleValider(p, true)}
                                  style={{
                                    display: "inline-flex",
                                    alignItems: "center",
                                    gap: "0.25rem",
                                    padding: "0.35rem 0.6rem",
                                    borderRadius: "0.4rem",
                                    border: "none",
                                    backgroundColor: "#059669",
                                    color: "white",
                                    fontSize: "0.75rem",
                                    fontWeight: 600,
                                    cursor: "pointer",
                                  }}
                                >
                                  <CheckCircle2 size={13} />
                                  Valider sujet
                                </button>
                                <button
                                  type="button"
                                  disabled={busyId === p.id}
                                  onClick={() => {
                                    setRejectTarget(p);
                                    setRejectComment("");
                                  }}
                                  style={{
                                    display: "inline-flex",
                                    alignItems: "center",
                                    gap: "0.25rem",
                                    padding: "0.35rem 0.6rem",
                                    borderRadius: "0.4rem",
                                    border: "1px solid #fca5a5",
                                    backgroundColor: "#fee2e2",
                                    color: "#b91c1c",
                                    fontSize: "0.75rem",
                                    fontWeight: 600,
                                    cursor: "pointer",
                                  }}
                                >
                                  <XCircle size={13} />
                                  Rejeter
                                </button>
                              </>
                            )}

                            <button
                              type="button"
                              onClick={() => {
                                setVerifTarget(p);
                                setVerifComment(p.commentaireVerifStage || "");
                              }}
                              style={{
                                display: "inline-flex",
                                alignItems: "center",
                                gap: "0.25rem",
                                padding: "0.35rem 0.6rem",
                                borderRadius: "0.4rem",
                                border: "1px solid #f59e0b",
                                backgroundColor: "#fffbeb",
                                color: "#92400e",
                                fontSize: "0.75rem",
                                fontWeight: 600,
                                cursor: "pointer",
                              }}
                            >
                              <ClipboardCheck size={13} />
                              Vérif. Stage
                            </button>

                            <button
                              type="button"
                              onClick={() => void openEncadrantModal(p)}
                              style={{
                                display: "inline-flex",
                                alignItems: "center",
                                gap: "0.25rem",
                                padding: "0.35rem 0.6rem",
                                borderRadius: "0.4rem",
                                border: "1px solid #059669",
                                backgroundColor: "#ecfdf5",
                                color: "#065f46",
                                fontSize: "0.75rem",
                                fontWeight: 600,
                                cursor: "pointer",
                              }}
                            >
                              <UserPlus size={13} />
                              Encadrant (IA)
                            </button>

                            <button
                              type="button"
                              onClick={() => void openCahierModal(p)}
                              style={{
                                display: "inline-flex",
                                alignItems: "center",
                                gap: "0.25rem",
                                padding: "0.35rem 0.6rem",
                                borderRadius: "0.4rem",
                                border: "1px solid var(--border)",
                                backgroundColor: "var(--surface)",
                                color: "var(--foreground)",
                                fontSize: "0.75rem",
                                fontWeight: 600,
                                cursor: "pointer",
                              }}
                            >
                              <Clock size={13} />
                              Cahier & DL
                            </button>

                            {(p.statut === "EN_ATTENTE_JURY" || (p.statut === "JURY_AFFECTE" && !p.pvVerrouille)) && (
                              <button
                                type="button"
                                onClick={() => setJuryModalProject(p)}
                                style={{
                                  display: "inline-flex",
                                  alignItems: "center",
                                  gap: "0.25rem",
                                  padding: "0.35rem 0.6rem",
                                  borderRadius: "0.4rem",
                                  border: "1px solid #6366f1",
                                  backgroundColor: "#eef2ff",
                                  color: "#3730a3",
                                  fontSize: "0.75rem",
                                  fontWeight: 600,
                                  cursor: "pointer",
                                }}
                              >
                                <Sparkles size={13} />
                                {p.statut === "JURY_AFFECTE" ? "Jury" : "Jury & Rapport"}
                              </button>
                            )}

                            {p.pvVerrouille && (
                              <>
                                <Link
                                  href={`/timetable/pfe/pv/${p.id}`}
                                  style={{
                                    display: "inline-flex",
                                    alignItems: "center",
                                    gap: "0.25rem",
                                    padding: "0.35rem 0.6rem",
                                    borderRadius: "0.4rem",
                                    backgroundColor: "#0f172a",
                                    color: "white",
                                    fontSize: "0.75rem",
                                    fontWeight: 600,
                                    textDecoration: "none",
                                  }}
                                >
                                  <FileText size={13} />
                                  PV
                                </Link>
                                {!p.finStageValidee && (
                                  <button
                                    type="button"
                                    disabled={busyId === p.id}
                                    onClick={() => void handleCloturerStage(p)}
                                    style={{
                                      display: "inline-flex",
                                      alignItems: "center",
                                      gap: "0.25rem",
                                      padding: "0.35rem 0.6rem",
                                      borderRadius: "0.4rem",
                                      border: "none",
                                      backgroundColor: "#047857",
                                      color: "white",
                                      fontSize: "0.75rem",
                                      fontWeight: 600,
                                      cursor: "pointer",
                                    }}
                                  >
                                    <Flag size={13} />
                                    Clôturer Fin Stage
                                  </button>
                                )}
                              </>
                            )}
                          </div>
                        </td>
                      </tr>
                    );
                  })}
                </tbody>
              </table>
            </div>
          )}
        </section>
      </main>

      <JuryPfeModal
        open={Boolean(juryModalProject)}
        projet={juryModalProject}
        onClose={() => setJuryModalProject(null)}
        onSuccess={handleJuryUpdated}
      />

      {/* MODAL VERIFICATION DOCUMENTS AVANT STAGE */}
      <Modal
        open={Boolean(verifTarget)}
        onClose={() => setVerifTarget(null)}
        title={verifTarget ? `Avant Stage · Vérification documents (${verifTarget.binomeEtudiants})` : "Vérification documents"}
        busy={Boolean(busyId)}
        maxWidth="620px"
      >
        {verifTarget && (
          <div style={{ padding: "1.5rem", display: "grid", gap: "1rem" }}>
            <div style={{ padding: "0.85rem", borderRadius: "0.55rem", backgroundColor: "#f8fafc", border: "1px solid var(--border)", fontSize: "0.85rem", display: "grid", gap: "0.35rem" }}>
              <div><strong>Convention de stage :</strong> {verifTarget.docConventionUrl || "Non fournie"}</div>
              <div><strong>Attestation d&apos;assurance :</strong> {verifTarget.docAssuranceUrl || "Non fournie"}</div>
              <div><strong>Fiche descriptive :</strong> {verifTarget.docFicheDescriptiveUrl || "Non fournie"}</div>
              <div>
                <strong>Encadrant entreprise :</strong> {verifTarget.encadrantEntrepriseNom || "—"}{" "}
                {verifTarget.encadrantEntrepriseEmail ? `(${verifTarget.encadrantEntrepriseEmail})` : ""}{" "}
                {verifTarget.encadrantEntrepriseTel ? `· ${verifTarget.encadrantEntrepriseTel}` : ""}
              </div>
            </div>

            <div className="planning-field">
              <label htmlFor="verif-comment">Commentaire du comité / Responsable PFE</label>
              <textarea
                id="verif-comment"
                rows={3}
                value={verifComment}
                onChange={(e) => setVerifComment(e.target.value)}
                placeholder="Ex: Documents conformes, ou préciser les pièces manquantes..."
              />
            </div>

            <div style={{ display: "flex", justifyContent: "flex-end", gap: "0.6rem" }}>
              <button type="button" onClick={() => setVerifTarget(null)}>Fermer</button>
              <button
                type="button"
                disabled={Boolean(busyId)}
                onClick={() => void handleVerifierStage("A_CORRIGER")}
                style={{ padding: "0.5rem 0.9rem", borderRadius: "0.4rem", border: "1px solid #fca5a5", backgroundColor: "#fee2e2", color: "#b91c1c", fontWeight: 600, cursor: "pointer" }}
              >
                À corriger
              </button>
              <button
                type="button"
                disabled={Boolean(busyId)}
                onClick={() => void handleVerifierStage("VALIDE")}
                style={{ padding: "0.5rem 0.9rem", borderRadius: "0.4rem", border: "none", backgroundColor: "#059669", color: "white", fontWeight: 600, cursor: "pointer" }}
              >
                Valider & passer en Durant Stage
              </button>
            </div>
          </div>
        )}
      </Modal>

      {/* MODAL RECOMMANDATION & AFFECTATION ENCADRANT */}
      <Modal
        open={Boolean(encTarget)}
        onClose={() => setEncTarget(null)}
        title={encTarget ? `Durant Stage · Recommandation Encadrant (${encTarget.titre})` : "Affecter Encadrant"}
        busy={Boolean(busyId)}
        maxWidth="680px"
      >
        {encTarget && (
          <div style={{ padding: "1.5rem", display: "grid", gap: "1rem" }}>
            <div style={{ fontSize: "0.84rem", color: "var(--muted)" }}>
              Recommandations classées selon l&apos;affinité entre la spécialité du professeur et le sujet PFE ({encTarget.technologiesCles || encTarget.titre}).
            </div>

            {loadingRecos ? (
              <p style={{ textAlign: "center", color: "var(--muted)" }}>Calcul des recommandations...</p>
            ) : (
              <div style={{ display: "grid", gap: "0.5rem", maxHeight: "260px", overflowY: "auto" }}>
                {encRecos.map((r) => (
                  <label
                    key={r.enseignantId}
                    style={{
                      display: "flex",
                      alignItems: "flex-start",
                      gap: "0.65rem",
                      padding: "0.7rem",
                      borderRadius: "0.5rem",
                      border: selectedEncId === String(r.enseignantId) ? "2px solid #059669" : "1px solid var(--border)",
                      backgroundColor: selectedEncId === String(r.enseignantId) ? "#ecfdf5" : "var(--background)",
                      cursor: "pointer",
                      fontSize: "0.83rem",
                    }}
                  >
                    <input
                      type="radio"
                      name="encadrant-reco"
                      checked={selectedEncId === String(r.enseignantId)}
                      onChange={() => setSelectedEncId(String(r.enseignantId))}
                      style={{ marginTop: "3px" }}
                    />
                    <div style={{ flex: 1 }}>
                      <div style={{ display: "flex", justifyContent: "space-between", gap: "0.5rem" }}>
                        <strong>
                          {r.nomComplet} {r.recommande ? "★ Recommandé" : ""}
                        </strong>
                        <span style={{ fontWeight: 700, color: "#059669" }}>{r.scoreAffinite}% affinité</span>
                      </div>
                      <div style={{ color: "var(--muted)", marginTop: "0.15rem" }}>{r.justification}</div>
                    </div>
                  </label>
                ))}
              </div>
            )}

            <div className="planning-field">
              <label htmlFor="enc-freq">Rythme des séances d&apos;encadrement (Mois 8 exclu, Mois 9+ vérif. rapport)</label>
              <select
                id="enc-freq"
                value={selectedFreq}
                onChange={(e) => setSelectedFreq(e.target.value as FrequenceEncadrement)}
              >
                <option value="HEBDO_30MIN">30 minutes par semaine</option>
                <option value="QUINZAINE_1H">1 heure tous les 15 jours</option>
              </select>
            </div>

            <div style={{ display: "flex", justifyContent: "flex-end", gap: "0.6rem" }}>
              <button type="button" onClick={() => setEncTarget(null)}>Annuler</button>
              <button
                type="button"
                disabled={!selectedEncId || Boolean(busyId)}
                onClick={() => void handleAffecterEncadrant()}
                className="planning-primary"
              >
                Affecter cet encadrant
              </button>
            </div>
          </div>
        )}
      </Modal>

      {/* MODAL CAHIER D'ENCADREMENT & DEADLINES V1 / V2 */}
      <Modal
        open={Boolean(cahierTarget)}
        onClose={() => setCahierTarget(null)}
        title={cahierTarget ? `Cahier d'encadrement & Deadlines · ${cahierTarget.binomeEtudiants}` : "Cahier & Deadlines"}
        busy={Boolean(busyId)}
        maxWidth="680px"
      >
        {cahierTarget && (
          <div style={{ padding: "1.5rem", display: "grid", gap: "1rem" }}>
            <div style={{ display: "grid", gridTemplateColumns: "1fr 1fr auto", gap: "0.75rem", alignItems: "end", padding: "0.85rem", borderRadius: "0.55rem", backgroundColor: "#f8fafc", border: "1px solid var(--border)" }}>
              <div className="planning-field">
                <label htmlFor="respo-dl1">Deadline Rapport V1</label>
                <input id="respo-dl1" type="date" value={dlV1} onChange={(e) => setDlV1(e.target.value)} />
              </div>
              <div className="planning-field">
                <label htmlFor="respo-dl2">Deadline Rapport V2 Finale</label>
                <input id="respo-dl2" type="date" value={dlV2} onChange={(e) => setDlV2(e.target.value)} />
              </div>
              <button type="button" disabled={Boolean(busyId)} onClick={() => void handleSaveDeadlines()} className="planning-primary">
                Enregistrer
              </button>
            </div>

            <div>
              <h4 style={{ margin: "0 0 0.5rem", fontSize: "0.95rem", fontWeight: 700 }}>
                Séances consignées ({cahierSeances.length})
              </h4>
              {cahierSeances.length === 0 ? (
                <p style={{ color: "var(--muted)", fontSize: "0.84rem" }}>Aucune séance enregistrée dans le cahier pour ce projet.</p>
              ) : (
                <div style={{ display: "grid", gap: "0.5rem", maxHeight: "260px", overflowY: "auto" }}>
                  {cahierSeances.map((s) => (
                    <div key={s.id} style={{ padding: "0.7rem", borderRadius: "0.45rem", border: "1px solid var(--border)", fontSize: "0.82rem" }}>
                      <div style={{ fontWeight: 700 }}>
                        {s.dateSeance} ({s.dureeMinutes} min) · {s.modeSeance === "VERIFICATION_RAPPORT" ? "Mois 9+ Vérif. Rapport" : "Suivi"}
                      </div>
                      <div>{s.travailRealise}</div>
                      {s.remarquesEncadrant && <div style={{ color: "var(--muted)" }}>Remarques : {s.remarquesEncadrant}</div>}
                    </div>
                  ))}
                </div>
              )}
            </div>
          </div>
        )}
      </Modal>

      {/* MODAL REJET SUJET */}
      <Modal
        open={Boolean(rejectTarget)}
        onClose={() => setRejectTarget(null)}
        title="Rejeter le sujet PFE"
        busy={Boolean(busyId)}
        maxWidth="520px"
      >
        <div style={{ padding: "1.5rem", display: "flex", flexDirection: "column", gap: "1rem" }}>
          <p style={{ margin: 0, fontSize: "0.9rem" }}>
            Motif de rejet pour <strong>{rejectTarget?.titre}</strong> :
          </p>
          <div className="planning-field">
            <label htmlFor="reject-reason">Commentaire à destination des étudiants *</label>
            <textarea
              id="reject-reason"
              rows={3}
              value={rejectComment}
              onChange={(e) => setRejectComment(e.target.value)}
              placeholder="Ex: Problématique insuffisante, merci de préciser l'architecture..."
            />
          </div>
          <div style={{ display: "flex", justifyContent: "flex-end", gap: "0.75rem" }}>
            <button type="button" onClick={() => setRejectTarget(null)} style={{ padding: "0.5rem 1rem", borderRadius: "0.4rem", border: "1px solid var(--border)", background: "var(--surface)" }}>
              Annuler
            </button>
            <button
              type="button"
              disabled={!rejectComment.trim() || Boolean(busyId)}
              onClick={() => rejectTarget && void handleValider(rejectTarget, false, rejectComment)}
              style={{ padding: "0.5rem 1rem", borderRadius: "0.4rem", border: "none", backgroundColor: "#dc2626", color: "white", fontWeight: 600, cursor: "pointer" }}
            >
              Confirmer le rejet
            </button>
          </div>
        </div>
      </Modal>
    </>
  );
}
