"use client";

import { useEffect, useRef, useState, type ReactNode } from "react";
import Link from "next/link";
import { usePathname, useRouter } from "next/navigation";
import { ApiClient, ApiError } from "@/lib/api-client";
import type { AcademicUser } from "@/lib/auth";
import { TimetableProvider, useTimetable } from "@/context/TimetableContext";
import { TimetableSidebar } from "./TimetableSidebar";

function canAccessRoute(role: string, pathname: string): boolean {
  if (["ROLE_SUPER_ADMIN", "ROLE_RESPONSABLE_PLANNING"].includes(role)) {
    return true;
  }
  if (["ROLE_RESPONSABLE_PFE", "ROLE_RESPONSABLE_FILIERE"].includes(role)) {
    return pathname.startsWith("/timetable/pfe") || pathname === "/timetable";
  }
  if (["ROLE_PROFESSEUR_PERMANENT", "ROLE_PROFESSEUR_VACATAIRE"].includes(role)) {
    return (
      pathname.startsWith("/timetable/teacher") ||
      pathname.startsWith("/timetable/pfe/pv")
    );
  }
  if (role === "ROLE_ETUDIANT") {
    return (
      pathname.startsWith("/timetable/student") ||
      pathname.startsWith("/timetable/pfe/pv")
    );
  }
  return false;
}

export function TimetableShell({ children }: { children: ReactNode }) {
  const router = useRouter();
  const pathname = usePathname();
  const [user, setUser] = useState<AcademicUser | null>(null);
  const [access, setAccess] = useState<
    "loading" | "granted" | "denied" | "error"
  >("loading");
  const [retry, setRetry] = useState(0);

  useEffect(() => {
    let active = true;
    if (!ApiClient.getToken()) {
      router.replace("/login");
      return;
    }
    ApiClient.get<AcademicUser>("/auth/me")
      .then((profile) => {
        if (!active) return;
        setUser(profile);
        setAccess(canAccessRoute(profile.role, pathname) ? "granted" : "denied");
      })
      .catch((error) => {
        if (!active) return;
        if (error instanceof ApiError && error.status === 401) {
          ApiClient.clearToken();
          router.replace("/login");
        } else setAccess("error");
      });
    return () => {
      active = false;
    };
  }, [router, retry, pathname]);

  if (access === "loading")
    return (
      <main className="planning-access" role="status">
        Vérification de votre accès…
      </main>
    );
  if (access === "denied")
    return (
      <main className="planning-access">
        <h1>Accès réservé</h1>
        <p>
          Votre rôle actuel ne dispose pas des autorisations pour cette page.
        </p>
        <Link href="/dashboard">Retour à mon espace</Link>
      </main>
    );
  if (access === "error")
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

  const isPlanningRole = user
    ? ["ROLE_SUPER_ADMIN", "ROLE_RESPONSABLE_PLANNING"].includes(user.role)
    : false;

  return (
    <TimetableProvider skipPlanningFetch={!isPlanningRole}>
      <Workspace user={user} isPlanningRole={isPlanningRole}>
        {children}
      </Workspace>
    </TimetableProvider>
  );
}

function Workspace({
  children,
  user,
  isPlanningRole,
}: {
  children: ReactNode;
  user: AcademicUser | null;
  isPlanningRole: boolean;
}) {
  const {
    mobileMenuOpen,
    setMobileMenuOpen,
    mode,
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
        Aller au contenu principal
      </a>
      <div className="planning-desktop-nav">
        <TimetableSidebar user={user} />
      </div>
      <dialog
        ref={menu}
        className="planning-mobile-dialog"
        aria-label="Navigation académique"
        onCancel={() => setMobileMenuOpen(false)}
        onClick={(event) => {
          if (event.target === event.currentTarget) setMobileMenuOpen(false);
        }}
      >
        <TimetableSidebar
          user={user}
          onCloseMobile={() => setMobileMenuOpen(false)}
        />
      </dialog>
      <div className="planning-main" id="planning-main">
        {isPlanningRole && (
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
        {isPlanningRole && error && (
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
        {isPlanningRole && loading && (
          <div className="planning-loading" role="status">
            Chargement des ressources académiques…
          </div>
        )}
        <div hidden={isPlanningRole && loading}>{children}</div>
      </div>
    </div>
  );
}
