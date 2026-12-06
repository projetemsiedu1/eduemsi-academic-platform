"use client";

import { useEffect, useState, type FormEvent } from "react";
import {
  Users,
  Phone,
  Mail,
  BookOpen,
  Calendar,
  Plus,
  Send,
  FileText,
  AlertTriangle,
  CheckCircle2,
  Clock,
  ExternalLink,
} from "lucide-react";
import { ApiClient, ApiError } from "@/lib/api-client";
import { Modal } from "@/components/ui/modal";
import type {
  CahierSeanceDto,
  EnvoyerGmailResponse,
  FrequenceEncadrement,
  PfeProjectDto,
} from "@/types/pfe";

export function TeacherEncadrementsTab() {
  const [encadrements, setEncadrements] = useState<PfeProjectDto[]>([]);
  const [cahier, setCahier] = useState<CahierSeanceDto[]>([]);
  const [selectedPfeId, setSelectedPfeId] = useState<number | "ALL">("ALL");
  const [loading, setLoading] = useState(true);
  const [notice, setNotice] = useState("");
  const [error, setError] = useState("");
  const [busy, setBusy] = useState(false);

  // Modal ajout séance au cahier
  const [seanceModalProjet, setSeanceModalProjet] = useState<PfeProjectDto | null>(null);
  const [dateSeance, setDateSeance] = useState("2026-09-15");
  const [heureDebut, setHeureDebut] = useState("10:00");
  const [frequence, setFrequence] = useState<FrequenceEncadrement>("HEBDO_30MIN");
  const [travailRealise, setTravailRealise] = useState("");
  const [remarquesEncadrant, setRemarquesEncadrant] = useState("");
  const [prochainesEtapes, setProchainesEtapes] = useState("");
  const [etudiantPresent, setEtudiantPresent] = useState(true);

  // Modal Rapport V1/V2 + Deadlines + Gmail
  const [rapportTarget, setRapportTarget] = useState<PfeProjectDto | null>(null);
  const [deadlineV1, setDeadlineV1] = useState("");
  const [deadlineV2, setDeadlineV2] = useState("");
  const [remarquesV1, setRemarquesV1] = useState("");
  const [gmailResult, setGmailResult] = useState<EnvoyerGmailResponse | null>(null);

  async function loadData() {
    setLoading(true);
    setError("");
    try {
      const [encRes, cahRes] = await Promise.allSettled([
        ApiClient.get<PfeProjectDto[]>("/pfe/encadrements/me"),
        ApiClient.get<CahierSeanceDto[]>("/pfe/cahier/me"),
      ]);
      if (encRes.status === "fulfilled" && Array.isArray(encRes.value)) {
        setEncadrements(encRes.value);
      }
      if (cahRes.status === "fulfilled" && Array.isArray(cahRes.value)) {
        setCahier(cahRes.value);
      }
    } catch (err) {
      setError(err instanceof ApiError ? err.message : "Impossible de charger vos encadrements.");
    } finally {
      setLoading(false);
    }
  }

  useEffect(() => {
    void loadData();
  }, []);

  function openAddSeance(p: PfeProjectDto) {
    setSeanceModalProjet(p);
    setFrequence(p.frequenceEncadrement || "HEBDO_30MIN");
    setDateSeance("2026-09-15");
    setHeureDebut("10:00");
    setTravailRealise("");
    setRemarquesEncadrant("");
    setProchainesEtapes("");
    setEtudiantPresent(true);
    setError("");
  }

  function openRapportModal(p: PfeProjectDto) {
    setRapportTarget(p);
    setDeadlineV1(p.deadlineRapportV1 || "");
    setDeadlineV2(p.deadlineRapportV2 || "");
    setRemarquesV1(p.rapportV1Remarques || "");
    setGmailResult(null);
    setError("");
  }

  const isAugustDate = dateSeance ? Number(dateSeance.split("-")[1]) === 8 : false;
  const isMonth9Plus = dateSeance ? Number(dateSeance.split("-")[1]) >= 9 : false;

  async function handleAddSeance(e: FormEvent) {
    e.preventDefault();
    if (!seanceModalProjet || busy) return;
    if (isAugustDate) {
      setError("Règle calendrier EMSI : le mois 8 (Août) est exclu des séances d'encadrement.");
      return;
    }
    setBusy(true);
    setError("");
    try {
      await ApiClient.post<CahierSeanceDto>(`/pfe/${seanceModalProjet.id}/cahier`, {
        dateSeance,
        heureDebut,
        frequence,
        travailRealise,
        remarquesEncadrant,
        prochainesEtapes,
        etudiantPresent,
      });
      setSeanceModalProjet(null);
      setNotice("Séance enregistrée dans votre cahier d'encadrement !");
      await loadData();
      setTimeout(() => setNotice(""), 4500);
    } catch (err) {
      setError(err instanceof ApiError ? err.message : "Erreur lors de l'enregistrement de la séance.");
    } finally {
      setBusy(false);
    }
  }

  async function handleSaveDeadlines() {
    if (!rapportTarget || busy) return;
    setBusy(true);
    setError("");
    try {
      const updated = await ApiClient.patch<PfeProjectDto>(`/pfe/${rapportTarget.id}/deadlines`, {
        deadlineRapportV1: deadlineV1 || null,
        deadlineRapportV2: deadlineV2 || null,
      });
      setRapportTarget(updated);
      setEncadrements((prev) => prev.map((x) => (x.id === updated.id ? updated : x)));
      setNotice("Deadlines V1 / V2 mises à jour et notifiées à l'étudiant.");
      setTimeout(() => setNotice(""), 4000);
    } catch (err) {
      setError(err instanceof ApiError ? err.message : "Impossible d'enregistrer les deadlines.");
    } finally {
      setBusy(false);
    }
  }

  async function handleSaveRemarquesV1() {
    if (!rapportTarget || !remarquesV1.trim() || busy) return;
    setBusy(true);
    setError("");
    try {
      const updated = await ApiClient.patch<PfeProjectDto>(
        `/pfe/${rapportTarget.id}/rapport-v1/remarques`,
        { remarques: remarquesV1.trim() },
      );
      setRapportTarget(updated);
      setEncadrements((prev) => prev.map((x) => (x.id === updated.id ? updated : x)));
      setNotice("Remarques sur la V1 envoyées à l'étudiant.");
      setTimeout(() => setNotice(""), 4000);
    } catch (err) {
      setError(err instanceof ApiError ? err.message : "Impossible d'enregistrer les remarques.");
    } finally {
      setBusy(false);
    }
  }

  async function handleSendV2Gmail() {
    if (!rapportTarget || busy) return;
    setBusy(true);
    setError("");
    try {
      const res = await ApiClient.post<EnvoyerGmailResponse>(
        `/pfe/${rapportTarget.id}/rapport-v2/envoyer-gmail`,
        {},
      );
      setGmailResult(res);
      setNotice(res.message);
      await loadData();
    } catch (err) {
      setError(err instanceof ApiError ? err.message : "Impossible d'envoyer la V2 par Gmail.");
    } finally {
      setBusy(false);
    }
  }

  const filteredCahier =
    selectedPfeId === "ALL"
      ? cahier
      : cahier.filter((c) => c.pfeProjetId === selectedPfeId);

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

      {/* BANDEAU REGLES CALENDRIER */}
      <div
        style={{
          padding: "1rem 1.25rem",
          borderRadius: "0.75rem",
          backgroundColor: "#ecfdf5",
          border: "1px solid #a7f3d0",
          color: "#065f46",
          display: "flex",
          justifyContent: "space-between",
          alignItems: "center",
          flexWrap: "wrap",
          gap: "0.75rem",
          fontSize: "0.85rem",
        }}
      >
        <div style={{ display: "flex", alignItems: "center", gap: "0.6rem" }}>
          <Clock size={18} />
          <span>
            <strong>Rythme des séances :</strong> 30 min / semaine ou 1h / 15 jours ·{" "}
            <strong>Mois 8 (Août) exclu</strong> ·{" "}
            <strong>Mois 9+ (Septembre+) : vérification du rapport PFE</strong>.
          </span>
        </div>
        <span style={{ fontWeight: 700 }}>
          {encadrements.length} étudiant(s) affecté(s) · {cahier.length} séance(s) au cahier
        </span>
      </div>

      {/* SECTION 1 : LISTE DES ETUDIANTS AFFECTES + CONTACTS */}
      <section style={{ display: "grid", gap: "1rem" }}>
        <div>
          <h3 style={{ margin: 0, fontSize: "1.1rem", fontWeight: 700 }}>
            Étudiants affectés à mon encadrement
          </h3>
          <p style={{ margin: "0.2rem 0 0", fontSize: "0.85rem", color: "var(--muted)" }}>
            Consultez les coordonnées complètes (nom, prénom, téléphone, email), le sujet PFE, le cahier d&apos;encadrement et les versions du rapport.
          </p>
        </div>

        {loading ? (
          <p style={{ color: "var(--muted)", padding: "2rem", textAlign: "center" }}>
            Chargement de vos encadrements...
          </p>
        ) : encadrements.length === 0 ? (
          <div
            style={{
              padding: "2.5rem",
              textAlign: "center",
              backgroundColor: "var(--surface)",
              borderRadius: "0.75rem",
              border: "1px solid var(--border)",
              color: "var(--muted)",
            }}
          >
            Aucun étudiant PFE n&apos;est encore affecté à votre encadrement.
          </div>
        ) : (
          <div style={{ display: "grid", gap: "1rem" }}>
            {encadrements.map((p) => (
              <div
                key={p.id}
                style={{
                  backgroundColor: "var(--surface)",
                  border: "1px solid var(--border)",
                  borderRadius: "0.75rem",
                  padding: "1.25rem",
                  display: "grid",
                  gap: "0.9rem",
                }}
              >
                <div
                  style={{
                    display: "flex",
                    justifyContent: "space-between",
                    alignItems: "flex-start",
                    flexWrap: "wrap",
                    gap: "1rem",
                  }}
                >
                  <div style={{ flex: "1 1 360px" }}>
                    <div style={{ display: "flex", gap: "0.5rem", flexWrap: "wrap", marginBottom: "0.4rem" }}>
                      <span
                        style={{
                          fontSize: "0.72rem",
                          fontWeight: 700,
                          padding: "0.2rem 0.55rem",
                          borderRadius: "9999px",
                          backgroundColor: "#dbeafe",
                          color: "#1e40af",
                        }}
                      >
                        {p.phaseCourante || "DURANT_STAGE"}
                      </span>
                      <span
                        style={{
                          fontSize: "0.72rem",
                          fontWeight: 700,
                          padding: "0.2rem 0.55rem",
                          borderRadius: "9999px",
                          backgroundColor: "#ecfdf5",
                          color: "#065f46",
                        }}
                      >
                        {p.frequenceEncadrement === "QUINZAINE_1H"
                          ? "Séance : 1h / 15 jours"
                          : "Séance : 30 min / semaine"}
                      </span>
                      <span
                        style={{
                          fontSize: "0.72rem",
                          fontWeight: 700,
                          padding: "0.2rem 0.55rem",
                          borderRadius: "9999px",
                          backgroundColor: "#f1f5f9",
                          color: "#334155",
                        }}
                      >
                        Cahier : {p.nbSeancesCahier ?? 0} séance(s)
                      </span>
                    </div>

                    <h4 style={{ margin: "0 0 0.25rem", fontSize: "1.05rem", fontWeight: 700 }}>
                      {p.titre}
                    </h4>
                    <div style={{ fontSize: "0.83rem", color: "var(--muted)" }}>
                      {p.entrepriseAccueil ? `Entreprise : ${p.entrepriseAccueil} · ` : ""}
                      Filière : {p.filiereCode || "Ingénierie"}
                      {p.technologiesCles ? ` · Stack : ${p.technologiesCles}` : ""}
                    </div>
                  </div>

                  <div style={{ display: "flex", gap: "0.5rem", flexWrap: "wrap" }}>
                    <button
                      type="button"
                      onClick={() => openAddSeance(p)}
                      style={{
                        display: "inline-flex",
                        alignItems: "center",
                        gap: "0.35rem",
                        padding: "0.5rem 0.85rem",
                        borderRadius: "0.45rem",
                        border: "none",
                        backgroundColor: "#059669",
                        color: "white",
                        fontSize: "0.82rem",
                        fontWeight: 600,
                        cursor: "pointer",
                      }}
                    >
                      <Plus size={15} />
                      Ajouter au cahier
                    </button>
                    <button
                      type="button"
                      onClick={() => openRapportModal(p)}
                      style={{
                        display: "inline-flex",
                        alignItems: "center",
                        gap: "0.35rem",
                        padding: "0.5rem 0.85rem",
                        borderRadius: "0.45rem",
                        border: "1px solid #6366f1",
                        backgroundColor: "#eef2ff",
                        color: "#3730a3",
                        fontSize: "0.82rem",
                        fontWeight: 600,
                        cursor: "pointer",
                      }}
                    >
                      <FileText size={15} />
                      Rapports V1/V2 & Gmail
                    </button>
                  </div>
                </div>

                {/* CONTACTS ÉTUDIANTS */}
                <div
                  style={{
                    display: "grid",
                    gridTemplateColumns: "repeat(auto-fit, minmax(260px, 1fr))",
                    gap: "0.75rem",
                    padding: "0.85rem",
                    borderRadius: "0.6rem",
                    backgroundColor: "var(--background)",
                    border: "1px solid var(--border)",
                  }}
                >
                  <div>
                    <div style={{ fontSize: "0.72rem", fontWeight: 700, color: "#059669", textTransform: "uppercase" }}>
                      <Users size={12} style={{ display: "inline", marginRight: "0.3rem" }} />
                      Étudiant 1 {p.etudiant1Matricule ? `(${p.etudiant1Matricule})` : ""}
                    </div>
                    <div style={{ fontWeight: 700, fontSize: "0.92rem", marginTop: "0.2rem" }}>
                      {p.etudiant1Nom || p.binomeEtudiants}
                    </div>
                    <div style={{ display: "flex", flexDirection: "column", gap: "0.2rem", marginTop: "0.3rem", fontSize: "0.82rem", color: "var(--muted)" }}>
                      <span style={{ display: "inline-flex", alignItems: "center", gap: "0.35rem" }}>
                        <Mail size={13} />
                        {p.etudiant1Email ? (
                          <a href={`mailto:${p.etudiant1Email}`} style={{ color: "#2563eb", textDecoration: "none" }}>
                            {p.etudiant1Email}
                          </a>
                        ) : (
                          "Email non renseigné"
                        )}
                      </span>
                      <span style={{ display: "inline-flex", alignItems: "center", gap: "0.35rem" }}>
                        <Phone size={13} />
                        {p.etudiant1Telephone || "Téléphone non renseigné"}
                      </span>
                    </div>
                  </div>

                  {p.etudiant2Id && (
                    <div>
                      <div style={{ fontSize: "0.72rem", fontWeight: 700, color: "#059669", textTransform: "uppercase" }}>
                        <Users size={12} style={{ display: "inline", marginRight: "0.3rem" }} />
                        Binôme ({p.etudiant2Matricule || "Étudiant 2"})
                      </div>
                      <div style={{ fontWeight: 700, fontSize: "0.92rem", marginTop: "0.2rem" }}>
                        {p.etudiant2Nom}
                      </div>
                      <div style={{ display: "flex", flexDirection: "column", gap: "0.2rem", marginTop: "0.3rem", fontSize: "0.82rem", color: "var(--muted)" }}>
                        <span style={{ display: "inline-flex", alignItems: "center", gap: "0.35rem" }}>
                          <Mail size={13} />
                          {p.etudiant2Email || "—"}
                        </span>
                        <span style={{ display: "inline-flex", alignItems: "center", gap: "0.35rem" }}>
                          <Phone size={13} />
                          {p.etudiant2Telephone || "—"}
                        </span>
                      </div>
                    </div>
                  )}

                  <div>
                    <div style={{ fontSize: "0.72rem", fontWeight: 700, color: "#475569", textTransform: "uppercase" }}>
                      État Rapports & Deadlines
                    </div>
                    <div style={{ fontSize: "0.82rem", marginTop: "0.25rem", display: "grid", gap: "0.2rem" }}>
                      <div>
                        <strong>V1 (à corriger) :</strong>{" "}
                        {p.rapportV1Titre ? (
                          <span style={{ color: "#059669", fontWeight: 600 }}>Déposée</span>
                        ) : (
                          <span style={{ color: "var(--muted)" }}>En attente</span>
                        )}
                        {p.deadlineRapportV1 && ` (DL : ${p.deadlineRapportV1})`}
                      </div>
                      <div>
                        <strong>V2 (finale) :</strong>{" "}
                        {p.rapportV2Titre ? (
                          <span style={{ color: "#059669", fontWeight: 600 }}>
                            Déposée {p.rapportV2EnvoyeGmail ? "· Envoyée Gmail ✓" : "· À envoyer Gmail"}
                          </span>
                        ) : (
                          <span style={{ color: "var(--muted)" }}>Non déposée</span>
                        )}
                        {p.deadlineRapportV2 && ` (DL : ${p.deadlineRapportV2})`}
                      </div>
                    </div>
                  </div>
                </div>
              </div>
            ))}
          </div>
        )}
      </section>

      {/* SECTION 2 : MON CAHIER D'ENCADREMENT */}
      <section
        style={{
          backgroundColor: "var(--surface)",
          border: "1px solid var(--border)",
          borderRadius: "0.75rem",
          padding: "1.5rem",
          display: "grid",
          gap: "1rem",
        }}
      >
        <div style={{ display: "flex", justifyContent: "space-between", alignItems: "center", flexWrap: "wrap", gap: "0.75rem" }}>
          <div>
            <h3 style={{ margin: 0, fontSize: "1.1rem", fontWeight: 700, display: "flex", alignItems: "center", gap: "0.5rem" }}>
              <BookOpen size={18} style={{ color: "#059669" }} />
              Mon Cahier d&apos;Encadrement ({filteredCahier.length} séance{filteredCahier.length > 1 ? "s" : ""})
            </h3>
            <p style={{ margin: "0.2rem 0 0", fontSize: "0.83rem", color: "var(--muted)" }}>
              Suivi chronologique du travail réalisé avec vos étudiants (hors mois d&apos;août · vérification du rapport à partir du mois 9).
            </p>
          </div>
          <select
            value={selectedPfeId}
            onChange={(e) => setSelectedPfeId(e.target.value === "ALL" ? "ALL" : Number(e.target.value))}
            style={{ minHeight: "38px", padding: "0 0.75rem", borderRadius: "0.45rem", border: "1px solid var(--border)" }}
          >
            <option value="ALL">Tous mes étudiants ({cahier.length})</option>
            {encadrements.map((p) => (
              <option key={p.id} value={p.id}>
                {p.binomeEtudiants} — {p.titre.substring(0, 32)}
              </option>
            ))}
          </select>
        </div>

        {filteredCahier.length === 0 ? (
          <p style={{ color: "var(--muted)", textAlign: "center", padding: "1.5rem" }}>
            Aucune séance consignée dans ce cahier pour le moment.
          </p>
        ) : (
          <div style={{ display: "grid", gap: "0.75rem" }}>
            {filteredCahier.map((s) => (
              <div
                key={s.id}
                style={{
                  border: "1px solid var(--border)",
                  borderRadius: "0.6rem",
                  padding: "1rem",
                  backgroundColor: "var(--background)",
                }}
              >
                <div style={{ display: "flex", justifyContent: "space-between", alignItems: "center", flexWrap: "wrap", gap: "0.5rem", marginBottom: "0.4rem" }}>
                  <div style={{ display: "flex", alignItems: "center", gap: "0.5rem", flexWrap: "wrap" }}>
                    <span style={{ fontWeight: 700, fontSize: "0.88rem", display: "inline-flex", alignItems: "center", gap: "0.3rem" }}>
                      <Calendar size={14} style={{ color: "#059669" }} />
                      {s.dateSeance} à {s.heureDebut} ({s.dureeMinutes} min)
                    </span>
                    <span
                      style={{
                        fontSize: "0.72rem",
                        fontWeight: 700,
                        padding: "0.15rem 0.5rem",
                        borderRadius: "9999px",
                        backgroundColor: s.modeSeance === "VERIFICATION_RAPPORT" ? "#ede9fe" : "#ecfdf5",
                        color: s.modeSeance === "VERIFICATION_RAPPORT" ? "#5b21b6" : "#065f46",
                      }}
                    >
                      {s.modeSeance === "VERIFICATION_RAPPORT" ? "Mois 9+ · Vérification Rapport" : "Suivi Technique"}
                    </span>
                    <span
                      style={{
                        fontSize: "0.72rem",
                        fontWeight: 600,
                        padding: "0.15rem 0.5rem",
                        borderRadius: "9999px",
                        backgroundColor: s.etudiantPresent ? "#d1fae5" : "#fee2e2",
                        color: s.etudiantPresent ? "#065f46" : "#991b1b",
                      }}
                    >
                      {s.etudiantPresent ? "Présent" : "Absent"}
                    </span>
                  </div>
                  <span style={{ fontSize: "0.8rem", fontWeight: 600, color: "var(--muted)" }}>
                    {s.etudiants} · {s.pfeTitre}
                  </span>
                </div>
                <p style={{ margin: "0.25rem 0", fontSize: "0.86rem" }}>
                  <strong>Travail réalisé :</strong> {s.travailRealise}
                </p>
                {s.remarquesEncadrant && (
                  <p style={{ margin: "0.2rem 0", fontSize: "0.83rem", color: "#334155" }}>
                    <strong>Remarques prof :</strong> {s.remarquesEncadrant}
                  </p>
                )}
                {s.prochainesEtapes && (
                  <p style={{ margin: "0.2rem 0 0", fontSize: "0.82rem", color: "#059669" }}>
                    <strong>Prochaines étapes :</strong> {s.prochainesEtapes}
                  </p>
                )}
              </div>
            ))}
          </div>
        )}
      </section>

      {/* MODAL AJOUT SEANCE CAHIER */}
      <Modal
        open={Boolean(seanceModalProjet)}
        onClose={() => setSeanceModalProjet(null)}
        title={seanceModalProjet ? `Cahier d'encadrement · ${seanceModalProjet.binomeEtudiants}` : "Nouvelle séance"}
        busy={busy}
        maxWidth="600px"
      >
        <form onSubmit={handleAddSeance} className="planning-resource-form" style={{ display: "flex", flexDirection: "column", gap: "1rem", padding: "1.5rem" }}>
          <div style={{ display: "grid", gridTemplateColumns: "1fr 1fr 1fr", gap: "0.75rem" }}>
            <div className="planning-field">
              <label htmlFor="cahier-date">Date (Mois 8 exclu) *</label>
              <input
                id="cahier-date"
                type="date"
                required
                value={dateSeance}
                onChange={(e) => setDateSeance(e.target.value)}
              />
            </div>
            <div className="planning-field">
              <label htmlFor="cahier-heure">Heure</label>
              <input
                id="cahier-heure"
                type="time"
                value={heureDebut}
                onChange={(e) => setHeureDebut(e.target.value)}
              />
            </div>
            <div className="planning-field">
              <label htmlFor="cahier-freq">Rythme / Durée</label>
              <select
                id="cahier-freq"
                value={frequence}
                onChange={(e) => setFrequence(e.target.value as FrequenceEncadrement)}
              >
                <option value="HEBDO_30MIN">30 min / semaine</option>
                <option value="QUINZAINE_1H">1h / 15 jours</option>
              </select>
            </div>
          </div>

          {isAugustDate && (
            <div style={{ padding: "0.65rem 0.85rem", borderRadius: "0.5rem", backgroundColor: "#fee2e2", color: "#991b1b", fontSize: "0.82rem", display: "flex", alignItems: "center", gap: "0.5rem" }}>
              <AlertTriangle size={16} />
              Le mois d&apos;août (mois 8) est exclu des séances d&apos;encadrement ! Choisissez un autre mois.
            </div>
          )}

          {!isAugustDate && isMonth9Plus && (
            <div style={{ padding: "0.65rem 0.85rem", borderRadius: "0.5rem", backgroundColor: "#ede9fe", color: "#5b21b6", fontSize: "0.82rem", display: "flex", alignItems: "center", gap: "0.5rem" }}>
              <CheckCircle2 size={16} />
              Mois 9+ détecté : cette séance sera automatiquement classée en mode <strong>Vérification du rapport</strong>.
            </div>
          )}

          <div className="planning-field">
            <label htmlFor="cahier-travail">Travail réalisé avec l&apos;étudiant *</label>
            <textarea
              id="cahier-travail"
              rows={3}
              required
              value={travailRealise}
              onChange={(e) => setTravailRealise(e.target.value)}
              placeholder="Ex: Revue de l'architecture backend, correction des chapitres du rapport..."
            />
          </div>

          <div className="planning-field">
            <label htmlFor="cahier-rem">Remarques de l&apos;encadrant</label>
            <textarea
              id="cahier-rem"
              rows={2}
              value={remarquesEncadrant}
              onChange={(e) => setRemarquesEncadrant(e.target.value)}
            />
          </div>

          <div className="planning-field">
            <label htmlFor="cahier-next">Objectifs pour la prochaine séance</label>
            <input
              id="cahier-next"
              value={prochainesEtapes}
              onChange={(e) => setProchainesEtapes(e.target.value)}
              placeholder="Ex: Finaliser le chapitre tests & déposer V2"
            />
          </div>

          <label style={{ display: "flex", alignItems: "center", gap: "0.5rem", fontSize: "0.85rem", cursor: "pointer" }}>
            <input
              type="checkbox"
              checked={etudiantPresent}
              onChange={(e) => setEtudiantPresent(e.target.checked)}
            />
            Étudiant présent à la séance
          </label>

          <div style={{ display: "flex", justifyContent: "flex-end", gap: "0.75rem", borderTop: "1px solid var(--border)", paddingTop: "1rem" }}>
            <button type="button" onClick={() => setSeanceModalProjet(null)} disabled={busy}>
              Annuler
            </button>
            <button type="submit" className="planning-primary" disabled={busy || isAugustDate}>
              {busy ? "Enregistrement..." : "Enregistrer la séance"}
            </button>
          </div>
        </form>
      </Modal>

      {/* MODAL RAPPORTS V1 / V2, DEADLINES & ENVOI GMAIL */}
      <Modal
        open={Boolean(rapportTarget)}
        onClose={() => setRapportTarget(null)}
        title={rapportTarget ? `Rapports & Gmail · ${rapportTarget.binomeEtudiants}` : "Rapports PFE"}
        busy={busy}
        maxWidth="720px"
      >
        {rapportTarget && (
          <div style={{ padding: "1.5rem", display: "grid", gap: "1.25rem" }}>
            {/* DEADLINES */}
            <div style={{ padding: "1rem", borderRadius: "0.6rem", backgroundColor: "#f8fafc", border: "1px solid var(--border)" }}>
              <h4 style={{ margin: "0 0 0.75rem", fontSize: "0.95rem", fontWeight: 700 }}>
                Deadlines de dépôt du rapport
              </h4>
              <div style={{ display: "grid", gridTemplateColumns: "1fr 1fr auto", gap: "0.75rem", alignItems: "end" }}>
                <div className="planning-field">
                  <label htmlFor="dl-v1">Deadline V1 (à corriger)</label>
                  <input id="dl-v1" type="date" value={deadlineV1} onChange={(e) => setDeadlineV1(e.target.value)} />
                </div>
                <div className="planning-field">
                  <label htmlFor="dl-v2">Deadline V2 (finale)</label>
                  <input id="dl-v2" type="date" value={deadlineV2} onChange={(e) => setDeadlineV2(e.target.value)} />
                </div>
                <button
                  type="button"
                  disabled={busy}
                  onClick={() => void handleSaveDeadlines()}
                  className="planning-primary"
                  style={{ minHeight: "40px" }}
                >
                  Enregistrer deadlines
                </button>
              </div>
            </div>

            {/* VERSION 1 (A CORRIGER) */}
            <div style={{ padding: "1rem", borderRadius: "0.6rem", border: "1px solid var(--border)", display: "grid", gap: "0.6rem" }}>
              <h4 style={{ margin: 0, fontSize: "0.95rem", fontWeight: 700 }}>
                Version 1 (À corriger)
              </h4>
              {rapportTarget.rapportV1Titre ? (
                <>
                  <div style={{ fontSize: "0.84rem" }}>
                    <strong>Fichier :</strong> {rapportTarget.rapportV1Titre} ({rapportTarget.rapportV1Url})
                  </div>
                  <div style={{ padding: "0.65rem", borderRadius: "0.4rem", backgroundColor: "#f8fafc", fontSize: "0.82rem", color: "#334155" }}>
                    {rapportTarget.rapportV1Contenu}
                  </div>
                  <div className="planning-field">
                    <label htmlFor="rem-v1">Remarques / Corrections à apporter sur la V1</label>
                    <textarea
                      id="rem-v1"
                      rows={2}
                      value={remarquesV1}
                      onChange={(e) => setRemarquesV1(e.target.value)}
                      placeholder="Indiquez les corrections à faire pour la V2..."
                    />
                  </div>
                  <div>
                    <button
                      type="button"
                      disabled={busy || !remarquesV1.trim()}
                      onClick={() => void handleSaveRemarquesV1()}
                      style={{ padding: "0.45rem 0.9rem", borderRadius: "0.4rem", border: "none", backgroundColor: "#059669", color: "white", fontWeight: 600, fontSize: "0.82rem", cursor: "pointer" }}
                    >
                      Envoyer corrections V1 à l&apos;étudiant
                    </button>
                  </div>
                </>
              ) : (
                <p style={{ margin: 0, fontSize: "0.84rem", color: "var(--muted)" }}>
                  La version V1 n&apos;a pas encore été déposée par l&apos;étudiant.
                </p>
              )}
            </div>

            {/* VERSION 2 (FINALE + ENVOI GMAIL) */}
            <div style={{ padding: "1rem", borderRadius: "0.6rem", border: "1px solid #c7d2fe", backgroundColor: "#eef2ff", display: "grid", gap: "0.65rem" }}>
              <h4 style={{ margin: 0, fontSize: "0.95rem", fontWeight: 700, color: "#312e81" }}>
                Version 2 (Finale) — Envoi par Gmail pour vérification
              </h4>
              {rapportTarget.rapportV2Titre ? (
                <>
                  <div style={{ fontSize: "0.84rem" }}>
                    <strong>Fichier :</strong> {rapportTarget.rapportV2Titre} ({rapportTarget.rapportV2Url})
                  </div>
                  <div style={{ padding: "0.65rem", borderRadius: "0.4rem", backgroundColor: "#ffffff", fontSize: "0.82rem", color: "#334155" }}>
                    {rapportTarget.rapportV2Contenu}
                  </div>
                  <div style={{ display: "flex", gap: "0.65rem", alignItems: "center", flexWrap: "wrap" }}>
                    <button
                      type="button"
                      disabled={busy}
                      onClick={() => void handleSendV2Gmail()}
                      style={{
                        display: "inline-flex",
                        alignItems: "center",
                        gap: "0.4rem",
                        padding: "0.55rem 1rem",
                        borderRadius: "0.45rem",
                        border: "none",
                        backgroundColor: "#4f46e5",
                        color: "white",
                        fontWeight: 600,
                        fontSize: "0.84rem",
                        cursor: "pointer",
                      }}
                    >
                      <Send size={15} />
                      {rapportTarget.rapportV2EnvoyeGmail
                        ? "Renvoyer V2 par Gmail"
                        : "Envoyer V2 par Gmail pour vérification"}
                    </button>
                    {rapportTarget.rapportV2EnvoyeGmail && (
                      <span style={{ fontSize: "0.78rem", fontWeight: 700, color: "#059669" }}>
                        ✓ Envoyée à : {rapportTarget.rapportV2DestinataireGmail}
                      </span>
                    )}
                  </div>
                  {gmailResult && (
                    <div style={{ padding: "0.65rem", borderRadius: "0.45rem", backgroundColor: "#ecfdf5", border: "1px solid #a7f3d0", fontSize: "0.82rem", color: "#065f46" }}>
                      <div>{gmailResult.message}</div>
                      <a
                        href={gmailResult.gmailComposeUrl}
                        target="_blank"
                        rel="noopener noreferrer"
                        style={{ display: "inline-flex", alignItems: "center", gap: "0.3rem", marginTop: "0.4rem", fontWeight: 700, color: "#1d4ed8" }}
                      >
                        <ExternalLink size={14} />
                        Ouvrir le brouillon dans Gmail
                      </a>
                    </div>
                  )}
                </>
              ) : (
                <p style={{ margin: 0, fontSize: "0.84rem", color: "#4338ca" }}>
                  En attente du dépôt de la V2 finale par l&apos;étudiant (après corrections de la V1).
                </p>
              )}
            </div>
          </div>
        )}
      </Modal>
    </div>
  );
}
