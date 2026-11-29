"use client";

import { useEffect, useState } from "react";
import { TimetableHeader } from "@/components/timetable/TimetableHeader";
import { TeacherSurveillances } from "@/components/timetable/TeacherSurveillances";
import { TeacherJurysTab, TeacherSujetsTab } from "@/components/timetable/TeacherPfeSection";
import { ApiClient } from "@/lib/api-client";
import type { ExamenDto } from "@/types/exams";
import type { SeanceItem } from "@/types/student";
import { GraduationCap, ShieldCheck, Clock, Users } from "lucide-react";

interface EnseignantProfil {
  id: number;
  matricule: string;
  nom: string;
  prenom: string;
  email: string;
  specialite?: string;
  grade?: string;
  typeContrat: "PERMANENT" | "VACATAIRE" | string;
  heuresContractuellesSemaine: number;
  heuresPlanifiees: number;
}

export function TeacherPortalView() {
  const [activeTab, setActiveTab] = useState<"SURVEILLANCES" | "COURS" | "SUJETS" | "JURYS">("SURVEILLANCES");
  const [profil, setProfil] = useState<EnseignantProfil | null>(null);
  const [seances, setSeances] = useState<SeanceItem[]>([]);
  const [surveillances, setSurveillances] = useState<ExamenDto[]>([]);
  const [loading, setLoading] = useState(true);

  useEffect(() => {
    let active = true;
    async function loadTeacherData() {
      setLoading(true);
      const [profRes, emploiRes, survRes] = await Promise.allSettled([
        ApiClient.get<EnseignantProfil>("/enseignants/me"),
        ApiClient.get<SeanceItem[]>("/enseignants/me/emploi"),
        ApiClient.get<ExamenDto[]>("/examens/surveillances/me"),
      ]);
      if (!active) return;
      if (profRes.status === "fulfilled" && profRes.value) setProfil(profRes.value);
      if (emploiRes.status === "fulfilled" && Array.isArray(emploiRes.value)) setSeances(emploiRes.value);
      if (survRes.status === "fulfilled" && Array.isArray(survRes.value)) setSurveillances(survRes.value);
      setLoading(false);
    }
    void loadTeacherData();
    return () => {
      active = false;
    };
  }, []);

  const distinctGroupes = Array.from(
    new Set(seances.map((s) => s.groupeNom).filter((g) => Boolean(g && g.trim())))
  );
  const plannedHours = seances.reduce((acc, s) => acc + (s.dureeMinutes || 90) / 60, 0);
  const displayHours = profil?.heuresPlanifiees ? profil.heuresPlanifiees : plannedHours;
  const contractHours = profil?.heuresContractuellesSemaine ?? 18;
  const fullName = profil ? `${profil.prenom} ${profil.nom}`.trim() : "Espace Enseignant";

  return (
    <div className="planning-overview">
      <TimetableHeader
        title={`Espace Enseignant · ${fullName}`}
        subtitle="Gérez vos séances de cours, surveillances d'examens, sujets PFE proposés et évaluations de jurys."
      />

      {/* STATS CARDS */}
      <div
        className="planning-stats-grid grid grid-cols-1 sm:grid-cols-2 lg:grid-cols-4 gap-4 mb-6"
        style={{ display: "grid", gridTemplateColumns: "repeat(auto-fit, minmax(220px, 1fr))", gap: "1rem", marginBottom: "1.5rem" }}
      >
        <div
          className="planning-stat-card bg-white border border-slate-200 rounded-xl p-5 shadow-sm flex flex-col gap-1.5"
          style={{ backgroundColor: "var(--surface)", border: "1px solid var(--border)", borderRadius: "0.75rem", padding: "1.15rem 1.25rem", display: "flex", flexDirection: "column", gap: "0.4rem", boxShadow: "0 1px 3px rgba(0,0,0,0.05)" }}
        >
          <div className="planning-stat-header flex items-center justify-between text-xs font-semibold text-slate-500 uppercase tracking-wide">
            <span>Surveillances Assignées</span>
            <ShieldCheck size={20} className="text-emerald-600" />
          </div>
          <p className="planning-stat-value text-2xl font-bold tracking-tight mt-1" style={{ color: "#059669", margin: "0.2rem 0 0" }}>
            {loading ? "…" : `${surveillances.length} Épreuve(s)`}
          </p>
          <span className="planning-stat-hint text-xs text-slate-500">Examens sous votre contrôle</span>
        </div>

        <div
          className="planning-stat-card bg-white border border-slate-200 rounded-xl p-5 shadow-sm flex flex-col gap-1.5"
          style={{ backgroundColor: "var(--surface)", border: "1px solid var(--border)", borderRadius: "0.75rem", padding: "1.15rem 1.25rem", display: "flex", flexDirection: "column", gap: "0.4rem", boxShadow: "0 1px 3px rgba(0,0,0,0.05)" }}
        >
          <div className="planning-stat-header flex items-center justify-between text-xs font-semibold text-slate-500 uppercase tracking-wide">
            <span>Volume d&apos;Enseignement</span>
            <Clock size={20} className="text-emerald-600" />
          </div>
          <p className="planning-stat-value text-2xl font-bold tracking-tight text-slate-900 mt-1" style={{ margin: "0.2rem 0 0" }}>
            {loading ? "…" : `${displayHours}h / ${contractHours}h`}
          </p>
          <span className="planning-stat-hint text-xs text-slate-500">
            Contrat {profil?.typeContrat ?? "PERMANENT"}
          </span>
        </div>

        <div
          className="planning-stat-card bg-white border border-slate-200 rounded-xl p-5 shadow-sm flex flex-col gap-1.5"
          style={{ backgroundColor: "var(--surface)", border: "1px solid var(--border)", borderRadius: "0.75rem", padding: "1.15rem 1.25rem", display: "flex", flexDirection: "column", gap: "0.4rem", boxShadow: "0 1px 3px rgba(0,0,0,0.05)" }}
        >
          <div className="planning-stat-header flex items-center justify-between text-xs font-semibold text-slate-500 uppercase tracking-wide">
            <span>Groupes Pris en Charge</span>
            <Users size={20} className="text-emerald-600" />
          </div>
          <p className="planning-stat-value text-2xl font-bold tracking-tight text-slate-900 mt-1" style={{ margin: "0.2rem 0 0" }}>
            {loading ? "…" : `${distinctGroupes.length} Groupe(s)`}
          </p>
          <span className="planning-stat-hint text-xs text-slate-500">
            {distinctGroupes.length > 0 ? distinctGroupes.join(", ") : "Aucune séance planifiée"}
          </span>
        </div>

        <div
          className="planning-stat-card bg-white border border-slate-200 rounded-xl p-5 shadow-sm flex flex-col gap-1.5"
          style={{ backgroundColor: "var(--surface)", border: "1px solid var(--border)", borderRadius: "0.75rem", padding: "1.15rem 1.25rem", display: "flex", flexDirection: "column", gap: "0.4rem", boxShadow: "0 1px 3px rgba(0,0,0,0.05)" }}
        >
          <div className="planning-stat-header flex items-center justify-between text-xs font-semibold text-slate-500 uppercase tracking-wide">
            <span>Statut de Qualification</span>
            <GraduationCap size={20} className="text-emerald-600" />
          </div>
          <p className="planning-stat-value text-2xl font-bold tracking-tight text-slate-900 mt-1" style={{ fontSize: "1.2rem", color: "#0f172a", margin: "0.2rem 0 0" }}>
            {profil?.grade || "Enseignant EMSI"}
          </p>
          <span className="planning-stat-hint text-xs text-slate-500">
            {profil?.specialite || "Corps enseignant"}
          </span>
        </div>
      </div>

      {/* ONGLETS NAVIGATION */}
      <div style={{ display: "flex", gap: "0.5rem", borderBottom: "1px solid var(--border)", marginBottom: "1.5rem", flexWrap: "wrap" }}>
        <button
          onClick={() => setActiveTab("SURVEILLANCES")}
          style={{
            padding: "0.75rem 1.25rem",
            fontWeight: 600,
            fontSize: "0.875rem",
            borderBottom: activeTab === "SURVEILLANCES" ? "2px solid #059669" : "2px solid transparent",
            color: activeTab === "SURVEILLANCES" ? "#059669" : "var(--muted)",
            background: "none",
            borderTop: 0,
            borderLeft: 0,
            borderRight: 0,
            cursor: "pointer",
          }}
        >
          Mes Surveillances d&apos;Examens & Contrôle Anti-Triche
        </button>
        <button
          onClick={() => setActiveTab("COURS")}
          style={{
            padding: "0.75rem 1.25rem",
            fontWeight: 600,
            fontSize: "0.875rem",
            borderBottom: activeTab === "COURS" ? "2px solid #059669" : "2px solid transparent",
            color: activeTab === "COURS" ? "#059669" : "var(--muted)",
            background: "none",
            borderTop: 0,
            borderLeft: 0,
            borderRight: 0,
            cursor: "pointer",
          }}
        >
          Planning des Cours Enseignés ({seances.length})
        </button>
        <button
          onClick={() => setActiveTab("SUJETS")}
          style={{
            padding: "0.75rem 1.25rem",
            fontWeight: 600,
            fontSize: "0.875rem",
            borderBottom: activeTab === "SUJETS" ? "2px solid #059669" : "2px solid transparent",
            color: activeTab === "SUJETS" ? "#059669" : "var(--muted)",
            background: "none",
            borderTop: 0,
            borderLeft: 0,
            borderRight: 0,
            cursor: "pointer",
          }}
        >
          Mes Sujets PFE (Catalogue)
        </button>
        <button
          onClick={() => setActiveTab("JURYS")}
          style={{
            padding: "0.75rem 1.25rem",
            fontWeight: 600,
            fontSize: "0.875rem",
            borderBottom: activeTab === "JURYS" ? "2px solid #059669" : "2px solid transparent",
            color: activeTab === "JURYS" ? "#059669" : "var(--muted)",
            background: "none",
            borderTop: 0,
            borderLeft: 0,
            borderRight: 0,
            cursor: "pointer",
          }}
        >
          Mes Jurys & Soutenances PFE
        </button>
      </div>

      {activeTab === "SURVEILLANCES" && <TeacherSurveillances />}
      {activeTab === "SUJETS" && <TeacherSujetsTab />}
      {activeTab === "JURYS" && <TeacherJurysTab />}

      {activeTab === "COURS" && (
        <div style={{ backgroundColor: "var(--surface)", borderRadius: "0.75rem", border: "1px solid var(--border)", padding: "1.5rem" }}>
          <h3 style={{ fontSize: "1.1rem", fontWeight: 700, marginBottom: "1rem" }}>
            Planning Hebdomadaire d&apos;Enseignement ({fullName})
          </h3>
          {loading ? (
            <p style={{ color: "var(--muted)", fontSize: "0.875rem" }}>Chargement de vos séances...</p>
          ) : seances.length === 0 ? (
            <p style={{ color: "var(--muted)", fontSize: "0.875rem" }}>
              Aucune séance d&apos;enseignement planifiée pour le moment.
            </p>
          ) : (
            <div style={{ overflowX: "auto" }}>
              <table className="planning-table">
                <thead>
                  <tr>
                    <th>Jour</th>
                    <th>Horaires</th>
                    <th>Module</th>
                    <th>Groupe</th>
                    <th>Salle & Campus</th>
                    <th>Type</th>
                  </tr>
                </thead>
                <tbody>
                  {seances.map((s) => {
                    const isTp = s.typeSalle === "LI_PC" || s.typeSalle === "LR_RESEAUX";
                    return (
                      <tr key={s.id}>
                        <td><strong>{s.jourSemaine}</strong></td>
                        <td>{s.horaireDebut?.substring(0, 5)} - {s.horaireFin?.substring(0, 5)}</td>
                        <td>{s.elementModuleIntitule || s.moduleNom}</td>
                        <td>{s.groupeNom}</td>
                        <td>{s.salleCode}{s.campusNom ? ` (${s.campusNom})` : ""}</td>
                        <td>
                          <span className={`badge ${isTp ? "badge-tp" : "badge-cours"}`}>
                            {isTp ? "TP" : "COURS"}
                          </span>
                        </td>
                      </tr>
                    );
                  })}
                </tbody>
              </table>
            </div>
          )}
        </div>
      )}
    </div>
  );
}
