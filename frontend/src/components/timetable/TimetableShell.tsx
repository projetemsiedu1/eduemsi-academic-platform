"use client";

import { Suspense, useEffect, useRef, useState, type ReactNode } from "react";
import Link from "next/link";
import { usePathname, useRouter } from "next/navigation";
import { ApiClient, ApiError } from "@/lib/api-client";
import { roleHomePath, type AcademicUser } from "@/lib/auth";
import { TimetableProvider, useTimetable } from "@/context/TimetableContext";
import { TimetableSidebar } from "./TimetableSidebar";

const PLANNER_ROLES = ["ROLE_SUPER_ADMIN", "ROLE_RESPONSABLE_PLANNING"];

function isPlannerRole(role: string): boolean {
  return PLANNER_ROLES.includes(role);
}

function canAccessTimetableRoute(role: string, pathname: string): boolean {
  if (isPlannerRole(role)) {
    return pathname !== "/timetable/student" && pathname !== "/timetable/teacher";
  }
  if (role === "ROLE_ETUDIANT") {
    return pathname === "/timetable/student" || pathname.startsWith("/timetable/pfe/pv/");
  }
  if (role === "ROLE_PROFESSEUR_PERMANENT" || role === "ROLE_PROFESSEUR_VACATAIRE") {
    return pathname === "/timetable/teacher" || pathname.startsWith("/timetable/pfe/pv/");
  }
  if (role === "ROLE_RESPONSABLE_PFE" || role === "ROLE_RESPONSABLE_FILIERE") {
    return pathname === "/timetable/pfe" || pathname.startsWith("/timetable/pfe/");
  }
  return false;
}

export function TimetableShell({ children }: { children: ReactNode }) {
  return (
    <Suspense
      fallback={
        <main className="planning-access" role="status">
          Vérification de votre accès…
        </main>
      }
    >
      <TimetableShellInner>{children}</TimetableShellInner>
    </Suspense>
  );
}

function TimetableShellInner({ children }: { children: ReactNode }) {
  const router = useRouter();
  const pathname = usePathname();
  const [session, setSession] = useState<{
    status: "loading" | "ready" | "error";
    role: string;
  }>({ status: "loading", role: "" });
  const [retry, setRetry] = useState(0);
  useEffect(() => {
    let active = true;
    if (!ApiClient.getToken()) {
      router.replace("/login");
      return;
    }
    ApiClient.get<AcademicUser>("/auth/me")
      .then((user) => {
        if (active) {
          setSession({ status: "ready", role: user.role });
        }
      })
      .catch((error) => {
        if (!active) return;
        if (error instanceof ApiError && error.status === 401) {
          ApiClient.clearToken();
          router.replace("/login");
        } else setSession({ status: "error", role: "" });
      });
    return () => {
      active = false;
    };
  }, [router, retry]);
  if (session.status === "loading")
    return (
      <TimetableProvider enabled={false}>
        <main className="planning-access" role="status">
          Vérification de votre accès…
        </main>
        <div hidden>{children}</div>
      </TimetableProvider>
    );
  if (session.status === "error")
    return (
      <main className="planning-access">
        <h1>Connexion au serveur indisponible</h1>
        <p>Votre session n’a pas pu être vérifiée.</p>
        <button onClick={() => setRetry((value) => value + 1)}>
          Réessayer
        </button>
        <Link href="/login">Retour à la connexion</Link>
      </main>
    );
  if (!canAccessTimetableRoute(session.role, pathname))
    return (
      <main className="planning-access">
        <h1>Accès réservé à cet espace</h1>
        <p>
          Votre profil dispose de son propre espace dédié.
        </p>
        <Link href={roleHomePath(session.role)}>Aller à mon espace</Link>
      </main>
    );
  const plannerEnabled = isPlannerRole(session.role);
  return (
    <TimetableProvider enabled={plannerEnabled}>
      <Workspace userRole={session.role}>{children}</Workspace>
    </TimetableProvider>
  );
}

function Workspace({
  children,
  userRole,
}: {
  children: ReactNode;
  userRole: string;
}) {
  const {
    mobileMenuOpen,
    setMobileMenuOpen,
    mode,
    isPlanningEnabled,
    switchMode,
    loading,
    error,
    notice,
    reload,
    busy,
  } = useTimetable();
  const menu = useRef<HTMLDialogElement>(null);
  useEffect(() => {
    if (mobileMenuOpen && !menu.current?.open) menu.current?.showModal();
    if (!mobileMenuOpen && menu.current?.open) menu.current.close();
  }, [mobileMenuOpen]);
  return (
    <div className="planning-app">
      <a className="skip-link" href="#planning-main">
        Aller au contenu de planification
      </a>
      <div className="planning-desktop-nav">
        <TimetableSidebar userRole={userRole} />
      </div>
      <dialog
        ref={menu}
        className="planning-mobile-dialog"
        aria-label="Navigation de planification"
        onCancel={() => setMobileMenuOpen(false)}
        onClick={(event) => {
          if (event.target === event.currentTarget) setMobileMenuOpen(false);
        }}
      >
        <TimetableSidebar
          userRole={userRole}
          onCloseMobile={() => setMobileMenuOpen(false)}
        />
      </dialog>
      <div className="planning-main" id="planning-main">
        {isPlanningEnabled && (
          <div
            className={`planning-data-source ${mode === "demo" ? "planning-demo" : ""}`}
          >
            <span>
              {mode === "demo"
                ? "Démonstration — données fictives, modifications temporaires"
                : "Données partagées du serveur"}
            </span>
            <button
              disabled={busy || loading}
              onClick={() => switchMode(mode === "live" ? "demo" : "live")}
            >
              {mode === "live"
                ? "Explorer la démonstration"
                : "Revenir aux données réelles"}
            </button>
          </div>
        )}
        {error && (
          <div className="planning-feedback error" role="alert">
            {error}
            {mode === "live" && (
              <button disabled={busy} onClick={() => void reload()}>
                Réessayer
              </button>
            )}
          </div>
        )}
        {notice && (
          <div className="planning-feedback" role="status">
            {notice}
          </div>
        )}
        {loading && (
          <div className="planning-loading" role="status">
            Chargement des ressources académiques…
          </div>
        )}
        <div hidden={loading}>{children}</div>
      </div>
    </div>
  );
}
